import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

final class CvmFinancialsState extends Equatable {
  const CvmFinancialsState({
    this.loading = false,
    this.ticker = '',
    this.data,
    this.notFound = false,
    this.failure,
  });

  final bool loading;
  final String ticker;
  final CvmFinancialsEntity? data;
  final bool notFound;
  final Failure? failure;

  @override
  List<Object?> get props => [loading, ticker, data, notFound, failure];
}

final class CvmTickerChanged {
  const CvmTickerChanged(this.ticker);
  final String ticker;
}

@injectable
class CvmFinancialsBloc extends Bloc<CvmTickerChanged, CvmFinancialsState> {
  CvmFinancialsBloc(this._repository) : super(const CvmFinancialsState()) {
    on<CvmTickerChanged>(_load, transformer: restartable());
  }

  final MarketIntelligenceRepository _repository;
  static final _b3Ticker = RegExp(r'^[A-Z]{4}\d{1,2}$');

  static String normalize(String ticker) =>
      ticker.trim().toUpperCase().replaceFirst(RegExp(r'\.SA$'), '');

  static bool isB3Ticker(String ticker) =>
      _b3Ticker.hasMatch(normalize(ticker));

  Future<void> _load(
    CvmTickerChanged event,
    Emitter<CvmFinancialsState> emit,
  ) async {
    final ticker = normalize(event.ticker);
    if (!_b3Ticker.hasMatch(ticker)) {
      emit(CvmFinancialsState(ticker: ticker, notFound: true));
      return;
    }
    emit(CvmFinancialsState(ticker: ticker, loading: true));
    // Each selection owns a new subscription, even when returning to A after B.
    await emit.forEach(
      _repository.watchCvmFinancials(ticker),
      onData: (result) => result.fold(
        onSuccess: (data) => CvmFinancialsState(
          ticker: ticker,
          data: data,
          notFound: data == null,
        ),
        onFailure: (failure) =>
            CvmFinancialsState(ticker: ticker, failure: failure),
      ),
    );
  }
}
