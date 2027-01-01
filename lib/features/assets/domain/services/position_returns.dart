import 'package:comprei_no_topo_app/core/copy/return_reasons.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_high_water.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_return_charts.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/wealth_history.dart';

/// Os retornos mensais de uma posição, do relatório do servidor. Vazia quando
/// ele não acompanha o ativo. O mês em que o relatório para no meio é o em
/// andamento. O mês sem retorno confirmado usa o estimado pelo servidor, com o
/// motivo; sem os dois, fica sem dado, com o motivo da falta.
List<CntMonthReturn> positionMonths(ReturnReport? report, String ticker) {
  final key = ticker.trim().toUpperCase();
  final series = report?.instruments
      .where((series) => series.key?.trim().toUpperCase() == key)
      .firstOrNull;
  final estimates = {
    for (final summary
        in report?.instrumentReturns ?? const <InstrumentReturn>[])
      if (summary.key == key)
        for (final month in summary.estimatedMonths) month.month: month,
  };
  CntMonthReturn? read(String month, [ReturnPoint? point]) {
    final date = WealthHistory.closing(month, report!.through);
    if (date == null) return null;
    final confirmed = point?.returnPct;
    final estimate = confirmed == null ? estimates[month] : null;
    return CntMonthReturn(
      year: date.year,
      month: date.month,
      pct: confirmed ?? estimate?.returnPct,
      cdiPct: point?.input.cdiPct,
      open: date.day < DateTime(date.year, date.month + 1, 0).day,
      estimate: estimate == null
          ? null
          : returnReasonLabel(estimate.reason ?? ''),
      gap: switch (point?.gap) {
        final code? when confirmed == null && estimate == null =>
          returnReasonLabel(code),
        _ => null,
      },
    );
  }

  final points = {
    for (final point in series?.points ?? const <ReturnPoint>[])
      ?point.input.month: point,
  };
  return [
    for (final month in {...points.keys, ...estimates.keys})
      ?read(month, points[month]),
  ]..sort((a, b) => _order(a).compareTo(_order(b)));
}

int _order(CntMonthReturn month) => month.year * 12 + month.month;

/// Uma janela de meses fechados. [months] nulo é desde a primeira compra.
/// Percentuais nulos quando a janela não está completa, e [gap] diz por quê.
/// [estimated] conta os meses estimados que entram nela. [missing] é o mês sem
/// retorno mais recente dela, com o motivo quando o servidor o informa.
typedef PositionWindow = ({
  int? months,
  double? pct,
  double? cdiPct,
  double? ibovPct,
  int estimated,
  WindowGap? gap,
  ({DateTime month, String? reason})? missing,
});

/// Por que falta a janela. [months] são os que ainda precisam fechar.
typedef WindowGap = ({WindowGapKind kind, int months});

enum WindowGapKind {
  /// A história é curta.
  short,

  /// Há um mês sem retorno dentro da janela.
  hole,

  /// A primeira compra não está nos registros, ou é de antes do histórico.
  unknownStart,
}

/// Um, três, seis e doze meses até o último fechado, e desde [firstPurchase]. O
/// CDI e o Ibovespa usam os mesmos meses. [ibov] vai de "AAAA-MM" ao retorno.
List<PositionWindow> positionWindows(
  List<CntMonthReturn> months, {
  DateTime? firstPurchase,
  Map<String, double> ibov = const {},
}) {
  final closed = [
    for (final month in months)
      if (!month.open) month,
  ];
  if (closed.isEmpty) return const [];
  final byOrder = {for (final month in closed) _order(month): month};
  final last = _order(closed.last), first = _order(closed.first);

  PositionWindow window(int? count, int from) {
    PositionWindow empty(WindowGapKind kind, {int missing = 0, int? hole}) => (
      months: count,
      pct: null,
      cdiPct: null,
      ibovPct: null,
      estimated: 0,
      gap: (kind: kind, months: missing),
      missing: hole == null
          ? null
          : (
              month: DateTime((hole - 1) ~/ 12, (hole - 1) % 12 + 1),
              reason: byOrder[hole]?.gap,
            ),
    );
    if (from < first) {
      return count == null
          ? empty(WindowGapKind.unknownStart)
          : empty(WindowGapKind.short, missing: first - from);
    }
    if (from > last) return empty(WindowGapKind.short, missing: from - last);
    final span = [for (var at = from; at <= last; at++) byOrder[at]];
    final pct = compoundPct(span.map((m) => m?.pct));
    if (pct == null) {
      var at = last;
      while (byOrder[at]?.known ?? false) {
        at--;
      }
      return empty(WindowGapKind.hole, hole: at);
    }
    return (
      months: count,
      pct: pct,
      cdiPct: compoundPct(span.map((m) => m?.cdiPct)),
      ibovPct: compoundPct(
        span.map(
          (m) => ibov['${m!.year}-${m.month.toString().padLeft(2, '0')}'],
        ),
      ),
      estimated: estimatedCount(span),
      gap: null,
      missing: null,
    );
  }

  return [
    for (final count in const [1, 3, 6, 12]) window(count, last - count + 1),
    firstPurchase == null
        ? window(null, first - 1)
        : window(null, firstPurchase.year * 12 + firstPurchase.month),
  ];
}

/// O retorno acumulado contra o topo dele. Diferente do saldo, não sobe com
/// aporte nem cai com venda. Vale a sequência de meses fechados que chega até o
/// último, sem lacuna. [estimated] conta os meses estimados dela.
({CntHighWater? water, int months, int estimated}) returnHighWater(
  List<CntMonthReturn> months,
) {
  final run = <double>[];
  var estimated = 0;
  int? next;
  for (final month in months.reversed) {
    if (month.open) continue;
    if (!month.known || (next != null && _order(month) != next - 1)) break;
    run.add(month.pct!);
    if (month.estimated) estimated++;
    next = _order(month);
  }
  final index = [100.0];
  for (final pct in run.reversed) {
    index.add(index.last * (1 + pct / 100));
  }
  return (
    water: CntHighWater.of(index.length, (i) => index[i]),
    months: run.length,
    estimated: estimated,
  );
}

/// O indicador de risco do ativo. Nulo quando o relatório não o calcula.
RiskRow? positionRisk(RiskReport? report, String ticker) {
  final key = ticker.trim().toUpperCase();
  return report?.rows
      .where(
        (row) =>
            row.scope == 'instrument' && row.key?.trim().toUpperCase() == key,
      )
      .firstOrNull;
}
