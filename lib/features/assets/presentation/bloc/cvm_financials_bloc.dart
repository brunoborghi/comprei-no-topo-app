import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_fundamentals.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

final class CvmFinancialsState extends Equatable {
  const CvmFinancialsState({
    this.loading = false,
    this.ticker = '',
    this.period = StatementPeriod.annual,
    this.data,
    this.notFound = false,
    this.failure,
  });

  final bool loading;
  final String ticker;

  /// A escolha entre Anual e Trimestral. Continua na troca de ativo.
  final StatementPeriod period;
  final CvmFinancialsEntity? data;

  /// A fonte respondeu que não há demonstrações neste período.
  final bool notFound;
  final Failure? failure;

  @override
  List<Object?> get props => [loading, ticker, period, data, notFound, failure];
}

sealed class CvmFinancialsEvent {
  const CvmFinancialsEvent();
}

/// Abre um ativo, ou tenta de novo o mesmo.
final class CvmTickerChanged extends CvmFinancialsEvent {
  const CvmTickerChanged(this.ticker);
  final String ticker;
}

final class CvmPeriodChanged extends CvmFinancialsEvent {
  const CvmPeriodChanged(this.period);
  final StatementPeriod period;
}

@injectable
class CvmFinancialsBloc extends Bloc<CvmFinancialsEvent, CvmFinancialsState> {
  CvmFinancialsBloc(MarketIntelligenceRepository repository)
    : _load = LoadFinancials(repository),
      super(const CvmFinancialsState()) {
    on<CvmFinancialsEvent>(_onEvent, transformer: restartable());
  }

  final LoadFinancials _load;
  final _reads = LatestMarketRead();

  /// O que já chegou do ativo aberto: voltar ao outro período não pede de novo.
  final _ready = <StatementPeriod, CvmFinancialsEntity>{};
  static final _b3Ticker = RegExp(r'^[A-Z]{4}\d{1,2}$');

  static String normalize(String ticker) =>
      ticker.trim().toUpperCase().replaceFirst(RegExp(r'\.SA$'), '');

  static bool isB3Ticker(String ticker) =>
      _b3Ticker.hasMatch(normalize(ticker));

  Future<void> _onEvent(
    CvmFinancialsEvent event,
    Emitter<CvmFinancialsState> emit,
  ) async {
    _reads.cancel();
    var ticker = state.ticker, period = state.period;
    switch (event) {
      case CvmTickerChanged():
        ticker = normalize(event.ticker);
        _ready.clear();
      case CvmPeriodChanged():
        period = event.period;
    }
    if (!_b3Ticker.hasMatch(ticker)) {
      emit(CvmFinancialsState(ticker: ticker, period: period, notFound: true));
      return;
    }
    if (_ready[period] case final data?) {
      emit(CvmFinancialsState(ticker: ticker, period: period, data: data));
      return;
    }
    emit(CvmFinancialsState(ticker: ticker, period: period, loading: true));
    final read = _reads.start();
    final result = await _load(ticker, period: period, read: read);
    if (read.cancelled || emit.isDone) return;
    emit(
      result.fold(
        onSuccess: (reading) => switch (reading.dataOrNull) {
          null => CvmFinancialsState(
            ticker: ticker,
            period: period,
            notFound: true,
          ),
          final data when data.ticker != ticker => CvmFinancialsState(
            ticker: ticker,
            period: period,
            failure: const ServerFailure(
              code: 'CVM_TICKER_MISMATCH',
              message: 'Demonstrativos incompatíveis com o ativo selecionado.',
            ),
          ),
          final data => CvmFinancialsState(
            ticker: ticker,
            period: period,
            data: _ready[period] = data,
          ),
        },
        onFailure: (failure) => CvmFinancialsState(
          ticker: ticker,
          period: period,
          failure: failure,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _reads.cancel();
    return super.close();
  }
}
