import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/entities/tax_report_entities.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/tax_draft_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/tax/tax_format_helpers.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class TaxBalancePanel extends StatefulWidget {
  const TaxBalancePanel({
    super.key,
    required this.report,
    required this.month,
    required this.edit,
    required this.selectMonth,
  });

  final TaxReportEntity report;
  final int month;
  final ValueChanged<int>? edit;
  final ValueChanged<int> selectMonth;

  @override
  State<TaxBalancePanel> createState() => _TaxBalancePanelState();
}

class _TaxBalancePanelState extends State<TaxBalancePanel> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final assessment = widget.report.assessment;
    if (assessment == null || assessment.periods.isEmpty) {
      return const SizedBox.shrink();
    }
    final periods = assessment.periods;
    final current = widget.month == 0
        ? periods.last
        : periods[widget.month - 1];
    final balances = current.balances;
    final issues = current.warnings;
    final settlement = current.settlement;
    final pending = periods.where((p) => p.warnings.isNotEmpty).length;
    final suggest = assessment.suggestedRights;
    final estimated = balances.any((b) => b.estimatedFees);
    final provisional = balances.any((b) => b.assumedOpening);
    final name = TaxFormatHelpers.fullMonths[current.month - 1];
    final metrics = [
      ('Resultado líquido', current.result),
      ('Perdas a compensar', current.remaining),
      ('IR antes de créditos', current.estimate),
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
                      'Apuração  ·  $name de ${widget.report.year}',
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
                  TextButton.icon(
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
                            Text(
                              TaxFormatHelpers.formatMoney(value),
                              style: t.sectionTitle,
                            )
                          else
                            Flexible(
                              child: Text(
                                TaxFormatHelpers.formatMoney(value),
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
            [
              'Estimativa antes do IRRF e de pagamentos.',
              if (provisional)
                'O cálculo parte de zero para cada perda inicial não informada.',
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
                for (final p in periods.where((p) => p.warnings.isNotEmpty))
                  TextButton(
                    onPressed: () => widget.selectMonth(p.month),
                    child: Text(
                      'Revisar ${TaxFormatHelpers.shortMonths[p.month - 1]}',
                    ),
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
          for (final warning in issues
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
                              TaxBookDraft.modes[b.mode] ?? b.mode,
                              style: t.bodySemiBold.copyWith(color: c.primary),
                            ),
                            const SizedBox(height: 8),
                            for (final col in [
                              ('Vendas', b.sales),
                              ('Custo com despesas', b.cost),
                              ('Despesas de venda', b.fees),
                              ('Resultado', b.result),
                              ('Ganho isento', b.exempt),
                              ('Perda anterior', b.prior),
                              ('Perda utilizada', b.used),
                              ('Saldo de perdas', b.remaining),
                              ('Base de cálculo', b.base),
                              ('IR estimado', b.estimate),
                            ])
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 3,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(col.$1, style: t.label),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        TaxFormatHelpers.formatMoney(col.$2),
                                        textAlign: TextAlign.end,
                                        style: t.tableValue,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (b.assumedOpening)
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
                  Text('IRRF e DARF 6015', style: t.bodySemiBold),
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
                  for (final e in [
                    ('IRRF no mês', settlement.withheld),
                    ('IRRF utilizado', settlement.creditUsed),
                    ('Crédito restante', settlement.creditBalance),
                    ('Valor anterior', settlement.previousSmall),
                    ('Para o próximo mês', settlement.deferred),
                    ('Principal estimado', settlement.principal),
                    ('Principal informado', settlement.paid),
                    ('Diferença', settlement.outstanding),
                  ])
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(e.$1, style: t.label),
                        Text(
                          TaxFormatHelpers.formatMoney(e.$2),
                          style: t.tableValue,
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                settlement.principal == null
                    ? 'Fechamento pendente. Confira as retenções e os meses anteriores.'
                    : 'Projeção sem juros e multas. Somam-se os valores abaixo de R\$ 10 até atingir o mínimo. Confira os comprovantes antes de pagar.',
                style: t.label,
              ),
            ],
            const SizedBox(height: 14),
            Text(
              'Os prejuízos passam aos meses seguintes dentro de cada modalidade. As operações comuns incluem direitos de subscrição. Consulte Apuração para ver os outros meses.',
              style: t.label,
            ),
          ],
        ],
      ),
    );
  }
}
