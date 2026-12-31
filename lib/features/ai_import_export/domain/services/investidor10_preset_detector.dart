import 'package:comprei_no_topo_app/core/config/remote_defaults/platform_defaults.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/import_deduplication_service.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/import_preset_detector.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';

/// Deterministic Level-1 preset for Investidor10 CSV exports, aligned with
/// `LEIA-ME_dicionario_de_colunas.md` and the Movimentações-Only invariant.
final class Investidor10PresetDetector implements ImportPresetDetector {
  const Investidor10PresetDetector();

  static const _dedup = ImportDeduplicationService();

  @override
  String get id => 'investidor10';

  @override
  String get displayName => 'Investidor10 (Determinístico • Movimentações)';

  @override
  bool canHandle(List<ParsedSheetData> sheets) {
    for (final sheet in sheets) {
      final headers = _normalizedHeaderSet(sheet.headers);
      if (_isMovementsSheet(headers) ||
          _isCompleteSheet(headers) ||
          _isPositionsOnlySheet(headers) ||
          _isDividendsOnlySheet(headers)) {
        return true;
      }
    }
    return false;
  }

  @override
  PresetDetectionOutcome parse({
    required List<ParsedSheetData> sheets,
    required PortfolioSnapshot existingSnapshot,
  }) {
    final hasMovements = sheets.any((s) {
      final h = _normalizedHeaderSet(s.headers);
      return _isMovementsSheet(h) || _isCompleteSheet(h);
    });

    if (!hasMovements) {
      return PresetRejectedFile(
        presetId: id,
        reason:
            'Arquivo de posições ou proventos detectado. O Comprei no Topo '
            'importa apenas movimentações — posições e proventos são calculados '
            'automaticamente pela plataforma com base nos dados de mercado. '
            'Envie o arquivo de movimentações (ex.: carteira_investidor10_movimentacoes.csv).',
      );
    }

    final existingExternalIds = existingSnapshot.transactions
        .map((t) => t.externalId?.trim().toLowerCase())
        .whereType<String>()
        .where((s) => s.isNotEmpty)
        .toSet();

    final rows = <ImportPreviewRowEntity>[];
    var rowCounter = 0;

    for (final sheet in sheets) {
      final headerLookup = _buildHeaderLookup(sheet.headers);
      final headerSet = headerLookup.keys.toSet();
      if (!_isMovementsSheet(headerSet) && !_isCompleteSheet(headerSet)) {
        continue;
      }

      final hasTipoRegistro = headerSet.contains('tipo_registro');

      for (final raw in sheet.rows) {
        if (hasTipoRegistro) {
          final regType = _read(
            raw,
            headerLookup,
            'tipo_registro',
          ).toLowerCase();
          if (regType != 'movimentacao' && regType != 'movimentação') {
            continue;
          }
        }

        final ticker = _read(raw, headerLookup, 'ticker').toUpperCase();
        if (ticker.isEmpty) {
          return PresetRejectedFile(
            presetId: id,
            reason: 'Ativo ausente na linha ${rowCounter + 1}.',
          );
        }

        final idMov = _read(raw, headerLookup, 'id_movimentacao');
        final externalId = idMov.isNotEmpty ? 'inv10:$idMov' : null;
        final date = _normalizeDate(_read(raw, headerLookup, 'data'));
        final name = _read(raw, headerLookup, 'nome_ativo', fallback: ticker);
        final rawClass = _read(raw, headerLookup, 'classe_ativo');
        final assetClass = AssetClass.fromContract(rawClass);
        final rawCurrency = _read(raw, headerLookup, 'moeda');
        final currency = _resolveCurrency(rawCurrency, rawClass);

        final rawOp = _read(raw, headerLookup, 'tipo_operacao');
        final rawEffect = _read(raw, headerLookup, 'efeito_na_quantidade');
        final isConversion = rawOp.toLowerCase().startsWith('convers');
        final original = _read(
          raw,
          headerLookup,
          'tipo_ordem_original',
        ).toLowerCase();
        final effect = rawEffect.toLowerCase();
        if (isConversion &&
            (!const ['entrada', 'saída', 'saida'].contains(effect) ||
                (original.isNotEmpty &&
                    original != (effect == 'entrada' ? 'compra' : 'venda')))) {
          return PresetRejectedFile(
            presetId: id,
            reason:
                'Linha ${rowCounter + 1} com direção de conversão inválida.',
          );
        }
        final type = _resolveTransactionType(rawOp, rawEffect);

        // Always use high-precision `quantidade`, ignoring rounded `quantidade_exibida_investidor10`.
        final quantity = _readNum(raw, headerLookup, 'quantidade');
        final unitPrice = _readNum(raw, headerLookup, 'preco_unitario');
        var total = _readNum(raw, headerLookup, 'valor_total');
        if (_read(raw, headerLookup, 'valor_total').isEmpty &&
            !type.isCorporateEvent &&
            quantity > 0 &&
            unitPrice > 0) {
          total = quantity * unitPrice;
        }

        final fees = _readNum(
          raw,
          headerLookup,
          headerLookup.containsKey('taxas') ? 'taxas' : 'corretagem',
        );
        if ((rawCurrency.isNotEmpty &&
                !const ['BRL', 'USD'].contains(rawCurrency.toUpperCase())) ||
            [
              quantity,
              unitPrice,
              total,
              fees,
            ].any((x) => !x.isFinite || x < 0) ||
            DateTime.tryParse(date)?.toIso8601String().split('T').first !=
                date) {
          return PresetRejectedFile(
            presetId: id,
            reason:
                'Linha ${rowCounter + 1} inválida. Confira data, moeda, sinais e taxas.',
          );
        }
        final rawFactor = _readNum(raw, headerLookup, 'fator_multiplicador');
        final eventFactor = rawFactor > 0 ? rawFactor : null;

        final source = _read(raw, headerLookup, 'corretora_ou_fonte');
        final fatorEvento = _read(raw, headerLookup, 'fator_evento');
        final vencimento = _read(raw, headerLookup, 'vencimento');
        final obs = _read(raw, headerLookup, 'observacoes');

        final notesParts = <String>[
          if (rawOp.toLowerCase().startsWith('convers'))
            'Conversão ($rawEffect)',
          if (source.isNotEmpty) 'Fonte: $source',
          if (fatorEvento.isNotEmpty) 'Fator: $fatorEvento',
          if (vencimento.isNotEmpty) 'Vencimento: $vencimento',
          if (obs.isNotEmpty) obs,
        ];
        final notes = notesParts.join(' • ');

        final yieldCurve = assetClass == AssetClass.rendaFixa
            ? _extractYieldCurve('$name $obs')
            : null;

        final (status, action, reason) = _reconcile(
          externalId: externalId,
          existingExternalIds: existingExternalIds,
          ticker: ticker,
          date: date,
          type: type,
          assetClass: assetClass,
          quantity: quantity,
          totalBrl: total,
          existingSnapshot: existingSnapshot,
        );

        rows.add(
          ImportPreviewRowEntity(
            rowId: 'inv10_row_${rowCounter++}',
            sheetName: sheet.sheetName,
            category: 'transactions',
            ticker: ticker,
            name: name,
            date: date,
            type: type,
            assetClass: assetClass,
            quantity: quantity,
            unitPrice: unitPrice,
            totalBrl: total,
            feesBrl: fees,
            notes: notes,
            isConversion: isConversion,
            yieldCurve: yieldCurve,
            currency: currency,
            externalId: externalId,
            eventFactor: eventFactor,
            matchStatus: status,
            action: action,
            reason: currency == CurrencyCode.usd && !type.isCorporateEvent
                ? '$reason · Total em USD. O arquivo não comprova o custo em reais.'
                : reason,
          ),
        );
      }
    }

    return PresetMatched(
      presetId: id,
      sourceLabel: '$displayName • ${rows.length} movimentações',
      rows: rows,
    );
  }

