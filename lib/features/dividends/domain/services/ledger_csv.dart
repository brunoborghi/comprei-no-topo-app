import '../entities/ledger.dart';

String ledgerCsv(LedgerPage page) {
  String field(Object? value) {
    var text = (value ?? '')
        .toString()
        .replaceAll(RegExp(r'[\r\n\t]'), ' ')
        .replaceAll('"', '""');
    if (value is! num && RegExp(r'^\s*[=+@-]').hasMatch(text)) text = "'$text";
    return '"$text"';
  }

  return [
    '\uFEFFrevision;queryId;id;date;instrument;assetClass;type;source;status;amountBrl',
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
