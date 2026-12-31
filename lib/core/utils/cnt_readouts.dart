import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/utils/cnt_chart_cells.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_text.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_return_charts.dart';
import 'package:equatable/equatable.dart';

/// A resposta de um gráfico em uma frase, tirada dos mesmos dados do desenho
/// (`lentes.md` 6 da mudança `ds-cume`). Descreve e nunca aconselha.
///
/// Com valores ocultos, só dinheiro e quantidade saem da frase. Percentual não é
/// dado sensível: a função sem `masked` não tem nada a esconder.
final class CntReadout extends Equatable {
  const CntReadout(this.text, {this.strong}) : notice = false;

  /// Não há o que dizer: nem leitura nem espaço para ela.
  static const none = CntReadout('');

  /// O que falta para haver resposta. Não é leitura: aparece sempre.
  const CntReadout.notice(this.text) : strong = null, notice = true;

  final String text;
  final bool notice;

  /// O dado principal, um trecho de [text].
  final String? strong;

  bool get isEmpty => text.isEmpty;

  /// Para o leitor de tela, sem abreviação nem sinal que ele não diga.
  String get spoken => text
      .replaceAll('p.p.', 'pontos percentuais')
      .replaceAll(CntFormat.minus, 'menos ');

  @override
  List<Object?> get props => [text, strong, notice];
}

/// "2,7% abaixo do topo de R$ 189,4 mil, há 61 dias."
///
/// [peak] é o maior valor até [asOf], no dia [peakDate].
CntReadout summitReadout({
  required double? current,
  required double? peak,
  required DateTime asOf,
  DateTime? peakDate,
  bool masked = false,
}) {
  if (!_known(current) || !_known(peak) || peak! <= 0) {
    return const CntReadout.notice('Ainda sem histórico para medir o topo.');
  }
  if (current! >= peak) {
    return CntReadout(
      peakDate == null
          ? 'No topo.'
          : 'No topo desde ${_day(peakDate, asOf.year)}.',
      strong: 'No topo',
    );
  }
  final gap = (1 - current / peak) * 100;
  final shown = gap < .05
      ? 'Menos de 0,1%'
      : CntFormat.percent(gap, decimals: 1);
  final days = peakDate == null ? 0 : _daysBetween(peakDate, asOf);
  return CntReadout(
    [
      '$shown abaixo do topo',
      if (!masked) ' de ${CntFormat.brlWords(peak)}',
      if (days > 0) ', há ${CntFormat.plural(days, 'dia', 'dias')}',
      '.',
    ].join(),
    strong: shown,
  );
}

/// "24,1% em 16 meses, 5,8 p.p. acima do CDI." [than] traz a preposição.
CntReadout returnReadout({
  required double? pct,
  required int months,
  double? benchmarkPct,
  String than = 'do CDI',
}) {
  if (!_known(pct) || months < 1) {
    return const CntReadout.notice(
      'A comparação começa com o primeiro mês fechado.',
    );
  }
  final shown = CntFormat.percent(pct!, decimals: 1);
  final apart = _known(benchmarkPct)
      ? pointsApart(pct, benchmarkPct, than, decimals: 1)
      : null;
  return CntReadout(
    [
      '$shown em ${_months(months)}',
      if (apart != null) ', ${apart.replaceFirst('Igual', 'igual')}',
      '.',
    ].join(),
    strong: shown,
  );
}

/// Quantos meses fecharam positivos e qual foi o pior, com o retorno já escrito
/// como aparece na tela. Nulo sem mês com retorno.
typedef MonthlyResults = ({
  int gains,
  int total,
  String worst,
  int worstYear,
  int worstMonth,
});

/// Só meses fechados. O que não tem retorno não conta. Alimenta a frase de
/// [returnsTableReadout] e os indicadores da tela.
MonthlyResults? monthlyResults(
  Iterable<({int year, int month, double? pct})> months,
) {
  final known = [
    for (final m in months)
      if (_known(m.pct)) m,
  ];
  if (known.isEmpty) return null;
  final worst = known.reduce((a, b) => b.pct! < a.pct! ? b : a);
  return (
    gains: known.where((m) => m.pct! > 0).length,
    total: known.length,
    worst: CntFormat.percent(worst.pct!, decimals: 1),
    worstYear: worst.year,
    worstMonth: worst.month,
  );
}

