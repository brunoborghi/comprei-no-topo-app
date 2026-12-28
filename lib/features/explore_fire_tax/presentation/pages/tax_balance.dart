part of 'tax_report_page.dart';

class _TaxBalancePanel extends StatefulWidget {
  const _TaxBalancePanel({
    required this.report,
    required this.month,
    required this.edit,
    required this.selectMonth,
  });
  final TaxData report;
  final int month;
  final ValueChanged<int> edit;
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

  /// A conta de uma modalidade por vez: alíquota e prejuízo são de cada uma.
  Widget? _waterfall(BuildContext context, List<TaxData> balances) {
    final charts = {
      for (final b in balances)
        if (taxWaterfall(b) case final steps?) b['mode'] as String: (b, steps),
    };
    if (charts.isEmpty) return null;
    final chosen = charts.containsKey(mode) ? mode! : charts.keys.first;
    final (balance, steps) = charts[chosen]!;
    final name = TaxBookDraft.modes[chosen]!;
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
              style: context.cntText.bodyStrong,
            ),
            if (charts.length > 1)
              CntSegmentedTabs<String>(
                items: [
                  for (final id in charts.keys) (id: id, label: _modeTabs[id]!),
                ],
                selected: chosen,
                onChanged: (id) => setState(() => mode = id),
              ),
          ],
        ),
        CntWaterfall(title: 'Composição da base, $name', steps: steps),
        if (balance['estimate'] case final num estimate)
          Text(
            'Imposto estimado sobre a base: ${_money(estimate)}.',
            style: context.cntText.label,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final assessment = widget.report['assessment'] as TaxData;
    final periods = _list(assessment['periods']);
    if (periods.isEmpty) return const SizedBox.shrink();
    final current = widget.month == 0
        ? periods.last
        : periods[widget.month - 1];
    final number = current['month'] as int;
    final calendar = _list(widget.report['calendar'])[number - 1];
    final balances = _list(current['balances']);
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
    final estimated = balances.any((b) => b['estimatedFees'] == true);
    final provisional = balances.any((b) => b['assumedOpening'] == true);
    final exempt = balances
        .where((b) => (b['exempt'] as num? ?? 0) > 0)
        .toList();
    final result = current['result'] as num?;
    final guide = taxGuideStatus(settlement);
    return CntSectionCard(
      title:
          'Cálculo de ${_monthNames[number - 1].toLowerCase()} de ${widget.report["year"]}',
      subtitle: 'Cálculo auxiliar. Não substitui a apuração oficial.',
      action: CntButton.ghost(
        label: 'Ajustes fiscais',
        icon: CntIcons.filter,
        size: CntControlSize.sm,
        onPressed: () => widget.edit(0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x4,
        children: [
          CntStatStrip(
            // Valor de cinco algarismos com centavos, sem abreviar.
            minItemWidth: 190,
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
          Text(
            [
              'O imposto estimado ainda não desconta o que foi retido nem o que você pagou.',
              if (provisional)
                'Prejuízos anteriores não informados entram como zero.',
              if (estimated) 'Inclui taxas estimadas.',
            ].join(' '),
            style: t.label,
          ),
          ?_waterfall(context, balances),
          for (final b in exempt)
            CntNotice(
              type: CntNoticeType.info,
              size: CntNoticeSize.sm,
              message:
                  '${TaxBookDraft.modes[b['mode']]}: ${_money(b['exempt'])} de ganho isento neste mês.',
            ),
          if (warnings.isNotEmpty)
            CntNotice(
              type: CntNoticeType.warning,
              title: 'Confira este mês',
              message: shown.join('\n'),
              action: warnings.length <= 2
                  ? null
                  : CntButton.ghost(
                      label: allWarnings
                          ? 'Ver menos'
                          : 'Ver todos os ${warnings.length} avisos',
                      size: CntControlSize.sm,
                      onPressed: () =>
                          setState(() => allWarnings = !allWarnings),
                    ),
            ),
          if (suggest != null && (widget.month == 0 || widget.month == 3))
            CntNotice(
              type: CntNoticeType.info,
              message:
                  'VAMO1 · $suggest direitos previstos em março. Confira a nota.',
              action: CntButton.ghost(
                label: 'Conferir direitos',
                size: CntControlSize.sm,
                onPressed: () => widget.edit(2),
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
                    label: 'Revisar ${_months[(p['month'] as int) - 1]}',
                    size: CntControlSize.sm,
                    onPressed: () => widget.selectMonth(p['month'] as int),
                  ),
              ],
            ),
          CntDisclosureGroup(
            children: [
              for (final b in balances)
                CntDisclosure(
                  key: ValueKey(b['mode']),
                  title: TaxBookDraft.modes[b['mode']]!,
                  summary: Text(
                    b['sales'] == 0
                        ? 'Sem vendas'
                        : 'Imposto estimado ${_money(b['estimate'])}',
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: CntSpace.x2,
                    children: [
                      _rows(b, _balanceRows, 'estimate'),
                      if (b['assumedOpening'] == true)
                        Text('Saldo inicial a confirmar', style: t.label),
                    ],
                  ),
                ),
              if (settlement != null)
                CntDisclosure(
                  key: const ValueKey('settlement'),
                  title: 'Imposto retido e DARF 6015',
                  summary: CntBadge(guide.label, tone: guide.tone),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: CntSpace.x3,
                    children: [
                      _rows(settlement, _settlementRows, 'outstanding'),
                      Text(
                        settlement['principal'] == null
                            ? 'Falta informação para fechar o mês. Confira o imposto retido e os meses anteriores.'
                            : 'Sem juros e multas. Valores abaixo de R\$ 10 somam-se até atingir o mínimo da guia. Confira os comprovantes antes de pagar.',
                        style: t.label,
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: CntButton.secondary(
                          label: 'Conferir retenções',
                          size: CntControlSize.sm,
                          onPressed: () => widget.edit(3),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          Text(
            'Os prejuízos passam aos meses seguintes, separados por tipo de operação. As operações comuns incluem direitos de subscrição.',
            style: t.label,
          ),
        ],
      ),
    );
  }
}
