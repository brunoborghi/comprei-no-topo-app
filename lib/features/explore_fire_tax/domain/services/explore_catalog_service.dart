import 'dart:math' as math;

import 'package:comprei_no_topo_app/features/market_news/domain/entities/live_quote_entity.dart';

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
    this.fiiSegment,
    this.vacancyPct,
    this.capRatePct,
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

  // FII-specific fields
  final String? fiiSegment; // Tijolo, Papel, Híbrido, FOF
  final double? vacancyPct;
  final double? capRatePct;
  final double? lastDividendBrl;
  final double? dailyLiquidityM;

  /// Bazin ceiling margin (6% target yield).
  double? get bazinMarginPct {
    if (dyPct <= 0 || price <= 0) return null;
    final annualDiv = price * (dyPct / 100.0);
    final ceiling = annualDiv / 0.06;
    return ((ceiling - price) / price) * 100.0;
  }

  /// Graham fair-value margin (`sqrt(22.5 * LPA * VPA)`).
  double? get grahamMarginPct {
    if (pl <= 0 || pvp <= 0 || price <= 0) return null;
    final lpa = price / pl;
    final vpa = price / pvp;
    if (lpa <= 0 || vpa <= 0) return null;
    final fairValue = math.sqrt(22.5 * lpa * vpa);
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
    fiiSegment,
    vacancyPct,
    capRatePct,
    lastDividendBrl,
    dailyLiquidityM,
  ];
}

final class ExploreCatalogService {
  const ExploreCatalogService();

