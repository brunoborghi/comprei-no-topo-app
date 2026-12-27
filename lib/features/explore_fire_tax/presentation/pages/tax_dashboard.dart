part of 'tax_report_page.dart';

class _Dashboard extends StatelessWidget {
  const _Dashboard({
    required this.periods,
    required this.annualSales,
    required this.month,
    required this.choose,
    this.balance,
  });
  final num? annualSales;
  final List<TaxData> periods;
  final int month;
  final ValueChanged<int> choose;
  final Widget? balance;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final selected = periods.where((m) => m['month'] == month).firstOrNull;
    final sales = periods.fold<int>(0, (n, p) => n + (p['sales'] as int));
    final maxSales = periods.fold<int>(
      1,
      (n, p) => (p['sales'] as int) > n ? p['sales'] as int : n,
    );
    final selectedSales = selected?['sales'] as int? ?? 0;
    return LayoutBuilder(
      builder: (context, box) {
        final contentWidth = box.maxWidth - 40;
        final cols = contentWidth >= 490
            ? 12
            : contentWidth >= 222
            ? 6
            : 4;
        final width = (contentWidth - 5 * (cols - 1)) / cols;
        final calendar = CntCardSurface(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        LucideIcons.calendarDays,
                        color: c.primary,
                        size: 17,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text('Vendas em bolsa', style: t.sectionTitle),
                      ),
                    ],
                  ),
                  if (month != 0)
                    TextButton(
                      onPressed: () => choose(0),
                      child: const Text('Ver ano inteiro'),
                    )
                  else
                    Text(
                      'Brasil  /  ${periods.length} ${periods.length == 1 ? "mês" : "meses"}',
                      style: t.label,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    selected == null
                        ? (sales == 0 ? 'Sem vendas' : _money(annualSales))
                        : selectedSales == 0
                        ? 'Sem vendas'
                        : _money(selected['recordedBrl']),
                    style: t.kpiValue,
                  ),
                  Text(
                    selected == null
                        ? '$sales ${sales == 1 ? "venda" : "vendas"} no ano'
                        : '${_months[month - 1]}  ·  $selectedSales ${selectedSales == 1 ? "registro" : "registros"}',
                    style: t.labelSemiBold,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 5,
                runSpacing: 6,
                children: [
                  for (var m = 1; m <= 12; m++)
                    SizedBox(
                      width: width,
                      child: _MonthTile(
                        number: m,
                        chosen: month == m,
                        period: m <= periods.length ? periods[m - 1] : null,
                        peak: maxSales,
                        onTap: () => choose(m),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            calendar,
            if (balance != null) ...[const SizedBox(height: 14), balance!],
          ],
        );
      },
    );
  }
}

/// One part of the yearly review, with at most one main action.
class _TaxStep {
  const _TaxStep({
    required this.title,
    required this.text,
    this.primary,
    this.others = const [],
    this.child,
  });
  final String title, text;
  final Widget? primary, child;
  final List<Widget> others;
}

class _TaxStepHeading extends StatelessWidget {
  const _TaxStepHeading({required this.number, required this.step});
  final int number;
  final _TaxStep step;
  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text('$number. ${step.title}', style: t.sectionTitle),
        ),
        const SizedBox(height: 4),
        Text(step.text, style: t.label),
        if (step.primary != null || step.others.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [?step.primary, ...step.others],
          ),
        ],
        if (step.child != null) ...[const SizedBox(height: 14), step.child!],
      ],
    );
  }
}

class _ReviewProgress extends StatelessWidget {
  const _ReviewProgress({
    required this.reviewed,
    required this.total,
    required this.matches,
    required this.issues,
    required this.onIssues,
  });
  final int reviewed, total, issues;

