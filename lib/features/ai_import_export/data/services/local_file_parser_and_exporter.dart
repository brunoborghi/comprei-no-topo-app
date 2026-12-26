import 'dart:convert';
import 'dart:typed_data';

import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/ai_import_export_repository.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/portfolio_export_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/custom_product_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_asset_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_transaction_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:excel/excel.dart';
import 'package:injectable/injectable.dart';
import 'package:share_plus/share_plus.dart';

/// Local parser for `.xlsx`, `.xls`, `.csv`, `.json` and multi-format exporter
/// (5-sheet `.xlsx`, PT-BR `.csv`, lossless `.json` backup).
@lazySingleton
class LocalFileParserAndExporter {
  LocalFileParserAndExporter(this._exportService);

  final PortfolioExportService _exportService;

  ParsedFileOutcome parse({
    required String fileName,
    required Uint8List bytes,
  }) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.json')) {
      return _parseJson(fileName, bytes);
    }
    if (lower.endsWith('.csv') || lower.endsWith('.txt')) {
      return _parseCsv(fileName, bytes);
    }
    if (lower.endsWith('.xlsx') || lower.endsWith('.xls')) {
      return _parseExcel(fileName, bytes);
    }
    throw const FormatException(
      'Formato não suportado. Use arquivos .xlsx, .xls, .csv ou .json.',
    );
  }

  Future<String> exportAndShare({
    required PortfolioSnapshot snapshot,
    required ExportFormat format,
  }) async {
    final dateTag = DateTime.now().toIso8601String().substring(0, 10);
    late final String fileName;
    late final String mimeType;
    late final Uint8List bytes;

    switch (format) {
      case ExportFormat.xlsxMultiSheet:
        fileName = 'comprei-no-topo_$dateTag.xlsx';
        mimeType =
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
        bytes = buildMultiSheetExcelBytes(snapshot);
      case ExportFormat.csvPosicoes:
        fileName = 'comprei-no-topo_posicoes_$dateTag.csv';
        mimeType = 'text/csv;charset=utf-8';
        bytes = Uint8List.fromList(
          utf8.encode(_exportService.buildPositionsCsvPtBr(snapshot)),
        );
      case ExportFormat.csvExtrato:
        fileName = 'comprei-no-topo_extrato_$dateTag.csv';
        mimeType = 'text/csv;charset=utf-8';
        bytes = Uint8List.fromList(
          utf8.encode(_exportService.buildLedgerCsvPtBr(snapshot)),
        );
      case ExportFormat.csvProventos:
        fileName = 'comprei-no-topo_proventos_$dateTag.csv';
        mimeType = 'text/csv;charset=utf-8';
        bytes = Uint8List.fromList(
          utf8.encode(
            _exportService.buildLedgerCsvPtBr(snapshot, onlyDividends: true),
          ),
        );
      case ExportFormat.jsonBackup:
        fileName = 'comprei-no-topo_backup_$dateTag.json';
        mimeType = 'application/json';
        bytes = Uint8List.fromList(
          utf8.encode(_exportService.buildJsonBackup(snapshot)),
        );
    }

    final result = await SharePlus.instance.share(
      ShareParams(
        fileNameOverrides: [fileName],
        files: [XFile.fromData(bytes, name: fileName, mimeType: mimeType)],
      ),
    );
    if (result.status == ShareResultStatus.dismissed) {
      throw const ExportDismissed();
    }
    return fileName;
  }

  /// Generates a 5-sheet `.xlsx` workbook:
  /// `Posicoes`, `Extrato`, `Proventos`, `Previdencia_Outros`, `Metas_e_IR`.
  Uint8List buildMultiSheetExcelBytes(PortfolioSnapshot snapshot) {
    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet();

    // 1. Posicoes
    final posSheet = excel['Posicoes'];
    posSheet.appendRow([
      TextCellValue('Ticker'),
      TextCellValue('Nome'),
      TextCellValue('Classe'),
      TextCellValue('Setor'),
      TextCellValue('Moeda'),
      TextCellValue('Quantidade'),
      TextCellValue('Preco Medio'),
      TextCellValue('Preco Atual'),
      TextCellValue('Investido BRL'),
      TextCellValue('Saldo BRL'),
      TextCellValue('Peso %'),
    ]);
    for (final a in snapshot.assets) {
      posSheet.appendRow([
        TextCellValue(a.ticker),
        TextCellValue(a.name),
        TextCellValue(a.assetClass.label),
        TextCellValue(a.sector),
        TextCellValue(a.currency.code),
        DoubleCellValue(a.quantity),
        DoubleCellValue(a.avgPrice),
        DoubleCellValue(a.currentPrice),
        DoubleCellValue(a.investedBrl),
        DoubleCellValue(a.balanceBrl),
        DoubleCellValue(a.weightPct),
      ]);
    }

    // 2. Extrato
    final extSheet = excel['Extrato'];
    extSheet.appendRow([
      TextCellValue('Data'),
      TextCellValue('Grupo'),
      TextCellValue('Tipo'),
      TextCellValue('Ticker'),
      TextCellValue('Classe'),
      TextCellValue('Quantidade'),
      TextCellValue('Preco Unitario'),
      TextCellValue('Total BRL'),
      TextCellValue('Taxas BRL'),
      TextCellValue('Observacoes'),
      TextCellValue('Moeda'),
    ]);
    for (final t in snapshot.transactions) {
      extSheet.appendRow([
        TextCellValue(t.date),
        TextCellValue(t.group.label),
        TextCellValue(t.type.label),
        TextCellValue(t.ticker ?? ''),
        TextCellValue(t.assetClass.label),
        DoubleCellValue(t.quantity ?? 0),
        DoubleCellValue(t.unitPrice ?? 0),
        DoubleCellValue(t.totalBrl),
        DoubleCellValue(t.feesBrl),
        TextCellValue(t.notes),
        TextCellValue(t.currency.code),
      ]);
    }

    // 3. Proventos
    final divSheet = excel['Proventos'];
    divSheet.appendRow([
      TextCellValue('Data'),
      TextCellValue('Tipo'),
      TextCellValue('Ticker'),
      TextCellValue('Classe'),
      TextCellValue('Total BRL'),
      TextCellValue('Observacoes'),
    ]);
    for (final t in snapshot.transactions.where((tx) => tx.type.isIncome)) {
      divSheet.appendRow([
        TextCellValue(t.date),
        TextCellValue(t.type.label),
        TextCellValue(t.ticker ?? ''),
        TextCellValue(t.assetClass.label),
        DoubleCellValue(t.totalBrl),
        TextCellValue(t.notes),
      ]);
    }

    // 4. Previdencia_Outros
    final prevSheet = excel['Previdencia_Outros'];
    prevSheet.appendRow([
      TextCellValue('Codigo'),
      TextCellValue('Nome'),
      TextCellValue('Categoria'),
      TextCellValue('Instituicao'),
      TextCellValue('Curva'),
      TextCellValue('Taxa'),
      TextCellValue('Regime IR'),
    ]);
    for (final p in snapshot.customProducts) {
      prevSheet.appendRow([
        TextCellValue(p.code),
        TextCellValue(p.name),
        TextCellValue(p.category),
        TextCellValue(p.institution),
        TextCellValue(p.curveType.contractValue),
        DoubleCellValue(p.rateValue),
        TextCellValue(p.taxRegime),
      ]);
    }

    // 5. Metas_e_IR
    final metasSheet = excel['Metas_e_IR'];
    metasSheet.appendRow([
      TextCellValue('Classe'),
      TextCellValue('Meta Alocacao %'),
    ]);
    for (final entry in snapshot.classTargets.entries) {
      metasSheet.appendRow([
        TextCellValue(entry.key.label),
        DoubleCellValue(entry.value),
      ]);
    }

    if (defaultSheet != null &&
        defaultSheet != 'Posicoes' &&
        excel.tables.containsKey(defaultSheet)) {
      excel.delete(defaultSheet);
    }

    final encoded = excel.encode();
    if (encoded == null) {
      throw const FormatException('Falha ao gerar arquivo Excel (.xlsx).');
    }
    return Uint8List.fromList(encoded);
  }

  ParsedFileOutcome _parseJson(String fileName, Uint8List bytes) {
    final text = utf8.decode(bytes).trim();
    final dynamic decoded;
    try {
      decoded = jsonDecode(text);
    } on FormatException {
      throw const FormatException(
        'JSON inválido. Confira o arquivo ou selecione outro backup.',
      );
    }

    // Native Comprei no Topo backup -> zero AI calls!
    if (decoded is Map<String, dynamic> &&
        (decoded['app'] == 'comprei-no-topo' ||
            decoded.containsKey('assets') ||
            decoded.containsKey('transactions'))) {
      final transactionsJson = decoded['transactions'];
      if (transactionsJson is List) {
        for (final tx in transactionsJson) {
          final date = tx is Map ? tx['date'] : null;
          if (date is! String ||
              DateTime.tryParse(date)?.toIso8601String().split('T').first !=
                  date ||
              tx['type'] == null ||
              (tx['currency'] != null &&
                  !const ['BRL', 'USD'].contains(tx['currency'])) ||
              ['quantity', 'totalBrl', 'feesBrl', 'unitPrice'].any(
                (key) => tx[key] != null && (tx[key] is! num || tx[key] < 0),
              )) {
            throw const FormatException(
              'Há lançamentos sem tipo ou com data inválida no backup.',
            );
          }
        }
      }
      final assets = (decoded['assets'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map((m) => PortfolioAssetModel.fromJson(m).toEntity())
          .toList(growable: false);
      final transactions =
          (decoded['transactions'] as List<dynamic>? ?? const [])
              .whereType<Map<String, dynamic>>()
              .map(
                (m) => PortfolioTransactionModel.fromJson(m).toEntity(
                  currency: CurrencyCode.fromContract(
                    m['currency']?.toString(),
                  ),
                  externalId: m['externalId']?.toString(),
                  eventFactor: (m['eventFactor'] as num?)?.toDouble(),
                ),
              )
              .toList(growable: false);
      final products = (decoded['customProducts'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map((m) => CustomProductModel.fromJson(m).toEntity())
          .toList(growable: false);

      final targets = <AssetClass, double>{
        ...PortfolioSnapshot.defaultClassTargets,
      };
      if (decoded['classTargets'] is Map) {
        for (final entry in (decoded['classTargets'] as Map).entries) {
          if (entry.key is String && entry.value is num) {
            targets[AssetClass.fromContract(entry.key as String)] =
                (entry.value as num).toDouble();
          }
        }
      }

      return ParsedFileOutcome(
        fileName: fileName,
        fileType: 'json',
        sheets: const [],
        nativeBackupSnapshot: PortfolioSnapshot(
          assets: assets,
          transactions: transactions,
          customProducts: products,
          corporateEventOverrides: [
            for (final value
                in (decoded['corporateEventOverrides'] as List? ?? const []))
              Map<String, Object?>.unmodifiable(value as Map),
          ],
          targetRevision: decoded['targetRevision'] as int? ?? 0,
          classTargets: targets,
        ),
      );
    }

    if (decoded is List) {
      final rows = decoded.whereType<Map<String, dynamic>>().toList();
      final headers = rows.isEmpty ? <String>[] : rows.first.keys.toList();
      return ParsedFileOutcome(
        fileName: fileName,
        fileType: 'json',
        sheets: [
          ParsedSheetData(sheetName: 'JSON', headers: headers, rows: rows),
        ],
      );
    }

    throw const FormatException('Estrutura JSON não reconhecida.');
  }

  void _validateHeaders(List<String> headers) {
    final names = headers
        .map((h) => h.trim().toLowerCase())
        .where((h) => h.isNotEmpty)
        .toList();
    if (names.toSet().length != names.length) {
      throw const FormatException('Cabeçalhos repetidos. Confira as colunas.');
    }
  }

  ParsedFileOutcome _parseCsv(String fileName, Uint8List bytes) {
    var text = utf8.decode(bytes, allowMalformed: true);
    if (text.startsWith('\uFEFF')) {
      text = text.substring(1);
    }
    final lines = const LineSplitter()
        .convert(text)
        .where((l) => l.trim().isNotEmpty)
        .toList();
    if (lines.isEmpty) {
      throw const FormatException('Arquivo CSV vazio.');
    }

    final firstLine = lines.first;
    final delimiter =
        ';'.allMatches(firstLine).length >= ','.allMatches(firstLine).length
        ? ';'
        : ',';

    final headers = _splitCsvLine(firstLine, delimiter);
    _validateHeaders(headers);
    if (headers.length < 2 || lines.length < 2) {
      throw const FormatException(
        'Inclua uma linha de cabeçalho e pelo menos um registro no CSV.',
      );
    }
    final rows = <Map<String, dynamic>>[];

    for (var i = 1; i < lines.length; i++) {
      final cols = _splitCsvLine(lines[i], delimiter);
      if (cols.length != headers.length) {
        throw FormatException(
          'Linha ${i + 1} do CSV com número incorreto de colunas.',
        );
      }
      final map = <String, dynamic>{};
      for (var c = 0; c < headers.length; c++) {
        map[headers[c]] = c < cols.length ? cols[c] : '';
      }
      rows.add(map);
    }

    return ParsedFileOutcome(
      fileName: fileName,
      fileType: 'csv',
      sheets: [
        ParsedSheetData(sheetName: fileName, headers: headers, rows: rows),
      ],
    );
  }

  ParsedFileOutcome _parseExcel(String fileName, Uint8List bytes) {
    final excel = Excel.decodeBytes(bytes);
    final sheets = <ParsedSheetData>[];

    for (final entry in excel.tables.entries) {
      final table = entry.value;
      if (table.rows.isEmpty) continue;

      final headers = table.rows.first
          .map((cell) => cell?.value?.toString().trim() ?? '')
          .toList();
      if (headers.every((h) => h.isEmpty)) continue;
      _validateHeaders(headers);

      final rows = <Map<String, dynamic>>[];
      for (var r = 1; r < table.rows.length; r++) {
        final rawRow = table.rows[r];
        final map = <String, dynamic>{};
        var hasValue = false;
        for (var c = 0; c < headers.length; c++) {
          if (headers[c].isEmpty) continue;
          final val = c < rawRow.length
              ? rawRow[c]?.value?.toString() ?? ''
              : '';
          if (val.trim().isNotEmpty) hasValue = true;
          map[headers[c]] = val;
        }
        if (hasValue) rows.add(map);
      }

      sheets.add(
        ParsedSheetData(
          sheetName: entry.key,
          headers: headers.where((h) => h.isNotEmpty).toList(),
          rows: rows,
        ),
      );
    }

    if (sheets.isEmpty) {
      throw const FormatException('Nenhuma aba com dados encontrada no Excel.');
    }

    return ParsedFileOutcome(
      fileName: fileName,
      fileType: 'xlsx',
      sheets: sheets.take(8).toList(growable: false),
    );
  }

  List<String> _splitCsvLine(String line, String delimiter) {
    final result = <String>[];
    final current = StringBuffer();
    var inQuotes = false;

    for (var i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') {
        if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
          current.write('"');
          i++;
        } else {
          inQuotes = !inQuotes;
        }
      } else if (ch == delimiter && !inQuotes) {
        result.add(current.toString().trim());
        current.clear();
      } else {
        current.write(ch);
      }
    }
    if (inQuotes) {
      throw const FormatException('Aspas não fechadas em um campo do CSV.');
    }
    result.add(current.toString().trim());
    return result;
  }
}

class ExportDismissed implements Exception {
  const ExportDismissed();
}
