part of 'tax_report_page.dart';

/// O que o PDF contém e a ação de gerar.
class _ExportGuide extends StatelessWidget {
  const _ExportGuide({
    required this.report,
    required this.current,
    required this.generating,
    required this.generate,
    required this.copyTexts,
  });
  final TaxData report;

  /// É o passo atual do roteiro: só ele tem o botão cheio.
  final bool current, generating;

  /// Nulo quando não há registros para resumir.
  final VoidCallback? generate;

  /// Nulo com valores ocultos ou consulta em andamento.
  final VoidCallback? copyTexts;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final periods = _list(report['assessment']?['periods']);
    final months = periods.where((p) => (p['warnings'] as List).isNotEmpty);
    final pending = periods.where((p) => p['settlement']?['principal'] == null);
    final initial =
        periods.isNotEmpty &&
        _list(periods.first['balances'])
            .any((b) => b['assumedOpening'] == true);
    final holdings = _list(report['assessment']?['holdings']);
    final intro = Text(
      'O PDF reúne os valores do ano por ficha da declaração, os textos para copiar, o cálculo de cada mês e o que falta conferir. Tudo vem do extrato e dos ajustes fiscais da carteira.',
      style: t.body,
    );
    final facts = periods.isEmpty
        ? null
        : CntKeyValueList(
            children: [
              CntKeyValue(
                label: 'Bens e direitos',
                value: Text(
                  '${CntFormat.plural(holdings.length, 'ativo', 'ativos')} com histórico em bolsa',
                ),
              ),
              CntKeyValue(
                label: 'Meses calculados',
                value: Text('${periods.length}'),
              ),
              if (months.isNotEmpty)
                CntKeyValue(
                  label: 'Meses com alertas',
                  value: Text(
                    months
                        .map((p) => _shortMonth(p['month'] as int))
                        .join(' · '),
                  ),
                ),
              if (pending.isNotEmpty)
                CntKeyValue(
                  label: 'Meses sem fechamento',
                  value: Text('${pending.length}'),
                ),
            ],
          );
    final rest = [
      if (periods.isEmpty)
        const CntNotice(
          type: CntNoticeType.info,
          size: CntNoticeSize.sm,
          message: 'Este ano tem apenas a conferência de registros. O cálculo do imposto está disponível em 2025 e 2026.',
        ),
      if (initial)
        const CntNotice(
          type: CntNoticeType.warning,
          size: CntNoticeSize.sm,
          message: 'Confirme os prejuízos iniciais na última declaração. O cálculo usa zero onde não há saldo informado.',
        ),
      Text(
        'Antes de declarar, confira os CNPJs e rendimentos nos informes das instituições. Use as notas para validar taxas e imposto retido. O arquivo tem dados financeiros e não tem senha.',
        style: t.label,
      ),
      Wrap(
        spacing: CntSpace.x2,
        runSpacing: CntSpace.x2,
        children: [
          CntButton(
            label: 'Gerar PDF',
            loadingLabel: 'Gerando…',
            loading: generating,
            icon: LucideIcons.fileText,
            kind: current ? CntButtonKind.primary : CntButtonKind.secondary,
            onPressed: generate,
          ),
          CntButton.ghost(
            label: 'Copiar textos',
            icon: CntIcons.copy,
            onPressed: copyTexts,
          ),
        ],
      ),
    ];
    Widget column(List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: children,
    );
    return CntCardSurface(
      child: LayoutBuilder(
        builder: (context, box) {
          final least = MediaQuery.textScalerOf(context)
              .scale(CntChartTheme.wideWidth);
          // Lado a lado, tudo o que se lê e se aciona fica numa coluna, sem vão
          // abaixo do texto. Numa coluna só, os números vêm logo depois dele.
          final beside =
              facts != null &&
              CntFlowGrid.columnsFor(box.maxWidth, minItemWidth: least) > 1;
          return beside
              ? CntFlowGrid(
                  minItemWidth: CntChartTheme.wideWidth,
                  maxColumns: 2,
                  children: [
                    column([intro, ...rest]),
                    facts,
                  ],
                )
              : column([intro, ?facts, ...rest]);
        },
      ),
    );
  }
}
