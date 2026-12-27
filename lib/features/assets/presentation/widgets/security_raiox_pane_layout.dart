part of 'security_raiox_pane.dart';

String _missingAnalysis(List<String> missing) {
  const lead = 'Ainda não dá para analisar este ativo.';
  if (missing.isEmpty) return lead;
  final last = missing.last;
  final list = missing.length == 1
      ? last
      : '${missing.take(missing.length - 1).join(', ')} e $last';
  return '$lead ${missing.length == 1 ? 'Falta' : 'Faltam'}: $list.';
}

extension _Layout on _SecurityRaioXPaneState {
  Widget _buildPane(BuildContext context, SecurityAssessment analysis) {
    final c = context.cnt;
    final asset = widget.asset;
    final profile = asset.effectiveDisplayProfile;
    final classColor =
        CntColors.assetClassColors[asset.assetClass.label] ?? c.primary;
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
    final scoreColor = checklist == null
        ? c.textSecondary
        : checklist.score >= 82
        ? c.positive
        : checklist.score >= 62
        ? c.info
        : c.warning;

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
    final dailyChange = asset.dailyChangePct;
    final curveBadge = _formatCurveBadge(asset);

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showBackHeader) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(LucideIcons.arrowLeft, size: 16),
              label: const Text('Voltar'),
            ),
          ),
          const SizedBox(height: 8),
        ],
        CntCardSurface(
          padding: EdgeInsets.all(context.cntDensity.compact ? 12 : 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // HEADER
              Wrap(
                spacing: 16,
                runSpacing: 12,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CntAssetMonogram(
                        ticker: asset.ticker,
                        brandCode: asset.brandCode,
                        accentColor: classColor,
                        size: 46,
                      ),
                      const SizedBox(width: 14),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 2,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  asset.ticker,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: c.textPrimary,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                Text(
                                  [
                                    '·',
                                    asset.assetClass.label,
                                    if (asset.sector !=
                                            asset.assetClass.label &&
                                        asset.sector.isNotEmpty) ...[
                                      '·',
                                      asset.sector,
                                    ],
                                  ].join(' '),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: c.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              asset.name,
                              style: TextStyle(
                                fontSize: 13,
                                color: c.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                if (profile.hasUnitPrice)
                                  Text(
                                    price == null
                                        ? '—'
                                        : profile.isTreasury
                                        ? 'PU ${_formatNative(asset, price)}'
                                        : _formatNative(asset, price),
                                    style: context.cntText.kpiValueSm.copyWith(
                                      fontSize: 20,
                                    ),
                                  ),
                                if (profile.hasDailyChange &&
                                    !widget.marketOnly &&
                                    dailyChange != null)
                                  CntMetricChange(
                                    change: dailyChange,
                                    child: Text(
                                      AppFormatters.percent(dailyChange),
                                      key: const Key(
                                        'raiox_header_daily_change',
                                      ),
                                    ),
                                  ),
                                if (asset.currency == CurrencyCode.usd &&
                                    asset.fxRate > 0)
                                  Text(
                                    '· USD/BRL ${CntFormat.decimal(asset.fxRate)}',
                                    style: CntTheme.monoNum(
                                      fontSize: 12,
                                      color: c.textSecondary,
                                    ),
                                  ),
                                if (profile.isFixedIncome)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: c.primarySoft,
                                      borderRadius: CntRadius.controls,
                                      border: Border.all(
                                        color: c.primary.withValues(
                                          alpha: 0.35,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      curveBadge,
                                      style: CntTheme.monoNum(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: c.primary,
                                      ),
                                    ),
                                  ),
                                if (profile.hasScore && checklist != null)
                                  Text(
                                    '· Score ${checklist.score}/100 (${checklist.label})',
                                    style: CntTheme.monoNum(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: scoreColor,
                                    ),
                                  ),
                                if (profile.hasDividends && asset.dy12m != null)
                                  Text(
                                    '· Rend. 12m: ${CntFormat.percent(asset.dy12m!, decimals: 2)}',
                                    style: CntTheme.monoNum(
                                      fontSize: 12,
                                      color: c.textSecondary,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  CntActionGroup(
                    primary: FilledButton.icon(
                      onPressed: () => QuickComposerSheet.show(
                        context,
                        initialTicker: asset.ticker,
                        initialAssetClass: asset.assetClass,
                      ),
                      icon: const Icon(LucideIcons.plus),
                      label: const Text('Registrar'),
                    ),
                    secondary: [
                      if (profile.isFixedIncome || profile.isTreasury)
                        OutlinedButton.icon(
                          key: const Key('configure_valuation_button'),
                          onPressed: () => _openValuationEditor(context, asset),
                          icon: const Icon(
                            LucideIcons.slidersHorizontal,
                            size: 15,
                          ),
                          label: Text(
                            profile.isFixedIncome
                                ? 'Configurar curva'
                                : 'Curva ou saldo',
                          ),
                        ),
                      if (profile.hasLiveChart)
                        OutlinedButton.icon(
                          onPressed:
                              widget.onChart ??
                              () {
                                CntHaptics.light();
                                context.go(
                                  '${AppDestination.mercado.path}?symbol=${Uri.encodeComponent(asset.ticker)}',
                                );
                              },
                          icon: const Icon(
                            LucideIcons.chartCandlestick,
                            size: 15,
                          ),
                          label: const Text('Ver gráfico'),
                        ),
                      if (profile.hasUnitPrice)
                        OutlinedButton.icon(
                          onPressed:
                              widget.onAlert ??
                              () {
                                CntHaptics.light();
                                context.go(
                                  '${AppDestination.explorar.path}?tab=alertas&ticker=${Uri.encodeComponent(asset.ticker)}',
                                );
                              },
                          icon: const Icon(LucideIcons.bell),
                          label: const Text('Alerta'),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // OWNED POSITION STRIP
              if (!widget.marketOnly && asset.pricing != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    asset.pricingLabel,
                    style: context.cntText.label.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                ),
              if (privatePosition)
                const CntNotice(
                  type: CntNoticeType.info,
                  message:
                      'Posição e resultados ocultos pelo modo de privacidade.',
                )
              else if (!widget.marketOnly && asset.hasPricingGap)
                CntNotice(
                  type: CntNoticeType.info,
                  message: [
                    'Quantidade: ${asset.quantity}',
                    if (asset.referenceBrl case final value?)
                      asset.lacksValuation
                          ? 'Custo: ${AppFormatters.brl(value)}'
                          : 'Saldo: ${AppFormatters.brl(value)}',
                    if (asset.profitabilityPct case final result?)
                      'Rentabilidade: ${AppFormatters.percent(result)}',
                  ].join(' · '),
                )
              else if (!widget.marketOnly)
                _OwnedPositionStrip(asset)
              else
                Text(
                  'Consulta de mercado · Sem posição na carteira',
                  style: context.cntText.label.copyWith(color: c.textSecondary),
                ),
              const SizedBox(height: 18),

              // SUB-TABS
              CntUnderlineTabs<_RaioXTab>(
                selected: effectiveSubTab,
                onChanged: (tab) => _updateView(() => _subTab = tab),
                items: availableTabs,
                expand: false,
              ),
              const SizedBox(height: 18),

              if (_failed)
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    const Text('Não foi possível atualizar o perfil.'),
                    TextButton(
                      onPressed: () =>
                          _bloc.add(ProfileRequested(widget.asset)),
                      child: const Text('Tentar novamente'),
                    ),
                  ],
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
                CntNotice(
                  type: CntNoticeType.info,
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
                  profile.hasMultiples)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _SecurityIndicators(
                      asset: asset,
                      isFii: isFii,
                      profile: _marketProfile,
                      dy: dy,
                      pending: _pending,
                    ),
                    const SizedBox(height: 16),
                    if (profile.profileKind == 'equities_br')
                      CvmFinancialsSection(ticker: asset.ticker),
                  ],
                )
              else if (privatePosition)
                const CntNotice(
                  type: CntNoticeType.info,
                  message: 'Histórico oculto pelo modo de privacidade.',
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

    if (widget.embedInDrawer) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
        child: content,
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: content,
    );
  }
}
