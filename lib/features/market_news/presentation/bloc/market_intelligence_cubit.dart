import 'dart:typed_data';

import 'package:comprei_no_topo_app/features/market_news/data/datasources/market_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/market_news/data/datasources/market_snapshots_firestore_datasource.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

final class MarketIntelligenceState extends Equatable {
  const MarketIntelligenceState({
    this.loading = false,
    this.macro,
    this.treasury,
    this.investorFlow,
    this.flowRange = '30d',
    this.dumpStatus,
    this.uploading = false,
    this.syncingCloud = false,
    this.feedbackMessage,
    this.error,
  });

  final bool loading;
  final MacroSnapshotEntity? macro;
  final TreasurySnapshotEntity? treasury;
  final InvestorFlowEntity? investorFlow;
  final String flowRange;
  final DumpStatusSummaryEntity? dumpStatus;
  final bool uploading;
  final bool syncingCloud;
  final String? feedbackMessage;
  final String? error;

  MarketIntelligenceState copyWith({
    bool? loading,
    MacroSnapshotEntity? macro,
    TreasurySnapshotEntity? treasury,
    InvestorFlowEntity? investorFlow,
    String? flowRange,
    DumpStatusSummaryEntity? dumpStatus,
    bool? uploading,
    bool? syncingCloud,
    String? feedbackMessage,
    bool clearFeedback = false,
    String? error,
    bool clearError = false,
  }) {
    return MarketIntelligenceState(
      loading: loading ?? this.loading,
      macro: macro ?? this.macro,
      treasury: treasury ?? this.treasury,
      investorFlow: investorFlow ?? this.investorFlow,
      flowRange: flowRange ?? this.flowRange,
      dumpStatus: dumpStatus ?? this.dumpStatus,
      uploading: uploading ?? this.uploading,
      syncingCloud: syncingCloud ?? this.syncingCloud,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [
        loading,
        macro,
        treasury,
        investorFlow,
        flowRange,
        dumpStatus,
        uploading,
        syncingCloud,
        feedbackMessage,
        error,
      ];
}

@injectable
class MarketIntelligenceCubit extends Cubit<MarketIntelligenceState> {
  MarketIntelligenceCubit(
    this._remoteDataSource,
    this._snapshotsDataSource,
  ) : super(const MarketIntelligenceState());

  final MarketRemoteDataSource _remoteDataSource;
  final MarketSnapshotsFirestoreDataSource _snapshotsDataSource;

  Future<void> loadAll() async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final results = await Future.wait<Object?>([
        _safe(() => _remoteDataSource.getMacroSnapshot()),
        _safe(() => _remoteDataSource.getTreasurySnapshot()),
        _safe(() => _remoteDataSource.getInvestorFlow(state.flowRange)),
        _safe(() => _remoteDataSource.getDumpStatus()),
      ]);
      if (isClosed) return;
      emit(
        state.copyWith(
          loading: false,
          macro: results[0] as MacroSnapshotEntity?,
          treasury: results[1] as TreasurySnapshotEntity?,
          investorFlow: results[2] as InvestorFlowEntity?,
          dumpStatus: results[3] as DumpStatusSummaryEntity?,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          loading: false,
          error: 'Não foi possível atualizar os dados de mercado.',
        ),
      );
    }
  }

  Future<void> changeFlowRange(String range) async {
    if (range == state.flowRange && state.investorFlow != null) return;
    emit(state.copyWith(flowRange: range, clearError: true));
    try {
      final flow = await _remoteDataSource.getInvestorFlow(range);
      if (isClosed) return;
      emit(state.copyWith(investorFlow: flow));
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(error: 'Falha ao carregar fluxo de investidores.'));
    }
  }

  Future<void> uploadDump({
    required String fileName,
    required Uint8List bytes,
    String? datasetType,
  }) async {
    emit(
      state.copyWith(
        uploading: true,
        clearError: true,
        clearFeedback: true,
      ),
    );
    try {
      final result = await _remoteDataSource.uploadDumpBytes(
        fileName: fileName,
        bytes: bytes,
        datasetType: datasetType,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          uploading: false,
          dumpStatus: result.status,
          feedbackMessage:
              'Dump ${result.fileName} ingerido (${result.recordCount} registros).',
        ),
      );
      await loadAll();
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          uploading: false,
          error: 'Falha ao enviar dump $fileName.',
        ),
      );
    }
  }

  Future<void> refreshAdminSnapshots() async {
    emit(
      state.copyWith(
        syncingCloud: true,
        clearError: true,
        clearFeedback: true,
      ),
    );
    try {
      final ok = await _remoteDataSource.refreshAdminSnapshots();
      if (isClosed) return;
      emit(
        state.copyWith(
          syncingCloud: false,
          feedbackMessage: ok
              ? 'Snapshots globais de mercado atualizados no servidor.'
              : 'Atualização concluída sem persistência remota.',
        ),
      );
      await loadAll();
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          syncingCloud: false,
          error: 'Acesso negado ou falha ao atualizar snapshots globais.',
        ),
      );
    }
  }

  Future<void> syncToCloud(String uid) async {
    if (uid.trim().isEmpty) return;
    emit(
      state.copyWith(
        syncingCloud: true,
        clearError: true,
        clearFeedback: true,
      ),
    );
    try {
      final count = await _snapshotsDataSource.syncBundle(
        uid: uid,
        macro: state.macro,
        treasury: state.treasury,
        investorFlow: state.investorFlow,
        dumpStatus: state.dumpStatus,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          syncingCloud: false,
          feedbackMessage:
              '$count snapshots de mercado sincronizados na nuvem.',
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          syncingCloud: false,
          error: 'Não foi possível sincronizar snapshots na nuvem.',
        ),
      );
    }
  }

  Future<T?> _safe<T>(Future<T> Function() fn) async {
    try {
      return await fn();
    } catch (_) {
      return null;
    }
  }
}
