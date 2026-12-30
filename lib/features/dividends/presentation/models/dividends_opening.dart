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
  final ended = year != report.asOf.year;
  if (paid == 0 && (!complete || report.partialBook)) return CntReadout.none;
  return incomeLead(
    year: year,
    monthsWithIncome: paid,
    months: ended ? 12 : report.asOf.month,
    // A frase compara com o ano anterior. A tela deixa escolher outro.
    changePct:
        complete &&
            summary.comparisonGap == null &&
            summary.compareYear == year - 1
        ? summary.yoyGrowthPct
        : null,
    receivedBefore: report.ledger.any(
      (tx) => tx.type.isIncome && !StatementTotals.isForecast(tx, report.asOf),
    ),
    ended: ended,
    voice: voice,
  );
}

/// Os caminhos de Proventos. [onClasses] mostra o bloco Proventos por classe. A
/// data do próximo pagamento já está no indicador A receber.
List<CntPath> incomePaths(
  DividendLedgerReport? report, {
  required VoidCallback onClasses,
}) => report == null
    ? const []
    : [
        ?topPayingClassPath([
          for (final share in report.summary.classShares.entries)
            (name: share.key.label, sharePct: share.percentage),
        ], onOpen: onClasses),
      ];

/// A frase que abre o Extrato. Os proventos são os recebidos, como no resumo, e o
/// que falta receber vem à parte. Cada movimentação conta uma vez só: uma de renda
/// com tipo desconhecido chega como compra, e já está nos proventos.
CntReadout statementOpening(StatementTotals totals, {required bool filtered}) {
  int count(TransactionType type) => totals.settled
      .where((tx) => tx.type == type && tx.group != TransactionGroup.renda)
      .length;
  return statementLead(
    total: totals.settled.length + totals.upcoming.length,
    purchases: count(TransactionType.compra),
    sales: count(TransactionType.venda),
    income: totals.payments,
    contributions: count(TransactionType.aporte),
    withdrawals: count(TransactionType.retirada),
    upcoming: totals.forecasts,
    filtered: filtered,
  );
}
