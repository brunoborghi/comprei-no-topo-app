import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/entities/cerrado_draft.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/repositories/cerrado_notes_repository.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

sealed class RiskCerradoEvent extends Equatable {
  const RiskCerradoEvent();
  @override
  List<Object?> get props => [];
}

final class RiskPortfolioChanged extends RiskCerradoEvent {
  RiskPortfolioChanged({
    required this.ownerId,
    required this.isAuthenticated,
    required List<PortfolioAssetEntity> assets,
    this.report,
    required this.ready,
  }) : assets = List.unmodifiable(assets);
  factory RiskPortfolioChanged.from(PortfolioView view) => RiskPortfolioChanged(
    ownerId: view.ownerId,
    isAuthenticated: view.isAuthenticated,
    assets: view.snapshot.assets,
    report: view.snapshot.returnReport?.risk,
    ready:
        view.status == PortfolioLoadStatus.ready &&
        !view.readFailed &&
        !view.readInProgress,
  );
  final String ownerId;
  final bool isAuthenticated, ready;
  final List<PortfolioAssetEntity> assets;
  final RiskReport? report;
  @override
  List<Object?> get props => [ownerId, isAuthenticated, assets, report, ready];
}

final class CerradoReloadRequested extends RiskCerradoEvent {
  const CerradoReloadRequested();
}

final class CerradoNoteEdited extends RiskCerradoEvent {
  const CerradoNoteEdited(this.ticker, this.score);
  final String ticker;
  final int score;
  @override
  List<Object?> get props => [ticker, score];
}

final class CerradoNotesReset extends RiskCerradoEvent {
  const CerradoNotesReset();
}

final class CerradoEditCancelled extends RiskCerradoEvent {
  const CerradoEditCancelled();
}

final class CerradoSaveRequested extends RiskCerradoEvent {
  const CerradoSaveRequested() : importing = false;
  const CerradoSaveRequested.importLocal() : importing = true;
  final bool importing;
  @override
  List<Object?> get props => [importing];
}

final class CerradoContributionChanged extends RiskCerradoEvent {
  const CerradoContributionChanged(this.amount);
  final double amount;
  @override
  List<Object?> get props => [amount];
}

enum CerradoNotesStatus { local, loading, confirmed, legacy, unavailable }

enum CerradoWriteStatus { idle, saving, saved }

final class RiskCerradoState extends Equatable {
  const RiskCerradoState({
    this.draft = const CerradoDraft.empty(),
    this.notesStatus = CerradoNotesStatus.local,
    this.writeStatus = CerradoWriteStatus.idle,
    this.contributionBrl = 5000,
    this.failure,
    this.summary,
    this.rows = const [],
    this.portfolioReady = false,
  });
  final CerradoDraft draft;
  final CerradoNotesStatus notesStatus;
  final CerradoWriteStatus writeStatus;
  final double contributionBrl;
  final Failure? failure;
  final RiskMetricsSummary? summary;
  final List<CerradoAssetAllocation> rows;
  final bool portfolioReady;

  bool get saving => writeStatus == CerradoWriteStatus.saving;
  bool get dirty => draft.edits.isNotEmpty;
  bool get canImport =>
      portfolioReady && !saving && notesStatus == CerradoNotesStatus.legacy;
  bool get canSave =>
      portfolioReady &&
      !saving &&
      dirty &&
      (notesStatus == CerradoNotesStatus.local ||
          notesStatus == CerradoNotesStatus.confirmed);
  @override
  List<Object?> get props => [
    draft,
    notesStatus,
    writeStatus,
    contributionBrl,
    failure,
    summary,
    rows,
    portfolioReady,
  ];
}

@injectable
class RiskCerradoBloc extends Bloc<RiskCerradoEvent, RiskCerradoState> {
  RiskCerradoBloc(this._service, this._repository)
    : super(const RiskCerradoState()) {
    on<RiskPortfolioChanged>(_sync);
    on<CerradoReloadRequested>((_, emit) => _reload(emit));
    on<CerradoNoteEdited>((event, emit) {
      final key = event.ticker.toUpperCase();
      if (_symbols.contains(key)) {
        _edit(emit, state.draft.edit({key: event.score}));
      }
    });
    on<CerradoNotesReset>(
      (_, emit) =>
          _edit(emit, state.draft.edit({for (final key in _symbols) key: 5})),
    );
    on<CerradoEditCancelled>((_, emit) => _edit(emit, state.draft.cancel()));
    on<CerradoSaveRequested>(_save);
    on<CerradoContributionChanged>((event, emit) {
      final amount = event.amount;
      _publish(emit, amount: amount.isFinite && amount >= 0 ? amount : 0);
    });
  }

  final RiskCerradoService _service;
  final CerradoNotesRepository _repository;
  RiskPortfolioChanged? _portfolio;
  int _generation = 0;
  Set<String> get _symbols => {
    for (final a in _portfolio?.assets ?? const <PortfolioAssetEntity>[])
      a.ticker.toUpperCase(),
  };