  static Set<String> _normalizedHeaderSet(List<String> headers) =>
      headers.map(_normalizeHeader).toSet();

  static Map<String, String> _buildHeaderLookup(List<String> headers) {
    final map = <String, String>{};
    for (final h in headers) {
      map[_normalizeHeader(h)] = h;
    }
    return map;
  }

  static String _normalizeHeader(String raw) {
    var cleaned = raw.trim();
    if (cleaned.startsWith('\uFEFF')) {
      cleaned = cleaned.substring(1).trim();
    }
    return cleaned.toLowerCase();
  }

  static bool _isMovementsSheet(Set<String> h) =>
      h.contains('ticker') &&
      h.contains('data') &&
      h.contains('tipo_operacao') &&
      (h.contains('id_movimentacao') || h.contains('classe_ativo'));

  static bool _isCompleteSheet(Set<String> h) =>
      h.contains('tipo_registro') &&
      h.contains('ticker') &&
      h.contains('tipo_operacao');

  static bool _isPositionsOnlySheet(Set<String> h) =>
      !h.contains('tipo_operacao') &&
      !h.contains('tipo_registro') &&
      h.contains('ticker') &&
      (h.contains('preco_medio') ||
          h.contains('sinal_compra') ||
          h.contains('saldo_brl'));

  static bool _isDividendsOnlySheet(Set<String> h) =>
      !h.contains('tipo_operacao') &&
      !h.contains('tipo_registro') &&
      ((h.contains('data_com') && h.contains('data_pagamento')) ||
          (h.contains('ano') &&
              h.contains('mes') &&
              h.contains('valor_proventos')));

