import 'dart:convert';

import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';

import 'explore_catalog_service.dart';

abstract final class ExploreListings {
  static Map<String, ScreenerSecurityEntity> unique(
    Iterable<ScreenerSecurityEntity> pool,
  ) {
    final byTicker = <String, ScreenerSecurityEntity>{};
    final conflicts = <String>{};
    for (final s in pool) {
      if (byTicker[s.ticker] != null &&
          byTicker[s.ticker]!.identityKey != s.identityKey) {
        conflicts.add(s.ticker);
      }
      byTicker[s.ticker] = s;
    }
    byTicker.removeWhere((key, _) => conflicts.contains(key));
    return byTicker;
  }

  static String marketFor(AssetClass? assetClass) {
    if (assetClass == null) return 'todos';
    return switch (assetClass) {
      AssetClass.etfs => 'etfs',
      AssetClass.acoesBr => 'acoes',
      AssetClass.fiis => 'fiis',
      AssetClass.bdrs => 'bdrs',
      AssetClass.stocksEua => 'eua',
      AssetClass.cripto => 'cripto',
      // A API não tem filtro para a classe: ver [filteredHere].
      AssetClass.fundosListados ||
      AssetClass.tesouro ||
      AssetClass.rendaFixa ||
      AssetClass.previdenciaOutros => 'todos',
    };
  }

  /// A consulta traz todas as classes e a seleção é feita no app.
  static bool filteredHere(AssetClass? assetClass) =>
      assetClass == AssetClass.fundosListados;

  static AssetClass _parseAssetClass(MarketSearchItemEntity item) {
    final raw = item.assetClass.toLowerCase();
    final qt = item.quoteType.toLowerCase();
    if (AssetClass.fromContract(raw) == AssetClass.fundosListados) {
      return AssetClass.fundosListados;
    }
    if (raw.contains('fii')) return AssetClass.fiis;
    if (raw.contains('cripto') || qt == 'cryptocurrency') {
      return AssetClass.previdenciaOutros;
    }
    if (raw.contains('eua') ||
        raw.contains('stock') ||
        item.currency == 'USD') {
      return AssetClass.stocksEua;
    }
    if (raw.contains('tesouro')) return AssetClass.tesouro;
    if (raw.contains('renda fixa')) return AssetClass.rendaFixa;
    if (raw.contains('prev')) return AssetClass.previdenciaOutros;
    return AssetClass.acoesBr;
  }

  static ScreenerSecurityEntity fromCatalog(
    MarketSearchItemEntity item,
    DateTime now,
  ) {
    final ticker = item.displayTicker.trim().toUpperCase();
    final trace = item.trace;
    final price = trace == null ? item.price : trace.value('price', now);
    return ScreenerSecurityEntity(
      ticker: ticker,
      catalogTrace: trace,
      listingKey:
          trace?.instrumentId ??
          jsonEncode([
            item.exchange,
            item.currency,
            item.quoteType,
            item.assetClass,
            item.symbol,
          ]),
      name: item.name.isNotEmpty ? item.name : ticker,
      assetClass: _parseAssetClass(item),
      sector: item.sector.isNotEmpty ? item.sector : 'Mercado geral',
      price: price ?? 0.0,
      change: trace == null ? item.changePct : trace.value('changePct', now),
      unavailable: {
        if (price == null) ScreenerMetric.price,
        ScreenerMetric.pl,
        ScreenerMetric.pvp,
        ScreenerMetric.dy,
        ScreenerMetric.roe,
      },
      pl: 0.0,
      pvp: 0.0,
      dyPct: 0.0,
      roePct: 0.0,
      annualVolatilityPct: null,
      beta: null,
      fiiSegment:
          ['', 'fii', 'fiis'].contains(item.sector.trim().toLowerCase()) ||
              item.sector.toLowerCase().contains('miscellaneous')
          ? null
          : item.sector,
      dailyLiquidityM: null,
    );
  }

