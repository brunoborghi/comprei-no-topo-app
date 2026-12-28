part of 'overview_sections.dart';

/// Movers and largest positions. On wide pages a map of every position is the
/// second view of the same section.
class MoversAndTopPositionsGrid extends StatefulWidget {
  const MoversAndTopPositionsGrid({
    super.key,
    required this.summary,
    required this.isWide,
    this.quotesPending = false,
    this.positions = const [],
  });

  final PortfolioSummaryEntity? summary;
  final bool isWide;

  /// No quote has answered yet: an empty column is unknown, not "none".
  final bool quotesPending;

  /// Every position, for the map. Without them the map is not offered.
  final List<PortfolioAssetEntity> positions;

  @override
  State<MoversAndTopPositionsGrid> createState() =>
      _MoversAndTopPositionsGridState();
}

class _MoversAndTopPositionsGridState extends State<MoversAndTopPositionsGrid> {
  bool _map = false;

  Widget _treemap(BuildContext context) => CntTreemap(
    masked: context.select<PrivacyCubit, bool>((c) => c.state),
    items: [
      for (final asset in widget.positions)
        if (!asset.lacksValuation)
          CntTreemapItem(
            label: asset.ticker,
            assetClass: asset.assetClass.label,
            value: asset.balanceBrl,
            change: asset.dailyChangePct,
          ),
    ],
    onOpen: (item) => context.go(_positionPath(item.label)),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final MoversAndTopPositionsGrid(:summary, :isWide, :quotesPending) = widget;
    final offersMap = isWide && widget.positions.isNotEmpty;
    final view = !offersMap
        ? null
        : CntSegmentedTabs<bool>(
            items: const [
              (id: false, label: 'Listas'),
              (id: true, label: 'Mapa'),
            ],
            selected: _map,
            onChanged: (map) => setState(() => _map = map),
          );
    if (offersMap && _map) {
      return CntSectionCard(
        title: 'Mapa de posições',
        subtitle: 'O tamanho é o peso na carteira e a cor, a variação do dia.',
        action: view,
        child: _treemap(context),
      );
    }
    const movers = CntSectionCard(
      embedded: true,
      title: 'Maiores altas e quedas da carteira',
      subtitle: 'Variação desde o último fechamento, na moeda do ativo.',
      child: SizedBox.shrink(),
    );
    const positions = CntSectionCard(
      embedded: true,
      title: '5 maiores posições',
      subtitle: 'Maior representatividade patrimonial',
      child: SizedBox.shrink(),
    );
    final all = CntActionLink(
      label: 'Ver todos',
      onTap: () => context.go(AppDestination.ativos.path),
    );
    List<Widget> moversList(bool gains) {
      final title = gains ? 'Maiores altas' : 'Maiores quedas';
      final items = (gains ? summary?.topGainers : summary?.topLosers)
          ?.where(
            (a) =>
                a.dailyChangePct != null &&
                (gains
                    ? a.effectiveDailyChangePct > 0
                    : a.effectiveDailyChangePct < 0),
          )
          .take(5)
          .toList(growable: false);
      return [
        CntTableHeader(
          inset: CntSpace.x3,
          child: Row(
            spacing: CntSpace.x2,
            children: [
              Icon(
                gains ? LucideIcons.arrowUpRight : LucideIcons.arrowDownRight,
                size: CntSize.iconXs,
                color: gains ? c.positive : c.negative,
              ),
              Flexible(child: Text(title)),
            ],
          ),
        ),
        if (items == null || (quotesPending && items.isEmpty))
          CntAreaSkeleton.custom(
            label: 'Carregando $title',
            child: const _PositionRows(),
          )
        else if (items.isEmpty)
          CntEmptyState(
            size: CntStateSize.inline,
            kind: CntEmptyKind.unavailable,
            title: gains ? 'Sem altas confirmadas' : 'Sem quedas confirmadas',
          )
        else
          for (final asset in items) _MoverItemTile(asset: asset),
      ];
    }

    final gainers = moversList(true);
    final losers = moversList(false);
    final assets = summary?.topPositions;
    final top = [
      const CntTableHeader(
        inset: CntSpace.x3,
        child: Row(
          spacing: CntSpace.x2,
          children: [
            Expanded(child: Text('Ativo e peso')),
            Expanded(child: Text('Saldo e retorno', textAlign: TextAlign.end)),
          ],
        ),
      ),
      if (assets == null)
        const CntAreaSkeleton.custom(
          label: 'Carregando principais posições',
          child: _PositionRows(),
        )
      else if (assets.isEmpty)
        const CntEmptyState(
          size: CntStateSize.inline,
          title: 'Adicione ativos para acompanhar suas maiores posições.',
        )
      else
        for (final asset in assets.take(5)) _TopPositionRow(asset: asset),
    ];

    // Every rank, including the column headings, shares one measured height.
    Widget rows(List<List<Widget>> columns) {
      final count = columns.map((list) => list.length).reduce(math.max);
      return Column(
        children: [
          for (var i = 0; i < count; i++)
            CntEqualHeightRow(
              gap: CntSpace.x4,
              flexes: columns.length == 3 ? const [1, 1, 2] : null,
              children: [
                for (final list in columns)
                  i < list.length ? list[i] : const SizedBox.shrink(),
              ],
            ),
        ],
      );
    }

    return CntCardSurface(
      padding: EdgeInsets.all(
        MediaQuery.sizeOf(context).width < 640
            ? CntSpace.x4
            : context.cntDensity.cardPadding,
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final width =
              box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
          Widget heading(Widget title, Widget? action) => action == null
              ? title
              : width < 410
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [title, action],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: CntSpace.x3,
                  children: [
                    Expanded(child: title),
                    action,
                  ],
                );
          final moversHeader = heading(movers, view);
          final topHeader = heading(positions, all);
          if (isWide && width >= 1000) {
            return Column(
              children: [
                CntEqualHeightRow(
                  gap: CntSpace.x8,
                  children: [moversHeader, topHeader],
                ),
                rows([gainers, losers, top]),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              moversHeader,
              if (width >= 500)
                rows([gainers, losers])
              else ...[
                ...gainers,
                const SizedBox(height: CntSpace.x4),
                ...losers,
              ],
              const CntDivider(gap: CntSpace.x6),
              topHeader,
              ...top,
            ],
          );
        },
      ),
    );
  }
}

