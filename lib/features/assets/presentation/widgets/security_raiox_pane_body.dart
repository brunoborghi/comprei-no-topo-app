part of 'security_raiox_pane.dart';

/// O que as abas leem de um ativo.
class _RaioXData {
  const _RaioXData({
    required this.asset,
    required this.profile,
    required this.checklist,
    required this.transactions,
    required this.report,
    required this.masked,
    required this.marketOnly,
    required this.onRetry,
  });

  final PortfolioAssetEntity asset;
  final SecurityProfileState profile;
  final _ChecklistResult? checklist;

  /// Só as do ativo.
  final List<PortfolioTransactionEntity> transactions;
  final ReturnReport? report;
  final bool masked, marketOnly;

  /// Pede o perfil de novo.
  final VoidCallback onRetry;

  bool get pending => profile.loading;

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
  final ValueChanged<int> onDesiredYield;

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
    final motion = CntMotion.of(context);
    return BlocProvider.value(
      value: _benchmark,
      child: AnimatedSwitcher(
        duration: motion.base,
        switchInCurve: CntMotion.enter,
        switchOutCurve: CntMotion.exit.flipped,
        layoutBuilder: (current, previous) => Stack(
          fit: StackFit.passthrough,
          children: [
            // Quem sai só esmaece: não se toca nem se lê.
            for (final old in previous)
              ExcludeSemantics(child: IgnorePointer(child: old)),
            ?current,
          ],
        ),
        child: _RaioXTabs(
          key: ValueKey((asset.ticker, lens)),
          data: data,
          lens: lens,
          statements: _cvm,
          onDesiredYield: widget.onDesiredYield,
        ),
      ),
    );
  }
}

/// As abas de uma visão, a começar pela dela. A troca de visão volta a ela.
class _RaioXTabs extends StatefulWidget {
  const _RaioXTabs({
    super.key,
    required this.data,
    required this.lens,
    required this.statements,
    required this.onDesiredYield,
  });

  final _RaioXData data;

  /// Nula em renda fixa, Tesouro e cripto: uma ordem só.
  final CntLens? lens;
  final CvmFinancialsBloc Function() statements;
  final ValueChanged<int> onDesiredYield;

  @override
  State<_RaioXTabs> createState() => _RaioXTabsState();
}

class _RaioXTabsState extends State<_RaioXTabs> {
  _RaioXTab? _picked;

  List<_RaioXTab> get _tabs => [
    ...switch (widget.lens) {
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
    final data = widget.data, tabs = _tabs;
    final tab = tabs.contains(_picked) ? _picked! : tabs.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x5,
      children: [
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
    return PositionPriceView(
      asset: data.asset,
      report: data.report,
      transactions: data.transactions,
      masked: data.masked,
      rangeShown: data.rangeShown,
      marketOnly: data.marketOnly,
    );
  }
}
