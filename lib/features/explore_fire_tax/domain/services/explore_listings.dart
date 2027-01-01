import 'dart:convert';

import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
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
      // Fora do catálogo por classe. Fundos Listados têm o buscador.
      AssetClass.fundosListados ||
      AssetClass.tesouro ||
      AssetClass.rendaFixa ||
      AssetClass.previdenciaOutros => 'todos',
    };
  }

  static AssetClass _parseAssetClass(MarketSearchItemEntity item) {
    if (item.assetClass.trim().isNotEmpty) {
      return AssetClass.fromContract(item.assetClass);
    }
    if (item.quoteType.toLowerCase() == 'cryptocurrency') {
      return AssetClass.cripto;
    }
    return item.currency == 'USD' ? AssetClass.stocksEua : AssetClass.acoesBr;
  }

  /// Uma linha do buscador. A lista lê [ScreenerSecurityEntity.indicators]; os
  /// campos avulsos servem ao comparador até o perfil chegar.
  static ScreenerSecurityEntity fromScreener(ScreenerListing item) {
    final m = item.metrics;
    return ScreenerSecurityEntity(
      ticker: item.symbol.trim().toUpperCase(),
      name: item.name.isNotEmpty ? item.name : item.symbol,
      assetClass: AssetClass.fromContract(item.assetClass),
      sector: item.sector ?? '',
      price: item.price ?? 0,
      change: item.changePct,
      pl: m[ScreenerKey.pl] ?? 0,
      pvp: m[ScreenerKey.pvp] ?? 0,
      dyPct: m[ScreenerKey.dividendYieldPct] ?? 0,
      roePct: m[ScreenerKey.roePct] ?? 0,
      marketCapBi: m[ScreenerKey.marketCapBn],
      lastDividendBrl: m[ScreenerKey.lastDividend],
      dailyLiquidityM: m[ScreenerKey.dailyTradedValueMn],
      indicators: m,
      unavailable: {
        if (item.price == null) ScreenerMetric.price,
        if (m[ScreenerKey.pl] == null) ScreenerMetric.pl,
        if (m[ScreenerKey.pvp] == null) ScreenerMetric.pvp,
        if (m[ScreenerKey.dividendYieldPct] == null) ScreenerMetric.dy,
        if (m[ScreenerKey.roePct] == null) ScreenerMetric.roe,
      },
    );
  }

  /// Junta ao que o comparador e os alertas consultam. O mesmo ativo pode vir do
  /// buscador, sem praça, e do catálogo, com ela: fica um só, o mais completo.
  static List<ScreenerSecurityEntity> pool(
    List<ScreenerSecurityEntity> existing,
    List<ScreenerSecurityEntity> incoming,
  ) {
    String key(ScreenerSecurityEntity s) => '${s.ticker}|${s.assetClass.name}';
    bool plain(ScreenerSecurityEntity s) => s.listingKey == null;
    final richer = {
      for (final s in existing)
        if (!plain(s) || s.low52 != null) key(s),
    };
    final located = {
      for (final s in incoming)
        if (!plain(s)) key(s),
    };
    return merge(
      [
        for (final s in existing)
          if (!plain(s) || !located.contains(key(s))) s,
      ],
      [
        for (final s in incoming)
          if (!plain(s) || !richer.contains(key(s))) s,
      ],
    );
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
      currency: CurrencyCode.fromContract(item.currency),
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
      currency: item.currency,
      indicators: item.indicators,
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
      lastDividendBrl: lastDividend.isEmpty
          ? item.lastDividendBrl
          : lastDividend.first.amountPerShare,
      dailyLiquidityM: fundamentals.liquidezMediaM ?? item.dailyLiquidityM,
    );
  }

  /// O que o buscador informou vale sobre o perfil, que não traz P/VP de fundo e
  /// calcula o DY de outro jeito: o comparador mostra o mesmo que a lista.
  static ScreenerSecurityEntity withIndicators(
    ScreenerSecurityEntity item,
    Map<ScreenerKey, double> indicators,
  ) {
    if (indicators.isEmpty) return item;
    return ScreenerSecurityEntity(
      ticker: item.ticker,
      catalogTrace: item.catalogTrace,
      listingKey: item.listingKey,
      name: item.name,
      assetClass: item.assetClass,
      currency: item.currency,
      indicators: indicators,
      sector: item.sector,
      price: item.price,
      change: item.change,
      low52: item.low52,
      high52: item.high52,
      lpa: item.lpa,
      vpa: item.vpa,
      marketCapBi: indicators[ScreenerKey.marketCapBn] ?? item.marketCapBi,
      unavailable: {
        ...item.unavailable.where(
          (metric) => switch (metric) {
            ScreenerMetric.price => true,
            ScreenerMetric.pl => !indicators.containsKey(ScreenerKey.pl),
            ScreenerMetric.pvp => !indicators.containsKey(ScreenerKey.pvp),
            ScreenerMetric.dy => !indicators.containsKey(
              ScreenerKey.dividendYieldPct,
            ),
            ScreenerMetric.roe => !indicators.containsKey(ScreenerKey.roePct),
          },
        ),
      },
      pl: indicators[ScreenerKey.pl] ?? item.pl,
      pvp: indicators[ScreenerKey.pvp] ?? item.pvp,
      dyPct: indicators[ScreenerKey.dividendYieldPct] ?? item.dyPct,
      roePct: indicators[ScreenerKey.roePct] ?? item.roePct,
      evEbitda: item.evEbitda,
      roicPct: item.roicPct,
      netMarginPct: item.netMarginPct,
      debtEbitda: item.debtEbitda,
      cagrRev5yPct: item.cagrRev5yPct,
      cagrNet5yPct: item.cagrNet5yPct,
      annualVolatilityPct: item.annualVolatilityPct,
      beta: item.beta,
      lastDividendBrl:
          indicators[ScreenerKey.lastDividend] ?? item.lastDividendBrl,
      dailyLiquidityM:
          indicators[ScreenerKey.dailyTradedValueMn] ?? item.dailyLiquidityM,
    );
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
