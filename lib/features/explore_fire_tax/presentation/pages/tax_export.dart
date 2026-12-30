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
    return CntCardSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x4,
        children: [
          CntFlowGrid(
            // Cada lado para na largura de leitura. Só dividem a linha quando
            // cabem os dois.
            minItemWidth: CntSize.readingMax,
            rowGap: CntSpace.x4,
            children: [
              CntReadingWidth(
                child: Text(
                  'O PDF reúne os valores do ano por ficha da declaração, os textos para copiar, o cálculo de cada mês e o que falta conferir. Tudo vem do extrato e dos ajustes fiscais da carteira.',
                  style: t.body,
                ),
              ),
              if (periods.isNotEmpty)
                CntReadingWidth(
                  child: CntKeyValueList(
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
                  ),
                ),
            ],
          ),
          if (periods.isEmpty)
            const CntReadingWidth(
              child: CntNotice(
                type: CntNoticeType.info,
                size: CntNoticeSize.sm,
                message: 'Este ano tem apenas a conferência de registros. O cálculo do imposto está disponível em 2025 e 2026.',
              ),
            ),
          if (initial)
            const CntReadingWidth(
              child: CntNotice(
                type: CntNoticeType.warning,
                size: CntNoticeSize.sm,
                message: 'Confirme os prejuízos iniciais na última declaração. O cálculo usa zero onde não há saldo informado.',
              ),
            ),
          CntReadingWidth(
            child: Text(
              'Antes de declarar, confira os CNPJs e rendimentos nos informes das instituições. Use as notas para validar taxas e imposto retido. O arquivo tem dados financeiros e não tem senha.',
              style: t.label,
            ),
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
        ],
      ),
    );
  }
}
