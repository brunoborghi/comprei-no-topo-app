import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_fundamentals.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// [answered] é a resposta sem falha, mesmo que a API não tenha o ativo. Nesse
/// caso [data] é nulo.
typedef TickerFundamentalsState = ({
  TickerFundamentals? data,
  bool loading,
  bool answered,
  bool failed,
});

/// Os indicadores do ativo aberto no Raio-X.
final class TickerFundamentalsCubit extends Cubit<TickerFundamentalsState> {
  TickerFundamentalsCubit(this._load) : super(_idle);

  static const TickerFundamentalsState _idle = (
    data: null,
    loading: false,
    answered: false,
    failed: false,
  );

  final LoadTickerFundamentals? _load;
  final _reads = LatestMarketRead();

  /// Nulo é ativo sem múltiplos: nada a pedir.
  Future<void> load(String? ticker) async {
    final load = _load;
    if (load == null || ticker == null) {
      _reads.cancel();
      return emit(_idle);
    }
    final read = _reads.start();
    emit((data: null, loading: true, answered: false, failed: false));
    final result = await load(ticker, read: read);
    if (isClosed || read.cancelled) return;
    final data = result.dataOrNull?.dataOrNull;
    // Uma resposta sem nenhum indicador não é leitura: o perfil continua valendo.
    final empty = data == null || data.values.isEmpty && data.origins.isEmpty;
    emit((
      data: empty ? null : data,
      loading: false,
      answered: result.isSuccess,
      failed: result is Err,
    ));
  }

  @override
  Future<void> close() {
    _reads.cancel();
    return super.close();
  }
}
