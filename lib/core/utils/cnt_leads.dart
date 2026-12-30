import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_text.dart'
    show monthNames;
import 'package:comprei_no_topo_app/core/utils/cnt_crossing_span.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_high_water.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_summit_text.dart';

// A frase que abre cada tela (`design.md` 3 da mudança `telas-que-conversam`).
// Descreve e nunca aconselha. Sem dado, devolve `CntReadout.none`, e a tela fica
// sem frase. Só a da Visão geral cita dinheiro e só a da Independência cita um
// ano que revela o tamanho da carteira: as outras não têm o que esconder.
// Chame de um seletor ou de um modelo de apresentação, com a leitura pronta.

/// Visão geral: "2,7% abaixo do topo de R$ 440,6 mil, há 61 dias."
CntReadout overviewLead(
  CntHighWater? high, {
  bool masked = false,
  DateTime? now,
}) => high == null
    ? CntReadout.none
    : highWaterReadout(high, masked: masked, now: now);

/// Pendências: "2 itens a conferir e 1 em atualização automática."
CntReadout issuesLead({required int toCheck, required int automatic}) {
  if (toCheck <= 0) return const CntReadout('Nada a conferir.');
  final lead = CntFormat.plural(toCheck, 'item', 'itens');
  return CntReadout(
    '$lead a conferir'
    '${automatic > 0 ? ' e $automatic em atualização automática' : ''}.',
    strong: lead,
  );
}

/// Meus ativos: "Ações BR é a maior classe, com 43,5% da carteira."
///
/// [classes] traz o peso de cada classe na carteira inteira, sem filtro.
CntReadout positionsLead(Iterable<({String name, double weightPct})> classes) {
  final held = [
    for (final item in classes)
      if (item.weightPct.isFinite && item.weightPct > 0) item,
  ];
  if (held.isEmpty) return CntReadout.none;
  if (held.length == 1) {
    final name = held.single.name;
    return CntReadout('Toda a carteira está em $name.', strong: name);
  }
  final top = held.reduce((a, b) => b.weightPct > a.weightPct ? b : a);
  return CntReadout(
    '${top.name} é a maior classe, com ${_share(top.weightPct)} da carteira.',
    strong: top.name,
  );
}

/// Raio-X de um ativo da carteira: "7,9% abaixo do topo, há 91 dias. Em
/// travessia há 3 meses."
///
/// [high] é o topo da posição. [crossingDays] é a duração da compra em travessia
/// mais antiga, nula quando não há. O valor do topo não entra na frase. Fora da
/// carteira, não chame.
CntReadout assetLead(
  CntHighWater? high, {
  int? crossingDays,
  CntVoiceCopy voice = const CntVoiceCopy(),
  DateTime? now,
}) {
  if (high == null) return CntReadout.none;
  final summit = highWaterReadout(high, masked: true, now: now);
  if (crossingDays == null) return summit;
  return CntReadout(
    '${summit.text} ${voice.crossingFor(crossingSpan(crossingDays))}.',
    strong: summit.strong,
  );
}

/// Proventos: "Renda em todos os meses de 2026, 23,5% acima de 2025."
///
/// [months] são os meses do ano que já contam: 12 em ano fechado. [changePct] é
/// a variação contra o mesmo período do ano anterior, nula quando a tela não a
/// mostra.
CntReadout incomeLead({
  required int year,
  required int monthsWithIncome,
  required int months,
  double? changePct,
  CntVoiceCopy voice = const CntVoiceCopy(),
}) {
  if (monthsWithIncome <= 0) return CntReadout('${voice.noIncomeYet}.');
  final span = monthsWithIncome >= months
      ? 'todos os meses'
      : '$monthsWithIncome de ${CntFormat.plural(months, 'mês', 'meses')}';
  final change = changePct == null || !changePct.isFinite
      ? ''
      : switch (CntFormat.percent(changePct.abs(), decimals: 1)) {
          '0,0%' => ', igual a ${year - 1}',
          final shown =>
            ', $shown ${changePct > 0 ? 'acima' : 'abaixo'} de ${year - 1}',
        };
  return CntReadout('Renda em $span de $year$change.', strong: span);
}

