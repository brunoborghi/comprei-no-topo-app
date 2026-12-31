import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/options_drawer.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/options_section.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/follow_up_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_follow_up.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:material_ui/material_ui.dart';

/// Opções no Raio-X. Da Onda 4 de `brapi-acompanhamento`.
const raioXOpcoesScreens = <ScreenStory>[
  ScreenStory('Raio-X, Opções', [
    ScreenState('Com opções', _ready),
    ScreenState('Sem volatilidade implícita', _unrated),
    ScreenState('Sem opções', _none),
    ScreenState('Carregando', _loading),
    ScreenState('Falha', _failed),
    ScreenState('Sem leitura na fonte', _missing),
    ScreenState('Valores ocultos', _ready, masked: true),
  ]),
  ScreenStory('Raio-X, grade de opções', [
    ScreenState('Pronta', _chainReady),
    ScreenState('Séries sem volatilidade', _chainUnrated),
    ScreenState('Carregando', _chainLoading),
    ScreenState('Falha', _chainFailed),
    ScreenState('Sem leitura na fonte', _chainMissing),
  ]),
];

Widget _ready(BuildContext _) =>
    const OptionsPreview(OptionsKind.ready, key: ValueKey('com-opcoes'));
Widget _unrated(BuildContext _) => const OptionsPreview(
  OptionsKind.unrated,
  key: ValueKey('sem-volatilidade'),
);
Widget _none(BuildContext _) =>
    const OptionsPreview(OptionsKind.none, key: ValueKey('sem-opcoes'));
Widget _loading(BuildContext _) =>
    const OptionsPreview(OptionsKind.loading, key: ValueKey('carregando'));
Widget _failed(BuildContext _) =>
    const OptionsPreview(OptionsKind.failed, key: ValueKey('falha'));
Widget _missing(BuildContext _) =>
    const OptionsPreview(OptionsKind.missing, key: ValueKey('sem-dado'));

Widget _chainReady(BuildContext _) => _Stage(OptionsKind.ready);
Widget _chainUnrated(BuildContext _) => _Stage(OptionsKind.unrated);
Widget _chainLoading(BuildContext _) => _Stage(OptionsKind.loading);
Widget _chainFailed(BuildContext _) => _Stage(OptionsKind.failed);
Widget _chainMissing(BuildContext _) => _Stage(OptionsKind.missing);

enum OptionsKind { ready, unrated, none, loading, failed, missing }

/// A seção com um ativo fictício, sem rede: a largura do celular e, a partir do
/// tablet, a do painel do Raio-X.
class OptionsPreview extends StatelessWidget {
  const OptionsPreview(this.kind, {super.key});
  final OptionsKind kind;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final repository = CatalogOptions(kind);
    return SingleChildScrollView(
      padding: EdgeInsets.all(CntPageScaffold.marginFor(width)),
      child: Align(
        alignment: Alignment.topRight,
        child: SizedBox(
          width: width < CntBreakpoint.tablet.min
              ? null
              : AppLayoutTokens.drawerWidth(
                  width,
                  minimum: CntPanelSize.lg.width,
                ),
          child: OptionsScope(
            ticker: CatalogOptions.ticker,
            load: LoadOptions(repository),
            child: OptionsSection(loadChain: LoadOptionChain(repository)),
          ),
        ),
      ),
    );
  }
}

/// Abre o painel dentro do quadro do catálogo. Fechado, o botão abre de novo.
class _Stage extends StatelessWidget {
  _Stage(this.kind) : super(key: ValueKey(kind));
  final OptionsKind kind;

  @override
  Widget build(BuildContext context) => Navigator(
    onGenerateRoute: (_) => PageRouteBuilder<void>(
      pageBuilder: (_, _, _) =>
          ColoredBox(color: context.cnt.canvas, child: _Launcher(kind)),
    ),
  );
}

class _Launcher extends StatefulWidget {
  const _Launcher(this.kind);
  final OptionsKind kind;

  @override
  State<_Launcher> createState() => _LauncherState();
}

