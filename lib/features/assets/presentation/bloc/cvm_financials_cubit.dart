import 'package:comprei_no_topo_app/features/market_news/data/datasources/market_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

final class CvmFinancialsState extends Equatable {
  const CvmFinancialsState({
    this.loading = false,
    this.ticker = '',
    this.data,
    this.notFound = false,
    this.error,
  });

  final bool loading;
  final String ticker;
  final CvmFinancialsEntity? data;
  final bool notFound;
  final String? error;

  CvmFinancialsState copyWith({
    bool? loading,
    String? ticker,
    CvmFinancialsEntity? data,
    bool clearData = false,
    bool? notFound,
    String? error,
    bool clearError = false,
  }) {
    return CvmFinancialsState(
      loading: loading ?? this.loading,
      ticker: ticker ?? this.ticker,
      data: clearData ? null : (data ?? this.data),
      notFound: notFound ?? this.notFound,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [loading, ticker, data, notFound, error];
}

@injectable
class CvmFinancialsCubit extends Cubit<CvmFinancialsState> {
  CvmFinancialsCubit(this._remoteDataSource)
      : super(const CvmFinancialsState());

  final MarketRemoteDataSource _remoteDataSource;

  static final RegExp b3TickerPattern = RegExp(r'^[A-Z]{4}\d{1,2}$');

  static bool isB3Ticker(String ticker) {
    final clean = ticker.trim().toUpperCase().replaceAll(RegExp(r'\.SA$'), '');
    return b3TickerPattern.hasMatch(clean);
  }

  Future<void> loadForTicker(String ticker) async {
    final clean = ticker.trim().toUpperCase().replaceAll(RegExp(r'\.SA$'), '');
    if (!b3TickerPattern.hasMatch(clean)) {
      emit(
        CvmFinancialsState(
          loading: false,
          ticker: clean,
          notFound: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        loading: true,
        ticker: clean,
        notFound: false,
        clearError: true,
        clearData: true,
      ),
    );

    try {
      final result = await _remoteDataSource.getCvmFinancials(clean);
      if (isClosed) return;
      if (result == null) {
        emit(
          state.copyWith(
            loading: false,
            notFound: true,
            clearData: true,
          ),
        );
      } else {
        emit(
          state.copyWith(
            loading: false,
            data: result,
            notFound: false,
          ),
        );
      }
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          loading: false,
          error: 'Não foi possível carregar demonstrativos CVM de $clean.',
        ),
      );
    }
  }
}
