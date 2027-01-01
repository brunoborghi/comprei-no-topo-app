import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';

import '../../../market_news/domain/entities/fundamentals_readings.dart';
import '../services/explore_catalog_service.dart';
import '../services/explore_listings.dart';
import 'load_explore_profiles.dart';

typedef ComparisonResult = ({
  List<ScreenerSecurityEntity> items,
  Map<String, CvmRatiosEntity> ratios,
});

final class CompareSecurities {
  const CompareSecurities(this._profiles, this._intelligence);
  final LoadExploreProfiles _profiles;
  final MarketIntelligenceRepository _intelligence;
  static const maximum = 4;
  Future<ComparisonResult> call(
    MarketRead read,
    List<ScreenerSecurityEntity> selected, {
    bool force = false,
  }) async {
    final ratios = <String, CvmRatiosEntity>{};
    Future<void> financials(ScreenerSecurityEntity security) async {
      if (security.assetClass != AssetClass.acoesBr ||
          !RegExp(r'^[A-Z]{4}\d{1,2}$').hasMatch(security.ticker)) {
        return;
      }
      final result = await _intelligence.getCvmFinancials(
        security.ticker,
        read: read,
      );
      // CVM is optional. A missing or failed lookup must preserve the quote.
      final data = result.dataOrNull;
      if (read.cancelled ||
          data == null ||
          data.ticker != security.ticker ||
          !const {
            'brapi',
            'dump',
            'dadosdemercado_api',
          }.contains(data.source)) {
        return;
      }
      final r = data.ratios;
      // A leitura nova já vem conferida, com o motivo do que falta.
      if (data.source == 'brapi' || r.fiscalYear != null) {
        ratios[security.ticker] = r;
        return;
      }
      final rows = data.incomes.reversed.take(6).toList();
      final fullPeriod =
          rows.length == 6 &&
          rows.asMap().entries.every(
            (e) => e.value.year == rows.first.year - e.key,
          );
      // Old dumps have no independent ROIC observation.
      ratios[security.ticker] = CvmRatiosEntity(
        fiscalYear: r.fiscalYear,
        reasons: r.reasons,
        roePct: r.roePct,
        roicPct: data.source == 'dump' ? null : r.roicPct,
        netMarginPct: r.netMarginPct,
        ebitdaMarginPct: r.ebitdaMarginPct,
        netDebtToEbitda: r.netDebtToEbitda,
        currentLiquidity: r.currentLiquidity,
        cagrRevenue5yPct:
            fullPeriod && rows.every((r) => (r.revenueBn ?? 0) > 0)
            ? r.cagrRevenue5yPct
            : null,
        cagrNetIncome5yPct:
            fullPeriod && rows.every((r) => (r.netIncomeBn ?? 0) > 0)
            ? r.cagrNetIncome5yPct
            : null,
      );
    }

    final indicators = <String, Map<ScreenerKey, double>>{
      for (final item in selected) item.ticker: item.indicators,
    };
    // A lista já trouxe a linha de quem foi escolhido nela: só falta pedir a dos
    // demais. Sem resposta, fica o que o perfil informar.
    Future<void> screener(ScreenerSecurityEntity security) async {
      final market = ExploreCriteria(assetClass: security.assetClass).market;
      if (market == null || !force && security.indicators.isNotEmpty) return;
      final result = await _intelligence.searchScreener(
        ScreenerQuery(
          market: market,
          search: security.ticker,
          limit: ScreenerQuery.maxLimit,
        ),
        read: read,
      );
      for (final row
          in result.dataOrNull?.dataOrNull?.items ??
              const <ScreenerListing>[]) {
        if (row.symbol.trim().toUpperCase() == security.ticker) {
          indicators[security.ticker] = row.metrics;
        }
      }
    }

    final profiles = _profiles(read, selected, force: force);
    await Future.wait([...selected.map(financials), ...selected.map(screener)]);
    final updates = await profiles;
    return (
      items: List<ScreenerSecurityEntity>.unmodifiable(
        selected.map(
          (item) => ExploreListings.withIndicators(
            updates[item.identityKey] ?? item,
            indicators[item.ticker]!,
          ),
        ),
      ),
      ratios: Map<String, CvmRatiosEntity>.unmodifiable(ratios),
    );
  }
}
