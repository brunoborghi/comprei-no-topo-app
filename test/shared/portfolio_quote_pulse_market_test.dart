import 'package:clock/clock.dart';
import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_kind.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_sessions.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/settings_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/visible_refresh.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_types.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_quote_pulse.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_settings.dart';

class _Portfolio extends Cubit<PortfolioView> implements PortfolioRefresh {
  _Portfolio() : super(const PortfolioState());
  final asked = <Set<MarketKind>?>[];

  @override
  void requestQuotes({
    Set<MarketKind>? markets,
    List<String> symbols = const [],
  }) => asked.add(markets);
  @override
  void retry(PortfolioView origin) {}
  @override
  void reloadAfterImport(PortfolioView origin) {}
}

class _Card extends StatefulWidget {
  const _Card(this.onRead);
  final VoidCallback onRead;
  @override
  State<_Card> createState() => _CardState();
}

class _CardState extends VisibleRefreshState<_Card> {
  @override
  MarketKind get market => MarketKind.b3;
  @override
  Duration get refreshInterval => platform.settings.b3Refresh;
  @override
  bool get loadOnFirstAppearance => true;
  @override
  void requestRefresh() => widget.onRead();
  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// Quarta-feira, 6 de janeiro de 2027, na hora de Brasília.
DateTime _wednesday(int hour, [int minute = 0]) =>
    DateTime.utc(2027, 1, 6, hour + 3, minute);

/// Corre [body] com o relógio do app em [start], andando com `pump`.
Future<void> _at(
  WidgetTester tester,
  DateTime start,
  Future<void> Function() body,
) {
  final origin = tester.binding.clock.now();
  return withClock(
    Clock(() => start.add(tester.binding.clock.now().difference(origin))),
    body,
  );
}

void main() {
  Widget pulse(
    _Portfolio portfolio,
    FakeSettings settings, {
    List<String> symbols = const [],
  }) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider<PortfolioFeed>.value(value: PortfolioFeed(portfolio)),
      RepositoryProvider<PortfolioRefresh>.value(value: portfolio),
    ],
    child: BlocProvider<SettingsCubit>.value(
      value: settings,
      child: PortfolioQuotePulse(
        symbols: symbols,
        child: const SizedBox.shrink(),
      ),
    ),
  );

  Future<void> minutes(WidgetTester tester, int count) async {
    for (var i = 0; i < count; i++) {
      await tester.pump(const Duration(minutes: 1));
    }
  }

  testWidgets('B3 aberta: cinco pedidos em cinco minutos', (tester) async {
    final portfolio = _Portfolio();
    final settings = FakeSettings(
      sessions: MarketSessions.local(_wednesday(14)),
    );
    await _at(tester, _wednesday(14), () async {
      await tester.pumpWidget(pulse(portfolio, settings));
      await minutes(tester, 5);
      expect(portfolio.asked, hasLength(5));
      expect(
        portfolio.asked,
        everyElement({MarketKind.b3, MarketKind.us, MarketKind.fx}),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  testWidgets('sábado: só cripto continua', (tester) async {
    final saturday = DateTime.utc(2027, 1, 9, 15);
    final portfolio = _Portfolio(), idle = _Portfolio();
    final settings = FakeSettings(sessions: MarketSessions.local(saturday));
    await _at(tester, saturday, () async {
      await tester.pumpWidget(
        pulse(portfolio, settings, symbols: const ['BTC-USD']),
      );
      await minutes(tester, 3);
      expect(portfolio.asked, [
        {MarketKind.crypto},
        {MarketKind.crypto},
        {MarketKind.crypto},
      ]);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(pulse(idle, settings));
      await minutes(tester, 30);
      expect(idle.asked, isEmpty);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  testWidgets('B3 fechada: uma leitura ao aparecer e nenhuma em 30 minutos', (
    tester,
  ) async {
    var reads = 0;
    final settings = FakeSettings(
      sessions: MarketSessions.local(_wednesday(20)),
    );
    await _at(tester, _wednesday(20), () async {
      await tester.pumpWidget(
        BlocProvider<SettingsCubit>.value(
          value: settings,
          child: _Card(() => reads++),
        ),
      );
      expect(reads, 1);
      await minutes(tester, 30);
      expect(reads, 1);
      ScreenRefresh.instance.request();
      expect(reads, 2, reason: 'puxar a tela lê mesmo fechado');
      await tester.pumpWidget(const SizedBox.shrink());
      ScreenRefresh.instance.request();
      expect(reads, 2);
    });
  });

  testWidgets('a abertura lê na hora e retoma o intervalo', (tester) async {
    var reads = 0;
    final settings = FakeSettings(
      sessions: MarketSessions.local(_wednesday(9, 50)),
    );
    await _at(tester, _wednesday(9, 50), () async {
      await tester.pumpWidget(
        BlocProvider<SettingsCubit>.value(
          value: settings,
          child: _Card(() => reads++),
        ),
      );
      await minutes(tester, 9);
      expect(reads, 1);
      await minutes(tester, 1);
      expect(reads, 2);
      await minutes(tester, 2);
      expect(reads, 4);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  testWidgets('feriado informado pela API: nada no horário de pregão', (
    tester,
  ) async {
    var reads = 0;
    final start = _wednesday(9, 50);
    // A tela abre com a regra local, que não conhece o feriado.
    final settings = FakeSettings(sessions: MarketSessions.local(start));
    await _at(tester, start, () async {
      await tester.pumpWidget(
        BlocProvider<SettingsCubit>.value(
          value: settings,
          child: _Card(() => reads++),
        ),
      );
      settings.change(
        sessions: marketSessions(
          b3: MarketSession(
            open: false,
            nextChangeAt: _wednesday(10).add(const Duration(days: 1)),
          ),
        ),
      );
      // A primeira entrega o estado; a segunda refaz a tela com ele.
      await tester.pump();
      await tester.pump();
      await minutes(tester, 120);
      expect(reads, 1);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  testWidgets('intervalo gravado pelo administrador conta da última leitura', (
    tester,
  ) async {
    final portfolio = _Portfolio();
    final settings = FakeSettings();
    await _at(tester, _wednesday(14), () async {
      await tester.pumpWidget(pulse(portfolio, settings));
      await minutes(tester, 1);
      expect(portfolio.asked.single, contains(MarketKind.b3));
      settings.change(
        settings: const RemoteSettings(b3Refresh: Duration(seconds: 120)),
      );
      // A primeira entrega o estado; a segunda refaz a tela com ele.
      await tester.pump();
      await tester.pump();
      await minutes(tester, 1);
      expect(portfolio.asked.last, isNot(contains(MarketKind.b3)));
      await minutes(tester, 1);
      expect(portfolio.asked.last, contains(MarketKind.b3));
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  testWidgets('gráfico com o pregão fechado não promete atualização', (
    tester,
  ) async {
    var reads = 0;
    final settings = FakeSettings(
      sessions: marketSessions(b3: const MarketSession(open: false)),
    );
    Widget chart(MarketKind market) => BlocProvider<SettingsCubit>.value(
      value: settings,
      child: MaterialApp(
        theme: CntTheme.light(),
        home: Scaffold(
          body: CntIsolatedLiveCountdown(
            intervalSeconds: 60,
            market: market,
            isPaused: false,
            onTogglePause: () {},
            onRefreshTick: () => reads++,
          ),
        ),
      ),
    );
    await tester.pumpWidget(chart(MarketKind.b3));
    expect(find.text('Fechado'), findsOneWidget);
    await minutes(tester, 10);
    expect(reads, 0);
    await tester.pumpWidget(chart(MarketKind.crypto));
    expect(find.text('Atualiza a cada 60 s'), findsOneWidget);
    await minutes(tester, 2);
    expect(reads, 2);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
