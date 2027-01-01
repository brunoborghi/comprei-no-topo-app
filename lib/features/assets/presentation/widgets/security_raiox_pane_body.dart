part of 'security_raiox_pane.dart';

/// O que as abas leem de um ativo.
class _RaioXData {
  const _RaioXData({
    required this.asset,
    required this.profile,
    required this.indicators,
    required this.checklist,
    required this.transactions,
    required this.report,
    required this.masked,
    required this.marketOnly,
    required this.onRetry,
    required this.onRetryIndicators,
    this.fund,
    this.fundPending = false,
  });

  /// Com a leitura do fundo, que chega depois e só existe em FII.
  _RaioXData withFund(FiiInsight? fund, {required bool pending}) => _RaioXData(
    asset: asset,
    profile: profile,
    indicators: indicators,
    checklist: checklist,
    transactions: transactions,
    report: report,
    masked: masked,
    marketOnly: marketOnly,
    onRetry: onRetry,
    onRetryIndicators: onRetryIndicators,
    fund: fund,
    fundPending: pending,
  );

  final PortfolioAssetEntity asset;
  final SecurityProfileState profile;
  final TickerFundamentalsState indicators;
  final _ChecklistResult? checklist;

  /// Só as do ativo.
  final List<PortfolioTransactionEntity> transactions;
  final ReturnReport? report;
  final bool masked, marketOnly;

  /// Pede o perfil de novo.
  final VoidCallback onRetry;

  /// Pede de novo só os indicadores.
  final VoidCallback onRetryIndicators;

  /// Indicadores, vacância e imóveis do fundo, que a seção dele mostra.
  final FiiInsight? fund;
  final bool fundPending;

  bool get pending => profile.loading;

  /// Algum indicador ainda pode mudar.
  bool get measuring =>
      pending ||
      indicators.loading ||
      fundPending &&
          (valuation.dividendYieldPct == null || valuation.vacancyPct == null);

  /// A leitura do ativo manda em todos os indicadores dela: o que ela não traz
  /// ou retém fica nulo. Sem ela, vale [fallback], do perfil ou da carteira.
  double? indicator(FundamentalKey key, double? fallback) =>
      switch (indicators.data) {
        null => fallback,
        final data when data.withheld(key) => null,
        final data => data.values[key],
      };

  FundValuation get valuation => FundValuation.of(
    reading: indicators.data,
    fund: fund,
    profileYieldPct: profile.assessment.dy,
    // O DY da carteira vem antes do perfil, e a origem é só do perfil.
    profileYieldOrigin: profile.assessment.dy == market?.dy12m
        ? market?.yieldOrigin
        : null,
    now: DateTime.now(),
  );

  double? get dividendYield => valuation.dividendYieldPct;

  /// Só do que precisa de explicação: o divergente e o retido.
  CntOrigin? originOf(FundamentalKey key) {
    final data = indicators.data;
    if (data == null) return null;
    if (data.withheld(key)) {
      return CntOrigin(
        status: CntOriginStatus.unavailable,
        collected: data.collectedAt,
        reason: readingReasonLabel('restricted'),
      );
    }
    if (!data.divergent(key)) return null;
    return CntOrigin(
      status: data.stale ? CntOriginStatus.stale : CntOriginStatus.current,
      source: data.origins[key]?.source,
      collected: data.collectedAt,
      reason: 'A conferência interna difere deste valor.',
    );
  }

  /// O perfil não veio por falha. Sem falha e sem perfil, a fonte não tem o dado.
  bool get failed => profile.failure != null && market == null;
  DynamicAssetProfileEntity? get market => profile.profile;

  /// O cabeçalho já mostra a faixa quando o perfil a traz.
  bool get rangeShown =>
      market?.fiftyTwoWeekLow != null && market?.fiftyTwoWeekHigh != null;
}

enum _RaioXTab {
  price('Técnica'),
  business('Fundamentos'),
  income('Proventos'),
  movements('Movimentações');

  const _RaioXTab(this.label);
  final String label;
}

/// A parte da tela que muda com a visão. O cabeçalho e a posição ficam fora: a
/// troca não os reconstrói nem mexe na rolagem.
class _RaioXBody extends StatefulWidget {
  const _RaioXBody(
    this.data, {
    required this.createStatements,
    required this.benchmark,
    required this.onDesiredYield,
  });

  final _RaioXData data;
  final CvmFinancialsBloc Function() createStatements;
  final LoadBenchmarkHistory? Function() benchmark;
  final ValueChanged<double> onDesiredYield;

  @override
  State<_RaioXBody> createState() => _RaioXBodyState();
}

class _RaioXBodyState extends State<_RaioXBody> {
  /// Vivem com a tela: a volta a uma aba não busca tudo de novo.
  CvmFinancialsBloc? _statements;
  late final _benchmark = BenchmarkMonthsCubit(widget.benchmark());

