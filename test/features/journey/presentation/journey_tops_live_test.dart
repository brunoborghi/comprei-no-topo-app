import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_crossing_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_journey_chart.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_journey.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/load_journey_candles.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_recall_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_tops_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_content.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_live_sources.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_recall_line.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_recall_slot.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_tops_host.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/shared/showcase/journey_prototype_fixture.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/cnt_app.dart';
import '../../../support/journey_fixture.dart';
import '../../../support/journey_income_fixture.dart';
import '../../../support/journey_tops_fixture.dart';

class _Portfolio extends Cubit<PortfolioState> {
  _Portfolio(super.initialState);
  void set(PortfolioState state) => emit(state);
}

void main() {
  late HeldMarket market;
  late _Portfolio portfolio;
  late SharedDevicePreferences preferences;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    market = HeldMarket();
  });

  PortfolioState wallet({double price = 131}) => journeyPortfolio(
    PortfolioSnapshot(
      revision: 1,
      transactions: [
        topsBuy('2025-07-10'),
        topsBuy('2025-12-28', id: 'tx'),
      ],
      assets: [topsAsset('WEGE3', price: price)],
      consolidatedHistory: journeySnapshot().consolidatedHistory,
    ),
  );

  Future<void> show(
    WidgetTester tester,
    Widget child, {
    PortfolioState? state,
    bool visible = true,
  }) async {
    tester.view
      ..physicalSize = const Size(1440, 3000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final privacy = await testPrivacy();
    addTearDown(privacy.close);
    portfolio = _Portfolio(state ?? wallet());
    addTearDown(portfolio.close);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<PrivacyCubit>.value(value: privacy),
          RepositoryProvider<PortfolioFeed>.value(
            value: PortfolioFeed(portfolio),
          ),
        ],
        child: MaterialApp(
          theme: CntTheme.dark(),
          builder: (context, app) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: app!,
          ),
          home: Scaffold(
            body: TickerMode(enabled: visible, child: child),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Widget host(JourneyTab tab, {ValueChanged<String>? onOpen}) =>
      JourneyTopsHost(
        create: () => JourneyTopsCubit(
          const BuildJourney(),
          LoadJourneyCandles(LoadMarketCandles(market), generation: () => 1),
        ),
        now: () => journeyNow,
        child: JourneyContent(
          view: journeyPrototype,
          year: 2026,
          onYearChanged: (_) {},
          onShare: (_) {},
          onTabChanged: (_) {},
          onOpenAsset: onOpen ?? (_) {},
          tab: tab,
          sources: const JourneySources(
            line: journeyLineSource,
            tops: journeyTopsSource,
            history: journeyHistory,
            onReevaluate: journeyReevaluate,
            notices: {
              JourneyTab.line: journeyPricesNotice,
              JourneyTab.tops: journeyPricesNotice,
            },
          ),
        ),
      );

  testWidgets('o museu só afirma que está vazio depois de avaliar', (
    tester,
  ) async {
    final opened = <String>[];
    await show(tester, host(JourneyTab.tops, onOpen: opened.add));
    expect(find.text('Avaliando 0 de 1 ativo'), findsOneWidget);
    expect(find.text('Nenhuma compra perto da máxima.'), findsNothing);
    market.fail(0);
    await tester.pumpAndSettle();
    expect(find.textContaining('Preços indisponíveis para 1'), findsOneWidget);
    expect(find.text('Nenhuma compra perto da máxima.'), findsNothing);
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();
    market.succeed(1, overcomeCloses);
    await tester.pumpAndSettle();
    expect(find.text('1 superado.'), findsOneWidget);
    // O alto conta a mesma avaliação.
    expect(find.text('Topos superados'), findsOneWidget);
    // No rodapé, abaixo das peças.
    expect(
      tester.getTopLeft(find.text('Reavaliar')).dy,
      greaterThan(tester.getBottomLeft(find.byType(CntCrossingFrame)).dy),
    );
    await tester.tap(find.byType(CntCrossingFrame));
    expect(opened, ['WEGE3']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a linha existe antes dos preços e ganha os marcos', (
    tester,
  ) async {
    await show(tester, host(JourneyTab.line));
    expect(find.byType(CntJourneyChart), findsOneWidget);
    expect(find.text('Topo superado em 14 meses'), findsNothing);
    market.succeed(0, overcomeCloses);
    await tester.pumpAndSettle();
    expect(find.text('Topo superado em 14 meses'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fora da tela não pede velas, e sair cancela', (tester) async {
    final sliver = host(JourneyTab.line);
    await show(tester, sliver, visible: false);
    expect(market.requests, isEmpty);
    await show(tester, sliver);
    expect(market.requests, hasLength(1));
    await tester.pumpWidget(const SizedBox());
    expect(market.requests.single.read.cancelled, isTrue);
  });

  group('lembrança', () {
    var opened = 0;
    Widget slot() => Column(
      children: [
        JourneyRecallSlot(
          create: () => JourneyRecallCubit(preferences, FakeJourneySettings()),
          now: () => journeyNow,
          onOpen: ({required closing}) => opened++,
        ),
      ],
    );

    testWidgets('mostra, abre a Travessia e dispensa para sempre', (
      tester,
    ) async {
      await show(tester, slot());
      expect(
        find.text('Há 1 ano você comprou WEGE3. Hoje está 31,0% acima.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Ver na Travessia'));
      expect(opened, 1);
      await tester.tap(find.byTooltip('Dispensar'));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(JourneyRecallSlot)).height, 0);
      expect(preferences.journeySeen('uid'), {'bought/tx/1'});
      await tester.pumpWidget(const SizedBox());
      await show(tester, slot());
      expect(find.byType(JourneyRecallLine), findsNothing);
      expect(market.requests, isEmpty);
    });

    testWidgets('sem lembrança, altura zero; some se o preço cair', (
      tester,
    ) async {
      await show(tester, slot(), state: wallet(price: 90));
      expect(tester.getSize(find.byType(JourneyRecallSlot)).height, 0);
      portfolio.set(wallet());
      await tester.pumpAndSettle();
      expect(find.byType(JourneyRecallLine), findsOneWidget);
      portfolio.set(wallet(price: 90));
      await tester.pumpAndSettle();
      expect(find.byType(JourneyRecallLine), findsNothing);
    });
  });
}
