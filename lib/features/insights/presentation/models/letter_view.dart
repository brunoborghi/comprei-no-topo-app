import 'package:comprei_no_topo_app/features/insights/domain/entities/letter.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/findings_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:equatable/equatable.dart';

/// A aba Carta.
final class LetterView extends Equatable {
  const LetterView({
    this.current,
    this.archive = const [],
    this.findings = const {},
    this.ai = const InsightAi(),
    this.nothingNew = false,
  });

  /// A carta desta semana. Nula enquanto não foi escrita.
  final Letter? current;

  /// As anteriores, da mais nova à mais antiga.
  final List<Letter> archive;

  /// Os achados que ainda existem, pelo identificador. O item de um achado que
  /// deixou de existir aparece sem o cartão.
  final Map<String, FindingView> findings;
  final InsightAi ai;

  /// Não há achado nem resumo da Travessia: nada foi pedido.
  final bool nothingNew;

  @override
  List<Object?> get props => [current, archive, findings, ai, nothingNew];
}