  Future<void> _sync(
    RiskPortfolioChanged event,
    Emitter<RiskCerradoState> emit,
  ) async {
    if (isClosed) return;
    final previous = _portfolio;
    _portfolio = event;
    if (previous?.ownerId == event.ownerId &&
        previous?.isAuthenticated == event.isAuthenticated) {
      _publish(
        emit,
        refreshPortfolio: true,
        draft: event.ready ? state.draft.retain(_symbols) : state.draft,
      );
      return;
    }
    _generation++;
    final local = _repository.readLocalNotes(ownerId: event.ownerId);
    _publish(
      emit,
      reset: true,
      draft: const CerradoDraft.empty().accept(local.notes),
      status: event.isAuthenticated
          ? CerradoNotesStatus.loading
          : CerradoNotesStatus.local,
    );
    if (event.isAuthenticated) await _reload(emit, local: local);
  }

  Future<void> _reload(
    Emitter<RiskCerradoState> emit, {
    LocalCerradoNotes? local,
  }) async {
    final p = _portfolio;
    if (p == null || !p.isAuthenticated || state.saving || isClosed) return;
    final ticket = ++_generation;
    final cache = local ?? _repository.readLocalNotes(ownerId: p.ownerId);
    _publish(
      emit,
      status: CerradoNotesStatus.loading,
      write: CerradoWriteStatus.idle,
      clearFailure: true,
    );
    final result = await _repository.readConfirmed(p.ownerId);
    if (isClosed || emit.isDone || ticket != _generation) return;
    final remote = result.dataOrNull;
    if (remote == null) {
      _publish(
        emit,
        status: CerradoNotesStatus.unavailable,
        failure: result.failureOrNull,
      );
      return;
    }
    final offer = remote.isEmpty && cache.legacy && cache.notes.isNotEmpty;
    _publish(
      emit,
      status: offer ? CerradoNotesStatus.legacy : CerradoNotesStatus.confirmed,
      draft: state.draft.accept(offer ? cache.notes : remote),
      clearFailure: true,
    );
  }

  void _edit(Emitter<RiskCerradoState> emit, CerradoDraft next) {
    _publish(
      emit,
      draft: next,
      write: state.saving ? CerradoWriteStatus.saving : CerradoWriteStatus.idle,
      clearFailure: state.notesStatus != CerradoNotesStatus.unavailable,
    );
  }

  Future<void> _save(
    CerradoSaveRequested event,
    Emitter<RiskCerradoState> emit,
  ) async {
    final p = _portfolio;
    if (p == null || isClosed || p.ownerId.isEmpty) return;
    if (event.importing ? !state.canImport : !state.canSave) return;
    if (ambiguousCerradoSymbols(p.assets)) {
      _publish(
        emit,
        failure: const ValidationFailure(
          message: 'Há instrumentos diferentes com o mesmo código. Revise os ativos.',
        ),
      );
      return;
    }
    final ticket = ++_generation;
    final batch = state.draft.submit(importing: event.importing);
    _publish(
      emit,
      draft: batch,
      write: CerradoWriteStatus.saving,
      clearFailure: true,
    );
    final result = await _repository.saveNotes(
      ownerId: p.ownerId,
      isAuthenticated: p.isAuthenticated,
      baseline: event.importing ? const {} : batch.base,
      changes: batch.pending,
    );
    if (isClosed || emit.isDone || ticket != _generation) return;
    final saved = result.dataOrNull;
    if (saved == null) {
      final restored = state.draft.reject();
      _publish(
        emit,
        draft: _portfolio!.ready ? restored.retain(_symbols) : restored,
        status: p.isAuthenticated
            ? CerradoNotesStatus.unavailable
            : CerradoNotesStatus.local,
        write: CerradoWriteStatus.idle,
        failure: result.failureOrNull,
      );
      return;
    }
    final next = state.draft.accept(saved);
    _publish(
      emit,
      draft: next,
      status: p.isAuthenticated
          ? CerradoNotesStatus.confirmed
          : CerradoNotesStatus.local,
      write: next.edits.isEmpty
          ? CerradoWriteStatus.saved
          : CerradoWriteStatus.idle,
      clearFailure: true,
    );
  }

  void _publish(
    Emitter<RiskCerradoState> emit, {
    CerradoDraft? draft,
    CerradoNotesStatus? status,
    CerradoWriteStatus? write,
    double? amount,
    Failure? failure,
    bool clearFailure = false,
    bool reset = false,
    bool refreshPortfolio = false,
  }) {
    final p = _portfolio;
    if (p == null || isClosed || emit.isDone) return;
    final prev = reset ? const RiskCerradoState() : state;
    final notes = draft ?? prev.draft;
    final contribution = amount ?? prev.contributionBrl;
    final unchanged =
        !refreshPortfolio &&
        identical(notes.base, prev.draft.base) &&
        contribution == prev.contributionBrl;
    final summary =
        (unchanged ? prev.summary : null) ??
        _service.compute(
          assets: p.assets,
          report: p.report,
          cerradoNotes: notes.base,
          newContributionBrl: contribution,
        );
    final rows = notes.edits.isEmpty && notes.pending.isEmpty
        ? summary.cerradoAllocations
        : _service.preview(
            assets: p.assets,
            notes: notes.visible,
            contribution: contribution,
            original: summary.cerradoAllocations,
          );
    emit(
      RiskCerradoState(
        draft: notes,
        notesStatus: status ?? prev.notesStatus,
        writeStatus: write ?? prev.writeStatus,
        contributionBrl: contribution,
        summary: summary,
        rows: List.unmodifiable(rows),
        portfolioReady: p.ready && p.ownerId.isNotEmpty,
        failure: clearFailure ? null : failure ?? prev.failure,
      ),
    );
  }
}