  static const List<ScreenerSecurityEntity> catalog = [
    ScreenerSecurityEntity(
      ticker: 'ITUB4',
      name: 'Itaú Unibanco PN',
      assetClass: AssetClass.acoesBr,
      sector: 'Bancos',
      price: 35.80,
      pl: 8.6,
      pvp: 1.75,
      dyPct: 7.4,
      roePct: 21.5,
      roicPct: 18.2,
      netMarginPct: 24.8,
      cagrRev5yPct: 10.4,
      cagrNet5yPct: 11.8,
      annualVolatilityPct: 21.4,
      beta: 0.89,
    ),
    ScreenerSecurityEntity(
      ticker: 'BBAS3',
      name: 'Banco do Brasil ON',
      assetClass: AssetClass.acoesBr,
      sector: 'Bancos',
      price: 27.40,
      pl: 4.3,
      pvp: 0.88,
      dyPct: 9.8,
      roePct: 20.4,
      roicPct: 16.5,
      netMarginPct: 22.1,
      cagrRev5yPct: 11.2,
      cagrNet5yPct: 15.6,
      annualVolatilityPct: 25.8,
      beta: 1.04,
    ),
    ScreenerSecurityEntity(
      ticker: 'BBSE3',
      name: 'BB Seguridade ON',
      assetClass: AssetClass.acoesBr,
      sector: 'Seguros',
      price: 36.20,
      pl: 8.9,
      pvp: 6.40,
      dyPct: 9.6,
      roePct: 72.4,
      roicPct: 58.0,
      netMarginPct: 68.2,
      cagrRev5yPct: 9.8,
      cagrNet5yPct: 12.1,
      annualVolatilityPct: 18.6,
      beta: 0.62,
    ),
    ScreenerSecurityEntity(
      ticker: 'WEGE3',
      name: 'WEG S.A. ON',
      assetClass: AssetClass.acoesBr,
      sector: 'Bens Industriais',
      price: 52.40,
      pl: 34.2,
      pvp: 11.4,
      dyPct: 1.65,
      roePct: 33.1,
      evEbitda: 25.4,
      roicPct: 29.8,
      netMarginPct: 17.6,
      debtEbitda: -0.35,
      cagrRev5yPct: 21.3,
      cagrNet5yPct: 28.4,
      annualVolatilityPct: 26.2,
      beta: 0.78,
    ),
    ScreenerSecurityEntity(
      ticker: 'TAEE11',
      name: 'Taesa Unit',
      assetClass: AssetClass.acoesBr,
      sector: 'Energia Elétrica',
      price: 34.90,
      pl: 9.1,
      pvp: 1.72,
      dyPct: 8.9,
      roePct: 18.8,
      evEbitda: 8.4,
      roicPct: 12.6,
      netMarginPct: 44.5,
      debtEbitda: 3.60,
      cagrRev5yPct: 8.2,
      cagrNet5yPct: 7.4,
      annualVolatilityPct: 16.9,
      beta: 0.54,
    ),
    ScreenerSecurityEntity(
      ticker: 'HGLG11',
      name: 'CSHG Logística FII',
      assetClass: AssetClass.fiis,
      sector: 'Logística',
      price: 162.50,
      pl: 0,
      pvp: 1.02,
      dyPct: 8.6,
      roePct: 8.8,
      annualVolatilityPct: 11.4,
      beta: 0.36,
      fiiSegment: 'Tijolo',
      vacancyPct: 5.4,
      capRatePct: 8.9,
      lastDividendBrl: 1.10,
      dailyLiquidityM: 7.8,
    ),
    ScreenerSecurityEntity(
      ticker: 'BTLG11',
      name: 'BTG Pactual Logística FII',
      assetClass: AssetClass.fiis,
      sector: 'Logística',
      price: 101.80,
      pl: 0,
      pvp: 0.99,
      dyPct: 9.2,
      roePct: 9.4,
      annualVolatilityPct: 10.8,
      beta: 0.34,
      fiiSegment: 'Tijolo',
      vacancyPct: 2.1,
      capRatePct: 9.4,
      lastDividendBrl: 0.78,
      dailyLiquidityM: 11.2,
    ),
    ScreenerSecurityEntity(
      ticker: 'XPML11',
      name: 'XP Malls FII',
      assetClass: AssetClass.fiis,
      sector: 'Shoppings',
      price: 106.40,
      pl: 0,
      pvp: 0.95,
      dyPct: 9.8,
      roePct: 9.7,
      annualVolatilityPct: 12.2,
      beta: 0.42,
      fiiSegment: 'Tijolo',
      vacancyPct: 4.1,
      capRatePct: 9.6,
      lastDividendBrl: 0.92,
      dailyLiquidityM: 14.5,
    ),
    ScreenerSecurityEntity(
      ticker: 'MXRF11',
      name: 'Maxi Renda FII',
      assetClass: AssetClass.fiis,
      sector: 'Recebíveis',
      price: 10.12,
      pl: 0,
      pvp: 1.03,
      dyPct: 11.8,
      roePct: 11.5,
      annualVolatilityPct: 9.8,
      beta: 0.28,
      fiiSegment: 'Papel',
      vacancyPct: 0.0,
      capRatePct: 12.1,
      lastDividendBrl: 0.10,
      dailyLiquidityM: 12.4,
    ),
    ScreenerSecurityEntity(
      ticker: 'KNCR11',
      name: 'Kinea Rendimentos FII',
      assetClass: AssetClass.fiis,
      sector: 'Recebíveis',
      price: 103.80,
      pl: 0,
      pvp: 1.01,
      dyPct: 11.2,
      roePct: 11.1,
      annualVolatilityPct: 8.6,
      beta: 0.22,
      fiiSegment: 'Papel',
      vacancyPct: 0.0,
      capRatePct: 11.4,
      lastDividendBrl: 0.98,
      dailyLiquidityM: 9.6,
    ),
    ScreenerSecurityEntity(
      ticker: 'VISC11',
      name: 'Vinci Shopping Centers FII',
      assetClass: AssetClass.fiis,
      sector: 'Shoppings',
      price: 108.40,
      pl: 0,
      pvp: 0.87,
      dyPct: 9.1,
      roePct: 8.4,
      annualVolatilityPct: 12.9,
      beta: 0.45,
      fiiSegment: 'Tijolo',
      vacancyPct: 6.2,
      capRatePct: 9.3,
      lastDividendBrl: 0.82,
      dailyLiquidityM: 5.1,
    ),
    ScreenerSecurityEntity(
      ticker: 'AAPL',
      name: 'Apple Inc.',
      assetClass: AssetClass.stocksEua,
      sector: 'Tecnologia',
      price: 228.40,
      pl: 33.8,
      pvp: 45.2,
      dyPct: 0.44,
      roePct: 147.0,
      evEbitda: 24.8,
      roicPct: 54.0,
      netMarginPct: 26.4,
      debtEbitda: 0.42,
      cagrRev5yPct: 8.4,
      cagrNet5yPct: 12.9,
      annualVolatilityPct: 22.8,
      beta: 0.92,
    ),
    ScreenerSecurityEntity(
      ticker: 'NVDA',
      name: 'NVIDIA Corporation',
      assetClass: AssetClass.stocksEua,
      sector: 'Tecnologia',
      price: 138.50,
      pl: 48.0,
      pvp: 36.0,
      dyPct: 0.04,
      roePct: 91.0,
      evEbitda: 41.2,
      roicPct: 68.5,
      netMarginPct: 55.6,
      debtEbitda: -0.25,
      cagrRev5yPct: 64.2,
      cagrNet5yPct: 78.5,
      annualVolatilityPct: 44.5,
      beta: 1.55,
    ),
    ScreenerSecurityEntity(
      ticker: 'MSFT',
      name: 'Microsoft Corporation',
      assetClass: AssetClass.stocksEua,
      sector: 'Tecnologia',
      price: 428.00,
      pl: 34.5,
      pvp: 11.2,
      dyPct: 0.72,
      roePct: 35.8,
      evEbitda: 23.6,
      roicPct: 28.4,
      netMarginPct: 35.9,
      debtEbitda: -0.18,
      cagrRev5yPct: 14.2,
      cagrNet5yPct: 17.8,
      annualVolatilityPct: 21.6,
      beta: 0.88,
    ),
    ScreenerSecurityEntity(
      ticker: 'VOO',
      name: 'Vanguard S&P 500 ETF',
      assetClass: AssetClass.stocksEua,
      sector: 'ETF Índice EUA',
      price: 538.20,
      pl: 24.6,
      pvp: 4.6,
      dyPct: 1.28,
      roePct: 22.0,
      annualVolatilityPct: 15.8,
      beta: 0.72,
    ),
    ScreenerSecurityEntity(
      ticker: 'SCHD',
      name: 'Schwab US Dividend Equity ETF',
      assetClass: AssetClass.stocksEua,
      sector: 'ETF Dividendos EUA',
      price: 84.50,
      pl: 16.4,
      pvp: 3.1,
      dyPct: 3.52,
      roePct: 26.4,
      cagrNet5yPct: 9.4,
      annualVolatilityPct: 13.4,
      beta: 0.58,
    ),
  ];

  List<ScreenerSecurityEntity> filter({
    AssetClass? assetClass,
    double? maxPl,
    double? maxPvp,
    double? minDy,
    double? minRoe,
    String query = '',
  }) {
    final q = query.trim().toLowerCase();
    return catalog
        .where((item) {
          if (assetClass != null && item.assetClass != assetClass) return false;
          if (maxPl != null && item.pl > 0 && item.pl > maxPl) return false;
          if (maxPvp != null && item.pvp > maxPvp) return false;
          if (minDy != null && item.dyPct < minDy) return false;
          if (minRoe != null && item.roePct < minRoe) return false;
          if (q.isNotEmpty) {
            final match =
                item.ticker.toLowerCase().contains(q) ||
                item.name.toLowerCase().contains(q) ||
                item.sector.toLowerCase().contains(q);
            if (!match) return false;
          }
          return true;
        })
        .toList(growable: false);
  }
}
