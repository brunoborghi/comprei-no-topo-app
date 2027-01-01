part of 'tax_report_page.dart';

/// Os doze meses do ano. O mês escolhido também filtra os registros.
class _Dashboard extends StatelessWidget {
  const _Dashboard({
    required this.periods,
    required this.assessments,
    required this.annualSales,
    required this.month,
    required this.choose,
  });
  final num? annualSales;
  final List<TaxData> periods;

  /// Cálculo de cada mês. Vazio quando os informes já foram conferidos.
  final List<TaxData> assessments;
  final int month;
  final ValueChanged<int> choose;

  static const _columns = [12, 6, 4, 3];
  static const _minTile = 136.0;

  /// Só divisores de doze, para a última linha não ficar pela metade.
  static int columnsFor(BuildContext context, double width) {
    final least = MediaQuery.textScalerOf(context).scale(_minTile);
    return _columns.firstWhere(
      (n) => width >= n * least + (n - 1) * CntSpace.x2,
      orElse: () => 2,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final selected = periods.where((m) => m['month'] == month).firstOrNull;
    final count = selected == null
        ? periods.fold<int>(0, (n, p) => n + (p['sales'] as int))
        : selected['sales'] as int;
    final value = selected == null ? annualSales : selected['recordedBrl'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x3,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: CntSpace.x3,
          children: [
            _MoneyText(
              (money) => [
                selected == null
                    ? 'Vendas em bolsa no ano'
                    : _months[month - 1],
                count == 0
                    ? 'nenhuma venda'
                    : '${money(value)} em ${CntFormat.plural(count, 'venda', 'vendas')}',
              ].join(' · '),
              style: t.bodyStrong,
            ),
            if (selected != null)
              CntButton.ghost(
                label: 'Ver ano inteiro',
                size: CntControlSize.sm,
                onPressed: () => choose(0),
              ),
          ],
        ),
        LayoutBuilder(
          builder: (context, box) {
            final columns = columnsFor(context, box.maxWidth);
            return Column(
              spacing: CntSpace.x2,
              children: [
                for (var start = 1; start <= 12; start += columns)
                  CntEqualHeightRow(
                    gap: CntSpace.x2,
                    children: [
                      for (var m = start; m < start + columns; m++)
                        _MonthTile(
                          number: m,
                          chosen: month == m,
                          period: m <= periods.length ? periods[m - 1] : null,
                          assessment: m <= assessments.length
                              ? assessments[m - 1]
                              : null,
                          onTap: () => choose(m),
                        ),
                    ],
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _MonthTile extends StatelessWidget {
  const _MonthTile({
    required this.number,
    required this.chosen,
    required this.period,
    required this.assessment,
    required this.onTap,
  });
  final int number;
  final bool chosen;
  final TaxData? period, assessment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText, c = context.cnt;
    final masked = context.select((PrivacyCubit c) => c.state);
    final period = this.period;
    final count = period?['sales'] as int? ?? 0;
    final amount = period?['recordedBrl'] as num?;
    final status = period == null ? null : taxMonthStatus(period, assessment);
    return CntCardSurface(
      padding: const EdgeInsets.all(CntSpace.x3),
      selected: chosen,
      onTap: period == null ? null : onTap,
      child: Semantics(
        label: [
          _monthNames[number - 1],
          if (status == null)
            'ainda sem dados'
          else ...[
            if (count > 0)
              '${CntFormat.plural(count, 'venda', 'vendas')}, ${masked && amount != null ? maskedValueLabel : _money(amount)}',
            status.label,
          ],
        ].join(', '),
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CntSpace.x1_5,
            children: [
              Text(
                _months[number - 1],
                style: t.labelStrong.copyWith(
                  color: chosen ? c.primary : c.textSecondary,
                ),
              ),
              if (count > 0 && amount != null)
                CntAmount(
                  amount.toDouble(),
                  size: CntAmountSize.body,
                  compact: true,
                )
              else
                Text(
                  count > 0 ? 'A conferir' : '—',
                  style: t.bodyStrong.copyWith(color: c.textSecondary),
                ),
              if (status != null)
                CntBadge(status.label, tone: status.tone)
              else
                Text('Sem dados', style: t.caption),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fundo gravado numa classe que o catálogo não confirma. O texto é o da API e só
/// cita o ativo e a classe, então continua à vista com valores ocultos.
class _ClassNotice extends StatelessWidget {
  const _ClassNotice(this.notice);
  final TaxClassNotice notice;

  @override
  Widget build(BuildContext context) {
    final open = CntPathOpener.actionOf(
      context,
      CntPathTarget.asset(notice.ticker),
    );
    return CntNotice(
      type: CntNoticeType.warning,
      title: 'Classe a conferir',
      message: notice.message,
      action: open == null
          ? null
          : CntButton.ghost(
              label: 'Abrir Raio-X',
              size: CntControlSize.sm,
              onPressed: open,
            ),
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
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CntSpace.x3,
    children: [
      CntProgress(
        total == 0 ? 0 : reviewed / total,
        label: 'Conferência',
        detail: Text('$reviewed de $total itens conferidos'),
      ),
      if (matches case final count?)
        Text(
          '${CntFormat.plural(count, 'saldo confere', 'saldos conferem')} com os informes',
          style: context.cntText.label,
        ),
      if (issues > 0)
        CntNotice(
          type: CntNoticeType.warning,
          size: CntNoticeSize.sm,
          message:
              '${CntFormat.plural(issues, 'item precisa', 'itens precisam')} de ajuste.',
          action: CntButton.ghost(
            label: 'Resolver pendências',
            size: CntControlSize.sm,
            onPressed: onIssues,
          ),
        ),
    ],
  );
}

/// O roteiro enquanto o relatório não chega.
class _TaxLoading extends StatelessWidget {
  const _TaxLoading();
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      CntStepHeading(
        number: 1,
        title: _stepTitles[0],
        state: CntStepState.pending,
        child: LayoutBuilder(
          builder: (context, box) {
            // A mesma conta dos meses, para nada mudar de lugar ao carregar.
            final columns = _Dashboard.columnsFor(context, box.maxWidth);
            final rows = 12 ~/ columns;
            return CntShapedSkeleton.grid(
              columns: columns,
              rows: rows,
              height: rows * 100,
            );
          },
        ),
      ),
      CntStepHeading(
        number: 2,
        title: _stepTitles[1],
        state: CntStepState.pending,
        child: const CntCardSurface(
          child: CntShapedSkeleton.table(columns: [4, 2]),
        ),
      ),
      CntStepHeading(
        number: 3,
        title: _stepTitles[2],
        state: CntStepState.pending,
        last: true,
        child: const CntCardSurface(child: CntShapedSkeleton.lines()),
      ),
    ],
  );
}

class _Resources extends StatelessWidget {
  const _Resources({required this.notice, required this.underSteps});
  final String? notice;

  /// Logo depois dos passos, começa na borda dos cards deles.
  final bool underSteps;
  static const links = {
    'Manual do ReVar': 'https://www.gov.br/receitafederal/pt-br/assuntos/meu-imposto-de-renda/pagamento/renda-variavel/manual',
    'Calcular com o ReVar':
        'https://www.gov.br/pt-br/servicos/apurar-imposto-sobre-renda-variavel',
    'Emitir DARF na Receita': 'https://www.gov.br/pt-br/servicos/emitir-darf-para-pagamento-de-tributos-federais',
    'Declaração pré-preenchida': 'https://www.gov.br/receitafederal/pt-br/assuntos/meu-imposto-de-renda/preenchimento/declaracao-pre-preenchida',
    'Compensação de perdas': 'https://www.gov.br/receitafederal/pt-br/assuntos/meu-imposto-de-renda/pagamento/renda-variavel/bolsa-de-valores-1/compensacoes',
  };
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(
      start: underSteps ? CntStepHeading.indentOf(context) : 0,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x3,
      children: [
        if (notice != null)
          CntNotice(type: CntNoticeType.info, message: notice!),
        Wrap(
          spacing: CntSpace.x2,
          children: [
            for (final link in links.entries)
              CntButton.ghost(
                label: link.key,
                trailingIcon: CntIcons.openElsewhere,
                size: CntControlSize.sm,
                onPressed: () => openExternalArticle(context, link.value),
              ),
          ],
        ),
      ],
    ),
  );
}
