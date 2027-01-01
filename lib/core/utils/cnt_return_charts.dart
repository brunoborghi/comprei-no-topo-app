import 'dart:math' as math;
import 'dart:ui';

import 'package:equatable/equatable.dart';

/// Contas dos gráficos de retorno, risco e contribuição. Tudo puro.

/// Retorno de um mês, em porcento. [open] é o mês em andamento: aparece no
/// desenho e não entra em total, frase nem distribuição.
final class CntMonthReturn extends Equatable {
  const CntMonthReturn({
    required this.year,
    required this.month,
    required this.pct,
    this.cdiPct,
    this.open = false,
    this.estimate,
    this.gap,
  });

  final int year;

  /// De 1 a 12.
  final int month;
  final double? pct, cdiPct;
  final bool open;

  /// Por que o retorno é estimado, para leitura. Nulo no confirmado.
  final String? estimate;
  bool get estimated => estimate != null;

  /// Por que falta o retorno, para leitura. Nulo quando o servidor não diz.
  final String? gap;

  int get _order => year * 12 + month;
  bool get known => pct?.isFinite ?? false;

  @override
  List<Object?> get props => [year, month, pct, cdiPct, open, estimate, gap];
}

/// Meses fechados e com retorno, do mais antigo ao mais novo.
List<CntMonthReturn> closedMonths(Iterable<CntMonthReturn> months) => [
  for (final m in months)
    if (m.known && !m.open) m,
]..sort((a, b) => a._order.compareTo(b._order));

/// Quantos meses fechados com retorno são estimados.
int estimatedCount(Iterable<CntMonthReturn?> months) =>
    months.where((m) => m != null && m.known && !m.open && m.estimated).length;

/// "Inclui 5 meses estimados". Nulo sem nenhum.
String? estimatedNote(int count) => count == 0
    ? null
    : 'Inclui $count ${count == 1 ? 'mês estimado' : 'meses estimados'}';

/// Retornos em sequência, em porcento. Nulo sem nenhum ou com um que falta.
double? compoundPct(Iterable<double?> returns) {
  var factor = 1.0, any = false;
  for (final value in returns) {
    if (value == null || !value.isFinite) return null;
    factor *= 1 + value / 100;
    any = true;
  }
  return any ? (factor - 1) * 100 : null;
}

/// Um ano da tabela. [months] vai de janeiro a dezembro.
typedef CntReturnYear = ({
  int year,
  List<CntMonthReturn?> months,
  double? pct,
  double? cdiPct,
});

/// Os anos, do mais recente ao mais antigo. O total compõe os meses fechados. Um
/// mês sem dado entre dois com dado deixa o ano sem total: compor por cima do
/// buraco daria outro número. O CDI compõe os mesmos meses.
List<CntReturnYear> returnYears(Iterable<CntMonthReturn> months) {
  final sorted = months.toList()..sort((a, b) => a._order.compareTo(b._order));
  final known = sorted.where((m) => m.known);
  if (known.isEmpty) return const [];
  final closed = closedMonths(sorted);
  final byOrder = {for (final m in sorted) m._order: m};
  return [
    for (var year = known.last.year; year >= known.first.year; year--)
      () {
        final row = [for (var m = 1; m <= 12; m++) byOrder[year * 12 + m]];
        // Do primeiro ao último mês fechado da história, dentro deste ano.
        final span = [
          if (closed.isNotEmpty)
            for (var m = 1; m <= 12; m++)
              if (year * 12 + m >= closed.first._order &&
                  year * 12 + m <= closed.last._order)
                row[m - 1],
        ];
        return (
          year: year,
          months: row,
          pct: compoundPct(span.map((m) => m?.pct)),
          cdiPct: compoundPct(span.map((m) => m?.cdiPct)),
        );
      }(),
  ];
}

/// Uma faixa do histograma: de [from] a [to], em porcento, e os meses dela.
typedef CntReturnBin = ({double from, double to, List<CntMonthReturn> months});

/// Nove faixas iguais, com a do meio centrada no zero. A largura é o maior mês
/// em módulo dividido por 4,5, para cima em passos de meio ponto.
List<CntReturnBin> returnBins(List<CntMonthReturn> months) {
  const count = 9, middle = count ~/ 2;
  final reach = months.fold(0.0, (top, m) => math.max(top, m.pct!.abs()));
  // A folga evita que 4,5 / 4,5 vire 1,0000001 e suba um passo.
  final width = math.max(.5, (reach / 4.5 / .5 - 1e-9).ceil() * .5);
  final bins = [for (var i = 0; i < count; i++) <CntMonthReturn>[]];
  for (final m in months) {
    // Simétrico: o limite entre duas faixas fica com a mais distante do zero.
    final steps = (m.pct!.abs() / width + .5 + 1e-9).floor();
    bins[middle + math.min(steps, middle) * m.pct!.sign.toInt()].add(m);
  }
  return [
    for (final (i, bin) in bins.indexed)
      (
        from: (i - middle - .5) * width,
        to: (i - middle + .5) * width,
        months: bin,
      ),
  ];
}

