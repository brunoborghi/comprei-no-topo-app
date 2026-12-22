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
    this.selicRefPct,
  });

  final Map<String, int> cerradoNotes;
  final double contributionBrl;
  final RiskMetricsSummary? summary;
  final String? errorMessage;
  final double? selicRefPct;

  @override
  List<Object?> get props => [
        cerradoNotes,
        contributionBrl,
        summary,
        errorMessage,
        selicRefPct,
      ];
}

@injectable
class RiskCerradoCubit extends Cubit<RiskCerradoState> {
  RiskCerradoCubit(this._service, this._notesRepository)
      : super(
          RiskCerradoState(
            cerradoNotes: _notesRepository.readLocalNotes(),
          ),
        );

  final RiskCerradoService _service;
  final CerradoNotesRepository _notesRepository;

  List<PortfolioAssetEntity> _assets = const [];
  String _ownerId = 'guest';
  bool _isAuthenticated = false;
  double? _selicRefPct;

  void syncPortfolio({
    required List<PortfolioAssetEntity> assets,
    required String ownerId,
    required bool isAuthenticated,
  }) {
    _assets = assets;
    _ownerId = ownerId;
    _isAuthenticated = isAuthenticated;
    _recompute();
  }

  void setSelicRef(double? selicPct) {
    final next = (selicPct != null && selicPct > 0) ? selicPct : null;
    if (_selicRefPct == next) return;
    _selicRefPct = next;
    _recompute();
  }

  double get _computeSelic =>
      _selicRefPct ?? RiskCerradoService.defaultSelicRefPct;

  void setContribution(double amountBrl) {
    final safe = amountBrl < 0 ? 0.0 : amountBrl;
    emit(
      RiskCerradoState(
        cerradoNotes: state.cerradoNotes,
        contributionBrl: safe,
        selicRefPct: _selicRefPct,
        summary: _service.compute(
          assets: _assets,
          cerradoNotes: state.cerradoNotes,
          newContributionBrl: safe,
          selicRefPct: _computeSelic,
        ),
      ),
    );
  }

  Future<void> updateNote(String ticker, int note) async {
    final key = ticker.toUpperCase();
    final updated = Map<String, int>.from(state.cerradoNotes)
      ..[key] = note.clamp(1, 10);

    emit(
      RiskCerradoState(
        cerradoNotes: updated,
        contributionBrl: state.contributionBrl,
        selicRefPct: _selicRefPct,
        summary: _service.compute(
          assets: _assets,
          cerradoNotes: updated,
          newContributionBrl: state.contributionBrl,
          selicRefPct: _computeSelic,
        ),
      ),
    );

    final result = await _notesRepository.saveNotes(
      ownerId: _ownerId,
      isAuthenticated: _isAuthenticated,
      notes: updated,
    );
    if (isClosed) return;

    result.fold(
      onSuccess: (_) {},
      onFailure: (failure) {
        emit(
          RiskCerradoState(
            cerradoNotes: updated,
            contributionBrl: state.contributionBrl,
            selicRefPct: _selicRefPct,
            summary: state.summary,
            errorMessage: failure.message,
          ),
        );
      },
    );
  }

  void _recompute() {
    emit(
      RiskCerradoState(
        cerradoNotes: state.cerradoNotes,
        contributionBrl: state.contributionBrl,
        selicRefPct: _selicRefPct,
        summary: _service.compute(
          assets: _assets,
          cerradoNotes: state.cerradoNotes,
          newContributionBrl: state.contributionBrl,
          selicRefPct: _computeSelic,
        ),
      ),
    );
  }
}
