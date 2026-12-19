import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';

/// Pure Dart reconciliation & deterministic local header-mapping service per
/// `openspec/specs/ai-and-smart-import-export/spec.md`.
final class ImportDeduplicationService {
  const ImportDeduplicationService();

  /// Builds a deterministic local header mapping when AI is unavailable or bypassed.
  ImportProposalEntity buildLocalHeuristicProposal(
    List<ParsedSheetData> sheets,
  ) {
    final mappings = sheets.map((sheet) {
      final lowerName = sheet.sheetName.toLowerCase();
      final colMap = <String, String>{};

      for (final h in sheet.headers) {
        final norm = _normalizeHeader(h);
        if (norm.contains('ticker') ||
            norm.contains('codigo') ||
            norm.contains('ativo') ||
            norm.contains('papel')) {
          colMap.putIfAbsent('ticker', () => h);
        } else if (norm.contains('nome') || norm.contains('descricao')) {
          colMap.putIfAbsent('name', () => h);
        } else if (norm.contains('data') || norm.contains('date')) {
          colMap.putIfAbsent('date', () => h);
        } else if (norm.contains('tipo') || norm.contains('operacao')) {
          colMap.putIfAbsent('type', () => h);
        } else if (norm.contains('classe') || norm.contains('categoria')) {
          colMap.putIfAbsent('assetClass', () => h);
        } else if (norm.contains('qtd') ||
            norm.contains('quant') ||
            norm.contains('cotas')) {
          colMap.putIfAbsent('quantity', () => h);
        } else if (norm.contains('preco') ||
            norm.contains('unitario') ||
            norm.contains('pm')) {
          colMap.putIfAbsent('unitPrice', () => h);
        } else if (norm.contains('total') ||
            norm.contains('valor') ||
            norm.contains('saldo')) {
          colMap.putIfAbsent('totalBrl', () => h);
        } else if (norm.contains('taxa') || norm.contains('corretagem')) {
          colMap.putIfAbsent('feesBrl', () => h);
        } else if (norm.contains('obs') || norm.contains('nota')) {
          colMap.putIfAbsent('notes', () => h);
        }
      }

      String category = 'transactions';
      String defaultType = TransactionType.compra.label;
      if (lowerName.contains('provento') || lowerName.contains('dividendo')) {
        category = 'dividends';
        defaultType = TransactionType.dividendo.label;
      } else if (lowerName.contains('posic') || lowerName.contains('carteira')) {
        category = 'positions';
      } else if (lowerName.contains('prev') || lowerName.contains('custom')) {
        category = 'custom_products';
        defaultType = TransactionType.aporte.label;
      } else if (lowerName.contains('meta') || lowerName.contains('ir')) {
        category = 'ignore';
      }

      return ImportSheetMappingEntity(
        sheetName: sheet.sheetName,
        category: colMap.containsKey('ticker') ? category : 'ignore',
        confidence: colMap.containsKey('ticker') ? 'media' : 'baixa',
        notes: 'Mapeamento heurístico local determinístico.',
        currency: 'BRL',
        defaultAssetClass: AssetClass.acoesBr.label,
        defaultTransactionType: defaultType,
        columnMap: colMap,
      );
    }).toList(growable: false);

    return ImportProposalEntity(
      detectedSource: 'Mapeamento Local Determinístico',
      summary: 'Colunas mapeadas localmente sem dependência da API de IA.',
      sheets: mappings,
      model: 'local-heuristic',
      usedFallback: true,
      generatedAt: DateTime.now().toUtc(),
    );
  }

