import 'package:comprei_no_topo_app/core/utils/cnt_leads.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_tone.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_waterfall.dart';

import '../../domain/services/tax_guide.dart';
import '../../domain/services/tax_listed_funds.dart';
import 'tax_data.dart';

/// O caminho das vendas até a base de cálculo de uma modalidade, só com as
/// parcelas da API. Uma etapa que não fecha com o valor da API fica de fora.
/// Nulo quando não há conta a mostrar.
List<CntWaterfallStep>? taxWaterfall(TaxData balance) {
  double? read(String key) => (balance[key] as num?)?.toDouble();
  bool same(double a, double b) => (a - b).abs() < .005;
  final sales = read('sales'), result = read('result');
  if (sales == null || sales == 0 || result == null) return null;
  final cost = read('cost'), base = read('base');
  final fees = read('fees') ?? 0;
  final exempt = read('exempt') ?? 0, used = read('used') ?? 0;
  final opens = cost != null && same(sales - cost - fees, result);
  final closes = base != null && same(result - exempt - used, base);
  if (!opens && !closes) return null;
  return [
    if (opens) ...[
      CntWaterfallStep('Vendas', sales),
      CntWaterfallStep('Custo', -cost),
      if (fees != 0) CntWaterfallStep('Despesas', -fees),
      const CntWaterfallStep.total('Resultado'),
    ] else
      CntWaterfallStep('Resultado', result),
    if (closes) ...[
      if (exempt != 0) CntWaterfallStep('Ganho isento', -exempt),
      if (used != 0) CntWaterfallStep('Prejuízo usado', -used),
      const CntWaterfallStep.total('Base de cálculo'),
    ],
  ];
}

typedef TaxStatus = ({String label, CntTone tone});

const TaxStatus _due = (label: 'DARF a pagar', tone: CntTone.warning);
const TaxStatus _toCheck = (label: 'A conferir', tone: CntTone.warning);

/// Situação da guia do mês, lida do fechamento da API.
TaxStatus taxGuideStatus(TaxData? settlement) =>
    switch (taxGuideOf(settlement)) {
      TaxGuide.paid => (label: 'DARF pago', tone: CntTone.positive),
      TaxGuide.due => _due,
      TaxGuide.below => (label: 'Abaixo do mínimo', tone: CntTone.info),
      TaxGuide.none => (label: 'Sem DARF', tone: CntTone.neutral),
      TaxGuide.toCheck => _toCheck,
    };

/// Selo de um mês. Sem [assessment] só se sabe quantas vendas houve.
TaxStatus taxMonthStatus(TaxData period, TaxData? assessment) {
  final sales = period['sales'] as int;
  final guide = assessment == null
      ? null
      : taxGuideStatus(assessment['settlement'] as TaxData?);
  final due = (assessment?['settlement']?['principal'] as num? ?? 0) > 0;
  if (sales == 0 && !due) {
    return (label: 'Sem vendas', tone: CntTone.neutral);
  }
  if (guide == null) {
    return (
      label: sales == 1 ? '1 venda' : '$sales vendas',
      tone: CntTone.neutral,
    );
  }
  final exempt =
      (assessment!['balances'] as List? ?? const []).cast<TaxData>().any(
        (row) => (row['exempt'] as num? ?? 0) > 0,
      ) ||
      taxListedFundsOf(assessment).any((row) => (row.exempt ?? 0) > 0);
  if (exempt && !due && assessment['estimate'] == 0) {
    return (label: 'Isento', tone: CntTone.positive);
  }
  return guide;
}

/// A frase de abertura e os meses, de 1 a 12, com DARF a pagar.
typedef TaxOpening = ({CntReadout lead, List<int> dueMonths});

/// Conta os meses pelo selo que cada um mostra. Sem a apuração mensal, como com
/// os informes já conferidos, não há frase.
TaxOpening taxOpening(TaxData? report) {
  final assessment = report?['assessment'];
  final reconciled = (report?['sections'] as List? ?? const [])
      .cast<TaxData>()
      .any((section) => section['title'] == 'Pendências');
  final periods = (report?['calendar'] as List? ?? const []).cast<TaxData>();
  final months = assessment is TaxData
      ? (assessment['periods'] as List? ?? const []).cast<TaxData>()
      : const <TaxData>[];
  if (reconciled || periods.isEmpty || months.isEmpty) {
    return (lead: CntReadout.none, dueMonths: const []);
  }
  final due = <int>[];
  var toCheck = 0;
  for (final (i, period) in periods.indexed) {
    final status = taxMonthStatus(period, months.elementAtOrNull(i));
    if (status == _due) due.add(period['month'] as int);
    if (status == _toCheck) toCheck++;
  }
  return (
    lead: taxLead(
      year: report!['year'] as int,
      due: due.length,
      toCheck: toCheck,
    ),
    dueMonths: due,
  );
}