/// "19 de 24 meses positivos. Pior mês: −3,1%, em março de 2026."
/// [note] é a ressalva da conta, como "Inclui 5 meses estimados".
CntReadout returnsTableReadout(
  Iterable<({int year, int month, double? pct})> months, {
  String? note,
}) {
  final results = monthlyResults(months);
  if (results == null) return const CntReadout.notice('Ainda sem mês fechado.');
  final gains = results.gains;
  final lead =
      '${gains == 0 ? 'Nenhum' : gains} de ${_months(results.total)} '
      '${gains > 1 ? 'positivos' : 'positivo'}';
  return CntReadout(
    '$lead. Pior mês: ${results.worst}, em '
    '${_monthName(results.worstMonth)} de ${results.worstYear}.'
    '${note == null ? '' : ' $note.'}',
    strong: lead,
  );
}

/// "Ações BR renderam mais que a carteira com volatilidade maior."
///
/// [plural] é o número do nome. Sem ele, vale o da primeira palavra: "Ações BR"
/// é plural, "Cripto" e um código não.
CntReadout riskReturnReadout({
  required String name,
  required double? returnPct,
  required double? volatilityPct,
  required double? portfolioReturnPct,
  required double? portfolioVolatilityPct,
  required int months,
  int monthsNeeded = 12,
  bool? plural,
}) {
  if (months < monthsNeeded) {
    return CntReadout.notice(
      '${_missingMonths(monthsNeeded - months)} para medir a volatilidade.',
    );
  }
  if (![
    returnPct,
    volatilityPct,
    portfolioReturnPct,
    portfolioVolatilityPct,
  ].every(_known)) {
    return const CntReadout.notice('Sem dados para comparar com a carteira.');
  }
  final verb = plural ?? isPluralName(name) ? 'renderam' : 'rendeu';
  // A comparação vale para o número mostrado, com uma casa.
  final gain = switch (_compare(returnPct!, portfolioReturnPct!)) {
    > 0 => 'mais que',
    < 0 => 'menos que',
    _ => 'o mesmo que',
  };
  final swing = switch (_compare(volatilityPct!, portfolioVolatilityPct!)) {
    > 0 => 'maior',
    < 0 => 'menor',
    _ => 'igual',
  };
  return CntReadout(
    '$name $verb $gain a carteira com volatilidade $swing.',
    strong: name,
  );
}

/// "Ações BR responderam por 46% do resultado."
///
/// [parts] são os resultados em reais, positivos ou negativos.
CntReadout contributionReadout(
  Iterable<({String name, double value})> parts, {
  bool? plural,
}) {
  final known = [
    for (final p in parts)
      if (p.value.isFinite && p.value != 0) p,
  ];
  if (known.isEmpty) {
    return const CntReadout.notice('Sem resultado no período.');
  }
  final total = known.fold<double>(0, (sum, p) => sum + p.value);
  final loss = total < 0;
  final lead = known.reduce(
    (a, b) => (loss ? b.value < a.value : b.value > a.value) ? b : a,
  );
  final many = plural ?? isPluralName(lead.name);
  // Com ganhos e perdas juntos, a parte é sobre a soma dos ganhos, como na linha
  // do gráfico. Sobre o saldo dos dois, passaria do todo.
  final mixed = mixedSigns(known.map((p) => p.value));
  final share = mixed
      ? lead.value /
            known.fold(0.0, (sum, p) => sum + math.max(0, p.value)) *
            100
      : lead.value / total * 100;
  // Um só ganho, ou a carteira no prejuízo com algum ganho: a parte não diz nada.
  if (mixed && (loss || share >= 100)) {
    return CntReadout(
      '${lead.name} ${many ? 'tiveram' : 'teve'} '
      '${loss ? 'a maior perda' : 'o maior ganho'} do período.',
      strong: lead.name,
    );
  }
  final shown = CntFormat.percent(share, decimals: 0);
  return CntReadout(
    '${lead.name} ${many ? 'responderam' : 'respondeu'} por $shown '
    '${mixed
        ? 'dos ganhos'
        : loss
        ? 'da perda'
        : 'do resultado'}.',
    strong: shown,
  );
}

/// "Em 12 meses, 5,8 p.p. acima do CDI."
///
/// [windows] são as janelas com o número de meses, nulo em "Desde a primeira
/// compra". Vale a mais longa com dado, até 12 meses.
CntReadout periodReturnsReadout(
  Iterable<({int? months, double? pct, double? cdiPct})> windows,
) {
  final known = [
    for (final w in windows)
      if (_known(w.pct) && (w.months ?? 13) <= 12) w,
  ];
  if (known.isEmpty) {
    return const CntReadout.notice(
      'A comparação começa com o primeiro mês fechado.',
    );
  }
  final best = known.reduce((a, b) => b.months! > a.months! ? b : a);
  final lead = 'Em ${_months(best.months!)}';
  final apart = pointsApart(best.pct, best.cdiPct, 'do CDI', decimals: 1);
  if (apart == null) {
    final shown = CntFormat.percent(best.pct!, decimals: 1);
    return CntReadout('$lead, rentabilidade de $shown.', strong: shown);
  }
  final shown = apart.replaceFirst('Igual', 'igual');
  return CntReadout('$lead, $shown.', strong: shown);
}