  CvmFinancialsBloc _cvm() => _statements ??= widget.createStatements();

  @override
  void dispose() {
    _statements?.close();
    _benchmark.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data, asset = data.asset;
    // Sem o cubit acima, vale a visão padrão.
    final lens = _hasLens(asset)
        ? context.select<LensCubit?, CntLens?>((cubit) => cubit?.state) ??
              CntLens.business
        : null;
    final profile = asset.effectiveDisplayProfile;
    final tabs = _RaioXTabs(
      data: data,
      lens: lens,
      statements: _cvm,
      onDesiredYield: widget.onDesiredYield,
    );
    final fundamentals = context.settings.fundamentalsEnabled;
    final news = profile.hasLiveChart ? securityNewsSlot(asset.ticker) : null;
    return BlocProvider.value(
      value: _benchmark,
      // Com a chave, outro ativo monta de novo e aparece pronto, mesmo que a
      // visão dele seja outra.
      child: CntLensFade(
        key: ValueKey(asset.ticker),
        lens: lens ?? CntLens.business,
        child: fiiInsightScope(
          ticker: fundamentals && profile.isFii ? asset.ticker : null,
          child: ownershipScope(
            ticker: fundamentals && _isB3Stock(asset) ? asset.ticker : null,
            child: optionsScope(
              ticker: _mayHaveOptions(asset) ? asset.ticker : null,
              child: news == null
                  ? tabs
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [tabs, news],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// As abas de uma visão, a começar pela dela. A troca de visão volta a ela.
class _RaioXTabs extends StatefulWidget {
  const _RaioXTabs({
    required this.data,
    required this.lens,
    required this.statements,
    required this.onDesiredYield,
  });

  final _RaioXData data;

  /// Nula em renda fixa, Tesouro e cripto: uma ordem só.
  final CntLens? lens;
  final CvmFinancialsBloc Function() statements;
  final ValueChanged<double> onDesiredYield;

  @override
  State<_RaioXTabs> createState() => _RaioXTabsState();
}

class _RaioXTabsState extends State<_RaioXTabs> {
  _RaioXTab? _picked;

  @override
  void didUpdateWidget(_RaioXTabs old) {
    super.didUpdateWidget(old);
    if (old.lens != widget.lens) _picked = null;
  }

  List<_RaioXTab> _tabs({required bool fundamentals}) => [
    ...switch (widget.lens) {
      CntLens.price ||
      CntLens.business when !fundamentals => const [_RaioXTab.price],
      CntLens.price => const [_RaioXTab.price, _RaioXTab.business],
      CntLens.business => const [_RaioXTab.business, _RaioXTab.price],
      null => const <_RaioXTab>[],
    },
    if (widget.data.asset.effectiveDisplayProfile.hasDividends)
      _RaioXTab.income,
    _RaioXTab.movements,
  ];

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final tabs = _tabs(fundamentals: context.settings.fundamentalsEnabled);
    final tab = tabs.contains(_picked) ? _picked! : tabs.first;
    // Sem a aba Fundamentos, a tese não tem outro lugar.
    final thesis = tabs.contains(_RaioXTab.business)
        ? null
        : _thesisOf(context, data);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x5,
      children: [
        ?thesis,
        CntUnderlineTabs<_RaioXTab>(
          selected: tab,
          onChanged: (tab) => setState(() => _picked = tab),
          items: [
            for (final id in tabs)
              (
                id: id,
                label: id.label,
                count: id == _RaioXTab.movements
                    ? data.transactions.length
                    : null,
              ),
          ],
          expand: false,
        ),
        switch (tab) {
          _RaioXTab.price => _price(context),
          _RaioXTab.business => _BusinessView(
            data,
            statements: widget.statements,
            onDesiredYield: widget.onDesiredYield,
          ),
          _RaioXTab.income => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x6,
            children: [
              _Dividends(data),
              if (!data.marketOnly) _Movements.income(data),
            ],
          ),
          _RaioXTab.movements => _Movements(data),
        },
      ],
    );
  }

  Widget _price(BuildContext context) {
    final data = widget.data;
    if (!data.marketOnly) {
      final owner = context.select<PortfolioFeed, String?>(
        (feed) => feed.state.isAuthenticated ? feed.state.ownerId : null,
      );
      unawaited(context.read<BenchmarkMonthsCubit>().show(owner));
    }
    final options = _mayHaveOptions(data.asset)
        ? optionsSlot(data.asset.ticker)
        : null;
    final price = PositionPriceView(
      asset: data.asset,
      report: data.report,
      transactions: data.transactions,
      masked: data.masked,
      rangeShown: data.rangeShown,
      marketOnly: data.marketOnly,
    );
    return options == null
        ? price
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [price, options],
          );
  }
}