/// Extrato: "102 movimentações: 8 compras, 91 proventos e 1 aporte."
///
/// O que é zero não aparece. [total] pode passar da soma: há movimentações de
/// outros tipos. Com filtro: "12 movimentações neste filtro."
CntReadout statementLead({
  required int total,
  int purchases = 0,
  int sales = 0,
  int income = 0,
  int contributions = 0,
  int withdrawals = 0,
  bool filtered = false,
}) {
  if (total <= 0) return CntReadout.none;
  final lead = _count(total, 'movimentação', 'movimentações');
  if (filtered) return CntReadout('$lead neste filtro.', strong: lead);
  final parts = [
    if (purchases > 0) _count(purchases, 'compra', 'compras'),
    if (sales > 0) _count(sales, 'venda', 'vendas'),
    if (income > 0) _count(income, 'provento', 'proventos'),
    if (contributions > 0) _count(contributions, 'aporte', 'aportes'),
    if (withdrawals > 0) _count(withdrawals, 'retirada', 'retiradas'),
  ];
  return CntReadout(
    parts.isEmpty ? '$lead.' : '$lead: ${_list(parts)}.',
    strong: lead,
  );
}

/// Risco e metas: "Concentração moderada: três posições somam 67% da carteira."
///
/// [diversification] é a leitura em palavras de `CntTerm.diversificacao`, como
/// `PortfolioRiskMetrics.diversification` a escreve. [positions] conta só as que
/// têm saldo.
CntReadout riskLead({
  required String diversification,
  required int positions,
  required double topThreePct,
}) {
  if (positions <= 0) return CntReadout.none;
  if (positions < 3) {
    final lead = CntFormat.plural(positions, 'posição', 'posições');
    return CntReadout('Toda a carteira está em $lead.', strong: lead);
  }
  final level = switch (diversification) {
    'Diversificada' => 'baixa',
    'Moderada' => 'moderada',
    'Concentrada' => 'alta',
    _ => null,
  };
  if (level == null || !topThreePct.isFinite) return CntReadout.none;
  final lead = 'Concentração $level';
  return CntReadout(
    '$lead: três posições somam '
    '${CntFormat.percent(topThreePct, decimals: 0)} da carteira.',
    strong: lead,
  );
}

/// O cartão da maior queda, em Risco e metas: "A maior queda foi de 9,1%, de
/// fevereiro a abril de 2026."
///
/// [pct] é o tamanho da queda, com ou sem sinal.
CntReadout drawdownReadout({
  required double pct,
  required DateTime from,
  required DateTime to,
}) {
  if (!pct.isFinite) return CntReadout.none;
  if (pct == 0) return const CntReadout('Nenhuma queda no período analisado.');
  final start = monthNames[from.month - 1];
  final end = '${monthNames[to.month - 1]} de ${to.year}';
  final period = from.year != to.year
      ? 'de $start de ${from.year} a $end'
      : from.month != to.month
      ? 'de $start a $end'
      : 'em $end';
  final shown = _share(pct.abs());
  return CntReadout('A maior queda foi de $shown, $period.', strong: shown);
}

/// Mercado: "VALE3 está 4,2% abaixo da máxima de 52 semanas, e é 12,8% da sua
/// carteira."
///
/// [high52w] é a máxima da cotação e [weightPct], o peso na carteira. Sem um, a
/// frase traz só o outro.
CntReadout marketLead({
  required String ticker,
  double? price,
  double? high52w,
  double? weightPct,
}) {
  final weight = weightPct != null && weightPct.isFinite && weightPct > 0
      ? 'é ${_share(weightPct)} da sua carteira'
      : null;
  final high = _positive(price) && _positive(high52w)
      ? switch ((1 - price! / high52w!) * 100) {
          > 0 && final gap => 'está ${_share(gap)} abaixo da máxima',
          _ => 'está na máxima',
        }
      : null;
  if (high == null && weight == null) return CntReadout.none;
  return CntReadout(
    '$ticker ${[if (high != null) '$high de 52 semanas', ?weight].join(', e ')}.',
    strong: ticker,
  );
}

/// O rótulo da frase de Notícias quando ela é a manchete do resumo.
const aiLeadLabel = 'Gerado por IA';

/// Panorama, Notícias: a manchete do resumo do dia, como o painel a mostra. Vai
/// com [aiLeadLabel] em `CntLeadLine.label`. Sem resumo, use [newsCountLead].
CntReadout newsHeadlineLead(String? headline) {
  final text = headline?.trim() ?? '';
  return text.isEmpty ? CntReadout.none : CntReadout(text);
}

/// Panorama, Notícias sem resumo: "4 notícias, 2 sobre ativos da sua carteira."
CntReadout newsCountLead({required int total, required int aboutPortfolio}) {
  if (total <= 0) return CntReadout.none;
  final lead = _count(total, 'notícia', 'notícias');
  return CntReadout(
    '$lead'
    '${aboutPortfolio > 0 ? ', $aboutPortfolio sobre ativos da sua carteira' : ''}.',
    strong: lead,
  );
}

