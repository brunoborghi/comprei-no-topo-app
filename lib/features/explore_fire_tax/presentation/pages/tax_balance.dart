part of 'tax_report_page.dart';

/// Os valores de uma modalidade e as etapas da conta.
typedef _Chart = (TaxData, List<CntWaterfallStep>);

class _TaxBalancePanel extends StatefulWidget {
  const _TaxBalancePanel({
    super.key,
    required this.report,
    required this.month,
    required this.edit,
    required this.selectMonth,
  });
  final TaxData report;
  final int month;

  /// Nulo com valores ocultos ou consulta em andamento.
  final ValueChanged<int>? edit;
  final ValueChanged<int> selectMonth;
  @override
  State<_TaxBalancePanel> createState() => _TaxBalancePanelState();
}

class _TaxBalancePanelState extends State<_TaxBalancePanel> {
  static const _modeTabs = {
    'common': 'Comuns',
    'day_trade': 'Day trade',
    'fii': 'FIIs',
  };
  static const _listedFunds = 'Fundos Listados';
  static const _balanceRows = {
    'sales': 'Vendas',
    'cost': 'Custo com despesas',
    'fees': 'Despesas de venda',
    'result': 'Resultado',
    'exempt': 'Ganho isento',
    'prior': 'Prejuízo anterior',
    'used': 'Prejuízo usado',
    'remaining': 'Prejuízo que sobra',
    'base': 'Base de cálculo',
    'estimate': 'Imposto estimado',
  };
  static const _settlementRows = {
    'withheld': 'Retido no mês',
    'creditUsed': 'Retido e já usado',
    'creditBalance': 'Retido que sobra',
    'previousSmall': 'Veio do mês anterior',
    'deferred': 'Passa ao próximo mês',
    'principal': 'Guia estimada',
    'paid': 'Pagamento informado',
    'outstanding': 'Diferença',
  };

  bool allWarnings = false;
  String? mode;

  /// O que a pessoa abriu ou fechou. Vale mais que o padrão de cada largura.
  final opened = <String, bool>{};

  @override
  void didUpdateWidget(_TaxBalancePanel old) {
    super.didUpdateWidget(old);
    if (old.month != widget.month) allWarnings = false;
  }

  Widget _rows(TaxData values, Map<String, String> labels, String total) =>
      CntReadingWidth(
        child: CntKeyValueList(
          children: [
            for (final MapEntry(:key, value: label) in labels.entries)
              CntKeyValue(
                label: label,
                value: _amount(values[key]),
                kind: key == total
                    ? CntKeyValueKind.emphasis
                    : CntKeyValueKind.row,
              ),
          ],
        ),
      );

