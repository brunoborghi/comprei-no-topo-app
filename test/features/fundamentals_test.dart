import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_catalog_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comprei_no_topo_app/features/market_news/data/models/live_quote_model.dart';
import 'package:comprei_no_topo_app/features/market_news/data/models/dados_de_mercado_models.dart';

void main() {
  test(
    'Dois papéis preservam preços. Ausência de múltiplo bloqueia score.',
    () {
      ScreenerSecurityEntity paper(
        String ticker,
        double price,
        Set<ScreenerMetric> missing,
      ) => ScreenerSecurityEntity(
        ticker: ticker,
        name: 'Emissor',
        assetClass: AssetClass.acoesBr,
        sector: 'Petróleo',
        price: price,
        pl: price / 2,
        pvp: 1,
        dyPct: 5,
        roePct: 0,
        unavailable: missing,
      );
      final common = paper('PETR3', 30, {});
      final preferred = paper('PETR4', 24, {ScreenerMetric.pvp});
      expect(common.metric(ScreenerMetric.pl), 15);
      expect(preferred.metric(ScreenerMetric.pl), 12);
      expect(preferred.metric(ScreenerMetric.roe), 0);
      expect(preferred.metric(ScreenerMetric.pvp), isNull);
      expect(preferred.fundamentalScore, isNull);
      expect(common.fundamentalScore, isNotNull);
    },
  );
  test('Volume em unidades não cria liquidez financeira média', () {
    final profile = DynamicAssetProfileModel.fromJson({
      'ticker': 'PETR3',
      'price': 42,
      'fundamentals': {
        'sessionVolumeUnits': 12345,
        'liquidezMediaM': null,
        'roePct': 0,
      },
    }).entity;
    expect(profile.fundamentals.sessionVolumeUnits, 12345);
    expect(profile.fundamentals.liquidezMediaM, isNull);
    expect(profile.fundamentals.roePct, 0);
    expect(profile.fundamentals.pl, isNull);
  });
  test('CVM mantém exercício, lacuna e zero distintos', () {
    final data = CvmFinancialsModel.fromJson({
      'ticker': 'PETR4',
      'source': 'dump',
      'fiscalYear': 2025,
      'reasons': {'cagrRevenue5yPct': 'six_consecutive_years_required'},
      'ratios': {'roePct': 0, 'netMarginPct': -5},
      'balances': [
        {'year': 2025, 'equityBn': 0},
      ],
    });
    expect(data.ratios.fiscalYear, 2025);
    expect(data.ratios.roePct, 0);
    expect(data.ratios.netMarginPct, -5);
    expect(data.ratios.roicPct, isNull);
    expect(
      data.ratios.reasons['cagrRevenue5yPct'],
      'six_consecutive_years_required',
    );
    expect(data.balances.single.equityBn, 0);
    expect(data.balances.single.netDebtBn, isNull);
  });
}
