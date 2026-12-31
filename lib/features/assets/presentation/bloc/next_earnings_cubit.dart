import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_follow_up.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Sem resultado marcado e com falha, [event] é nulo: o selo é um complemento do
/// cabeçalho e não tem estado de erro próprio.
typedef NextEarningsState = ({MarketEventEntity? event, bool loading});

/// O próximo resultado do ativo aberto no Raio-X.
final class NextEarningsCubit extends Cubit<NextEarningsState> {
  NextEarningsCubit(this._load) : super((event: null, loading: false));

  final LoadNextEarnings _load;
  final _reads = LatestMarketRead();

  Future<void> load(String ticker) async {
    final read = _reads.start();
    emit((event: null, loading: true));
    final result = await _load(ticker, read: read);
    if (isClosed || read.cancelled) return;
    emit((event: result.dataOrNull?.dataOrNull, loading: false));
  }

  @override
  Future<void> close() {
    _reads.cancel();
    return super.close();
  }
}