class _LauncherState extends State<_Launcher> {
  void _open() {
    if (!mounted) return;
    unawaited(
      showOptionChain(
        context,
        ticker: CatalogOptions.ticker,
        expirations: CatalogOptions.expirations,
        expiration: CatalogOptions.expirations.first,
        load: LoadOptionChain(CatalogOptions(widget.kind)),
        useRootNavigator: false,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  @override
  Widget build(BuildContext context) => Center(
    child: CntButton.secondary(label: 'Abrir', onPressed: _open),
  );
}

/// Ativo fictício: oito vencimentos e [strikes] preços de exercício em cada um.
class CatalogOptions implements MarketIntelligenceRepository {
  const CatalogOptions(this.kind, {this.strikes = 24});
  final OptionsKind kind;
  final int strikes;

  static const ticker = 'CNTA4';
  static final expirations = [
    for (var i = 1; i <= 8; i++) DateTime(2027, i, 15),
  ];

  Future<Result<Reading<T>>> _answer<T>(T Function() data) => switch (kind) {
    OptionsKind.loading => Completer<Result<Reading<T>>>().future,
    OptionsKind.failed => Future.value(const Err(NetworkFailure())),
    OptionsKind.missing => Future.value(
      Success(ReadingMissing<T>(ReadingGap.notAvailable)),
    ),
    _ => Future.value(Success(ReadingReady(data()))),
  };

  @override
  Future<Result<Reading<OptionsOverview>>> getOptions(
    String ticker, {
    MarketRead? read,
  }) => _answer(
    () => OptionsOverview(
      ticker: ticker,
      source: 'brapi',
      fetchedAt: DateTime(2026, 12, 30, 9),
      referenceDate: kind == OptionsKind.ready ? DateTime(2026, 12, 29) : null,
      reasons: [
        if (kind == OptionsKind.none) 'no_options',
        if (kind == OptionsKind.unrated) 'not_available',
      ],
      expirations: kind == OptionsKind.none ? const [] : expirations,
      volatility: kind == OptionsKind.ready
          ? OptionVolatility(
              date: DateTime(2026, 12, 29),
              impliedPct: 32.14,
              rank: 41.6,
              percentile: 55,
              windowDays: 252,
            )
          : null,
    ),
  );

  @override
  Future<Result<Reading<OptionChain>>> getOptionChain(
    String ticker,
    DateTime expiration, {
    OptionSide? side,
    MarketRead? read,
  }) => _answer(
    () => OptionChain(
      ticker: ticker,
      expiration: expiration,
      source: 'brapi',
      fetchedAt: DateTime(2026, 12, 30, 9),
      referenceDate: DateTime(2026, 12, 29),
      underlyingPrice: 10.0 + strikes ~/ 2 * .5 + .1,
      reasons: [if (kind == OptionsKind.unrated) 'not_available'],
      series: [
        for (var i = 0; i < strikes; i++)
          for (final side in OptionSide.values) _series(side, i, 10.0 + i * .5),
      ],
    ),
  );

  /// A cada três, uma sem negócio no pregão: só os contratos em aberto.
  OptionSeries _series(OptionSide side, int i, double strike) {
    final traded = kind == OptionsKind.ready && i % 3 != 1;
    final call = side == OptionSide.call;
    final step = (i + 1) / (strikes + 1);
    final price = .12 + (call ? 1 - step : step) * 6;
    return OptionSeries(
      symbol: '${ticker.substring(0, 4)}${call ? 'A' : 'M'}${100 + i}',
      side: side,
      style: call ? 'american' : 'european',
      strike: strike,
      close: traded ? price : null,
      bid: traded ? price - .03 : null,
      ask: traded ? price + .04 : null,
      trades: traded ? 12.0 + i * 7 : null,
      openInterest: 1200.0 + i * 1375,
      impliedVolatilityPct: traded ? 29.5 + (i - strikes / 2).abs() * .4 : null,
      delta: traded ? (call ? 1 - step : -step) : null,
      gamma: traded ? .0412 : null,
      theta: traded ? -4.31 : null,
      vega: traded ? 1.87 : null,
    );
  }

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
