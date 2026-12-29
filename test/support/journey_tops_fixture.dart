import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';

/// Uma compra a [price], a preço de pregão.
PortfolioTransactionEntity topsBuy(
  String date, {
  String ticker = 'WEGE3',
  double price = 100,
  AssetClass assetClass = AssetClass.acoesBr,
  CurrencyCode currency = CurrencyCode.brl,
  String? id,
}) => PortfolioTransactionEntity(
  id: id ?? '$ticker-$date',
  ownerId: 'uid',
  date: date,
  group: TransactionGroup.negociacao,
  type: TransactionType.compra,
  ticker: ticker,
  assetClass: assetClass,
  quantity: 10,
  unitPrice: price,
  currency: currency,
  totalBrl: price * 10,
  feesBrl: 0,
  status: 'Confirmado',
  notes: '',
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
);

PortfolioAssetEntity topsAsset(
  String ticker, {
  double quantity = 10,
  double price = 100,
  AssetClass assetClass = AssetClass.acoesBr,
  CurrencyCode currency = CurrencyCode.brl,
  String? customProductId,
}) => PortfolioAssetEntity(
  id: ticker,
  ownerId: 'uid',
  ticker: ticker,
  name: ticker,
  assetClass: assetClass,
  sector: '',
  currency: currency,
  quantity: quantity,
  avgPrice: 100,
  currentPrice: price,
  fxRate: 1,
  balanceBrl: quantity * price,
  investedBrl: quantity * 100,
  customProductId: customProductId,
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
);

/// Velas diárias com os fechamentos de [closes], por data ISO.
CandleSeriesEntity topsSeries(
  String ticker,
  Map<String, double> closes, {
  String currency = 'BRL',
}) => CandleSeriesEntity(
  symbol: ticker,
  resolvedSymbol: ticker,
  name: ticker,
  exchange: 'B3',
  currency: currency,
  range: '5y',
  interval: '1d',
  isIntraday: false,
  fetchedAt: DateTime.utc(2026, 12, 28),
  bars: [
    for (final MapEntry(key: day, value: close) in closes.entries)
      CandleBarEntity(
        time: DateTime.parse('${day}T13:00:00Z').millisecondsSinceEpoch ~/ 1000,
        open: close,
        high: close,
        low: close,
        close: close,
        volume: 1,
      ),
  ],
);

/// Comprado a 100 em 10/07/2025, perto da máxima. Caiu a 75 e voltou em
/// 12/09/2026: topo superado em 429 dias e posição mantida na queda.
const overcomeCloses = {
  '2025-06-02': 80.0,
  '2025-07-09': 100.0,
  '2025-07-10': 100.0,
  '2025-12-01': 75.0,
  '2026-09-11': 99.0,
  '2026-09-12': 101.0,
  '2026-12-28': 106.2,
};

/// O mesmo começo, e ainda 11,4% abaixo.
const crossingCloses = {
  '2025-06-02': 80.0,
  '2025-07-09': 100.0,
  '2025-07-10': 100.0,
  '2026-12-28': 88.6,
};

typedef CandleRequest = ({
  String symbol,
  MarketRead read,
  Completer<Result<CandleSeriesEntity>> answer,
});

/// Guarda cada pedido de velas até o teste responder.
class HeldMarket implements LiveMarketRepository {
  final requests = <CandleRequest>[];

  List<String> get symbols => [for (final r in requests) r.symbol];

  @override
  Future<Result<CandleSeriesEntity>> fetchCandles({
    required String symbol,
    String range = '6mo',
    String interval = '1d',
    MarketRead? read,
  }) {
    final answer = Completer<Result<CandleSeriesEntity>>();
    requests.add((symbol: symbol, read: read!, answer: answer));
    return answer.future;
  }

  void succeed(int i, [Map<String, double> closes = const {}]) => requests[i]
      .answer
      .complete(Success(topsSeries(requests[i].symbol, closes)));

  void fail(int i) => requests[i].answer.complete(
    const Err(NetworkFailure(message: 'sem rede')),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