  static ScreenerSecurityEntity mergeProfile(
    ScreenerSecurityEntity item,
    DynamicAssetProfileEntity profile,
  ) {
    final fundamentals = profile.fundamentals;
    final lastDividend =
        profile.events
            .where((e) => e.amountPerShare != null && e.amountPerShare! > 0)
            .toList()
          ..sort((a, b) => b.exDate.compareTo(a.exDate));
    return ScreenerSecurityEntity(
      ticker: item.ticker,
      catalogTrace: item.catalogTrace,
      listingKey: item.listingKey,
      name: profile.name.isNotEmpty ? profile.name : item.name,
      assetClass: item.assetClass,
      sector: profile.sector.trim().isNotEmpty ? profile.sector : item.sector,
      price: profile.priceAvailable ? profile.price : item.price,
      // Profile change may use the start of a historical chart. Keep the daily catalog change.
      change: item.change,
      low52: (profile.fiftyTwoWeekLow ?? 0) > 0
          ? profile.fiftyTwoWeekLow
          : item.low52,
      high52: (profile.fiftyTwoWeekHigh ?? 0) > 0
          ? profile.fiftyTwoWeekHigh
          : item.high52,
      lpa: fundamentals.lpa ?? item.lpa,
      vpa: fundamentals.vpa ?? item.vpa,
      marketCapBi: fundamentals.valorMercadoBi ?? item.marketCapBi,
      unavailable: {
        ...item.unavailable.where(
          (key) => switch (key) {
            ScreenerMetric.price => !profile.priceAvailable,
            ScreenerMetric.pl => fundamentals.pl == null,
            ScreenerMetric.pvp => fundamentals.pvp == null,
            ScreenerMetric.dy =>
              profile.dy12m == null && fundamentals.dividendYieldPct == null,
            ScreenerMetric.roe => fundamentals.roePct == null,
          },
        ),
      },
      pl: fundamentals.pl ?? item.pl,
      pvp: fundamentals.pvp ?? item.pvp,
      dyPct: profile.dy12m ?? fundamentals.dividendYieldPct ?? item.dyPct,
      roePct: fundamentals.roePct ?? item.roePct,
      evEbitda: item.evEbitda,
      roicPct: item.roicPct,
      netMarginPct: item.netMarginPct,
      debtEbitda: item.debtEbitda,
      cagrRev5yPct: item.cagrRev5yPct,
      cagrNet5yPct: item.cagrNet5yPct,
      annualVolatilityPct: item.annualVolatilityPct,
      beta: item.beta,
      fiiSegment: item.fiiSegment,
      vacancyPct: item.vacancyPct,
      capRatePct: item.capRatePct,
      lastDividendBrl: lastDividend.isEmpty
          ? item.lastDividendBrl
          : lastDividend.first.amountPerShare,
      dailyLiquidityM: fundamentals.liquidezMediaM ?? item.dailyLiquidityM,
    );
  }

  static List<ScreenerSecurityEntity> filter(
    List<ScreenerSecurityEntity> items, {
    required double minDy,
    required double maxPvp,
    required double maxPl,
    required double minRoe,
  }) {
    if (minDy <= 0 && maxPvp >= 50 && maxPl >= 50 && minRoe <= 0) {
      return items;
    }
    return items
        .where((item) {
          return matchesExploreMetrics(
            item,
            minDy: minDy,
            maxPvp: maxPvp,
            maxPl: maxPl,
            minRoe: minRoe,
          );
        })
        .toList(growable: false);
  }

  static List<ScreenerSecurityEntity> merge(
    List<ScreenerSecurityEntity> existing,
    List<ScreenerSecurityEntity> incoming,
  ) {
    final map = <String, ScreenerSecurityEntity>{
      for (final item in existing) item.identityKey: item,
      for (final item in incoming) item.identityKey: item,
    };
    return List.unmodifiable(map.values);
  }
}

bool matchesExploreMetrics(
  ScreenerSecurityEntity item, {
  required double minDy,
  required double maxPvp,
  required double maxPl,
  required double minRoe,
}) {
  if (minDy > 0 && item.dyPct < minDy) return false;
  if (maxPvp < 50 && item.pvp > 0 && item.pvp > maxPvp) return false;
  if (maxPl < 50 && item.pl > 0 && item.pl > maxPl) return false;
  if (minRoe > 0 && item.roePct > 0 && item.roePct < minRoe) {
    return false;
  }
  return true;
}
