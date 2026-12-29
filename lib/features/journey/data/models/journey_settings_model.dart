import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:comprei_no_topo_app/features/journey/domain/entities/income_step.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_settings.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';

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
      closings: List.unmodifiable(
        <MonthClosing>[
          if (journey is Map)
            if (journey['closings'] case final Map<Object?, Object?> raw)
              for (final MapEntry(:key, :value) in raw.entries)
                if (key is String && ClosingMonths.index(key) != null)
                  _closing(key, value),
        ]..sort((a, b) => a.month.compareTo(b.month)),
      ),
    );
  }

  /// O mês gravado está fechado mesmo com um campo fora do contrato: só esse
  /// campo fica sem dado.
  static MonthClosing _closing(String month, Object? raw) {
    final data = raw is Map ? raw : const <Object?, Object?>{};
    final gap = data['maxGapPp'], magic = data['magic'];
    final closedAt = data['closedAt'], balanced = data['balanced'];
    return MonthClosing(
      month: month,
      closedAt: closedAt is Timestamp ? closedAt.toDate().toUtc() : null,
      record: ClosingRecord(
        balanced: balanced is bool ? balanced : null,
        maxGapPp: gap is num && gap >= 0 && gap <= 100 ? gap.toDouble() : null,
        tax: ClosingTax.parse(data['darf']),
        magic: List.unmodifiable([
          if (magic is List)
            for (final ticker in magic.take(ClosingRecord.maxMagic))
              if (ticker is String && ClosingRecord.isTicker(ticker)) ticker,
        ]),
      ),
    );
  }

  /// Sem a data, que é a do servidor.
  static Map<String, Object?> encodeClosing(ClosingRecord record) => {
    'balanced': record.balanced,
    'maxGapPp': record.maxGapPp,
    'darf': record.tax?.name,
    'magic': record.magic,
  };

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
