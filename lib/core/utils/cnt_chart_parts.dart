import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';

/// Contas de desenho dos gráficos de parte, desvio, faixa e meses. Tudo puro.

/// Parte de cada valor no total, de 0 a 1. Negativo e não finito contam zero.
List<double> sharesOf(Iterable<double> values) {
  final clean = [for (final v in values) v.isFinite ? math.max(0.0, v) : 0.0];
  final total = clean.fold(0.0, (sum, v) => sum + v);
  return [for (final v in clean) total > 0 ? v / total : 0];
}

/// Início e fim de cada parte numa barra de [width], com [gap] entre as que
/// aparecem. A parte menor que [min] é desenhada com [min], tirado das outras.
/// Parte zero não aparece. Soma abaixo de 1 deixa o fim da barra vazio, e soma
/// acima de 1 é reduzida para caber.
List<(double, double)?> partSpans(
  List<double> shares, {
  required double width,
  double gap = 0,
  double min = 0,
}) {
  final shown = [
    for (final (i, share) in shares.indexed)
      if (share.isFinite && share > 0) i,
  ];
  final spans = List<(double, double)?>.filled(shares.length, null);
  if (shown.isEmpty) return spans;
  final total = shown.fold(0.0, (sum, i) => sum + shares[i]);
  final room = math.max(0.0, width - gap * (shown.length - 1));
  final filled = room * math.min(1, total);
  final floor = math.min(min, filled / shown.length);
  // Quem sobe para o mínimo tira espaço das outras, e isso pode levar mais uma
  // para baixo dele.
  final small = <int>{};
  double unit() {
    final left = shown.where((i) => !small.contains(i));
    final weight = left.fold(0.0, (sum, i) => sum + shares[i]);
    return weight > 0 ? (filled - floor * small.length) / weight : 0;
  }

  while (true) {
    final per = unit();
    final more = shown
        .where((i) => !small.contains(i) && shares[i] * per < floor)
        .toList();
    if (more.isEmpty) break;
    small.addAll(more);
  }
  final per = unit();
  var x = 0.0;
  for (final i in shown) {
    final size = small.contains(i) ? floor : shares[i] * per;
    spans[i] = (x, x + size);
    x += size + gap;
  }
  return spans;
}

/// Os itens na ordem de [keys]. O que não está nela vem depois, na ordem em que
/// chegou.
List<T> inKeyOrder<T>(
  Iterable<T> items,
  String Function(T item) key,
  Iterable<String> keys,
) {
  final rank = {for (final (i, name) in keys.indexed) name: i};
  final indexed = items.indexed.toList()
    ..sort((a, b) {
      final x = rank[key(a.$2)] ?? rank.length;
      final y = rank[key(b.$2)] ?? rank.length;
      return x != y ? x.compareTo(y) : a.$1.compareTo(b.$1);
    });
  return [for (final (_, item) in indexed) item];
}

/// Percentual com uma casa só quando ela diz algo: "18%" e "18,4%".
String shortPercent(double value) =>
    CntFormat.percent(value, decimals: (value * 10).round() % 10 == 0 ? 0 : 1);

/// "+5,8 p.p." e "−7,0 p.p.".
String signedPoints(double value) =>
    '${(value * 10).round() > 0 ? '+' : ''}'
    '${CntFormat.decimal(value, decimals: 1)} p.p.';

/// Dentro da margem, já com o arredondamento que a tela mostra: um desvio
/// escrito "2,0 p.p." está na margem de 2.
bool withinTolerance(double drift, double tolerance) =>
    (drift.abs() * 10).round() <= (tolerance * 10).round();

/// Desvio que chega à ponta do gráfico. A faixa de tolerância nunca passa da
/// metade dele, para continuar sendo uma faixa.
double driftReach(Iterable<double> drifts, double tolerance) => drifts.fold(
  math.max(tolerance * 2, .1),
  (reach, drift) => math.max(reach, drift.abs()),
);

/// Lugar de [value] entre [min] e [max], de 0 a 1. Fora da faixa, fica na ponta.
double scalePosition(double value, double min, double max) =>
    max > min ? ((value - min) / (max - min)).clamp(0.0, 1.0) : .5;

/// Faixa em que [value] está. [ends] são os fins, em ordem. O fim de uma faixa
/// já é o começo da seguinte, menos na última.
int bandAt(double value, List<double> ends) {
  final at = ends.indexWhere((end) => value < end);
  return at < 0 ? ends.length - 1 : at;
}

/// "a 12% do máximo de 52 semanas", "no máximo…" ou "5% acima do máximo…".
/// Medido sobre [max]. Sem um máximo positivo não há percentual.
String? distanceToMax(double value, double max, String name) {
  if (!value.isFinite || !max.isFinite || max <= 0) return null;
  final gap = (value - max) / max * 100;
  if ((gap * 10).round() == 0) return 'no $name';
  final text = shortPercent(gap.abs());
  return gap < 0 ? 'a $text do $name' : '$text acima do $name';
}

const monthNames = [
  'janeiro',
  'fevereiro',
  'março',
  'abril',
  'maio',
  'junho',
  'julho',
  'agosto',
  'setembro',
  'outubro',
  'novembro',
  'dezembro',
];

/// "março, junho e dezembro".
String joinNames(List<String> names) => names.length < 2
    ? names.join()
    : '${names.take(names.length - 1).join(', ')} e ${names.last}';

/// "Paga em março e junho. A receber em setembro." Mês fora de 1 a 12 não
/// conta, e o que já foi pago deixa de estar a receber.
String monthsSentence(Set<int> paid, Set<int> expected) {
  String list(bool Function(int month) test) => joinNames([
    for (var m = 1; m <= 12; m++)
      if (test(m)) monthNames[m - 1],
  ]);
  final done = list(paid.contains);
  final next = list((m) => expected.contains(m) && !paid.contains(m));
  return done.isEmpty && next.isEmpty
      ? 'Sem pagamento no ano'
      : [
          if (done.isNotEmpty) 'Paga em $done',
          if (next.isNotEmpty) 'A receber em $next',
        ].join('. ');
}

/// De quantos em quantos meses o rótulo cabe, em divisores de 12.
int monthStep(double cell, double label) => const [
  1,
  2,
  3,
  4,
  6,
].firstWhere((step) => cell * step >= label, orElse: () => 12);