  /// A conta de cada modalidade: alíquota e prejuízo são de cada uma. Quando
  /// cabem duas na largura cheia do gráfico, aparecem juntas. Senão, uma por vez.
  Widget _waterfalls(Map<String, _Chart> charts, {required bool masked}) =>
      LayoutBuilder(
        builder: (context, box) {
          final t = context.cntText;
          final least = MediaQuery.textScalerOf(context)
              .scale(CntChartTheme.wideWidth);
          final together =
              charts.length > 1 &&
              CntFlowGrid.columnsFor(box.maxWidth, minItemWidth: least) > 1;
          final chosen = charts.containsKey(mode) ? mode! : charts.keys.first;
          Widget chart(String id, {bool named = false}) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x3,
            children: [
              if (named) Text(_modeTabs[id]!, style: t.labelStrong),
              CntWaterfall(
                title: 'Composição da base, ${TaxBookDraft.modes[id]}',
                steps: charts[id]!.$2,
                masked: masked,
              ),
              if (charts[id]!.$1['estimate'] case final num estimate)
                _MoneyText(
                  (money) =>
                      'Imposto estimado sobre a base: ${money(estimate)}.',
                  style: t.label,
                ),
            ],
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x3,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: CntSpace.x3,
                runSpacing: CntSpace.x2,
                children: [
                  Text(
                    charts.length == 1
                        ? 'Composição da base · ${_modeTabs[chosen]}'
                        : 'Composição da base',
                    style: t.bodyStrong,
                  ),
                  if (charts.length > 1 && !together)
                    CntSegmentedTabs<String>(
                      items: [
                        for (final id in charts.keys)
                          (id: id, label: _modeTabs[id]!),
                      ],
                      selected: chosen,
                      onChanged: (id) => setState(() => mode = id),
                    ),
                ],
              ),
              if (together)
                CntFlowGrid(
                  minItemWidth: CntChartTheme.wideWidth,
                  children: [
                    for (final id in charts.keys)
                      KeyedSubtree(
                        key: ValueKey(id),
                        child: chart(id, named: true),
                      ),
                  ],
                )
              else
                chart(chosen),
            ],
          );
        },
      );

  /// Uma linha de Fundos Listados. Só a isenta tem ganho isento, e nenhuma tem
  /// valor de imposto.
  Widget _listedFund(TaxListedFund fund, String id) {
    final t = context.cntText;
    final exempt = fund.rule == TaxListedRule.exempt;
    return CntDisclosure(
      key: ValueKey(id),
      expanded: opened[id] ?? false,
      onChanged: (open) => setState(() => opened[id] = open),
      title: _listedFunds,
      summary: exempt
          ? _MoneyText(
              (money) => switch (fund.exempt) {
                null => 'FI-Infra · resultado a conferir',
                > 0 => 'FI-Infra · ganho isento ${money(fund.exempt)}',
                _ => 'FI-Infra · sem imposto',
              },
            )
          : const CntBadge('A conferir', tone: CntTone.warning),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x2,
        children: [
          CntReadingWidth(
            child: CntKeyValueList(
              children: [
                for (final (key, value) in [
                  ('sales', fund.sales),
                  ('cost', fund.cost),
                  ('fees', fund.fees),
                  ('result', fund.result),
                  if (exempt) ('exempt', fund.exempt),
                ])
                  CntKeyValue(label: _balanceRows[key]!, value: _amount(value)),
                CntKeyValue(
                  label: 'Imposto',
                  value: Text(exempt ? 'Sem imposto' : 'A conferir'),
                  kind: CntKeyValueKind.emphasis,
                ),
              ],
            ),
          ),
          CntReadingWidth(
            child: Text(
              exempt
                  ? 'O prejuízo não compensa outros ganhos.'
                  : 'Venda fora do cálculo e do total do mês.',
              style: t.label,
            ),
          ),
        ],
      ),
    );
  }

  /// Modalidades e fechamento em colunas de mesma quantidade de itens. A menor
  /// largura é a da coluna lateral, que já leva listas de rótulo e valor.
  Widget _columns(List<Widget> items, {required bool single}) => LayoutBuilder(
    builder: (context, box) {
      final least = MediaQuery.textScalerOf(context)
          .scale(CntPageScaffold.asideMin);
      return CntFlowGrid(
        minItemWidth: CntPageScaffold.asideMin,
        maxColumns: single
            ? 1
            : cntEvenColumns(
                items.length,
                CntFlowGrid.columnsFor(box.maxWidth, minItemWidth: least),
              ),
        rowGap: 0,
        children: [
          for (final item in items)
            Column(
              key: item.key,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [const CntDivider(), item],
            ),
        ],
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final masked = context.select((PrivacyCubit c) => c.state);
    final edit = widget.edit;
    final assessment = widget.report['assessment'] as TaxData;
    final periods = _list(assessment['periods']);
    if (periods.isEmpty) return const SizedBox.shrink();
    final current = widget.month == 0
        ? periods.last
        : periods[widget.month - 1];
    final number = current['month'] as int;
    final calendar = _list(widget.report['calendar'])[number - 1];
    final balances = _list(current['balances']);
    final funds = taxListedFundsOf(current);
    final settlement = current['settlement'] as TaxData?;
    final pending = periods
        .where((p) => (p['warnings'] as List).isNotEmpty)
        .toList();
    final suggest = assessment['suggestedRights'] as int?;
    final warnings = [
      for (final text in (current['warnings'] as List).cast<String>())
        if (suggest == null || !text.contains('VAMO1')) text,
    ];
    final shown = allWarnings ? warnings : warnings.take(2);
    final estimated =
        balances.any((b) => b['estimatedFees'] == true) ||
        funds.any((fund) => fund.estimatedFees);
    final provisional = balances.any((b) => b['assumedOpening'] == true);
    final exempt = [
      for (final b in balances)
        if ((b['exempt'] as num? ?? 0) > 0)
          (label: TaxBookDraft.modes[b['mode']]!, value: b['exempt'] as num),
      for (final fund in funds)
        if (fund.exempt case final value? when value > 0)
          (label: _listedFunds, value: value),
    ];
    final toCheck = funds.any((fund) => fund.rule == TaxListedRule.toCheck);
    final result = current['result'] as num?;
    final guide = taxGuideStatus(settlement);
    final charts = <String, _Chart>{
      for (final b in balances)
        if (taxWaterfall(b) case final steps?) b['mode'] as String: (b, steps),
    };
    return CntSectionCard(
      title:
          'Cálculo de ${_monthNames[number - 1].toLowerCase()} de ${widget.report["year"]}',
      subtitle: 'Cálculo auxiliar. Não substitui a apuração oficial.',
      action: CntButton.ghost(
        label: 'Ajustes fiscais',
        icon: CntIcons.filter,
        size: CntControlSize.sm,
        onPressed: edit == null ? null : () => edit(0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x4,
        children: [
          CntStatStrip(
            // Valor de cinco algarismos com centavos, sem abreviar.
            minItemWidth: 190,
            maxItemWidth: CntStatStrip.itemMax,
            children: [
              CntMetric(
                label: 'Vendas',
                value: calendar['sales'] == 0
                    ? const CntAmount(0)
                    : _amount(calendar['recordedBrl']),
              ),
              CntMetric(
                label: 'Resultado',
                value: result == null
                    ? _amount(null)
                    : CntAmount(result.toDouble(), tone: true),
              ),
              CntMetric(
                label: 'Imposto estimado',
                value: _amount(current['estimate']),
              ),
              CntMetric(
                label: 'Prejuízo a compensar',
                value: _amount(current['remaining']),
              ),
            ],
          ),
          CntReadingWidth(
            child: Text(
              [
                'O imposto estimado ainda não desconta o que foi retido nem o que você pagou.',
                if (provisional)
                  'Prejuízos anteriores não informados entram como zero.',
                if (estimated) 'Inclui taxas estimadas.',
              ].join(' '),
              style: t.label,
            ),
          ),
          // Um gráfico só divide a linha com o que vem depois dele, na mesma
          // ordem de leitura.
          LayoutBuilder(
            builder: (context, box) {
              final least = MediaQuery.textScalerOf(context)
                  .scale(CntChartTheme.wideWidth);
              // Ao lado do gráfico, a conta dele já vem aberta.
              final beside =
                  charts.length == 1 &&
                  CntFlowGrid.columnsFor(box.maxWidth, minItemWidth: least) > 1;
              return CntFlowGrid(
                minItemWidth: CntChartTheme.wideWidth,
                maxColumns: beside ? 2 : 1,
                rowGap: CntSpace.x4,
                children: [
                  if (charts.isNotEmpty)
                    KeyedSubtree(
                      key: const ValueKey('gráfico'),
                      child: _waterfalls(charts, masked: masked),
                    ),
                  Column(
                    key: const ValueKey('detalhes'),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: CntSpace.x4,
                    children: [
                      for (final (:label, :value) in exempt)
                        CntReadingWidth(
                          child: CntNotice(
                            type: CntNoticeType.info,
                            size: CntNoticeSize.sm,
                            message:
                                '$label: ${_money(value, masked: masked)} de ganho isento neste mês.',
                          ),
                        ),
                      if (warnings.isNotEmpty)
                        CntReadingWidth(
                          child: CntNotice(
                            type: CntNoticeType.warning,
                            title: 'Confira este mês',
                            // O texto vem da API e pode citar valores.
                            message: masked
                                ? '${CntFormat.plural(warnings.length, 'aviso', 'avisos')} neste mês. Mostre os valores para ler.'
                                : shown.join('\n'),
                            action: masked || warnings.length <= 2
                                ? null
                                : CntButton.ghost(
                                    label: allWarnings
                                        ? 'Ver menos'
                                        : 'Ver todos os ${warnings.length} avisos',
                                    size: CntControlSize.sm,
                                    onPressed: () => setState(
                                      () => allWarnings = !allWarnings,
                                    ),
                                  ),
                          ),
                        ),
                      if (suggest != null &&
                          (widget.month == 0 || widget.month == 3))
                        CntReadingWidth(
                          child: CntNotice(
                            type: CntNoticeType.info,
                            message:
                                'VAMO1 · ${masked ? '' : '$suggest '}direitos previstos em março. Confira a nota.',
                            action: CntButton.ghost(
                              label: 'Conferir direitos',
                              size: CntControlSize.sm,
                              onPressed: edit == null ? null : () => edit(2),
                            ),
                          ),
                        ),
                      if (widget.month == 0 && pending.isNotEmpty)
                        Wrap(
                          spacing: CntSpace.x2,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              CntFormat.plural(
                                pending.length,
                                'mês para revisar',
                                'meses para revisar',
                              ),
                              style: t.label,
                            ),
                            for (final p in pending)
                              CntButton.ghost(
                                label:
                                    'Revisar ${_shortMonth(p['month'] as int)}',
                                size: CntControlSize.sm,
                                onPressed: () =>
                                    widget.selectMonth(p['month'] as int),
                              ),
                          ],
                        ),
                      _columns([
                        for (final b in balances)
                          CntDisclosure(
                            key: ValueKey(b['mode']),
                            expanded:
                                opened[b['mode']] ??
                                (beside && charts.containsKey(b['mode'])),
                            onChanged: (open) => setState(
                              () => opened[b['mode'] as String] = open,
                            ),
                            title: TaxBookDraft.modes[b['mode']]!,
                            summary: _MoneyText(
                              (money) => b['sales'] == 0
                                  ? 'Sem vendas'
                                  : 'Imposto estimado ${money(b['estimate'])}',
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: CntSpace.x2,
                              children: [
                                _rows(b, _balanceRows, 'estimate'),
                                if (b['assumedOpening'] == true)
                                  Text(
                                    'Saldo inicial a confirmar',
                                    style: t.label,
                                  ),
                              ],
                            ),
                          ),
                        for (final (i, fund) in funds.indexed)
                          _listedFund(fund, 'fundos $i ${fund.rule.name}'),
                        if (settlement != null)
                          CntDisclosure(
                            key: const ValueKey('settlement'),
                            title: 'Imposto retido e DARF 6015',
                            summary: CntBadge(guide.label, tone: guide.tone),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: CntSpace.x3,
                              children: [
                                _rows(
                                  settlement,
                                  _settlementRows,
                                  'outstanding',
                                ),
                                CntReadingWidth(
                                  child: Text(
                                    settlement['principal'] == null && toCheck
                                        ? 'Há venda de Fundos Listados a conferir. O mês fica sem total e sem valor de guia.'
                                        : settlement['principal'] == null
                                        ? 'Falta informação para fechar o mês. Confira o imposto retido e os meses anteriores.'
                                        : 'Sem juros e multas. Valores abaixo de R\$ 10 somam-se até atingir o mínimo da guia. Confira os comprovantes antes de pagar.',
                                    style: t.label,
                                  ),
                                ),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: CntButton.secondary(
                                    label: 'Conferir retenções',
                                    size: CntControlSize.sm,
                                    onPressed: edit == null
                                        ? null
                                        : () => edit(3),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ], single: beside),
                    ],
                  ),
                ],
              );
            },
          ),
          CntReadingWidth(
            child: Text(
              'Os prejuízos passam aos meses seguintes, separados por tipo de operação. As operações comuns incluem direitos de subscrição.',
              style: t.label,
            ),
          ),
        ],
      ),
    );
  }
}
