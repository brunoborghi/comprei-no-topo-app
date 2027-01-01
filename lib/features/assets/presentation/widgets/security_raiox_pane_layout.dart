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

/// Sem negócio a analisar nem compra a ler nas velas, não há visão.
bool _hasLens(PortfolioAssetEntity asset) {
  final profile = asset.effectiveDisplayProfile;
  return !profile.isFixedIncome && !profile.isTreasury && !profile.isCrypto;
}

/// Ação negociada na B3: tem demonstrativos, controle e agenda de resultados.
bool _isB3Stock(PortfolioAssetEntity asset) =>
    asset.effectiveDisplayProfile.profileKind == 'equities_br';

/// A B3 lista opções de ações e de ETFs. Se o ativo tem, a leitura diz.
bool _mayHaveOptions(PortfolioAssetEntity asset) =>
    _isB3Stock(asset) ||
    (asset.assetClass == AssetClass.etfs && asset.currency == CurrencyCode.brl);

extension _Layout on _SecurityRaioXPaneState {
  Widget _buildPane(
    BuildContext context,
    SecurityProfileState state,
    TickerFundamentalsState indicators,
  ) {
    final asset = widget.asset, analysis = state.assessment;
    final privatePosition =
        !widget.marketOnly && context.select((PrivacyCubit c) => c.state);
    final checks = analysis.checklist, valuation = analysis.valuation;
    final dy = analysis.dy;
    final checklist =
        context.settings.fundamentalsEnabled &&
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
    final report = context.select<PortfolioFeed, ReturnReport?>(
      (feed) => feed.state.snapshot.returnReport,
    );
    final data = _RaioXData(
      asset: asset,
      profile: state,
      indicators: indicators,
      checklist: checklist,
      transactions: transactions,
      report: report,
      masked: privatePosition,
      marketOnly: widget.marketOnly,
      onRetry: _retry,
      onRetryIndicators: _loadIndicators,
    );
    // Sem preço, o cabeçalho já mostra a falha e a nova tentativa.
    final outdated =
        state.failure != null &&
        (analysis.price != null || !asset.effectiveDisplayProfile.hasUnitPrice);

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showBackHeader)
          Padding(
            padding: const EdgeInsets.only(bottom: CntSpace.x2),
            child: CntArrangeInert(
              child: CntBreadcrumbs(
                path: [_originLabel(context), asset.ticker],
                onNavigate: (_) => Navigator.of(context).pop(),
              ),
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
              CntArrangeInert(
                child: _SecurityHeader(
                  asset: asset,
                  price: analysis.price,
                  dividendYield: data.indicator(
                    FundamentalKey.dividendYieldPct,
                    asset.dy12m,
                  ),
                  market: state.profile,
                  pending: state.loading,
                  failed: data.failed,
                  onRetry: data.onRetry,
                  marketOnly: widget.marketOnly,
                  checklist: checklist,
                  // Só com posição, e com saldo a comparar com o topo dela.
                  lead:
                      widget.marketOnly ||
                          asset.quantity <= 0 ||
                          asset.hasPricingGap
                      ? null
                      : _PositionLead(asset: asset, report: report),
                ),
              ),
              if (outdated)
                CntArrangeInert(
                  child: CntNotice(
                    type: CntNoticeType.warning,
                    message: 'Não foi possível atualizar o perfil deste ativo.',
                    action: CntButton.ghost(
                      label: 'Tentar de novo',
                      size: CntControlSize.sm,
                      onPressed: data.onRetry,
                    ),
                  ),
                ),
              // Fora da carteira, o achado não é desta tela.
              if (!widget.marketOnly)
                for (final finding in CntInsightSignals.ofAsset(
                  context,
                  asset.ticker,
                ))
                  CntArrangeInert(
                    key: ValueKey(finding.id),
                    child: CntNotice(
                      type: finding.attention
                          ? CntNoticeType.warning
                          : CntNoticeType.info,
                      message: finding.textIn(CntVoice.of(context)),
                      size: CntNoticeSize.sm,
                    ),
                  ),
              CntArrangeInert(child: _actions(context, asset)),
              const CntDivider(),
              if (widget.marketOnly)
                Text(
                  'Consulta de mercado · Sem posição na carteira',
                  style: context.cntText.caption.copyWith(
                    color: context.cnt.textSecondary,
                  ),
                )
              else
                CntArrangeInert(
                  child: _OwnedPosition(
                    asset,
                    masked: privatePosition,
                    report: report,
                    transactions: transactions,
                    // Com visão, o gráfico e as compras ficam na aba do preço.
                    summit: !_hasLens(asset),
                    rangeShown: data.rangeShown,
                  ),
                ),
              _RaioXBody(
                data,
                createStatements: widget.statements,
                benchmark: widget.benchmark,
                onDesiredYield: (dy) => _bloc.add(DesiredYieldChanged(dy)),
                opened: _tab,
              ),
            ],
          ),
        ),
      ],
    );

    final margin = widget.embedInDrawer
        ? const EdgeInsets.only(bottom: CntSpace.x3)
        : const EdgeInsets.all(CntSpace.x4);
    return PurchaseReadingHost(
      ticker: asset.ticker,
      transactions: transactions,
      listed: asset.effectiveDisplayProfile.hasLiveChart,
      load: widget.candles,
      child: _RaioXArrange(
        tab: _tab,
        lens: _hasLens(asset),
        panel: widget.embedInDrawer,
        child: CustomScrollView(
          slivers: [
            CntNoticeSliver(
              padding: margin.copyWith(
                bottom: widget.embedInDrawer ? CntSpace.x3 : 0,
              ),
              child: CntArrangeInert(
                child: CntOfflineNotice(onRetry: data.onRetry),
              ),
            ),
            SliverPadding(
              padding: margin,
              sliver: SliverToBoxAdapter(child: content),
            ),
          ],
        ),
      ),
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
      leaveTo(
        GoRouter.of(context),
        '${AppDestination.mercado.path}?symbol=${Uri.encodeComponent(asset.ticker)}',
      );
    }

    void alert() {
      final open = widget.onAlert;
      if (open != null) return open();
      leaveTo(
        GoRouter.of(context),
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
    final statement = asset.assetClass == AssetClass.previdenciaOutros
        ? context.read<AssetDestinations?>()?.planStatement
        : null;
    // Em cotas, só o extrato muda o plano: a API recusa lançamento, saldo e
    // curva informados à mão.
    if (statement != null && asset.controlledByPlan) {
      return CntActionGroup(
        primary: CntButton(
          key: const Key('plan_statement_button'),
          label: 'Enviar extrato',
          icon: CntIcons.upload,
          onPressed: () => statement(context),
        ),
        secondary: const [],
      );
    }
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
            label: 'Ver no Mercado',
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
        if (statement != null)
          CntButton.secondary(
            key: const Key('plan_statement_button'),
            label: 'Enviar extrato',
            icon: CntIcons.upload,
            onPressed: () => statement(context),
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

/// O modo Organizar do Raio-X, dentro do painel ou da página dele. Arruma os
/// blocos da aba aberta e a ordem das abas.
class _RaioXArrange extends StatelessWidget {
  const _RaioXArrange({
    required this.tab,
    required this.lens,
    required this.panel,
    required this.child,
  });

  /// Nula antes do primeiro quadro.
  final ValueNotifier<String?> tab;
  final bool lens;

  /// Falso na página do celular, que é a tela à vista.
  final bool panel;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final arranging = context.select<ArrangeHub?, bool>(
      (hub) => hub?.state.active ?? false,
    );
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      // No modo, Esc larga o bloco ou sai do modo, e não fecha o painel.
      onKeyEvent: (_, event) =>
          arranging && event.logicalKey == LogicalKeyboardKey.escape
          ? KeyEventResult.handled
          : KeyEventResult.ignored,
      child: ValueListenableBuilder(
        valueListenable: tab,
        builder: (_, tab, child) => CntArrangeHost(
          surface: RaioXSurfaces.of(tab ?? RaioXTabId.moves, lens: lens),
          panel: panel,
          child: child!,
        ),
        child: child,
      ),
    );
  }
}

/// A entrada do modo no painel. A do cabeçalho do app é da tela de trás. Como
/// lá, não aparece no celular nem com um dos dois no modo.
class _ArrangeEntry extends StatelessWidget {
  const _ArrangeEntry();

  static bool fits(BuildContext context) =>
      context.select<ArrangeHub?, bool>(
        (hub) => hub != null && hub.state.panel != null && !hub.state.active,
      ) &&
      CntLayoutForm.forWidth(MediaQuery.sizeOf(context).width) ==
          CntLayoutForm.large;

  @override
  Widget build(BuildContext context) => CntIconButton(
    icon: LucideIcons.layoutDashboard,
    tooltip: 'Organizar o Raio-X',
    onPressed: () => context.read<ArrangeHub>().state.panel?.start(),
  );
}

/// O ativo, o preço de agora e onde ele está na faixa de 52 semanas.
class _SecurityHeader extends StatelessWidget {
  const _SecurityHeader({
    required this.asset,
    required this.price,
    required this.dividendYield,
    required this.market,
    required this.pending,
    required this.failed,
    required this.onRetry,
    required this.marketOnly,
    required this.checklist,
    this.lead,
  });

  final PortfolioAssetEntity asset;
  final double? price;

  /// O mesmo DY dos blocos abaixo.
  final double? dividendYield;
  final DynamicAssetProfileEntity? market;

  /// Sem [market]: a consulta está em curso ou falhou.
  final bool pending, failed, marketOnly;
  final VoidCallback onRetry;
  final _ChecklistResult? checklist;

  /// A frase de abertura, entre o nome do ativo e o preço.
  final Widget? lead;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final profile = asset.effectiveDisplayProfile;
    final market = this.market, checklist = this.checklist;
    final daily = asset.dailyChangePct;
    final low = market?.fiftyTwoWeekLow, high = market?.fiftyTwoWeekHigh;
    final ranged = low != null && high != null && low < high;
    final trend = market?.sparkline ?? const <double>[];
    // Sem fundamentos, sobra uma visão só: não há o que trocar.
    final fundamentals = context.settings.fundamentalsEnabled;
    final lens = _hasLens(asset) && fundamentals;
    final arrange = _ArrangeEntry.fits(context);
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
        )
      else if (profile.hasScore && fundamentals && pending && !marketOnly)
        const CntSkeleton(width: _scoreWidth, height: CntSpace.x6),
      if (dividendYield case final dy?
          when profile.hasDividends && asset.dy12m != null)
        CntBadge(
          'DY ${CntFormat.percent(dy)}',
          variant: CntBadgeVariant.outline,
        ),
      if (asset.currency == CurrencyCode.usd && asset.fxRate > 0)
        CntBadge(
          'USD/BRL ${CntFormat.decimal(asset.fxRate)}',
          variant: CntBadgeVariant.outline,
        ),
      if (_isB3Stock(asset)) ?nextEarningsSlot(asset.ticker),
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
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
                        if (arrange) const _ArrangeEntry(),
                      ],
                    ),
                    if (lens && !lensBeside) const CntLensSwitch(),
                  ],
                );
              },
            ),
            ?lead,
          ],
        ),
        if (profile.hasUnitPrice && price == null && failed)
          CntLoadFailure(
            subject: 'o preço',
            size: CntStateSize.inline,
            onRetry: onRetry,
          )
        else if (profile.hasUnitPrice)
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
                loading: pending && price == null,
              ),
              ?change,
              ?_freshness(),
            ],
          )
        else
          ?_freshness(),
        Wrap(spacing: CntSpace.x2, runSpacing: CntSpace.x2, children: badges),
        if (ranged || (pending && profile.hasLiveChart))
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x1,
            children: [
              Text('Faixa de 52 semanas', style: t.label),
              CntRangeBar(
                loading: !ranged,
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

  /// Largura do selo da nota enquanto o perfil não chega.
  static const _scoreWidth = 120.0;

  /// `pricingLabel` termina na moeda do saldo, sempre o real. Aqui o texto fica
  /// ao lado do preço, que pode estar em dólar.
  String get _priceLabel {
    final label = asset.pricingLabel, code = CurrencyCode.brl.code;
    return asset.currency == CurrencyCode.brl || !label.endsWith(code)
        ? label
        : label.substring(0, label.length - code.length) + asset.currency.code;
  }

  /// O horário acompanha o preço mostrado: o da avaliação da carteira ou, sem
  /// ela, o do perfil de mercado.
  CntFreshness? _freshness() {
    if (!marketOnly && asset.pricing != null) {
      return CntFreshness.delayed(_priceLabel);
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
