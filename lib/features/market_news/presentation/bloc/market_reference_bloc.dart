import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

final class ReferenceRequested {
  const ReferenceRequested(this.symbol);
  final String symbol;
}

typedef ReferenceState = ({CandleSeriesEntity? data, bool failed});

/// Each keyed tile owns one subscription to visibility and one pending read.
@injectable
class MarketReferenceBloc extends Bloc<ReferenceRequested, ReferenceState> {
  MarketReferenceBloc(LoadMarketCandles candles)
    : super((data: null, failed: false)) {
    on<ReferenceRequested>((event, emit) async {
      if (isClosed) return;
      final read = _reads.start();
      final result = await candles(
        read,
        symbol: event.symbol,
        range: '5d',
        interval: '15m',
      );
      if (isClosed || emit.isDone || read.cancelled) return;
      final next = result.dataOrNull;
      final valid =
          next != null &&
          next.bars.isNotEmpty &&
          next.bars.every((b) => b.close.isFinite && b.close > 0);
      emit((data: valid ? next : state.data, failed: !valid));
    }, transformer: droppable());
  }
  final _reads = LatestMarketRead();
  @override
  Future<void> close() {
    _reads.cancel();
    return super.close();
  }
}
