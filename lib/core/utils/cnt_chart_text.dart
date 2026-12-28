import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';

const _months = {
  'jan': 'janeiro',
  'fev': 'fevereiro',
  'mar': 'março',
  'abr': 'abril',
  'mai': 'maio',
  'jun': 'junho',
  'jul': 'julho',
  'ago': 'agosto',
  'set': 'setembro',
  'out': 'outubro',
  'nov': 'novembro',
  'dez': 'dezembro',
};

final _monthYear = RegExp(r'^([a-zç]{3})/(?:\d{2})?(\d{2})$');
final _day = RegExp(r'^(\d{2}/\d{2})/(?:\d{2})?(\d{2})$');

/// Nomes curtos das datas do eixo, na ordem em que aparecem: "fev", "mai" e, só
/// quando o ano muda, "jan 26". Rótulo que não é data fica como está.
List<String> axisLabels(Iterable<String> labels) {
  String? year;
  return [
    for (final label in labels)
      if (_split(label) case (:final short, year: final current))
        () {
          final turned = year != null && year != current;
          year = current;
          return !turned
              ? short
              : short.contains('/')
              ? '$short/$current'
              : '$short $current';
        }()
      else
        label,
  ];
}

({String short, String year})? _split(String label) {
  final text = label.toLowerCase();
  if (_monthYear.firstMatch(text) case final match?) {
    if (_months.containsKey(match[1])) {
      return (short: match[1]!, year: match[2]!);
    }
  }
  final day = _day.firstMatch(text);
  return day == null ? null : (short: day[1]!, year: day[2]!);
}

/// "Ago/2022" lido como "agosto de 2022".
String spokenPeriod(String label) {
  final text = label.toLowerCase();
  final month = _months[text.split('/').first];
  if (month == null) return label;
  if (!text.contains('/')) return month;
  final year = text.split('/').last;
  return '$month de ${year.length == 2 ? '20$year' : year}';
}

/// Diferença entre dois valores da série, em valor e em porcento do primeiro.
/// Sem um dos dois, não há diferença.
({double amount, double? percent})? chartChange(double? from, double? to) {
  if (from == null || to == null) return null;
  final amount = to - from;
  return (
    amount: amount,
    percent: from == 0 ? null : amount / from.abs() * 100,
  );
}

/// O gráfico em uma frase, para o leitor de tela: "Evolução do patrimônio de
/// fevereiro de 2025 a dezembro de 2026. Começou em R$ 62 mil, terminou em
/// R$ 184 mil, com topo de R$ 189 mil em outubro de 2026."
String chartSummary({
  required String title,
  required List<String> labels,
  required double? Function(int index) value,
  required String Function(double value) format,

  /// Em barras não há começo nem fim: contam o maior e o último valor.
  bool bars = false,
  bool masked = false,

  /// Valor final das outras séries, na ordem do gráfico.
  List<(String, double?)> others = const [],
}) {
  if (labels.isEmpty) return '$title. Sem dados para este período.';
  final first = spokenPeriod(labels.first), last = spokenPeriod(labels.last);
  final range = labels.length == 1
      ? '$title em $first'
      : '$title de $first a $last';
  if (masked) return '$range. Valores ocultos.';
  final known = [
    for (var i = 0; i < labels.length; i++)
      if (value(i) case final v?) (at: i, value: v),
  ];
  if (known.isEmpty) return '$range. Sem dados para este período.';
  final top = known.reduce((a, b) => b.value > a.value ? b : a);
  String at(int i) => spokenPeriod(labels[i]);
  final story = switch (known) {
    [final only] =>
      labels.length == 1
          ? format(only.value)
          : '${format(only.value)} em ${at(only.at)}, o único período com dado',
    _ when bars =>
      'Maior valor em ${at(top.at)}, ${format(top.value)}. '
          'Em ${at(known.last.at)}, ${format(known.last.value)}',
    _ when known.every((p) => p.value == top.value) =>
      'Ficou em ${format(top.value)} em todo o período',
    _ when top.at == known.last.at =>
      'Começou em ${format(known.first.value)} e terminou em '
          '${format(top.value)}, o maior valor do período',
    _ when top.at == known.first.at =>
      'Começou em ${format(top.value)}, o maior valor do período, e terminou '
          'em ${format(known.last.value)}',
    _ =>
      'Começou em ${format(known.first.value)}, terminou em '
          '${format(known.last.value)}, com topo de ${format(top.value)} em '
          '${at(top.at)}',
  };
  final missing = labels.length - known.length;
  return [
    range,
    story,
    if (missing > 0 && known.length > 1)
      'Sem dado em ${CntFormat.plural(missing, 'período', 'períodos')}',
    for (final (name, end) in others.take(3))
      if (end != null) '$name: ${format(end)} no fim',
  ].map((part) => '$part.').join(' ');
}
