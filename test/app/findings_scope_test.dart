import 'dart:async';

import 'package:comprei_no_topo_app/app/insights.dart';
import 'package:comprei_no_topo_app/app/insights/findings.dart';
import 'package:comprei_no_topo_app/app/portfolio_overview.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_insight_signals.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/cvm_financials_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_raiox_pane.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/insights/domain/usecases/insights_usecases.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/findings_cubit.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/mirror_cubit.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/finding_card.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/finding_line.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_fundamentals.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:comprei_no_topo_app/widgetbook/fake_insights_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/findings_fixture.dart';
import '../support/journey_tops_fixture.dart';

class _Portfolio extends Mock implements PortfolioBloc {}

class _Alerts extends Mock implements PriceAlertsBloc {}

class _Market extends Mock implements MarketIntelligenceRepository {}

/// Os achados do escopo do app até cada tela que os cita.
void main() {
  late FakeInsightsRepository account;
  late FindingsCubit cubit;
  late StreamController<PortfolioState> changes;
  late PortfolioState state;
  late List<String> funds;
  late GoRouter router;

  setUpAll(() => initializeDateFormatting('pt_BR'));

  setUp(() async {
    await getIt.reset();
    addTearDown(getIt.reset);
    SharedPreferences.setMockInitialValues({});
    account = FakeInsightsRepository();
    funds = [];
    final market = _Market();
    when(() => market.getFiiInsight(any(), read: any(named: 'read')))
        .thenAnswer((call) {
          funds.add(call.positionalArguments.single as String);
          return Completer<Never>().future;
        });
    getIt
      ..registerSingleton(LoadSeenFindings(account))
      ..registerSingleton(MarkFindingsSeen(account))
      ..registerSingleton(LoadTheses(account))
      ..registerSingleton(LoadFiiInsight(market))
      ..registerFactory(MirrorCubit.new);
    cubit = FindingsCubit();
    addTearDown(cubit.close);
    changes = StreamController.broadcast();
    addTearDown(changes.close);
  });

  Future<void> show(
    WidgetTester tester,
    Widget page,
    PortfolioState portfolio, {
    bool playful = false,
  }) async {
    tester.view
      ..physicalSize = const Size(1440, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    state = portfolio;
    final bloc = _Portfolio();
    when(() => bloc.state).thenAnswer((_) => state);
    when(() => bloc.stream).thenAnswer((_) => changes.stream);
    final alerts = _Alerts();
    when(() => alerts.state).thenReturn(const PriceAlertsState());
    when(() => alerts.stream).thenAnswer((_) => const Stream.empty());
    final privacy = PrivacyCubit(
      SharedDevicePreferences(await SharedPreferences.getInstance()),
    );
    addTearDown(privacy.close);
    router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(body: page),
        ),
        GoRoute(
          path: '/bussola',
          builder: (_, at) => Scaffold(
            body: AppCompassPage(
              tab: InsightTab.parse(at.uri.queryParameters['tab']),
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          AppPortfolioScope.value(value: bloc),
          BlocProvider<PrivacyCubit>.value(value: privacy),
          BlocProvider<PriceAlertsBloc>.value(value: alerts),
          AppFindingsScope(cubit: cubit, now: () => findingsNow),
        ],
        child: CntPathOpener(
          onOpen: (_) {},
          child: CntVoice(
            playful: playful,
            child: MaterialApp.router(
              theme: CntTheme.dark(),
              routerConfig: router,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  Future<void> change(WidgetTester tester, PortfolioState next) async {
    changes.add(state = next);
    for (var i = 0; i < 4; i++) {
      await tester.pump();
    }
  }

  Widget spy(List<List<String>> seen) => Builder(
    builder: (context) {
      seen.add([for (final item in CntInsightSignals.of(context)) item.path]);
      return Text(hasNewFindings(context) ? 'novo' : 'visto');
    },
  );

  testWidgets('a troca de conta refaz o que as telas citam', (tester) async {
    final seen = <List<String>>[];
    await show(tester, spy(seen), findingsPortfolio({'AAAA11': 100}));
    expect(seen.last, ['AAAA11 é 100% da carteira']);
    expect(find.text('novo'), findsOneWidget);
    await change(tester, const PortfolioState());
    expect(seen.last, isEmpty);
    expect(find.text('visto'), findsOneWidget);
    await change(tester, findingsPortfolio({'BBBB11': 100}, ownerId: 'outra'));
    expect(seen.last, ['BBBB11 é 100% da carteira']);
    expect(
      account.calls.where((call) => call == 'loadSeenFindings'),
      hasLength(2),
    );
    expect(funds, isEmpty, reason: 'a vacância espera a aba Achados');
  });

  testWidgets('o setor só vira achado depois que Risco o leu', (tester) async {
    final seen = <List<String>>[];
    late BuildContext screen;
    Future<void> report(int revision, {String ownerId = 'uid'}) async {
      CntInsightSignals.reportSectors(screen, (
        ownerId: ownerId,
        revision: revision,
        sectors: [
          (name: 'Financeiro', weightPct: 42),
          (name: 'Energia', weightPct: 20),
        ],
      ));
      for (var i = 0; i < 4; i++) {
        await tester.pump();
      }
    }

    const weight = 'AAAA11 é 100% da carteira';
    const sector = 'Financeiro é 42% da carteira';
    await show(
      tester,
      Builder(
        builder: (context) {
          screen = context;
          return spy(seen);
        },
      ),
      findingsPortfolio({'AAAA11': 100}),
    );
    expect(seen.last, [weight], reason: 'quem não abriu Risco não o vê');
    await report(7, ownerId: 'outra');
    expect(seen.last, [weight]);
    await report(7);
    expect(seen.last, unorderedEquals([weight, sector]));
    await change(tester, findingsPortfolio({'AAAA11': 100}, revision: 8));
    expect(seen.last, [weight], reason: 'a leitura é da carteira anterior');
    await report(8);
    expect(seen.last, contains(sector));
    await change(
      tester,
      findingsPortfolio({'AAAA11': 100}, revision: 8, ownerId: 'outra'),
    );
    expect(seen.last, [weight], reason: 'outra conta');
  });

  testWidgets('a mesma carteira não refaz as telas', (tester) async {
    final seen = <List<String>>[];
    await show(tester, spy(seen), findingsPortfolio({'AAAA11': 100}));
    final builds = seen.length;
    await change(
      tester,
      findingsPortfolio({'AAAA11': 100}).copyWith(quotesSettled: true),
    );
    expect(seen, hasLength(builds));
  });

  testWidgets('a aba Achados marca o que mostra, e só ela lê a vacância', (
    tester,
  ) async {
    await show(
      tester,
      const SizedBox(),
      findingsPortfolio({'AAAA11': 60, 'BBBB11': 40}),
    );
    router.go('/bussola?tab=carta');
    await tester.pumpAndSettle();
    expect(funds, isEmpty);
    expect(account.seen, isEmpty);
    router.go('/bussola?tab=achados');
    await tester.pumpAndSettle();
    expect(find.byType(FindingCard), findsNWidgets(2));
    expect(find.text('Novo'), findsNWidgets(2));
    expect(funds, ['AAAA11', 'BBBB11']);
    expect(account.seen, hasLength(2));
    expect(cubit.state.hasNew, isFalse);
    router.go('/');
    await tester.pumpAndSettle();
    router.go('/bussola');
    await tester.pumpAndSettle();
    expect(find.text('Novo'), findsNothing);
  });

  group('Visão geral', () {
    final overview = AppPortfolioOverview(now: () => findingsNow);
    final strip = find.byType(ExecutiveKpiStrip);

    testWidgets('o achado de maior prioridade leva à Bússola', (tester) async {
      await show(
        tester,
        overview,
        findingsPortfolio({'AAAA11': 40, 'BBBB11': 60}),
      );
      final line = find.byType(FindingLine);
      expect(line, findsOneWidget);
      expect(
        find.descendant(
          of: line,
          matching: find.textContaining('BBBB11 é 60% da carteira'),
        ),
        findsOneWidget,
      );
      expect(
        tester.getTopLeft(strip).dy,
        greaterThan(tester.getBottomLeft(line).dy),
      );
      await tester.tap(find.text('Ver na Bússola'));
      await tester.pump();
      await tester.pump();
      expect(router.state.uri.toString(), '/bussola?tab=achados');
    });

    testWidgets('sem achado, não ocupa espaço', (tester) async {
      await show(
        tester,
        overview,
        findingsPortfolio({for (var i = 10; i < 20; i++) 'AA${i}11': 10}),
      );
      expect(find.byType(FindingLine), findsNothing);
      expect(tester.getSize(find.byType(OverviewFindingSlot)).height, 0);
    });
  });

  group('Raio-X', () {
    Widget pane({bool marketOnly = false}) => SecurityRaioXPane(
      asset: topsAsset('AAAA3'),
      marketOnly: marketOnly,
      profile: () => null,
      benchmark: () => null,
      candles: () => LoadMarketCandles(HeldMarket()),
      statements: () => CvmFinancialsBloc(_Pending()),
    );
    final phrase = find.textContaining('AAAA3 é 100% da carteira');

    testWidgets('os achados do ativo, e só os dele', (tester) async {
      await show(tester, pane(), findingsPortfolio({'AAAA3': 100}));
      expect(
        find.ancestor(of: phrase, matching: find.byType(CntNotice)),
        findsOneWidget,
      );
      await change(tester, findingsPortfolio({'BBBB11': 100}));
      expect(find.textContaining('da carteira. O limite'), findsNothing);
    });

    testWidgets('no tom descontraído, a outra versão', (tester) async {
      await show(
        tester,
        pane(),
        findingsPortfolio({'AAAA3': 100}),
        playful: true,
      );
      expect(find.textContaining('AAAA3 já ocupa 100%'), findsOneWidget);
    });

    testWidgets('a consulta de mercado não traz achado', (tester) async {
      await show(
        tester,
        pane(marketOnly: true),
        findingsPortfolio({'AAAA3': 100}),
      );
      expect(phrase, findsNothing);
    });
  });
}

class _Pending extends Mock implements MarketIntelligenceRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => Completer<Never>().future;
}
