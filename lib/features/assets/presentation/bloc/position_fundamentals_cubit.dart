import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_fundamentals.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

typedef PositionFundamentalsState = ({
  String? owner,
  Map<String, PositionFundamentals> byTicker,
  bool waiting,
  bool failed,
});

/// Os indicadores das posições, para as colunas de Meus ativos.
final class PositionFundamentalsCubit extends Cubit<PositionFundamentalsState> {
  PositionFundamentalsCubit(this._load)
    : super((
        owner: null,
        byTicker: const {},
        waiting: _load != null,
        failed: false,
      ));

  final LoadPortfolioFundamentals? _load;
  final _reads = LatestMarketRead();
  (String, DateTime?)? _asked;

  /// O que [owner] pode ver. A resposta de outro titular não aparece.
  PositionFundamentalsState of(String owner) => state.owner == owner
      ? state
      : (
          owner: owner,
          byTicker: const {},
          waiting: _load != null,
          failed: false,
        );

  /// Pede uma vez por carga da carteira, que [readAt] identifica. Pode ser
  /// chamado durante a montagem: só publica depois da resposta. Até lá, os
  /// números da carga anterior continuam.
  Future<void> show(String owner, DateTime? readAt) async {
    if (_load == null || _asked == (owner, readAt)) return;
    _asked = (owner, readAt);
    await _read(owner);
  }

  Future<void> retry() async {
    final owner = _asked?.$1;
    if (_load == null || owner == null) return;
    emit((
      owner: owner,
      byTicker: of(owner).byTicker,
      waiting: true,
      failed: false,
    ));
    await _read(owner);
  }

  Future<void> _read(String owner) async {
    final read = _reads.start();
    final result = await _load!(owner, read: read);
    if (isClosed || read.cancelled) return;
    final failed = result is Err;
    emit((
      owner: owner,
      byTicker: failed
          ? of(owner).byTicker
          : {
              for (final item
                  in result.dataOrNull?.dataOrNull ??
                      const <PositionFundamentals>[])
                item.ticker.toUpperCase(): item,
            },
      waiting: false,
      failed: failed,
    ));
  }

  @override
  Future<void> close() {
    _reads.cancel();
    return super.close();
  }
}
