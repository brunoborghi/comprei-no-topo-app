part of 'security_raiox_pane.dart';

String _missingAnalysis(List<String> missing) {
  if (missing.isEmpty) return 'Faltam dados deste ativo.';
  final last = missing.last;
  final list = missing.length == 1
      ? last
      : '${missing.take(missing.length - 1).join(', ')} e $last';
  return '${missing.length == 1 ? 'Falta' : 'Faltam'}: $list.';
}

CntCurrency _currencyOf(PortfolioAssetEntity asset) =>
    asset.currency == CurrencyCode.usd ? CntCurrency.usd : CntCurrency.brl;

extension _Layout on _SecurityRaioXPaneState {
  Widget _buildPane(BuildContext context, SecurityAssessment analysis) {
    final asset = widget.asset;
    final profile = asset.effectiveDisplayProfile;
    final isFii = profile.isFii;

    final price = analysis.price,
        dy = analysis.dy,
        lpa = analysis.lpa,
        vpa = analysis.vpa,
        avgDps5y = analysis.avgDps5y;
    final valuation = analysis.valuation;
    final privatePosition =
        !widget.marketOnly && context.select((PrivacyCubit c) => c.state);
    final checks = analysis.checklist;
    final checklist =
        !privatePosition &&
            !widget.marketOnly &&
            checks != null &&
            valuation != null &&
            dy != null
        ? _buildChecklist(asset, valuation, dy, checks)
        : null;

    final transactions = context
        .select<PortfolioFeed, List<PortfolioTransactionEntity>>(
          (b) => b.state.snapshot.transactions
              .where(
                (tx) =>
                    (tx.ticker ?? '').toUpperCase() ==
                    asset.ticker.toUpperCase(),
              )
              .toList(),
        );

    final hasStatements = profile.profileKind == 'equities_br';
    final availableTabs = <({_RaioXTab id, String label, int? count})>[
      if (profile.hasValuation)
        (id: _RaioXTab.valuation, label: 'Análise', count: null),
      if (profile.hasMultiples)
        (
          id: _RaioXTab.indicadores,
          // Only Brazilian companies bring statements next to the multiples.
          label: hasStatements ? 'Resultados' : 'Indicadores',
          count: null,
        ),
      (
        id: _RaioXTab.proventos,
        label: 'Movimentações',
        count: transactions.length,
      ),
    ];

    final hasAnalysis =
        _pending ||
        valuation != null &&
            (checklist != null ||
                (widget.marketOnly || privatePosition) &&
                    (avgDps5y != null || (lpa != null && vpa != null)));
    final fundamentals = _marketProfile?.fundamentals;
    bool hasContent(_RaioXTab tab) => switch (tab) {
      _RaioXTab.valuation => hasAnalysis,
      _RaioXTab.indicadores =>
        hasStatements ||
            dy != null ||
            fundamentals?.pvp != null ||
            fundamentals?.pl != null ||
            fundamentals?.roePct != null,
      _RaioXTab.proventos => !privatePosition && transactions.isNotEmpty,
    };
    // Until the person picks a tab, open the first one that has something.
    final tabs = availableTabs.map((t) => t.id);
    final effectiveSubTab = tabs.contains(_subTab)
        ? _subTab!
        : tabs.firstWhere(hasContent, orElse: () => tabs.first);

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showBackHeader)
          Padding(
            padding: const EdgeInsets.only(bottom: CntSpace.x2),
            child: CntBreadcrumbs(
              path: [_originLabel(context), asset.ticker],
              onNavigate: (_) => Navigator.of(context).pop(),
            ),
          ),
        CntCardSurface(
          padding: EdgeInsets.all(
            context.cntDensity.compact ? CntSpace.x3 : CntSpace.x4,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x5,
            children: [
              _SecurityHeader(
                asset: asset,
                price: price,
                market: _marketProfile,
                pending: _pending,
                marketOnly: widget.marketOnly,
                checklist: checklist,
              ),
              _actions(context, asset),
              const CntDivider(),
              if (widget.marketOnly)
                Text(
                  'Consulta de mercado · Sem posição na carteira',
                  style: context.cntText.caption.copyWith(
                    color: context.cnt.textSecondary,
                  ),
                )
              else
                _OwnedPosition(
                  asset,
                  masked: privatePosition,
                  report: context.select<PortfolioFeed, ReturnReport?>(
                    (feed) => feed.state.snapshot.returnReport,
                  ),
                  transactions: transactions,
                  // O cabeçalho já mostra a faixa quando o perfil a traz.
                  rangeShown:
                      _marketProfile?.fiftyTwoWeekLow != null &&
                      _marketProfile?.fiftyTwoWeekHigh != null,
                ),
              CntUnderlineTabs<_RaioXTab>(
                selected: effectiveSubTab,
                onChanged: (tab) => _updateView(() => _subTab = tab),
                items: availableTabs,
                expand: false,
              ),
              if (_failed)
                CntNotice(
                  type: CntNoticeType.warning,
                  message: 'Não foi possível atualizar o perfil deste ativo.',
                  action: CntButton.ghost(
                    label: 'Tentar de novo',
                    size: CntControlSize.sm,
                    onPressed: () => _bloc.add(ProfileRequested(widget.asset)),
                  ),
                ),
              if (effectiveSubTab == _RaioXTab.valuation && hasAnalysis)
                _buildValuationTab(
                  context,
                  asset: asset,
                  valuation: valuation,
                  checklist: checklist,
                  isFii: isFii,
                  price: price,
                  vpa: vpa,
                  avgDps5y: avgDps5y,
                )
              else if (effectiveSubTab == _RaioXTab.valuation &&
                  profile.hasValuation)
                CntEmptyState(
                  kind: CntEmptyKind.unavailable,
                  title: 'Ainda não dá para analisar este ativo',
                  message: _missingAnalysis([
                    if (price == null) 'preço atual',
                    if (lpa == null && !isFii) 'lucro por ação',
                    if (vpa == null)
                      isFii
                          ? 'valor patrimonial por cota'
                          : 'patrimônio por ação',
                    if (avgDps5y == null) 'proventos dos últimos 5 anos',
                    if (dy == null) 'rendimento em 12 meses',
                  ]),
                )
              else if (effectiveSubTab == _RaioXTab.indicadores &&
                  profile.hasMultiples) ...[
                _SecurityIndicators(
                  asset: asset,
                  isFii: isFii,
                  hasStatements: hasStatements,
                  profile: _marketProfile,
                  dy: dy,
                  pending: _pending,
                ),
                if (hasStatements) CvmFinancialsSection(ticker: asset.ticker),
              ] else if (privatePosition)
                CntEmptyState(
                  kind: CntEmptyKind.masked,
                  title: 'Histórico oculto',
                  message: 'Mostre os valores para ver as movimentações.',
                  onAction: () => context.read<PrivacyCubit>().setMasked(false),
                )
              else
                _SecurityIncome(
                  dpsSeries: _marketProfile?.annualDps5y ?? const <double>[],
                  pending: _pending,
                  asset: asset,
                  transactions: transactions,
                  showDividendChart: profile.hasDividends,
                ),
            ],
          ),
        ),
      ],
    );

    return SingleChildScrollView(
      padding: widget.embedInDrawer
          ? const EdgeInsets.only(bottom: CntSpace.x3)
          : const EdgeInsets.all(CntSpace.x4),
      child: content,
    );
  }

  /// A página cheia pode ter sido aberta de qualquer tela.
  static String _originLabel(BuildContext context) {
    final path = GoRouter.maybeOf(context)
        ?.routerDelegate
        .currentConfiguration
        .uri
        .path;
    return AppDestination.values
        .firstWhere(
          (page) => path == page.path,
          orElse: () => AppDestination.ativos,
        )
        .label;
  }

  Widget _actions(BuildContext context, PortfolioAssetEntity asset) {
    final profile = asset.effectiveDisplayProfile;
    final curve = profile.isFixedIncome || profile.isTreasury;
    void chart() {
      final open = widget.onChart;
      if (open != null) return open();
      CntHaptics.light();
      context.go(
        '${AppDestination.mercado.path}?symbol=${Uri.encodeComponent(asset.ticker)}',
      );
    }

    void alert() {
      final open = widget.onAlert;
      if (open != null) return open();
      CntHaptics.light();
      context.go(
        '${AppDestination.explorar.path}?tab=alertas&ticker=${Uri.encodeComponent(asset.ticker)}',
      );
    }

    final curveLabel = profile.isFixedIncome
        ? 'Configurar curva'
        : 'Informar saldo';
    final more = {
      if (curve && profile.hasLiveChart) _RaioXAction.curve: curveLabel,
      if (profile.hasUnitPrice) _RaioXAction.alert: 'Criar alerta de preço',
    };
    return CntActionGroup(
      primary: CntButton(
        label: 'Registrar',
        icon: CntIcons.register,
        onPressed: () => QuickComposerSheet.show(
          context,
          initialTicker: asset.ticker,
          initialAssetClass: asset.assetClass,
        ),
      ),
      secondary: [
        if (profile.hasLiveChart)
          CntButton.secondary(
            label: 'Ver gráfico',
            icon: LucideIcons.chartCandlestick,
            onPressed: chart,
          )
        else if (curve)
          CntButton.secondary(
            key: const Key('configure_valuation_button'),
            label: curveLabel,
            icon: CntIcons.edit,
            onPressed: () => _openValuationEditor(context, asset),
          ),
        if (more.isNotEmpty)
          CntActionMenu<_RaioXAction>(
            label: 'Mais ações de ${asset.ticker}',
            actions: more,
            icons: const {
              _RaioXAction.curve: CntIcons.edit,
              _RaioXAction.alert: LucideIcons.bell,
            },
            onSelected: (action) => switch (action) {
              _RaioXAction.curve => _openValuationEditor(context, asset),
              _RaioXAction.alert => alert(),
            },
          ),
      ],
    );
  }
}