  /// Applies [proposal] across 100% of rows and tags each row as `novo`,
  /// `duplicado` (default `ignorar`), or `conflito` (default `mesclar`).
  List<ImportPreviewRowEntity> buildPreviewRows({
    required List<ParsedSheetData> sheets,
    required ImportProposalEntity proposal,
    required PortfolioSnapshot existingSnapshot,
  }) {
    final rows = <ImportPreviewRowEntity>[];
    var rowCounter = 0;

    for (final sheet in sheets) {
      final mapping = proposal.sheets.firstWhere(
        (m) => m.sheetName == sheet.sheetName,
        orElse: () => ImportSheetMappingEntity(
          sheetName: sheet.sheetName,
          category: 'ignore',
          confidence: 'baixa',
          notes: '',
          currency: 'BRL',
          defaultAssetClass: AssetClass.acoesBr.label,
          defaultTransactionType: TransactionType.compra.label,
          columnMap: const {},
        ),
      );
      if (mapping.category == 'ignore') continue;

      final col = mapping.columnMap;
      for (final raw in sheet.rows) {
        final ticker = _readStr(raw[col['ticker']]).toUpperCase();
        if (ticker.isEmpty) continue;

        final name = _readStr(raw[col['name']], fallback: ticker);
        final date = _normalizeDate(_readStr(raw[col['date']]));
        final type = TransactionType.fromContract(
          _readStr(raw[col['type']], fallback: mapping.defaultTransactionType),
        );
        final assetClass = AssetClass.fromContract(
          _readStr(raw[col['assetClass']], fallback: mapping.defaultAssetClass),
        );
        final qty = _readNum(raw[col['quantity']]);
        final unitPrice = _readNum(raw[col['unitPrice']]);
        var totalBrl = _readNum(raw[col['totalBrl']]);
        if (totalBrl <= 0 && qty > 0 && unitPrice > 0) {
          totalBrl = qty * unitPrice;
        }
        final feesBrl = _readNum(raw[col['feesBrl']]);
        final notes = _readStr(raw[col['notes']]);

        final (status, action, reason) = reconcileRow(
          category: mapping.category,
          ticker: ticker,
          date: date,
          type: type,
          quantity: qty,
          totalBrl: totalBrl,
          existingAssets: existingSnapshot.assets,
          existingTransactions: existingSnapshot.transactions,
        );

        rows.add(
          ImportPreviewRowEntity(
            rowId: 'imp_${rowCounter++}',
            sheetName: sheet.sheetName,
            category: mapping.category,
            ticker: ticker,
            name: name,
            date: date,
            type: type,
            assetClass: assetClass,
            quantity: qty,
            unitPrice: unitPrice,
            totalBrl: totalBrl,
            feesBrl: feesBrl,
            notes: notes,
            matchStatus: status,
            action: action,
            reason: reason,
          ),
        );
      }
    }

    return rows;
  }

  /// Reconciles a native Comprei no Topo JSON backup directly against existing state.
  List<ImportPreviewRowEntity> reconcileNativeBackup({
    required PortfolioSnapshot backupSnapshot,
    required PortfolioSnapshot existingSnapshot,
  }) {
    final rows = <ImportPreviewRowEntity>[];
    var idx = 0;

    for (final tx in backupSnapshot.transactions) {
      final ticker = (tx.ticker ?? tx.assetClass.label).toUpperCase();
      final (status, action, reason) = reconcileRow(
        category: tx.type.isIncome ? 'dividends' : 'transactions',
        ticker: ticker,
        date: tx.date,
        type: tx.type,
        quantity: tx.quantity ?? 0.0,
        totalBrl: tx.totalBrl,
        existingAssets: existingSnapshot.assets,
        existingTransactions: existingSnapshot.transactions,
      );

      rows.add(
        ImportPreviewRowEntity(
          rowId: 'bkp_tx_${idx++}',
          sheetName: 'Backup JSON (Extrato)',
          category: tx.type.isIncome ? 'dividends' : 'transactions',
          ticker: ticker,
          name: ticker,
          date: tx.date,
          type: tx.type,
          assetClass: tx.assetClass,
          quantity: tx.quantity ?? 0.0,
          unitPrice: tx.unitPrice ?? 0.0,
          totalBrl: tx.totalBrl,
          feesBrl: tx.feesBrl,
          notes: tx.notes,
          yieldCurve: tx.yieldCurve,
          matchStatus: status,
          action: action,
          reason: reason,
        ),
      );
    }

    if (rows.isEmpty) {
      for (final asset in backupSnapshot.assets) {
        final (status, action, reason) = reconcileRow(
          category: 'positions',
          ticker: asset.ticker.toUpperCase(),
          date: asset.updatedAt.toIso8601String().substring(0, 10),
          type: TransactionType.compra,
          quantity: asset.quantity,
          totalBrl: asset.investedBrl,
          existingAssets: existingSnapshot.assets,
          existingTransactions: existingSnapshot.transactions,
        );
        rows.add(
          ImportPreviewRowEntity(
            rowId: 'bkp_pos_${idx++}',
            sheetName: 'Backup JSON (Posições)',
            category: 'positions',
            ticker: asset.ticker,
            name: asset.name,
            date: asset.updatedAt.toIso8601String().substring(0, 10),
            type: TransactionType.compra,
            assetClass: asset.assetClass,
            quantity: asset.quantity,
            unitPrice: asset.avgPrice,
            totalBrl: asset.investedBrl,
            feesBrl: 0.0,
            notes: 'Restauração de posição',
            yieldCurve: asset.yieldCurve,
            matchStatus: status,
            action: action,
            reason: reason,
          ),
        );
      }
    }

    return rows;
  }