/// Valor em [part] (0 a 1) da lista, com interpolação entre vizinhos.
double quantile(List<double> values, double part) {
  final sorted = [...values]..sort();
  final at = part * (sorted.length - 1);
  final low = at.floor(), high = at.ceil();
  return sorted[low] + (sorted[high] - sorted[low]) * (at - low);
}

/// Uma linha de contribuição. [share] é a parte, em porcento, e [members] diz
/// quantas linhas ela soma.
typedef CntContributionRow = ({
  String label,
  double value,
  double? share,
  int members,
});

/// Do maior ganho à maior perda, em até [limit] linhas. As menores, em módulo,
/// somam em "Outros", no fim: uma perda grande não some no meio delas.
///
/// Com ganhos e perdas juntos, a parte é sobre a soma dos ganhos.
List<CntContributionRow> contributionRows(
  Iterable<({String label, double value})> parts, {
  int limit = 8,
}) {
  final known = [
    for (final p in parts)
      if (p.value.isFinite && p.value != 0) p,
  ];
  if (known.isEmpty) return const [];
  final gains = known.fold(0.0, (sum, p) => sum + math.max(0, p.value));
  final base = gains > 0
      ? gains
      : known.fold(0.0, (sum, p) => sum + p.value.abs());
  final small = <({String label, double value})>{};
  if (known.length > limit) {
    final bySize = [...known]
      ..sort((a, b) => b.value.abs().compareTo(a.value.abs()));
    small.addAll(bySize.skip(limit - 1));
  }
  CntContributionRow row(String label, double value, int members) => (
    label: label,
    value: value,
    // Só perdas: a parte é da perda, sem sinal.
    share: gains > 0 ? value / base * 100 : value.abs() / base * 100,
    members: members,
  );
  final shown = known.where((p) => !small.contains(p)).toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return [
    for (final p in shown) row(p.label, p.value, 1),
    if (small.isNotEmpty)
      row('Outros', small.fold(0, (sum, p) => sum + p.value), small.length),
  ];
}

/// Há ganhos e perdas entre os valores.
bool mixedSigns(Iterable<double> values) =>
    values.any((v) => v > 0) && values.any((v) => v < 0);

/// Marcas redondas de [min] a [max], que se alargam até a marca seguinte. O zero
/// está sempre entre elas.
List<double> roundTicks(double min, double max, {int count = 5}) {
  final low = math.min(0.0, min), high = math.max(0.0, max);
  final span = high - low;
  if (!span.isFinite || span <= 0) return const [0, 1];
  final raw = span / math.max(1, count - 1);
  final power = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
  final step = const [
    1.0,
    2.0,
    5.0,
    10.0,
  ].map((n) => n * power).firstWhere((step) => step >= raw - 1e-9);
  final from = (low / step + 1e-9).floor(), to = (high / step - 1e-9).ceil();
  return [for (var i = from; i <= to; i++) i * step];
}

/// Raio de uma bolha cuja área cresce com [weight], de [min] a [max].
double bubbleRadius(
  double weight,
  double top, {
  double min = 5,
  double max = 16,
}) => top <= 0 || !weight.isFinite || weight <= 0
    ? min
    : min + (max - min) * math.sqrt(math.min(1, weight / top));

/// Lugar do nome de cada marca, na ordem de prioridade: à direita, à esquerda,
/// acima ou abaixo dela. Nulo quando cobriria outro nome, outra marca ou sairia
/// de [bounds].
List<Rect?> placeLabels(
  List<({Offset at, double radius, Size size})> marks,
  Rect bounds, {
  double gap = 4,
}) {
  final placed = <Rect>[];
  final circles = [
    for (final m in marks) Rect.fromCircle(center: m.at, radius: m.radius),
  ];
  return [
    for (final (i, m) in marks.indexed)
      () {
        final Size(:width, :height) = m.size;
        final reach = m.radius + gap;
        final spots = [
          m.at.translate(reach, -height / 2),
          m.at.translate(-reach - width, -height / 2),
          m.at.translate(-width / 2, -reach - height),
          m.at.translate(-width / 2, reach),
        ];
        for (final spot in spots) {
          final box = spot & m.size;
          if (box.left < bounds.left ||
              box.right > bounds.right ||
              box.top < bounds.top ||
              box.bottom > bounds.bottom ||
              placed.any(box.overlaps)) {
            continue;
          }
          if (circles.indexed.any((c) => c.$1 != i && box.overlaps(c.$2))) {
            continue;
          }
          placed.add(box);
          return box;
        }
        return null;
      }(),
  ];
}
