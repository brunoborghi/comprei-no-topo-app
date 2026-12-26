import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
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
    this.forceRefresh = false,
  });

  final List<String> portfolioTickers;
  final Map<String, double> allocationSummary;
  final List<String> headlines;
  final List<Map<String, dynamic>> focus;
  final bool forceRefresh;

  @override
  List<Object?> get props => [
        portfolioTickers,
        allocationSummary,
        headlines,
        focus,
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
  final String? assetError;
  final AiLoadStatus briefingStatus;
  final AiMarketBriefingEntity? briefing;
  final String? briefingError;

  AiAnalystState copyWith({
    AiLoadStatus? assetStatus,
    AiAssetAnalysisEntity? assetAnalysis,
    String? assetError,
    bool clearAssetError = false,
    AiLoadStatus? briefingStatus,
    AiMarketBriefingEntity? briefing,
    String? briefingError,
    bool clearBriefingError = false,
  }) {
    return AiAnalystState(
      assetStatus: assetStatus ?? this.assetStatus,
      assetAnalysis: assetStatus == AiLoadStatus.loading
          ? null
          : assetAnalysis ?? this.assetAnalysis,
      assetError: clearAssetError ? null : (assetError ?? this.assetError),
      briefingStatus: briefingStatus ?? this.briefingStatus,
      briefing: briefingStatus == AiLoadStatus.loading
          ? null
          : briefing ?? this.briefing,
      briefingError:
          clearBriefingError ? null : (briefingError ?? this.briefingError),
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
  Completer<void>? _assetCancel;
  Completer<void>? _briefingCancel;

  void _cancelAssetRequest() {
    final pending = _assetCancel;
    _assetCancel = null;
    if (pending != null && !pending.isCompleted) {
      pending.complete();
    }
  }

  void _cancelBriefingRequest() {
    final pending = _briefingCancel;
    _briefingCancel = null;
    if (pending != null && !pending.isCompleted) {
      pending.complete();
    }
  }

  @override
  Future<void> close() {
    _cancelAssetRequest();
    _cancelBriefingRequest();
    return super.close();
  }

  Future<void> _onAssetAnalysisRequested(
    AiAssetAnalysisRequested event,
    Emitter<AiAnalystState> emit,
  ) async {
    _cancelAssetRequest();
    final cancel = Completer<void>();
    _assetCancel = cancel;

    emit(
      state.copyWith(
        assetStatus: AiLoadStatus.loading,
        clearAssetError: true,
      ),
    );

    final result = await _repository.analyzeAsset(
      asset: event.asset,
      valuation: event.valuation,
      forceRefresh: event.forceRefresh,
      cancelled: cancel.future,
    );

    if (identical(_assetCancel, cancel)) {
      _assetCancel = null;
    }
    if (isClosed || emit.isDone || cancel.isCompleted) return;
    result.fold(
      onSuccess: (analysis) => emit(
        state.copyWith(
          assetStatus: AiLoadStatus.ready,
          assetAnalysis: analysis,
          clearAssetError: true,
        ),
      ),
      onFailure: (failure) => emit(
        state.copyWith(
          assetStatus: AiLoadStatus.failure,
          assetError: failure.message,
        ),
      ),
    );
  }

  Future<void> _onMarketBriefingRequested(
    AiMarketBriefingRequested event,
    Emitter<AiAnalystState> emit,
  ) async {
    _cancelBriefingRequest();
    final cancel = Completer<void>();
    _briefingCancel = cancel;

    emit(
      state.copyWith(
        briefingStatus: AiLoadStatus.loading,
        clearBriefingError: true,
      ),
    );

    final result = await _repository.generateMarketBriefing(
      portfolioTickers: event.portfolioTickers,
      allocationSummary: event.allocationSummary,
      headlines: event.headlines,
      focus: event.focus,
      forceRefresh: event.forceRefresh,
      cancelled: cancel.future,
    );

    if (identical(_briefingCancel, cancel)) {
      _briefingCancel = null;
    }
    if (isClosed || emit.isDone || cancel.isCompleted) return;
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
          briefingError: failure.message,
        ),
      ),
    );
  }
}