/// A faixa em que caiu a metade central dos meses, do primeiro ao terceiro
/// quartil, já escrita como aparece na tela. Nula com menos de [monthsNeeded].
/// Alimenta a frase de [distributionReadout] e o indicador da tela.
({String low, String high})? middleHalf(
  List<double> months, {
  int monthsNeeded = 12,
}) {
  if (months.length < monthsNeeded) return null;
  String shown(double part) => CntFormat.percent(
    quantile(months, part),
    decimals: 1,
    showPlusSign: true,
  );
  return (low: shown(.25), high: shown(.75));
}

/// "Metade dos meses ficou entre −0,8% e +1,9%."
///
/// [months] são os retornos dos meses fechados.
CntReadout distributionReadout(List<double> months, {int monthsNeeded = 12}) {
  final half = middleHalf(months, monthsNeeded: monthsNeeded);
  if (half == null) {
    return CntReadout.notice(
      '${_missingMonths(monthsNeeded - months.length)} para mostrar a '
      'distribuição.',
    );
  }
  final (:low, :high) = half;
  if (low == high) {
    return CntReadout('Metade dos meses ficou em $low.', strong: low);
  }
  return CntReadout(
    'Metade dos meses ficou entre $low e $high.',
    strong: '$low e $high',
  );
}

/// "Proventos por ação cresceram 8% ao ano em 5 anos."
///
/// Um valor por ano fechado, do mais antigo ao mais novo. Conta a partir do
/// primeiro ano com provento. [unit] troca "ação" por "cota".
CntReadout dividendLadderReadout(
  List<double?> perShareByYear, {
  String unit = 'ação',
}) {
  final years = perShareByYear
      .skipWhile((v) => !_known(v) || v! <= 0)
      .toList(growable: false);
  if (years.length < 2) {
    return const CntReadout.notice('Menos de dois anos de proventos.');
  }
  if ((years.last ?? 0) <= 0) {
    return const CntReadout.notice('Sem proventos no último ano.');
  }
  final span = years.length - 1;
  final growth = annualGrowth(years.first, years.last, span);
  if (growth == null) {
    return const CntReadout.notice('Menos de dois anos de proventos.');
  }
  final rate = _rate(growth, 'cresceram', 'caíram', 'ficaram estáveis');
  return CntReadout(
    'Proventos por $unit ${rate.text} em ${_years(span)}.',
    strong: rate.strong,
  );
}

/// "Receita cresceu 9% ao ano e o lucro, 12%, em 5 anos."
///
/// Um valor por exercício, do mais antigo ao mais novo. A taxa não existe
/// quando o lucro começa ou termina em prejuízo: a frase diz isso.
CntReadout resultsReadout({
  required List<double?> revenue,
  required List<double?> profit,
}) {
  final span = revenue.length - 1;
  final growth = span < 1
      ? null
      : annualGrowth(revenue.first, revenue.last, span);
  if (growth == null) {
    return const CntReadout.notice(
      'Demonstrativos indisponíveis para este ativo.',
    );
  }
  final sales = _rate(growth, 'cresceu', 'caiu', 'ficou estável');
  final period = 'em ${_years(span)}';
  final from = profit.firstOrNull, to = profit.lastOrNull;
  final net = profit.length == revenue.length
      ? annualGrowth(from, to, span)
      : null;
  if (net == null) {
    final note = !_known(from) || !_known(to) || profit.length != revenue.length
        ? ''
        : from! <= 0 && to! <= 0
        ? ' Houve prejuízo no primeiro e no último ano.'
        : to! <= 0
        ? ' O lucro virou prejuízo.'
        : ' O prejuízo virou lucro.';
    return CntReadout(
      'Receita ${sales.text} $period.$note',
      strong: sales.strong,
    );
  }
  final gain = _rate(net, 'cresceu', 'caiu', 'ficou estável');
  if (gain.flat && sales.flat) {
    return CntReadout('Receita e lucro ficaram estáveis $period.');
  }
  // O verbo só se repete quando muda.
  final second = gain.verb == sales.verb
      ? 'o lucro, ${gain.strong}'
      : 'o lucro ${gain.text}';
  return CntReadout(
    'Receita ${sales.text} e $second, $period.',
    strong: sales.strong,
  );
}