/// Panorama, Boletim Focus: "O Focus projeta Selic de 14,00% e IPCA de 4,30%
/// para 2026." Sem uma das duas, não há frase.
CntReadout focusLead({
  required int year,
  required double? selicPct,
  required double? ipcaPct,
}) {
  if (selicPct == null ||
      ipcaPct == null ||
      !selicPct.isFinite ||
      !ipcaPct.isFinite) {
    return CntReadout.none;
  }
  final selic = 'Selic de ${CntFormat.percent(selicPct)}';
  return CntReadout(
    'O Focus projeta $selic e IPCA de ${CntFormat.percent(ipcaPct)} '
    'para $year.',
    strong: selic,
  );
}

/// Explorar, Buscar e Fundos: "9 ativos encontrados, ordenados por DY."
///
/// [sortedBy] entra no meio da frase: "DY", "P/L", "preço", "código". Com
/// [hasMore], a contagem é só do que já veio, e a frase diz "carregados".
CntReadout exploreLead({
  required int count,
  required String sortedBy,
  bool hasMore = false,
}) {
  if (count <= 0) return const CntReadout('Nenhum ativo neste filtro.');
  final lead = _count(count, 'ativo', 'ativos');
  final s = count == 1 ? '' : 's';
  return CntReadout(
    '$lead ${hasMore ? 'carregado' : 'encontrado'}$s, ordenado$s por $sortedBy.',
    strong: lead,
  );
}

/// Explorar, Comparador: "PETR4 tem o maior DY entre os 4 comparados."
///
/// Só há frase quando dá para afirmar: dois ativos ou mais, todos com DY, e um
/// à frente na casa que a tela mostra.
CntReadout comparisonLead(
  Iterable<({String ticker, double? yieldPct})> compared,
) {
  final items = compared.toList(growable: false);
  if (items.length < 2 ||
      items.any((item) => item.yieldPct?.isFinite != true)) {
    return CntReadout.none;
  }
  int shown(double value) => (value * 100).round();
  final top = items.reduce((a, b) => b.yieldPct! > a.yieldPct! ? b : a);
  final tied = items.where(
    (item) => shown(item.yieldPct!) == shown(top.yieldPct!),
  );
  if (tied.length > 1) return CntReadout.none;
  return CntReadout(
    '${top.ticker} tem o maior DY entre os ${items.length} comparados.',
    strong: top.ticker,
  );
}

/// Explorar, Alertas: "1 alerta ativo, nenhum disparado."
CntReadout alertsLead({required int active, required int triggered}) {
  if (active <= 0 && triggered <= 0) return CntReadout.none;
  final lead = active <= 0
      ? 'Nenhum alerta ativo'
      : CntFormat.plural(active, 'alerta ativo', 'alertas ativos');
  final fired = triggered <= 0
      ? 'nenhum disparado'
      : CntFormat.plural(triggered, 'disparado', 'disparados');
  return CntReadout('$lead, $fired.', strong: lead);
}

/// Independência: "Você chega lá em 2040, aos 51 anos.", a frase de
/// [projectionReadout].
///
/// [years] é o tempo até a meta que a simulação devolve, nulo quando ela fica
/// fora de [horizonYears]. Com valores ocultos, o ano sai.
CntReadout independenceLead({
  required double? years,
  required int horizonYears,
  required DateTime now,
  int? currentAge,
  bool hasContribution = true,
  bool masked = false,
}) {
  final arrival = years == null || !years.isFinite
      ? null
      : DateTime(now.year, now.month + (years * 12).round());
  return projectionReadout(
    year: arrival?.year,
    lastYear: now.year + horizonYears,
    age: arrival == null || currentAge == null
        ? null
        : currentAge + arrival.year - now.year,
    reached: years != null && years <= 0,
    hasContribution: hasContribution,
    masked: masked,
  );
}

/// Imposto de Renda: "Em 2025, 1 mês com DARF a pagar e 1 a conferir."
CntReadout taxLead({
  required int year,
  required int due,
  required int toCheck,
}) {
  final lead = due <= 0 ? 'nenhum mês' : CntFormat.plural(due, 'mês', 'meses');
  return CntReadout(
    'Em $year, $lead com DARF a pagar'
    '${toCheck > 0 ? ' e $toCheck a conferir' : ''}.',
    strong: lead,
  );
}

bool _positive(double? value) => value != null && value.isFinite && value > 0;

/// Com uma casa. O que existe nunca lê "0,0%".
String _share(double percent) => summitDistance(percent);

/// Com o ponto do milhar.
String _count(int count, String one, String many) =>
    '${CntFormat.decimal(count.toDouble(), decimals: 0)} '
    '${count == 1 ? one : many}';

/// "a, b e c".
String _list(List<String> parts) => parts.length < 2
    ? parts.join()
    : '${parts.sublist(0, parts.length - 1).join(', ')} e ${parts.last}';
