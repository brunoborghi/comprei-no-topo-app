import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';

import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:equatable/equatable.dart';

enum ScreenerMetric { price, pl, pvp, dy, roe }

final class ScreenerSecurityEntity extends Equatable {
  const ScreenerSecurityEntity({
    required this.ticker,
    this.catalogTrace,
    this.listingKey,
    required this.name,
    required this.assetClass,
    required this.sector,
    required this.price,
    this.unavailable = const {},
    required this.pl,
    required this.pvp,
    required this.dyPct,
    required this.roePct,
    this.marketCapBi,
    this.change,
    this.low52,
    this.high52,
    this.lpa,
    this.vpa,
    this.evEbitda,
    this.roicPct,
    this.netMarginPct,
    this.debtEbitda,
    this.cagrRev5yPct,
    this.cagrNet5yPct,
    this.annualVolatilityPct,
    this.beta,
    this.currency,
    this.indicators = const {},
    this.lastDividendBrl,
    this.dailyLiquidityM,
  });

  final MarketTrace? catalogTrace;
  final String? listingKey;
  String get identityKey => listingKey ?? ticker;
  final String ticker;
  final String name;
  final AssetClass assetClass;
  final String sector;
  // Keep the numeric inputs used by existing calculations, but distinguish
  // missing feed fields from explicit zeros for display and sorting.
  final Set<ScreenerMetric> unavailable;

  double? metric(ScreenerMetric key) {
    if (unavailable.contains(key)) return null;
    final value = switch (key) {
      ScreenerMetric.price => price,
      ScreenerMetric.pl => pl,
      ScreenerMetric.pvp => pvp,
      ScreenerMetric.dy => dyPct,
      ScreenerMetric.roe => roePct,
    };
    return value.isFinite ? value : null;
  }

  final double price;
  final double pl;
  final double pvp;
  final double dyPct;
  final double roePct;
  final double? marketCapBi, change, low52, high52, lpa, vpa;
  final double? evEbitda;
  final double? roicPct;
  final double? netMarginPct;
  final double? debtEbitda;
  final double? cagrRev5yPct;
  final double? cagrNet5yPct;
  final double? annualVolatilityPct;
  final double? beta;

  /// A moeda do preço. Nula, a da classe.
  final CurrencyCode? currency;

  bool get inDollar =>
      (currency ??
          (assetClass == AssetClass.stocksEua
              ? CurrencyCode.usd
              : CurrencyCode.brl)) ==
      CurrencyCode.usd;

  /// O que o buscador da API devolveu. Vazio no ativo que veio do catálogo.
  final Map<ScreenerKey, double> indicators;
  final double? lastDividendBrl;
  final double? dailyLiquidityM;

  /// Bazin ceiling margin for the target yield.
  double? bazinMarginPct(double desiredDyPct) {
    if (dyPct <= 0 || price <= 0) return null;
    final annualDiv = price * (dyPct / 100.0);
    final ceiling = annualDiv / (desiredDyPct / 100.0);
    return ((ceiling - price) / price) * 100.0;
  }

  /// Graham fair-value margin (`sqrt(factor * LPA * VPA)`).
  double? grahamMarginPct(double factor) {
    if (pl <= 0 || pvp <= 0 || price <= 0) return null;
    final lpa = price / pl;
    final vpa = price / pvp;
    if (lpa <= 0 || vpa <= 0) return null;
    final fairValue = math.sqrt(factor * lpa * vpa);
    return ((fairValue - price) / price) * 100.0;
  }

  /// Deterministic Fundamentalist Score (0–100) matching `computeFundamentalChecklist`.
  int? get fundamentalScore {
    if (assetClass != AssetClass.acoesBr ||
        [
          ScreenerMetric.pl,
          ScreenerMetric.pvp,
          ScreenerMetric.dy,
          ScreenerMetric.roe,
        ].any((m) => metric(m) == null)) {
      return null;
    }
    var score = 50;
    if (dyPct >= 6.0) score += 12;
    if (roePct >= 15.0) score += 12;
    if (pl > 0 && pl <= 12.0) score += 10;
    if (pvp > 0 && pvp <= 1.5) score += 8;
    if (debtEbitda != null && debtEbitda! <= 2.0) score += 6;
    if (cagrNet5yPct != null && cagrNet5yPct! >= 8.0) score += 6;

    return score.clamp(25, 98);
  }

  @override
  List<Object?> get props => [
    listingKey,
    catalogTrace,
    ticker,
    name,
    assetClass,
    sector,
    unavailable,
    price,
    pl,
    pvp,
    dyPct,
    roePct,
    marketCapBi,
    change,
    low52,
    high52,
    lpa,
    vpa,
    evEbitda,
    roicPct,
    netMarginPct,
    debtEbitda,
    cagrRev5yPct,
    cagrNet5yPct,
    annualVolatilityPct,
    beta,
    currency,
    indicators,
    lastDividendBrl,
    dailyLiquidityM,
  ];
}