/// "Faltam 38 cotas para o rendimento comprar uma cota por mês."
///
/// [one] e [many] trocam "cota" por "ação". Fora da carteira ([owned] falso), a
/// frase diz o total, que é público: "São necessárias 112 cotas…".
CntReadout magicNumberReadout({
  required double held,
  required int? needed,
  int monthsMissing = 0,
  bool masked = false,
  bool owned = true,
  String one = 'cota',
  String many = 'cotas',
}) {
  if (monthsMissing > 0) {
    return CntReadout.notice(
      '${_missingMonths(monthsMissing)} de proventos para calcular.',
    );
  }
  if (needed == null || needed <= 0 || !held.isFinite) {
    return const CntReadout.notice('Sem proventos para calcular.');
  }
  final goal = 'para o rendimento comprar uma $one por mês.';
  if (!owned) {
    final total = CntFormat.plural(needed, one, many);
    return CntReadout(
      '${needed == 1 ? 'É necessária' : 'São necessárias'} $total $goal',
      strong: total,
    );
  }
  final missing = (needed - held).ceil();
  if (missing <= 0) {
    return CntReadout(
      'O rendimento já compra uma $one por mês.',
      strong: 'já compra uma $one',
    );
  }
  if (masked) return CntReadout('Faltam $many $goal');
  final shown = CntFormat.plural(missing, one, many);
  return CntReadout(
    '${missing == 1 ? 'Falta' : 'Faltam'} $shown $goal',
    strong: shown,
  );
}

/// "FIIs e Ações BR andam juntos na maior parte do tempo (0,72)."
CntReadout correlationReadout(
  String a,
  String b,
  double? value, {
  int monthsMissing = 0,
}) => monthsMissing > 0
    ? CntReadout.notice('${_missingMonths(monthsMissing)} em comum.')
    : CntReadout(
        '${correlationSentence(a, b, value)}.',
        strong: _known(value) ? '$a e $b' : null,
      );

/// "Você chega lá em 2040, aos 51 anos."
///
/// [year] é o da chegada, nulo quando a meta fica depois de [lastYear]. O ano
/// revela o tamanho da carteira: com valores ocultos, sai da frase.
CntReadout projectionReadout({
  required int? year,
  required int lastYear,
  int? age,
  bool reached = false,
  bool hasContribution = true,
  bool masked = false,
}) {
  if (reached) return const CntReadout('Você já chegou lá.');
  if (!hasContribution && year == null) {
    return const CntReadout.notice('Informe o aporte mensal para projetar.');
  }
  if (year == null) {
    return CntReadout(
      masked
          ? 'A meta fica depois do período projetado.'
          : 'Você chega lá depois de $lastYear.',
    );
  }
  if (masked) return const CntReadout('Você chega lá.');
  return CntReadout(
    'Você chega lá em $year${age == null ? '' : ', aos $age anos'}.',
    strong: '$year',
  );
}

/// Taxa composta, em porcento ao ano, de [from] a [to]. Nula quando uma das
/// pontas falta ou não é positiva.
double? annualGrowth(double? from, double? to, int years) {
  if (!_known(from) || !_known(to) || from! <= 0 || to! <= 0 || years < 1) {
    return null;
  }
  return (math.pow(to / from, 1 / years) - 1) * 100;
}

bool _known(double? value) => value != null && value.isFinite;

int _compare(double a, double b) =>
    (a * 10).round().compareTo((b * 10).round());

/// O número do nome, pela primeira palavra: "Ações BR" é plural, "Cripto" e um
/// código não.
bool isPluralName(String name) => name.trim().split(' ').first.endsWith('s');

({String verb, String text, String strong, bool flat}) _rate(
  double pct,
  String up,
  String down,
  String flat,
) {
  if (pct.abs() < .5) {
    return (verb: flat, text: flat, strong: flat, flat: true);
  }
  final verb = pct > 0 ? up : down;
  final shown = CntFormat.percent(pct.abs(), decimals: 0);
  return (verb: verb, text: '$verb $shown ao ano', strong: shown, flat: false);
}

String _months(int count) => CntFormat.plural(count, 'mês', 'meses');

String _years(int count) => CntFormat.plural(count, 'ano', 'anos');

String _missingMonths(int count) =>
    '${count == 1 ? 'Falta' : 'Faltam'} ${_months(count)}';

String _day(DateTime date, int currentYear) =>
    '${date.day} de ${_monthName(date.month)}'
    '${date.year == currentYear ? '' : ' de ${date.year}'}';

String _monthName(int month) => monthNames[month - 1];

int _daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
