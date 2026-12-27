import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/repositories/cerrado_notes_repository.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

final class RiskCerradoState extends Equatable {
  const RiskCerradoState({
    this.cerradoNotes = const {},
    this.contributionBrl = 5000.0,
    this.summary,
    this.errorMessage,
    this.notesStatus = "local",
    this.selicRefPct,
  });

  final Map<String, int> cerradoNotes;
  final double contributionBrl;
  final RiskMetricsSummary? summary;
  final String? errorMessage;
  final String notesStatus;
  final double? selicRefPct;

  @override
  List<Object?> get props => [
    cerradoNotes,
    contributionBrl,
    summary,
    errorMessage,
    notesStatus,
    selicRefPct,
  ];
}

@injectable
class RiskCerradoCubit extends Cubit<RiskCerradoState> {
  RiskCerradoCubit(this._service, this._notesRepository)
    : super(const RiskCerradoState());

  int _session = 0;
  bool _saving = false;
  final RiskCerradoService _service;
  final CerradoNotesRepository _notesRepository;

  List<PortfolioAssetEntity> _assets = const [];
  String _ownerId = '';
  bool _isAuthenticated = false;
  double? _selicRefPct;

  RiskReport? _report;
  void syncPortfolio({
    RiskReport? report,
    required List<PortfolioAssetEntity> assets,
    required String ownerId,
    required bool isAuthenticated,
  }) {
    final changed = _ownerId != ownerId || isAuthenticated != _isAuthenticated;
    if (changed) {
      _session++;
      _saving = false;
      emit(
        RiskCerradoState(
          cerradoNotes: _notesRepository.readLocalNotes(ownerId: ownerId),
        ),
      );
    }
    _report = report;
    _assets = assets;
    _ownerId = ownerId;
    _isAuthenticated = isAuthenticated;
    _recompute();
    if (changed && isAuthenticated) refreshNotes();
  }

  Future<void> refreshNotes() async {
    final repo = _notesRepository;
    if (!_isAuthenticated ||
        repo is! RemoteCerradoNotes ||
        _saving ||
        isClosed) {
      return;
    }
    final session = ++_session;
    final local = state.cerradoNotes;
    _recompute(status: 'loading');
    try {
      final remote = await (repo as RemoteCerradoNotes).readConfirmed(_ownerId);
      if (isClosed || session != _session) return;
      final offer = remote.isEmpty && local.isNotEmpty;
      _recompute(
        notes: offer ? local : remote,
        status: offer ? 'legacy' : 'confirmed',
      );
    } catch (_) {
      if (!isClosed && session == _session) _recompute(status: 'offline');
    }
  }

  void setSelicRef(double? selicPct) {
    final next = (selicPct != null && selicPct > 0) ? selicPct : null;
    if (_selicRefPct == next) return;
    _selicRefPct = next;
    _recompute();
  }

  void setContribution(double amountBrl) {
    final safe = !amountBrl.isFinite || amountBrl < 0 ? 0.0 : amountBrl;
    emit(
      RiskCerradoState(
        cerradoNotes: state.cerradoNotes,
        notesStatus: state.notesStatus,
        contributionBrl: safe,
        selicRefPct: _selicRefPct,
        summary: _service.compute(
          report: _report,
          assets: _assets,
          cerradoNotes: state.cerradoNotes,
          newContributionBrl: safe,
          selicRefPct: _selicRefPct,
        ),
      ),
    );
  }

  List<CerradoAssetAllocation> preview(Map<String, int> notes) =>
      _service.computeCerradoContribution(
        assets: _assets,
        cerradoNotes: notes,
        newContributionBrl: state.contributionBrl,
      );

  Future<bool> saveDraft(Map<String, int> notes) async {
    if (_saving ||
        _ownerId.isEmpty ||
        isClosed ||
        state.notesStatus == 'loading' ||
        state.notesStatus == 'offline') {
      return false;
    }
    final instruments = <String, Set<String>>{};
    for (final asset in _assets) {
      instruments
          .putIfAbsent(asset.ticker.toUpperCase(), () => {})
          .add(asset.customProductId ?? asset.assetClass.label);
    }
    if (instruments.values.any((ids) => ids.length > 1)) return false;
    final session = _session;
    _saving = true;
    try {
      final result = await _notesRepository.saveNotes(
        ownerId: _ownerId,
        isAuthenticated: _isAuthenticated,
        notes: {
          ...state.cerradoNotes,
          for (final entry in notes.entries)
            entry.key.toUpperCase(): entry.value.clamp(1, 10),
        },
      );
      if (isClosed || session != _session) return false;
      final confirmed = result.dataOrNull;
      if (confirmed == null) {
        if (_notesRepository is RemoteCerradoNotes) {
          _recompute(status: 'offline');
        }
        return false;
      }
      emit(
        RiskCerradoState(
          cerradoNotes: confirmed,
          notesStatus: _isAuthenticated ? "confirmed" : "local",
          contributionBrl: state.contributionBrl,
          selicRefPct: _selicRefPct,
          summary: _service.compute(
            report: _report,
            assets: _assets,
            cerradoNotes: confirmed,
            newContributionBrl: state.contributionBrl,
            selicRefPct: _selicRefPct,
          ),
        ),
      );
      return true;
    } catch (_) {
      return false;
    } finally {
      if (session == _session) _saving = false;
    }
  }

  void _recompute({String? status, Map<String, int>? notes}) {
    emit(
      RiskCerradoState(
        notesStatus: status ?? state.notesStatus,
        cerradoNotes: notes ?? state.cerradoNotes,
        contributionBrl: state.contributionBrl,
        selicRefPct: _selicRefPct,
        summary: _service.compute(
          report: _report,
          assets: _assets,
          cerradoNotes: notes ?? state.cerradoNotes,
          newContributionBrl: state.contributionBrl,
          selicRefPct: _selicRefPct,
        ),
      ),
    );
  }
}