  static String _read(
    Map<String, dynamic> row,
    Map<String, String> lookup,
    String normalizedKey, {
    String fallback = '',
  }) {
    final originalKey = lookup[normalizedKey];
    if (originalKey == null) return fallback;
    final val = row[originalKey];
    if (val == null) return fallback;
    final s = val.toString().trim();
    return s.isEmpty ? fallback : s;
  }

  static double _readNum(
    Map<String, dynamic> row,
    Map<String, String> lookup,
    String normalizedKey,
  ) {
    final originalKey = lookup[normalizedKey];
    if (originalKey == null) return 0.0;
    return parseImportNumber(row[originalKey]);
  }

  static CurrencyCode _resolveCurrency(String rawCurrency, String rawClass) {
    final upper = rawCurrency.trim().toUpperCase();
    if (upper == 'USD') return CurrencyCode.usd;
    if (upper == 'BRL') return CurrencyCode.brl;
    final lowerClass = rawClass.trim().toLowerCase();
    if (lowerClass == 'stocks eua' ||
        lowerClass == 'reits' ||
        lowerClass == 'etfs internacionais') {
      return CurrencyCode.usd;
    }
    return CurrencyCode.brl;
  }

  static TransactionType _resolveTransactionType(
    String rawOp,
    String rawEffect,
  ) {
    final op = rawOp.trim().toLowerCase();
    final effect = rawEffect.trim().toLowerCase();

    if (op.startsWith('convers')) {
      return effect.startsWith('sa')
          ? TransactionType.venda
          : TransactionType.compra;
    }
    if (op == 'compra') return TransactionType.compra;
    if (op == 'venda') return TransactionType.venda;
    if (op.startsWith('desdobr')) return TransactionType.desdobramento;
    if (op.startsWith('grupam')) return TransactionType.grupamento;
    if (op.startsWith('bonif')) return TransactionType.bonificacao;
    return TransactionType.fromContract(rawOp);
  }

  /// Só o tipo e a taxa vão à API. A leitura seguinte da carteira traz a
  /// referência da configuração.
  static YieldCurveConfig? _extractYieldCurve(String text) {
    final pctCdi = RegExp(
      r'(\d+(?:[.,]\d+)?)\s*%\s*(?:do\s+)?cdi',
      caseSensitive: false,
    ).firstMatch(text);
    if (pctCdi != null) {
      final val = double.tryParse(pctCdi.group(1)!.replaceAll(',', '.'));
      if (val != null && val > 0) {
        return YieldCurveConfig(
          curveType: YieldCurveType.pctCdi,
          rateValue: val,
          cdiReferencePct: PlatformDefaults.cdiFallbackPct,
          ipcaReferencePct: PlatformDefaults.ipcaFallbackPct,
        );
      }
    }

    final ipca = RegExp(
      r'ipca\s*\+\s*(\d+(?:[.,]\d+)?)',
      caseSensitive: false,
    ).firstMatch(text);
    if (ipca != null) {
      final val = double.tryParse(ipca.group(1)!.replaceAll(',', '.'));
      if (val != null && val > 0) {
        return YieldCurveConfig(
          curveType: YieldCurveType.ipcaPlus,
          rateValue: val,
          cdiReferencePct: PlatformDefaults.cdiFallbackPct,
          ipcaReferencePct: PlatformDefaults.ipcaFallbackPct,
        );
      }
    }

    return null;
  }

  static String _normalizeDate(String raw) {
    if (raw.isEmpty) {
      return '';
    }
    final br = RegExp(r'^(\d{2})/(\d{2})/(\d{4})').firstMatch(raw);
    if (br != null) {
      return '${br.group(3)}-${br.group(2)}-${br.group(1)}';
    }
    return raw.length >= 10 ? raw.substring(0, 10) : raw;
  }

  static (ImportMatchStatus, ImportRowAction, String) _reconcile({
    required String? externalId,
    required Set<String> existingExternalIds,
    required String ticker,
    required String date,
    required TransactionType type,
    required AssetClass assetClass,
    required double quantity,
    required double totalBrl,
    required PortfolioSnapshot existingSnapshot,
  }) {
    if (externalId != null && externalId.isNotEmpty) {
      if (existingExternalIds.contains(externalId.toLowerCase())) {
        return (
          ImportMatchStatus.duplicado,
          ImportRowAction.ignorar,
          'Movimentação $externalId já importada anteriormente.',
        );
      }
      if (type != TransactionType.amortizacao) {
        return (
          ImportMatchStatus.novo,
          ImportRowAction.importar,
          'Movimentação pronta para importação ($externalId).',
        );
      }
    }

    return _dedup.reconcileRow(
      category: 'transactions',
      ticker: ticker,
      date: date,
      type: type,
      assetClass: assetClass,
      quantity: quantity,
      totalBrl: totalBrl,
      existingAssets: existingSnapshot.assets,
      existingTransactions: existingSnapshot.transactions,
    );
  }
}
