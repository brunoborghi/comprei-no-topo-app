import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/entities/tax_report.dart';

/// O relatório fiscal de 2026 com a situação de novembro.
TaxReport closingTaxReport(Map<String, Object?> settlement) => TaxReport(
  year: 2026,
  exercise: 2027,
  revision: 1,
  asOf: DateTime.utc(2026, 12, 28),
  version: '1',
  years: const [2026],
  fields: {
    'assessment': <String, Object?>{
      'periods': [
        <String, Object?>{'month': 11, 'settlement': settlement},
      ],
    },
  },
);
