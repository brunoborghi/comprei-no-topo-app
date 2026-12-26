import 'dart:convert';

import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';

/// Pure Dart multi-format export generators for PT-BR CSV (UTF-8 BOM + `;` +
/// decimal comma) and lossless JSON backup per
/// `openspec/specs/ai-and-smart-import-export/spec.md`.
final class PortfolioExportService {
  const PortfolioExportService();

  static const String utf8Bom = '\uFEFF';

  String buildPositionsCsvPtBr(PortfolioSnapshot snapshot) {
    final buf = StringBuffer(utf8Bom);
    buf.writeln(
      'Ticker;Nome;Classe;Setor;Moeda;Quantidade;Preco Medio;Preco Atual;Investido BRL;Saldo BRL;Peso %;DY 12m %;Curva',
    );
    for (final a in snapshot.assets) {
      buf.writeln(
        [
          _esc(a.ticker),
          _esc(a.name),
          _esc(a.assetClass.label),
          _esc(a.sector),
          _esc(a.currency.code),
          _numPtBr(a.quantity, decimals: 4),
          _numPtBr(a.avgPrice),
          _numPtBr(a.currentPrice),
          _numPtBr(a.investedBrl),
          _numPtBr(a.balanceBrl),
          _numPtBr(a.weightPct),
          _numPtBr(a.dy12m ?? 0.0),
          _esc(a.yieldCurve?.displayLabel ?? ''),
        ].join(';'),
      );
    }
    return buf.toString();
  }

  String buildLedgerCsvPtBr(
    PortfolioSnapshot snapshot, {
    bool onlyDividends = false,
  }) {
    final buf = StringBuffer(utf8Bom);
    buf.writeln(
      'Data;Grupo;Tipo;Ticker;Classe;Quantidade;Preco Unitario;Total BRL;Taxas BRL;Status;Curva;Observacoes;Moeda',
    );
    final txs = onlyDividends
        ? snapshot.transactions.where(
            (t) => t.group == TransactionGroup.renda || t.type.isIncome,
          )
        : snapshot.transactions;

    for (final t in txs) {
      buf.writeln(
        [
          _esc(t.date),
          _esc(t.group.label),
          _esc(t.type.label),
          _esc(t.ticker ?? ''),
          _esc(t.assetClass.label),
          t.quantity != null ? _numPtBr(t.quantity!, decimals: 4) : '',
          t.unitPrice != null ? _numPtBr(t.unitPrice!) : '',
          _numPtBr(t.totalBrl),
          _numPtBr(t.feesBrl),
          _esc(t.status),
          _esc(t.yieldCurve?.displayLabel ?? ''),
          _esc(t.notes),
          _esc(t.currency.code),
        ].join(';'),
      );
    }
    return buf.toString();
  }

  String buildJsonBackup(PortfolioSnapshot snapshot) {
    final payload = <String, dynamic>{
      'app': 'comprei-no-topo',
      'schemaVersion': '2.3.0',
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'targetRevision': snapshot.targetRevision,
      'corporateEventOverrides': snapshot.corporateEventOverrides,
      'classTargets': {
        for (final entry in snapshot.classTargets.entries)
          entry.key.label: entry.value,
      },
      'assets': snapshot.assets
          .map(
            (a) => {
              'id': a.id,
              'ownerId': a.ownerId,
              'ticker': a.ticker,
              'name': a.name,
              'assetClass': a.assetClass.label,
              'sector': a.sector,
              'currency': a.currency.code,
              'quantity': a.quantity,
              'avgPrice': a.avgPrice,
              'currentPrice': a.currentPrice,
              'fxRate': a.fxRate,
              'balanceBrl': a.balanceBrl,
              'investedBrl': a.investedBrl,
              'manualBalanceBrl': ?a.manualBalanceBrl,
              'dy12m': a.dy12m,
              'customProductId': a.customProductId,
              if (a.yieldCurve != null)
                'yieldCurve': {
                  'curveType': a.yieldCurve!.curveType.contractValue,
                  'rateValue': a.yieldCurve!.rateValue,
                },
            },
          )
          .toList(growable: false),
      'transactions': snapshot.transactions
          .map(
            (t) => {
              'id': t.id,
              'ownerId': t.ownerId,
              'date': t.date,
              'group': t.group.label,
              'type': t.type.label,
              'currency': t.currency.code,
              'externalId': t.externalId,
              'eventFactor': t.eventFactor,
              'createdAt': t.createdAt.toIso8601String(),
              'updatedAt': t.updatedAt.toIso8601String(),
              'ticker': t.ticker,
              'assetClass': t.assetClass.label,
              'quantity': t.quantity,
              'unitPrice': t.unitPrice,
              'totalBrl': t.totalBrl,
              'feesBrl': t.feesBrl,
              'status': t.status,
              'notes': t.notes,
              'customProductId': t.customProductId,
              if (t.yieldCurve != null)
                'yieldCurve': {
                  'curveType': t.yieldCurve!.curveType.contractValue,
                  'rateValue': t.yieldCurve!.rateValue,
                },
            },
          )
          .toList(growable: false),
      'customProducts': snapshot.customProducts
          .map(
            (p) => {
              'id': p.id,
              'ownerId': p.ownerId,
              'code': p.code,
              'name': p.name,
              'category': p.category,
              'institution': p.institution,
              'taxRegime': p.taxRegime,
              'curveType': p.curveType.contractValue,
              'rateValue': p.rateValue,
              'notes': p.notes,
            },
          )
          .toList(growable: false),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  String _numPtBr(double value, {int decimals = 2}) =>
      value.toStringAsFixed(decimals).replaceAll('.', ',');

  String _esc(String value) {
    var cleaned = value.replaceAll('\r', ' ').replaceAll('\n', ' ');
    if (RegExp(r'^\s*[=+@-]').hasMatch(cleaned)) cleaned = "'$cleaned";
    if (cleaned.contains(';') || cleaned.contains('"')) {
      return '"${cleaned.replaceAll('"', '""')}"';
    }
    return cleaned;
  }
}
