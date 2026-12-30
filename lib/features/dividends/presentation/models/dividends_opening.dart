import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_leads.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_paths.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:flutter/foundation.dart' show VoidCallback;

import '../../domain/services/dividend_ledger_service.dart';

/// A frase que abre Proventos, no ano escolhido.
///
/// [complete] é falso enquanto os eventos carregam ou quando falharam. Aí a
/// variação some, como no número principal, e um ano sem renda fica sem frase:
/// ainda não dá para dizer que nada foi pago.
CntReadout incomeOpening(
  DividendLedgerReport? report, {
  required bool complete,
  CntVoiceCopy voice = const CntVoiceCopy(),
}) {
  if (report == null) return CntReadout.none;
  final summary = report.summary;
  final year = summary.referenceYear;
  final paid = summary.monthlyComparison
      .where((month) => month.currentYearBrl > 0)
      .length;
  if (paid == 0 && (!complete || report.partialBook)) return CntReadout.none;
  return incomeLead(
    year: year,
    monthsWithIncome: paid,
    months: year == report.asOf.year ? report.asOf.month : 12,
    // A frase compara com o ano anterior. A tela deixa escolher outro.
    changePct:
        complete &&
            summary.comparisonGap == null &&
            summary.compareYear == year - 1
        ? summary.yoyGrowthPct
        : null,
    voice: voice,
  );
}

/// Os caminhos de Proventos. [onClasses] mostra o bloco Proventos por classe.
List<CntPath> incomePaths(
  DividendLedgerReport? report, {
  required VoidCallback onClasses,
}) => report == null
    ? const []
    : [
        ?nextPaymentPath(DateTime.tryParse(report.nextPaymentDay ?? '')),
        ?topPayingClassPath([
          for (final share in report.summary.classShares.entries)
            (name: share.key.label, sharePct: share.percentage),
        ], onOpen: onClasses),
      ];

/// A frase que abre o Extrato. Os proventos são os recebidos, como no resumo: o
/// que falta receber entra só no total.
CntReadout statementOpening(StatementTotals totals, {required bool filtered}) {
  int count(TransactionType type) => totals.counts[type] ?? 0;
  return statementLead(
    total: totals.settled.length + totals.upcoming.length,
    purchases: count(TransactionType.compra),
    sales: count(TransactionType.venda),
    income: totals.payments,
    contributions: count(TransactionType.aporte),
    withdrawals: count(TransactionType.retirada),
    filtered: filtered,
  );
}
