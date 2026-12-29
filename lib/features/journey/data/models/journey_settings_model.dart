import 'package:comprei_no_topo_app/features/journey/domain/entities/income_step.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_settings.dart';

/// O campo `journey` de `/users/{uid}`.
abstract final class JourneySettingsModel {
  /// Lê o documento de [owner]. Um degrau fora do contrato é descartado, e os
  /// outros continuam. O documento de outra conta não é lido.
  static JourneySettings decode(Map<String, dynamic>? document, String owner) {
    if (document == null || document['ownerId'] != owner) {
      throw const FormatException('Documento de outra conta');
    }
    final journey = document['journey'];
    final raw = journey is Map ? journey['incomeSteps'] : null;
    final steps = <String, IncomeStep>{};
    if (raw is List) {
      for (final item in raw) {
        final step = _step(item);
        if (step != null && steps.length < IncomeStep.maxOwn) {
          steps.putIfAbsent(step.id, () => step);
        }
      }
    }
    return JourneySettings(
      ownerId: owner,
      incomeSteps: List.unmodifiable(steps.values),
    );
  }

  static IncomeStep? _step(Object? raw) {
    if (raw is! Map) return null;
    if ((raw['id'], raw['label'], raw['monthlyBrl']) case (
      final String id,
      final String label,
      final num value,
    )) {
      final step = IncomeStep(
        id: id,
        label: label.trim(),
        monthlyBrl: value.toDouble(),
      );
      return step.isValidOwn ? step : null;
    }
    return null;
  }

  static List<Map<String, Object>> encode(List<IncomeStep> steps) => [
    for (final step in steps)
      {
        'id': step.id,
        'label': step.label.trim(),
        'monthlyBrl': step.monthlyBrl,
      },
  ];
}
