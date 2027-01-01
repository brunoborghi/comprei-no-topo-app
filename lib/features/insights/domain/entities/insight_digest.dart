import 'package:comprei_no_topo_app/features/insights/domain/entities/insight.dart';
import 'package:equatable/equatable.dart';

/// Um achado no resumo enviado à IA. Não há campo para valor em reais, saldo nem
/// quantidade, e uma medida fora de [InsightMetric.all] não entra.
final class InsightDigestItem extends Equatable {
  InsightDigestItem({
    required this.id,
    required this.kind,
    String subject = '',
    this.otherSubject,
    Map<String, num> metrics = const {},
  }) : subject = insightSubject(subject),
       metrics = Map.unmodifiable({
         for (final MapEntry(:key, :value) in metrics.entries)
           if (InsightMetric.all.contains(key) && value.isFinite) key: value,
       });

  /// De [insightId].
  final String id;
  final InsightKind kind;

  /// Código do ativo, classe ou setor. Vazio no achado da carteira inteira.
  final String subject;

  /// O outro código de um par.
  final String? otherSubject;
  final Map<String, num> metrics;

  @override
  List<Object?> get props => [id, kind, subject, otherSubject, metrics];
}
