import 'package:comprei_no_topo_app/features/assets/domain/services/purchase_crossing.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/purchase_reading.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_tops.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/asset_display_profile_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';

/// Um ativo com velas a pedir e as transações dele, na ordem do histórico.
typedef TickerPurchases = ({
  String ticker,
  List<PortfolioTransactionEntity> transactions,
  int purchases,
  bool holding,
});

/// `VALE3.SA` e `vale3` são o mesmo ativo.
String journeyTicker(String? raw) =>
    (raw ?? '').trim().toUpperCase().replaceFirst(RegExp(r'\.SA$'), '');

/// Os ativos com ao menos uma compra e preço de mercado, do comprado mais
/// recentemente ao mais antigo. Curva personalizada não tem velas.
List<TickerPurchases> tickersWithPurchases(
  Iterable<PortfolioTransactionEntity> transactions,
  Iterable<PortfolioAssetEntity> assets,
) {
  final byTicker = <String, List<PortfolioTransactionEntity>>{};
  for (final tx in transactions) {
    final ticker = journeyTicker(tx.ticker);
    if (ticker.isNotEmpty) (byTicker[ticker] ??= []).add(tx);
  }
  final owned = <String, List<PortfolioAssetEntity>>{};
  for (final asset in assets) {
    (owned[journeyTicker(asset.ticker)] ??= []).add(asset);
  }
  final found = <(DateTime, TickerPurchases)>[];
  for (final MapEntry(key: ticker, value: rows) in byTicker.entries) {
    final purchases = [
      for (final row in datedTransactions(rows))
        if (row.tx.type == TransactionType.compra) row,
    ];
    if (purchases.isEmpty) continue;
    final positions = owned[ticker];
    // Um ativo já vendido pode não vir na carteira. Vale a classe da compra.
    final listed = positions == null
        ? _listed(purchases.last.tx)
        : positions.any(
            (asset) =>
                asset.effectiveDisplayProfile.hasLiveChart &&
                !asset.isCustomCurveAsset,
          );
    if (!listed) continue;
    found.add((
      purchases.last.day,
      (
        ticker: ticker,
        transactions: rows,
        purchases: purchases.length,
        holding: positions?.any((asset) => asset.quantity > 0) ?? false,
      ),
    ));
  }
  found.sort((a, b) {
    final byDay = b.$1.compareTo(a.$1);
    return byDay != 0 ? byDay : a.$2.ticker.compareTo(b.$2.ticker);
  });
  return [for (final (_, item) in found) item];
}

bool _listed(PortfolioTransactionEntity tx) =>
    tx.yieldCurve == null &&
    (tx.customProductId ?? '').isEmpty &&
    AssetDisplayProfileEntity.fallbackForAssetClass(tx.assetClass).hasLiveChart;

/// As compras de [asset] contra as velas dele.
TickerTops readTickerTops(TickerPurchases asset, CandleSeriesEntity series) {
  final bars = series.bars;
  final reading = readPurchases(
    asset.transactions,
    bars,
    currency: series.currency,
  );
  final closes = dailyCloses(bars);
  return TickerTops(
    ticker: asset.ticker,
    currency: series.currency.toUpperCase(),
    notEvaluated: reading.total - reading.assessed,
    drops: readDrops(asset.transactions, bars),
    crossings: List.unmodifiable([
      for (final crossing in readCrossings(
        reading,
        bars,
        holding: asset.holding,
      ))
        (
          crossing: crossing,
          prices: switch (crossing.status) {
            CrossingStatus.crossing || CrossingStatus.overcome => samplePrices([
              for (final bar in closes)
                if (!bar.day.isBefore(crossing.boughtOn)) bar.close,
            ]),
            CrossingStatus.held || CrossingStatus.closed => const <double>[],
          },
        ),
    ]),
  );
}

/// O máximo de pontos no desenho de uma travessia.
const maxCrossingPoints = 60;

/// No máximo [max] preços, em passos iguais. O primeiro e o último ficam.
List<double> samplePrices(List<double> prices, {int max = maxCrossingPoints}) {
  assert(max > 1);
  final last = prices.length - 1;
  return List.unmodifiable(
    prices.length <= max
        ? prices
        : [
            for (var i = 0; i < max; i++)
              prices[(i * last / (max - 1)).round()],
          ],
  );
}
