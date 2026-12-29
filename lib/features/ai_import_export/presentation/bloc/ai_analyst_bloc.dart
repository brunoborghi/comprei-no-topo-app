import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/journey_digest.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/ai_import_export_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

sealed class AiAnalystEvent extends Equatable {
  const AiAnalystEvent();

  @override
  List<Object?> get props => [];
}

final class AiAssetAnalysisRequested extends AiAnalystEvent {
  const AiAssetAnalysisRequested({
    required this.asset,
    this.valuation,
    this.forceRefresh = false,
  });

  final PortfolioAssetEntity asset;
  final Map<String, dynamic>? valuation;
  final bool forceRefresh;

  @override
  List<Object?> get props => [asset, valuation, forceRefresh];
}

final class AiMarketBriefingRequested extends AiAnalystEvent {
  const AiMarketBriefingRequested({
    required this.portfolioTickers,
    required this.allocationSummary,
    required this.headlines,
    required this.focus,
    this.journey,
    this.forceRefresh = false,
  });

  final List<String> portfolioTickers;
  final Map<String, double> allocationSummary;
  final List<String> headlines;
  final List<Map<String, dynamic>> focus;

  /// Nulo quando a Travessia não está pronta.
  final JourneyDigest? journey;
  final bool forceRefresh;

  @override
  List<Object?> get props => [
    portfolioTickers,
    allocationSummary,
    headlines,
    focus,
    journey,
    forceRefresh,
  ];
}

enum AiLoadStatus { idle, loading, ready, failure }

final class AiAnalystState extends Equatable {
  const AiAnalystState({
    this.assetStatus = AiLoadStatus.idle,
    this.assetAnalysis,
    this.assetError,
    this.briefingStatus = AiLoadStatus.idle,
    this.briefing,
    this.briefingError,
  });

  final AiLoadStatus assetStatus;
  final AiAssetAnalysisEntity? assetAnalysis;
  final Failure? assetError;
  final AiLoadStatus briefingStatus;
  final AiMarketBriefingEntity? briefing;
  final Failure? briefingError;

  AiAnalystState copyWith({
    AiLoadStatus? assetStatus,
    AiAssetAnalysisEntity? assetAnalysis,
    Failure? assetError,
    bool clearAssetError = false,
    AiLoadStatus? briefingStatus,
    AiMarketBriefingEntity? briefing,
    Failure? briefingError,
    bool clearBriefingError = false,
    bool clearAssetAnalysis = false,
  }) {
    return AiAnalystState(
      assetStatus: assetStatus ?? this.assetStatus,
      assetAnalysis: clearAssetAnalysis
          ? null
          : assetAnalysis ?? this.assetAnalysis,
      assetError: clearAssetError ? null : (assetError ?? this.assetError),
      briefingStatus: briefingStatus ?? this.briefingStatus,
      briefing: briefing ?? this.briefing,
      briefingError: clearBriefingError
          ? null
          : (briefingError ?? this.briefingError),
    );
  }

  @override
  List<Object?> get props => [
    assetStatus,
    assetAnalysis,
    assetError,
    briefingStatus,
    briefing,
    briefingError,
  ];
}

@injectable
class AiAnalystBloc extends Bloc<AiAnalystEvent, AiAnalystState> {
  AiAnalystBloc(this._repository) : super(const AiAnalystState()) {
    on<AiAssetAnalysisRequested>(
      _onAssetAnalysisRequested,
      transformer: restartable(),
    );
    on<AiMarketBriefingRequested>(
      _onMarketBriefingRequested,
      transformer: restartable(),
    );
  }

  final AiImportExportRepository _repository;
  String? _analysedTicker;
  CancellationSignal? _asset, _briefing;

  @override
  Future<void> close() {
    _asset?.cancel();
    _briefing?.cancel();
    return super.close();
  }

  Future<void> _onAssetAnalysisRequested(
    AiAssetAnalysisRequested event,
    Emitter<AiAnalystState> emit,
  ) async {
    final ticker = event.asset.ticker.toUpperCase();
    emit(
      state.copyWith(
        assetStatus: AiLoadStatus.loading,
        clearAssetError: true,
        // A refresh keeps the reading on screen; another asset starts clean.
        clearAssetAnalysis: _analysedTicker != ticker,
      ),
    );

    if (isClosed) return;
    _asset?.cancel();
    final signal = _asset = CancellationSignal();
    final result = await _repository.analyzeAsset(
      cancellation: signal,
      asset: event.asset,
      valuation: event.valuation,
      forceRefresh: event.forceRefresh,
    );

    if (signal.cancelled || isClosed || emit.isDone) return;
    result.fold(
      onSuccess: (analysis) {
        _analysedTicker = ticker;
        emit(
          state.copyWith(
            assetStatus: AiLoadStatus.ready,
            assetAnalysis: analysis,
            clearAssetError: true,
          ),
        );
      },
      onFailure: (failure) => emit(
        state.copyWith(assetStatus: AiLoadStatus.failure, assetError: failure),
      ),
    );
  }

  Future<void> _onMarketBriefingRequested(
    AiMarketBriefingRequested event,
    Emitter<AiAnalystState> emit,
  ) async {
    emit(
      state.copyWith(
        briefingStatus: AiLoadStatus.loading,
        clearBriefingError: true,
      ),
    );

    if (isClosed) return;
    _briefing?.cancel();
    final signal = _briefing = CancellationSignal();
    final result = await _repository.generateMarketBriefing(
      cancellation: signal,
      portfolioTickers: event.portfolioTickers,
      allocationSummary: event.allocationSummary,
      headlines: event.headlines,
      focus: event.focus,
      journey: event.journey,
      forceRefresh: event.forceRefresh,
    );

    if (signal.cancelled || isClosed || emit.isDone) return;
    result.fold(
      onSuccess: (briefing) => emit(
        state.copyWith(
          briefingStatus: AiLoadStatus.ready,
          briefing: briefing,
          clearBriefingError: true,
        ),
      ),
      onFailure: (failure) => emit(
        state.copyWith(
          briefingStatus: AiLoadStatus.failure,
          briefingError: failure,
        ),
      ),
    );
  }
}