  /// Null until the statements are checked.
  final int? matches;
  final VoidCallback onIssues;
  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('$reviewed de $total registros revisados', style: t.labelSemiBold),
        const SizedBox(height: 6),
        _Meter(ratio: total == 0 ? 0 : reviewed / total, color: c.primary),
        if (matches case final count?) ...[
          const SizedBox(height: 8),
          Text(
            '${CntFormat.plural(count, 'saldo confere', 'saldos conferem')} com os informes',
            style: t.label,
          ),
        ],
        if (issues > 0)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: onIssues,
              icon: Icon(LucideIcons.circleAlert, color: c.warning, size: 16),
              label: Text('Resolver pendências ($issues)'),
            ),
          ),
      ],
    );
  }
}

class _Meter extends StatelessWidget {
  const _Meter({required this.ratio, required this.color});
  final double ratio;
  final Color color;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(4),
    child: Container(
      height: 5,
      color: context.cnt.borderSubtle,
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: ratio,
        child: ColoredBox(color: color, child: const SizedBox.expand()),
      ),
    ),
  );
}

class _MonthTile extends StatelessWidget {
  const _MonthTile({
    required this.number,
    required this.chosen,
    required this.period,
    required this.peak,
    required this.onTap,
  });
  final int number, peak;
  final bool chosen;
  final TaxData? period;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final count = period?['sales'] as int?;
    final month = _months[number - 1];
    final active = count != null;
    final info = !active
        ? 'Ainda sem dados'
        : count == 0
        ? 'Sem vendas registradas'
        : '$count ${count == 1 ? "venda" : "vendas"} · ${_money(period?["recordedBrl"])}';
    return Semantics(
      button: true,
      selected: chosen,
      enabled: active,
      label: '$month · $info',
      child: Tooltip(
        message: info,
        excludeFromSemantics: true,
        child: CntPressable(
          onTap: active ? onTap : null,
          enabled: active,
          selected: chosen,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
            decoration: BoxDecoration(
              color: chosen ? c.primarySoft : c.fieldWell,
              border: Border.all(color: chosen ? c.primary : c.borderSubtle),
              borderRadius: BorderRadius.circular(9),
            ),
            child: ExcludeSemantics(
              child: Column(
                children: [
                  Text(
                    month,
                    style: t.labelSemiBold.copyWith(
                      color: chosen ? c.primary : c.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  FittedBox(
                    child: Text(
                      active ? '$count' : '—',
                      style: t.bodySemiBold.copyWith(
                        color: chosen
                            ? c.primary
                            : count == 0 || !active
                            ? c.textSecondary
                            : c.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _Meter(ratio: (count ?? 0) / peak, color: c.primary),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Resources extends StatelessWidget {
  const _Resources({required this.notice});
  final String? notice;
  static const links = {
    'Manual do ReVar': 'https://www.gov.br/receitafederal/pt-br/assuntos/meu-imposto-de-renda/pagamento/renda-variavel/manual',
    'Calcular com o ReVar':
        'https://www.gov.br/pt-br/servicos/apurar-imposto-sobre-renda-variavel',
    'Emitir DARF na Receita': 'https://www.gov.br/pt-br/servicos/emitir-darf-para-pagamento-de-tributos-federais',
    'Declaração pré-preenchida': 'https://www.gov.br/receitafederal/pt-br/assuntos/meu-imposto-de-renda/preenchimento/declaracao-pre-preenchida',
    'Compensação de perdas': 'https://www.gov.br/receitafederal/pt-br/assuntos/meu-imposto-de-renda/pagamento/renda-variavel/bolsa-de-valores-1/compensacoes',
  };
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (notice != null) Text(notice!, style: context.cntText.label),
      const SizedBox(height: 8),
      Wrap(
        spacing: 12,
        children: [
          for (final link in links.entries)
            TextButton.icon(
              onPressed: () => openExternalArticle(context, link.value),
              icon: const Icon(LucideIcons.externalLink, size: 14),
              label: Text(link.key),
            ),
        ],
      ),
    ],
  );
}