String _positionPath(String ticker) =>
    '${AppDestination.ativos.path}?ticker=${Uri.encodeComponent(ticker)}';

class _MoverItemTile extends StatelessWidget {
  const _MoverItemTile({required this.asset});

  final PortfolioAssetEntity asset;

  @override
  Widget build(BuildContext context) {
    return CntDataRow(
      inset: CntSpace.x3,
      onTap: () => context.go(_positionPath(asset.ticker)),
      child: CntRecord(
        minInlineWidth: 218,
        leading: CntAssetMonogram(
          ticker: asset.ticker,
          brandCode: asset.brandCode,
          accentColor: context.cnt.assetClassColor(asset.assetClass.label),
          size: CntSize.controlSm,
        ),
        title: Text(asset.ticker),
        subtitle: asset.sector.isEmpty
            ? null
            : Text(asset.sector, maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: CntDelta(asset.effectiveDailyChangePct),
      ),
    );
  }
}

class _PositionRows extends StatelessWidget {
  const _PositionRows();
  @override
  Widget build(BuildContext context) =>
      const CntShapedSkeleton.table(columns: [1, 4, 2], rows: 5);
}

class _TopPositionRow extends StatelessWidget {
  const _TopPositionRow({required this.asset});

  final PortfolioAssetEntity asset;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return CntDataRow(
      inset: CntSpace.x3,
      onTap: () => context.go(_positionPath(asset.ticker)),
      child: LayoutBuilder(
        builder: (context, box) {
          final compact =
              box.maxWidth < 420 * MediaQuery.textScalerOf(context).scale(1);
          return CntRecord(
            leading: CntAssetMonogram(
              ticker: asset.ticker,
              brandCode: asset.brandCode,
              accentColor: c.assetClassColor(asset.assetClass.label),
              size: CntSize.logoMd,
            ),
            title: Wrap(
              spacing: CntSpace.x1_5,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(asset.ticker),
                CntMaskedValue(
                  CntFormat.percent(asset.weightPct, decimals: 1),
                  placeholder: '•••••%',
                  style: t.micro,
                ),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(asset.name, maxLines: 2, overflow: TextOverflow.ellipsis),
                if (compact)
                  PositionSparkline(asset: asset, width: 44, hideMissing: true),
              ],
            ),
            trailing: Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: CntSpace.x3,
              children: [
                if (!compact) PositionSparkline(asset: asset, width: 44),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: CntSpace.x0_5,
                  children: [
                    CntAmount(asset.balanceBrl, size: CntAmountSize.body),
                    CntDelta(asset.profitPct, private: true),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
