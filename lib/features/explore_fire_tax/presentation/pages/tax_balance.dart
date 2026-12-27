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
  final ValueChanged<int>? edit;
  final ValueChanged<int> selectMonth;
  @override
  State<_TaxBalancePanel> createState() => _TaxBalancePanelState();
}

class _TaxBalancePanelState extends State<_TaxBalancePanel> {
  bool expanded = false;
  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final assessment = widget.report['assessment'] as TaxData;
    final periods = _list(assessment['periods']);
    if (periods.isEmpty) return const SizedBox.shrink();
    final current = widget.month == 0
        ? periods.last
        : periods[widget.month - 1];
    final balances = _list(current['balances']);
    final issues = (current['warnings'] as List).cast<String>();
    final settlement = current['settlement'] as TaxData?;
    final pending = periods
        .where((p) => (p['warnings'] as List).isNotEmpty)
        .length;
    final suggest = assessment['suggestedRights'] as int?;
    final estimated = balances.any((b) => b['estimatedFees'] == true);
    final provisional = balances.any((b) => b['assumedOpening'] == true);
    final name = const [
      'Janeiro',
      'Fevereiro',
      'Março',
      'Abril',
      'Maio',
      'Junho',
      'Julho',
      'Agosto',
      'Setembro',
      'Outubro',
      'Novembro',
      'Dezembro',
    ][(current['month'] as int) - 1];
    final metrics = [
      ('Resultado das vendas', current['result']),
      ('Prejuízos que reduzem o próximo imposto', current['remaining']),
      ('Imposto estimado', current['estimate']),
    ];
    return CntCardSurface(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 6,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    LucideIcons.chartNoAxesColumn,
                    size: 17,
                    color: c.primary,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Cálculo de ${name.toLowerCase()} de ${widget.report["year"]}',
                      style: t.sectionTitle,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  if (widget.edit != null)
                    TextButton.icon(
                      onPressed: () => widget.edit!(0),
                      icon: const Icon(LucideIcons.slidersHorizontal, size: 16),
                      label: const Text('Ajustes fiscais'),
                    ),
                  FilledButton.icon(
                    onPressed: () => setState(() => expanded = !expanded),
                    icon: Icon(
                      expanded
                          ? LucideIcons.chevronUp
                          : LucideIcons.chevronDown,
                      size: 16,
                    ),
                    label: Text(expanded ? 'Recolher cálculo' : 'Ver cálculo'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, box) {
              final wide = box.maxWidth >= 630;
              return Wrap(
                runSpacing: 10,
                spacing: 12,
                children: [
                  for (final (label, value) in metrics)
                    SizedBox(
                      width: wide ? (box.maxWidth - 24) / 3 : box.maxWidth,
                      child: Flex(
                        direction: wide ? Axis.vertical : Axis.horizontal,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: wide
                            ? CrossAxisAlignment.start
                            : CrossAxisAlignment.center,
                        children: [
                          if (wide)
                            Text(label, style: t.label)
                          else
                            Expanded(child: Text(label, style: t.label)),
                          if (wide)
                            const SizedBox(height: 4)
                          else
                            const SizedBox(width: 8),
                          if (wide)
                            Text(_money(value), style: t.sectionTitle)
                          else
                            Flexible(
                              child: Text(
                                _money(value),
                                style: t.bodySemiBold,
                                textAlign: TextAlign.end,
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 10),
          Text(
            'Cálculo auxiliar. Não substitui a apuração oficial.',
            style: t.labelSemiBold,
          ),
          const SizedBox(height: 2),
          Text(
            [
              'Ainda sem descontar o imposto já retido e o que você pagou.',
              if (provisional)
                'Prejuízos anteriores não informados entram como zero.',
              if (estimated) 'Inclui taxas estimadas.',
              if (widget.month == 0 && pending > 0)
                '$pending ${pending == 1 ? "mês para revisar" : "meses para revisar"}.',
            ].join(' '),
            style: t.label,
          ),
          if (widget.month == 0 && pending > 0)
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (final p in periods.where(
                  (p) => (p['warnings'] as List).isNotEmpty,
                ))
                  TextButton(
                    onPressed: () => widget.selectMonth(p['month'] as int),
                    child: Text('Revisar ${_months[(p['month'] as int) - 1]}'),
                  ),
              ],
            ),
          if (suggest != null && (widget.month == 0 || widget.month == 3)) ...[
            const Divider(height: 22),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              children: [
                Text(
                  'VAMO1  ·  $suggest direitos previstos em março. Confira a nota.',
                  style: t.bodySemiBold,
                ),
                if (widget.edit != null)
                  TextButton.icon(
                    onPressed: () => widget.edit!(2),
                    icon: const Icon(LucideIcons.arrowRight, size: 16),
                    label: const Text('Conferir direitos'),
                  ),
              ],
            ),
          ],
          for (final warning
              in issues
                  .where((x) => suggest == null || !x.contains('VAMO1'))
                  .take(expanded ? issues.length : 2))
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(warning, style: t.label.copyWith(color: c.warning)),
            ),
          if (expanded) ...[
            const Divider(height: 26),
            LayoutBuilder(
              builder: (context, box) {
                final width = box.maxWidth < 760
                    ? box.maxWidth
                    : (box.maxWidth - 40) / 3;
                return Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  children: [
                    for (final b in balances)
                      SizedBox(
                        width: width,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              TaxBookDraft.modes[b['mode']]!,
                              style: t.bodySemiBold.copyWith(color: c.primary),
                            ),
                            const SizedBox(height: 8),
                            for (final col in const {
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
                            }.entries)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 3,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(col.value, style: t.label),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        _money(b[col.key]),
                                        textAlign: TextAlign.end,
                                        style: t.tableValue,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (b['assumedOpening'] == true)
                              Text('Saldo inicial a confirmar', style: t.label),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
            if (settlement != null) ...[
              const Divider(height: 24),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Imposto já retido e guia de pagamento (DARF 6015)',
                    style: t.bodySemiBold,
                  ),
                  if (widget.edit != null)
                    TextButton(
                      onPressed: () => widget.edit!(3),
                      child: const Text('Conferir retenções'),
                    ),
                ],
              ),
              Wrap(
                spacing: 24,
                runSpacing: 12,
                children: [
                  for (final e in const {
                    'withheld': 'Retido no mês',
                    'creditUsed': 'Retido e já usado',
                    'creditBalance': 'Retido que sobra',
                    'previousSmall': 'Veio do mês anterior',
                    'deferred': 'Passa ao próximo mês',
                    'principal': 'Guia estimada',
                    'paid': 'Pagamento informado',
                    'outstanding': 'Diferença',
                  }.entries)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(e.value, style: t.label),
                        Text(_money(settlement[e.key]), style: t.tableValue),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                settlement['principal'] == null
                    ? 'Falta informação para fechar o mês. Confira o imposto retido e os meses anteriores.'
                    : 'Sem juros e multas. Valores abaixo de R\$ 10 somam-se até atingir o mínimo da guia. Confira os comprovantes antes de pagar.',
                style: t.label,
              ),
            ],
            const SizedBox(height: 14),
            Text(
              'Os prejuízos passam aos meses seguintes, separados por tipo de operação. As operações comuns incluem direitos de subscrição.',
              style: t.label,
            ),
          ],
        ],
      ),
    );
  }
}