  (ImportMatchStatus, ImportRowAction, String) reconcileRow({
    required String category,
    required String ticker,
    required String date,
    required TransactionType type,
    required double quantity,
    required double totalBrl,
    required List<PortfolioAssetEntity> existingAssets,
    required List<PortfolioTransactionEntity> existingTransactions,
  }) {
    final upperTicker = ticker.toUpperCase();

    if (category == 'positions') {
      final match = existingAssets.where(
        (a) => a.ticker.toUpperCase() == upperTicker,
      );
      if (match.isEmpty) {
        return (
          ImportMatchStatus.novo,
          ImportRowAction.importar,
          'Nova posição não encontrada na carteira.',
        );
      }
      final existing = match.first;
      final sameQty = (existing.quantity - quantity).abs() <= 0.01;
      final sameInvested = (existing.investedBrl - totalBrl).abs() <= 0.50;
      if (sameQty && sameInvested) {
        return (
          ImportMatchStatus.duplicado,
          ImportRowAction.ignorar,
          'Posição idêntica já existe na carteira.',
        );
      }
      return (
        ImportMatchStatus.conflito,
        ImportRowAction.mesclar,
        'Posição já existe com quantidade ou custo diferente.',
      );
    }

    // Transactions & Dividends natural key reconciliation
    final sameDayTickerType = existingTransactions.where(
      (tx) =>
          (tx.ticker ?? '').toUpperCase() == upperTicker &&
          tx.date == date &&
          tx.type == type,
    );

    if (sameDayTickerType.isEmpty) {
      return (
        ImportMatchStatus.novo,
        ImportRowAction.importar,
        'Novo lançamento pronto para importação.',
      );
    }

    final exact = sameDayTickerType.any(
      (tx) => (tx.totalBrl - totalBrl).abs() <= 0.05,
    );
    if (exact) {
      return (
        ImportMatchStatus.duplicado,
        ImportRowAction.ignorar,
        'Lançamento idêntico (data, ativo, tipo e valor) já existe.',
      );
    }

    return (
      ImportMatchStatus.conflito,
      ImportRowAction.mesclar,
      'Existe lançamento na mesma data e tipo com valor divergente.',
    );
  }

  String _normalizeHeader(String raw) {
    return raw
        .trim()
        .toLowerCase()
        .replaceAll('ç', 'c')
        .replaceAll('ã', 'a')
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u');
  }

  String _readStr(Object? raw, {String fallback = ''}) {
    if (raw == null) return fallback;
    final s = raw.toString().trim();
    return s.isEmpty ? fallback : s;
  }

  double _readNum(Object? raw) {
    if (raw is num) return raw.toDouble();
    if (raw is String) {
      final cleaned = raw
          .replaceAll('R\$', '')
          .replaceAll('US\$', '')
          .replaceAll('%', '')
          .trim();
      if (cleaned.contains(',') && cleaned.contains('.')) {
        return double.tryParse(
              cleaned.replaceAll('.', '').replaceAll(',', '.'),
            ) ??
            0.0;
      }
      return double.tryParse(cleaned.replaceAll(',', '.')) ?? 0.0;
    }
    return 0.0;
  }

  String _normalizeDate(String raw) {
    if (raw.isEmpty) {
      final now = DateTime.now();
      return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    }
    final brMatch = RegExp(r'^(\d{2})/(\d{2})/(\d{4})').firstMatch(raw);
    if (brMatch != null) {
      return '${brMatch.group(3)}-${brMatch.group(2)}-${brMatch.group(1)}';
    }
    return raw.length >= 10 ? raw.substring(0, 10) : raw;
  }
}
