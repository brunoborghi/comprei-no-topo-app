part of 'explore_page.dart';

/// Quatro cartões lado a lado, dois no tablet e um no celular, com a mesma
/// altura em cada linha.
class _ComparisonGrid extends StatelessWidget {
  const _ComparisonGrid({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
      final columns = width >= 900
          ? 4
          : width >= 520
          ? 2
          : 1;
      if (columns == 1) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x3,
          children: children,
        );
      }
      return Column(
        spacing: CntSpace.x3,
        children: [
          for (var start = 0; start < children.length; start += columns)
            CntEqualHeightRow(
              gap: CntSpace.x3,
              children: [
                for (var i = start; i < start + columns; i++)
                  i < children.length ? children[i] : const SizedBox.shrink(),
              ],
            ),
        ],
      );
    },
  );
}

class _ComparisonSkeleton extends StatelessWidget {
  const _ComparisonSkeleton(this.tickers);
  final List<String> tickers;

  @override
  Widget build(BuildContext context) => _ComparisonGrid(
    children: [
      for (final ticker in tickers)
        CntCardSurface(
          padding: const EdgeInsets.all(CntSpace.x4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CntSpace.x2,
            children: [
              Text(ticker, style: context.cntText.bodyStrong),
              const CntBone(.7, CntSpace.x3),
              const CntBone(.44, CntSpace.x5),
            ],
          ),
        ),
      if (tickers.length < 4)
        const CntCardSurface(
          tone: CntCardTone.outline,
          padding: EdgeInsets.all(CntSpace.x4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CntSpace.x2,
            children: [CntBone(.4, CntSpace.x3), CntBone(1, CntSize.controlMd)],
          ),
        ),
    ],
  );
}

class _ComparedAssetCard extends StatelessWidget {
  const _ComparedAssetCard({
    required this.security,
    required this.wins,
    required this.showHighlights,
    required this.onDetail,
    required this.onRemove,
  });
  final Security security;
  final bool showHighlights;
  final int wins;
  final VoidCallback onDetail, onRemove;

  @override
  Widget build(BuildContext context) {
    final price = security.metric(ScreenerMetric.price);
    return CntCardSurface(
      padding: const EdgeInsets.all(CntSpace.x4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x2,
        children: [
          Row(
            children: [
              Expanded(child: ExploreAssetIdentity(security, onOpen: onDetail)),
              CntIconButton(
                icon: LucideIcons.x,
                tooltip: 'Remover ${security.ticker} da comparação',
                size: CntControlSize.sm,
                onPressed: onRemove,
              ),
            ],
          ),
          Wrap(
            spacing: CntSpace.x3,
            runSpacing: CntSpace.x1,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (price == null)
                const CntMarketValue(
                  label: 'Preço',
                  value: null,
                  unit: CntMarketUnit.brl,
                )
              else
                CntAmount(
                  price,
                  size: CntAmountSize.kpiSm,
                  masked: false,
                  currency: security.assetClass == AssetClass.stocksEua
                      ? CntCurrency.usd
                      : CntCurrency.brl,
                ),
              if (security.change != null)
                CntDelta(security.change, period: 'no dia'),
            ],
          ),
          if (showHighlights)
            Align(
              alignment: Alignment.centerLeft,
              child: CntBadge(
                CntFormat.plural(wins, 'destaque', 'destaques'),
                tone: wins > 0 ? CntTone.brand : CntTone.neutral,
                icon: wins > 0 ? LucideIcons.award : null,
              ),
            ),
        ],
      ),
    );
  }
}

class _AddComparisonAsset extends StatefulWidget {
  const _AddComparisonAsset({
    super.key,
    required this.count,
    required this.pool,
    required this.loading,
    required this.onAdd,
    required this.onSearchCatalog,
  });
  final int count;
  final List<Security> pool;
  final bool loading;
  final ValueChanged<String> onAdd, onSearchCatalog;

  @override
  State<_AddComparisonAsset> createState() => _AddComparisonAssetState();
}

class _AddComparisonAssetState extends State<_AddComparisonAsset> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CntCardSurface(
    tone: CntCardTone.outline,
    padding: const EdgeInsets.all(CntSpace.x4),
    child: _CatalogField(
      label: 'Adicionar ativo',
      hint: widget.loading ? 'Carregando catálogo…' : 'Código, nome ou setor',
      helper: '${widget.count} de 4 na comparação',
      pool: widget.pool,
      controller: _text,
      enabled: !widget.loading,
      suggestAlways: true,
      onSelected: (asset) {
        _text.clear();
        widget.onAdd(asset.ticker);
      },
      emptyAction: 'Procurar em Buscar ativos',
      onEmptyAction: widget.onSearchCatalog,
    ),
  );
}
