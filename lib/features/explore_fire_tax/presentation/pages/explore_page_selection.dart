part of 'explore_page.dart';

/// Ativos escolhidos, presos ao pé da lista entre buscas e páginas.
class _ComparisonTray extends StatelessWidget {
  const _ComparisonTray({
    required this.comparison,
    required this.onClear,
    required this.onOpen,
  });

  final ComparisonState comparison;
  final VoidCallback onClear, onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final tickers = comparison.compareTickers;
    final classes = {
      for (final item in comparison.compareSecurities)
        item.ticker: item.assetClass.label,
    };
    final width = MediaQuery.sizeOf(context).width;
    const step = CntSpace.x5;
    final stack = CntSize.logoMd + step * (tickers.length - 1);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.card,
        border: Border(
          top: BorderSide(
            color: c.highContrast ? c.borderStrong : c.borderSubtle,
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: CntPageScaffold.marginFor(width),
          vertical: CntSpace.x2,
        ),
        child: Row(
          spacing: CntSpace.x3,
          children: [
            ExcludeSemantics(
              child: SizedBox(
                width: stack,
                height: CntSize.logoMd,
                child: Stack(
                  children: [
                    for (final (i, ticker) in tickers.indexed)
                      Positioned(
                        left: i * step,
                        // O logotipo é translúcido: o fundo separa a pilha.
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: c.card,
                            borderRadius: CntRadius.controls,
                          ),
                          child: CntAssetLogo(
                            ticker: ticker,
                            accentColor: classes[ticker] == null
                                ? null
                                : c.assetClassColor(classes[ticker]!),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Semantics(
                label: 'Na comparação: ${tickers.join(', ')}',
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${tickers.length} de 4', style: t.labelStrong),
                    if (width >= CntBreakpoint.medium.min)
                      ExcludeSemantics(
                        child: Text(
                          tickers.join(', '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.caption.copyWith(color: c.textSecondary),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            CntIconButton(
              icon: LucideIcons.x,
              tooltip: 'Esvaziar comparação',
              onPressed: onClear,
            ),
            CntButton(label: 'Comparar', onPressed: onOpen),
          ],
        ),
      ),
    );
  }
}
