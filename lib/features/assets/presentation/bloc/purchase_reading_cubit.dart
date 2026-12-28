import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/services/purchase_reading.dart';

/// [series] são as velas diárias de cinco anos. Nula antes de chegarem, sem
/// mercado ou com falha.
typedef PurchaseReadingState = ({
  bool loading,
  PurchaseReading reading,
  CandleSeriesEntity? series,
});

/// Lê as compras de um ativo contra as velas diárias dele. As velas vêm uma vez
/// por ativo, e só quando há compra a avaliar ou um gráfico que as pede.
final class PurchaseReadingCubit extends Cubit<PurchaseReadingState> {
  PurchaseReadingCubit(this._load)
    : super((
        loading: false,
        reading: readPurchases(const [], const []),
        series: null,
      ));

  final LoadMarketCandles? _load;
  final _read = LatestMarketRead();
  String? _ticker;
  List<PortfolioTransactionEntity> _transactions = const [];
  CandleSeriesEntity? _series;
  bool _listed = true;

  /// [listed] diz se o ativo tem gráfico de mercado.
  void show(
    String ticker,
    List<PortfolioTransactionEntity> transactions, {
    bool listed = true,
  }) {
    if (ticker == _ticker && listEquals(transactions, _transactions)) return;
    final changed = ticker != _ticker;
    _ticker = ticker;
    _listed = listed;
    _transactions = transactions;
    if (changed) {
      _read.cancel();
      _series = null;
    }
    final load = _load;
    final pending =
        listed &&
        load != null &&
        _series == null &&
        transactions.any((tx) => tx.type == TransactionType.compra);
    // Um registro novo durante a leitura não pede as velas de novo.
    final reading = !changed && state.loading;
    _publish(loading: pending);
    if (pending && !reading) unawaited(_fetch(load, ticker));
  }

  /// As velas para um gráfico, com ou sem compra. Depois de uma falha, tenta de
  /// novo.
  void requestCandles() {
    final load = _load, ticker = _ticker;
    if (load == null || ticker == null || !_listed) return;
    if (_series != null || state.loading) return;
    _publish(loading: true);
    unawaited(_fetch(load, ticker));
  }

  Future<void> _fetch(LoadMarketCandles load, String ticker) async {
    final read = _read.start();
    final result = await load(
      read,
      symbol: ticker,
      range: '5y',
      interval: '1d',
    );
    if (isClosed || read.cancelled || ticker != _ticker) return;
    _series = result.dataOrNull;
    _publish(loading: false);
  }

  void _publish({required bool loading}) => emit((
    loading: loading,
    reading: readPurchases(
      _transactions,
      _series?.bars ?? const [],
      currency: _series?.currency,
      price: _series?.regularMarketPrice,
    ),
    series: _series,
  ));

  @override
  Future<void> close() {
    _read.cancel();
    return super.close();
  }
}
