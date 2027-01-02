/// O mercado da carteira de exemplo: velas inventadas e um repositório que só
/// as devolve. Nada aqui pede rede.
library;

import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';

/// Preço de TOPO3 no fim de cada mês, de dezembro de 2024 a dezembro de 2026. O
/// maior é o de agosto de 2026, mês da última compra.
const showcaseMonthlyPrices = <double>[
  22.10, 22.90, 23.40, 24.10, 25.30, 26.80, 26.10, 27.90, 28.90, //
  28.20, 29.60, 31.20, 32.00, 33.40, 32.70, 34.50, 36.20, 37.90, //
  39.60, 41.00, 42.30, 39.80, 37.10, 37.60, 38.40,
];

/// O último pregão da carteira de exemplo, depois do fechamento.
final showcaseNow = DateTime.utc(2026, 12, 30, 22);

/// Velas diárias de TOPO3: uma reta entre os fins de mês, com uma ondulação fixa
/// que some nas pontas. O último fechamento é o preço da posição.
final showcaseCandles = List<CandleBarEntity>.unmodifiable(_candles());

Iterable<CandleBarEntity> _candles() sync* {
  final last = DateTime.utc(2026, 12, 30);
  double? open;
  var n = 0;
  for (
    var day = DateTime.utc(2025);
    !day.isAfter(last);
    day = day.add(const Duration(days: 1))
  ) {
    if (day.weekday > DateTime.friday) continue;
    final month = (day.year - 2025) * 12 + day.month;
    final end = DateTime.utc(day.year, day.month + 1, 0);
    final part = day == last ? 1.0 : day.day / end.day;
    final from = showcaseMonthlyPrices[month - 1];
    final to = showcaseMonthlyPrices[month];
    final wave =
        math.sin(part * math.pi) *
        (.022 * math.sin(n * 1.7) + .014 * math.sin(n * .61));
    final close = (from + (to - from) * part) * (1 + wave);
    final start = open ?? close;
    final wick = close * (.004 + .006 * math.sin(n * 2.3).abs());
    yield CandleBarEntity(
      time: day.millisecondsSinceEpoch ~/ 1000,
      open: start,
      high: math.max(start, close) + wick,
      low: math.min(start, close) - wick * .8,
      close: close,
      volume: 1000000,
    );
    open = close;
    n++;
  }
}

/// Variação do dia na lista da carteira.
const showcaseQuotes = <({String ticker, double? change})>[
  (ticker: 'TOPO3', change: 1.12),
  (ticker: 'CUME11', change: -.42),
  (ticker: 'TRVS34', change: .86),
  (ticker: 'PICO4', change: 2.31),
  (ticker: 'MRCO11', change: -.18),
];

final showcaseIndices = {
  for (final (symbol, price, change) in const [
    ('^BVSP', 158420.0, .62),
    ('USDBRL=X', 5.41, -.18),
    ('^GSPC', 6912.4, .31),
    ('IFIX.SA', 3684.2, .09),
  ])
    symbol: LiveQuoteEntity(
      ticker: symbol,
      price: price,
      changePct: change,
      currency: symbol == '^GSPC' ? 'USD' : 'BRL',
      source: 'exemplo',
      updatedAt: showcaseNow,
    ),
};

const showcaseFocus = [
  FocusIndicatorEntity(
    name: 'Selic',
    unit: '%',
    value2026: 14,
    value2027: 12,
    trend4Weeks: [],
  ),
  FocusIndicatorEntity(
    name: 'IPCA',
    unit: '%',
    value2026: 4.3,
    value2027: 4,
    trend4Weeks: [],
  ),
];

final showcaseNews = [
  for (final (i, title) in const [
    'Bolsa fecha o dia em alta com ações de bancos',
    'Juros futuros recuam depois da ata do Copom',
    'Fundos imobiliários de logística anunciam rendimentos de dezembro',
  ].indexed)
    NewsItemEntity(
      id: 'exemplo-$i',
      title: title,
      publisher: 'Agência fictícia',
      link: '',
      publishedAt: DateTime(2026, 12, 30, 17 - i, 10),
      category: 'Mercado',
      relatedTickers: const [],
      source: 'exemplo',
    ),
];

/// Responde só as velas de TOPO3, da memória. Qualquer outro pedido é erro de
/// quem usa: uma miniatura não lê nem grava nada.
final class ShowcaseMarket implements LiveMarketRepository {
  const ShowcaseMarket();

  @override
  Future<Result<CandleSeriesEntity>> fetchCandles({
    required String symbol,
    String range = '6mo',
    String interval = '1d',
    MarketRead? read,
  }) async => Success(
    CandleSeriesEntity(
      symbol: symbol,
      resolvedSymbol: symbol,
      name: 'Companhia do Topo',
      exchange: 'B3',
      currency: 'BRL',
      isIntraday: false,
      fetchedAt: showcaseNow,
      regularMarketPrice: showcaseCandles.last.close,
      previousClose: showcaseCandles[showcaseCandles.length - 2].close,
      bars: showcaseCandles,
      range: range,
      interval: interval,
    ),
  );

  @override
  Never noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('A carteira de exemplo não faz pedidos.');
}
