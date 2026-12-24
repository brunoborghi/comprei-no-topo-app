import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/data/services/local_file_parser_and_exporter.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/portfolio_export_service.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/import_preset_detector.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart';

void main() {
  final folder = Platform.environment['INV14_EXPORT'];
  if (folder == null) return;
  test('CSV privado passa pelo preset e serializador de importação', () {
    const name = 'carteira_investidor10_movimentacoes.csv';
    final parsed = LocalFileParserAndExporter(
      const PortfolioExportService(),
    ).parse(fileName: name, bytes: File('$folder/$name').readAsBytesSync());
    final outcome = const ImportPresetRegistry().tryDetect(
      sheets: parsed.sheets,
      existingSnapshot: const PortfolioSnapshot(),
    );
    expect(outcome, isA<PresetMatched>());
    final rows = (outcome as PresetMatched).rows;
    expect(rows.length, 1682);
    expect(rows.where((e) => e.isConversion).length, 8);
    final now = DateTime.utc(2026, 12, 20);
    final payload = rows
        .map(
          (r) => PortfolioApiDataSourceImpl.transactionPayload(
            r.copyWith().toImportTransaction('test', now),
          ),
        )
        .toList();
    expect(payload.map((x) => x['externalId']).toSet().length, 1682);
    expect(payload.where((x) => x['group'] == 'Conversão').length, 8);
    File('build/inv14-import.json').writeAsStringSync(jsonEncode(payload));
  });
}
