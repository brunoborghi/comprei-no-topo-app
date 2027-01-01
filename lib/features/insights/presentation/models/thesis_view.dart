import 'package:comprei_no_topo_app/features/insights/domain/entities/thesis.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:equatable/equatable.dart';

/// Em que pé está a última gravação.
enum ThesisSave {
  idle,
  saving,
  failed,

  /// Outro aparelho gravou antes. A versão atual está em [ThesisView.thesis].
  conflict,

  /// A conta já tem o máximo de teses.
  tooMany,
  deleting,
  deleteFailed,
}

/// O bloco da tese no Raio-X de um ativo da carteira.
sealed class ThesisView extends Equatable {
  const ThesisView();

  @override
  List<Object?> get props => const [];
}

final class ThesisViewLoading extends ThesisView {
  const ThesisViewLoading();
}

final class ThesisViewFailure extends ThesisView {
  const ThesisViewFailure({this.retrying = false});

  final bool retrying;

  @override
  List<Object?> get props => [retrying];
}

final class ThesisViewReady extends ThesisView {
  const ThesisViewReady({
    this.thesis,
    this.ai = const InsightAi(),
    this.save = ThesisSave.idle,
  });

  /// Nula quando a pessoa ainda não escreveu.
  final Thesis? thesis;

  /// A conferência em curso.
  final InsightAi ai;
  final ThesisSave save;

  @override
  List<Object?> get props => [thesis, ai, save];
}