enum _RaioXAction { curve, alert }

/// O ativo, o preço de agora e onde ele está na faixa de 52 semanas.
class _SecurityHeader extends StatelessWidget {
  const _SecurityHeader({
    required this.asset,
    required this.price,
    required this.market,
    required this.pending,
    required this.marketOnly,
    required this.checklist,
  });

  final PortfolioAssetEntity asset;
  final double? price;
  final DynamicAssetProfileEntity? market;
  final bool pending, marketOnly;
  final _ChecklistResult? checklist;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final profile = asset.effectiveDisplayProfile;
    final market = this.market, checklist = this.checklist;
    final daily = asset.dailyChangePct;
    final low = market?.fiftyTwoWeekLow, high = market?.fiftyTwoWeekHigh;
    final trend = market?.sparkline ?? const <double>[];
    // Sem negócio a analisar nem compra a ler nas velas, não há lente.
    final lens =
        !profile.isFixedIncome && !profile.isTreasury && !profile.isCrypto;
    final identity = CntAssetCell(
      ticker: asset.ticker,
      name: asset.name,
      brandCode: asset.brandCode,
      accentColor: c.assetClassColor(asset.assetClass.label),
      size: CntAssetCellSize.lg,
    );
    final spark = CntSparkline.hasData(trend)
        ? CntSparkline(values: trend, size: CntSparklineSize.header)
        : null;
    final badges = [
      CntBadge(asset.assetClass.label),
      if (asset.sector.isNotEmpty && asset.sector != asset.assetClass.label)
        CntBadge(asset.sector, variant: CntBadgeVariant.outline),
      if (profile.hasScore && checklist != null)
        CntBadge(
          'Nota ${checklist.score} · ${checklist.label}',
          tone: checklist.tone,
        ),
      if (profile.hasDividends && asset.dy12m != null)
        CntBadge(
          'Rendeu ${CntFormat.percent(asset.dy12m!)} em 12 meses',
          variant: CntBadgeVariant.outline,
        ),
      if (asset.currency == CurrencyCode.usd && asset.fxRate > 0)
        CntBadge(
          'USD/BRL ${CntFormat.decimal(asset.fxRate)}',
          variant: CntBadgeVariant.outline,
        ),
    ];
    final change = profile.hasDailyChange && !marketOnly && daily != null
        ? CntDelta(
            daily,
            key: const Key('raiox_header_daily_change'),
            variant: CntDeltaVariant.pill,
            period: 'hoje',
          )
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x3,
      children: [
        LayoutBuilder(
          builder: (context, box) {
            final scaler = MediaQuery.textScalerOf(context);
            final lensBeside = lens && box.maxWidth >= scaler.scale(480);
            final sparkBeside =
                spark != null &&
                box.maxWidth >= scaler.scale(lensBeside ? 600 : 420);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: CntSpace.x2,
              children: [
                Row(
                  spacing: CntSpace.x4,
                  children: [
                    Expanded(child: identity),
                    if (sparkBeside) spark,
                    if (lensBeside) const CntLensSwitch(),
                  ],
                ),
                if (lens && !lensBeside) const CntLensSwitch(),
              ],
            );
          },
        ),
        if (profile.hasUnitPrice)
          Wrap(
            spacing: CntSpace.x3,
            runSpacing: CntSpace.x1,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (profile.isTreasury) Text('PU', style: t.label),
              CntAmount(
                price,
                currency: _currencyOf(asset),
                masked: false,
                rolling: true,
              ),
              ?change,
              ?_freshness(),
            ],
          )
        else
          ?_freshness(),
        Wrap(spacing: CntSpace.x2, runSpacing: CntSpace.x2, children: badges),
        if (low != null && high != null && low < high)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x1,
            children: [
              Text('Faixa de 52 semanas', style: t.label),
              CntRangeBar(
                value: price,
                min: low,
                max: high,
                minName: 'mínimo de 52 semanas',
                maxName: 'máximo de 52 semanas',
                currency: _currencyOf(asset),
                marks: [
                  if (!marketOnly && profile.hasAvgPrice && asset.avgPrice > 0)
                    CntRangeMark('Preço médio', asset.avgPrice, private: true),
                ],
              ),
            ],
          ),
      ],
    );
  }

  /// O horário acompanha o preço mostrado: o da avaliação da carteira ou, sem
  /// ela, o do perfil de mercado.
  CntFreshness? _freshness() {
    if (!marketOnly && asset.pricing != null) {
      return CntFreshness.delayed(asset.pricingLabel);
    }
    final market = this.market;
    if (market == null || !market.priceAvailable || market.price != price) {
      return null;
    }
    final age = CntFormat.quoteAge(market.fetchedAt);
    final detail =
        '${CntFormat.dateTimeBr(market.fetchedAt)} · ${market.source}';
    return age == 'Agora'
        ? CntFreshness.live(detail: detail, revision: market.fetchedAt)
        : CntFreshness.delayed(age, detail: detail);
  }
}
