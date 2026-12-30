part of 'fire_simulator_page.dart';

class _FireMagicNumbers extends StatelessWidget {
  const _FireMagicNumbers(
    this.positions, {
    required this.loading,
    required this.masked,
  });

  final List<MagicNumberPosition> positions;
  final bool loading, masked;

  /// A menor largura do cartão, a mesma da coluna lateral, e a divisão em quatro
  /// de `padroes.md` 1.1.
  static const _minCard = CntPageScaffold.asideMin;
  static const _maxColumns = 4;

  @override
  Widget build(BuildContext context) => CntSectionCard(
    embedded: true,
    title: CntTerm.cotasMaisUma.label,
    action: CntButton.ghost(
      label: 'Como funciona',
      icon: LucideIcons.circleQuestionMark,
      size: CntControlSize.sm,
      onPressed: () => showCntTermHelp(context, CntTerm.cotasMaisUma),
    ),
    child: loading
        ? const CntAreaSkeleton.custom(
            label: 'Carregando os ativos com proventos',
            child: CntFlowGrid(
              minItemWidth: _minCard,
              maxColumns: _maxColumns,
              gap: CntSpace.x3,
              rowGap: CntSpace.x3,
              children: [_MagicBones(), _MagicBones(), _MagicBones()],
            ),
          )
        : positions.isEmpty
        ? const CntEmptyState(
            kind: CntEmptyKind.unavailable,
            title: 'Faltam ativos com proventos',
            message: 'O cálculo precisa do histórico de pagamentos ou do DY.',
          )
        : LayoutBuilder(
            builder: (context, box) => CntFlowGrid(
              minItemWidth: _minCard,
              // Cinco cartões ficam em 3 + 2, e não em 4 + 1.
              maxColumns: cntEvenColumns(
                positions.length,
                CntFlowGrid.columnsFor(
                  box.maxWidth,
                  minItemWidth: MediaQuery.textScalerOf(context)
                      .scale(_minCard),
                  gap: CntSpace.x3,
                  maxColumns: _maxColumns,
                ),
              ),
              gap: CntSpace.x3,
              rowGap: CntSpace.x3,
              children: [
                for (final position in positions)
                  _MagicCard(
                    position,
                    masked: masked,
                    key: ValueKey(position.asset.id),
                  ),
              ],
            ),
          ),
  );
}

class _MagicBones extends StatelessWidget {
  const _MagicBones();

  @override
  Widget build(BuildContext context) => const CntCardSurface(
    tone: CntCardTone.inset,
    padding: EdgeInsets.all(CntSpace.x4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CntSpace.x3,
      children: [
        CntBone(.5, CntSize.logoMd),
        CntBone(1, CntSize.progress),
        CntBone(.8, CntSpace.x4),
      ],
    ),
  );
}

class _MagicCard extends StatelessWidget {
  const _MagicCard(this.position, {super.key, required this.masked});

  final MagicNumberPosition position;

  /// Some a quantidade e a proporção, que diria quantas cotas a pessoa tem.
  final bool masked;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final MagicNumberPosition(
      asset: a,
      :units,
      :known,
      :reached,
      missingUnits: missing,
    ) = position;
    String terms(String income) => [
      'DY ${CntFormat.percent(a.dy12m!)}',
      '$income por ano, estimado',
      if (a.pricing?['asOf'] case final Object day)
        'preço de ${CntFormat.dateBr(day)}',
    ].join(' · ');
    return CntCardSurface(
      tone: CntCardTone.inset,
      padding: const EdgeInsets.all(CntSpace.x4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x3,
        children: [
          Row(
            spacing: CntSpace.x2,
            children: [
              Expanded(
                child: CntAssetCell(
                  ticker: a.ticker,
                  name: a.name == a.ticker ? null : a.name,
                  brandCode: a.brandCode,
                  accentColor: context.cnt.assetClassColor(a.assetClass.label),
                ),
              ),
              if (known && !masked)
                CntBadge(
                  reached
                      ? 'Alcançado'
                      : '${missing == 1 ? 'Falta' : 'Faltam'} ${CntFormat.plural(missing, 'cota', 'cotas')}',
                  tone: reached ? CntTone.positive : CntTone.neutral,
                ),
            ],
          ),
          if (known && masked)
            Semantics(
              label: 'Quantidade oculta, de $units cotas',
              excludeSemantics: true,
              child: CntProgress(
                0,
                label: '••• cotas de $units',
                detail: const Text('•••%'),
              ),
            )
          else if (known)
            CntProgress(
              position.progress,
              label:
                  '${CntFormat.plural(a.quantity.floor(), 'cota', 'cotas')} de $units',
              detail: Text(
                CntFormat.percent(
                  position.progress * 100,
                  decimals: 0,
                  showPlusSign: false,
                ),
              ),
              tone: reached ? CntTone.positive : CntTone.brand,
            ),
          if (!known)
            Text('DY ou preço indisponível', style: t.caption)
          else if (masked)
            Text.rich(
              maskedSpan(terms(r'R$ •••'), t.caption),
              semanticsLabel: terms(maskedValueLabel),
            )
          else
            Text(
              terms(CntFormat.brl(position.yearlyIncomeBrl)),
              style: t.caption,
            ),
          if (!known)
            Text(
              'Falta o período dos proventos para calcular',
              style: t.caption,
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: CntButton.ghost(
              label: 'Registrar compra',
              icon: LucideIcons.plus,
              size: CntControlSize.sm,
              onPressed: () => context.read<AssetDestinations>().compose(
                context,
                initialTicker: a.ticker,
                initialAssetClass: a.assetClass,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
