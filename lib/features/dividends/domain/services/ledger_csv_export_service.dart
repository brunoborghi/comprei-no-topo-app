import 'package:comprei_no_topo_app/features/dividends/domain/entities/ledger_entities.dart';

/// Pure-Dart service that formats a [LedgerPageEntity] into a UTF-8 BOM
/// semicolon-delimited CSV with spreadsheet formula-injection protection.
class LedgerCsvExportService {
  const LedgerCsvExportService();

  static const List<String> columns = [
    'id',
    'date',
    'instrument',
    'assetClass',
    'type',
    'source',
    'status',
    'amountBrl',
  ];

  String buildCsv(LedgerPageEntity page) {
    String field(Object? value) {
      var text = (value ?? '')
          .toString()
          .replaceAll(RegExp(r'[\r\n\t]'), ' ')
          .replaceAll('"', '""');
      if (value is! num && RegExp(r'^\s*[=+@-]').hasMatch(text)) {
        text = "'$text";
      }
      return '"$text"';
    }

    return [
      '\uFEFFrevision;queryId;${columns.join(';')}',
      for (final row in page.rows)
        [
          page.revision,
          page.queryId,
          row.id,
          row.date,
          row.instrument,
          row.assetClass,
          row.type,
          row.source,
          row.status,
          row.amountBrl,
        ].map(field).join(';'),
    ].join('\r\n');
  }
}
