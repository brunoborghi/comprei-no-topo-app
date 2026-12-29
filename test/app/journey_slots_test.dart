import 'package:comprei_no_topo_app/app/journey_income.dart';
import 'package:comprei_no_topo_app/app/portfolio_overview.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividend_ledger_service.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/bloc/dividends_ledger_bloc.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/pages/dividends_ledger_page.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_next_step_card.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_recall_line.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/journey_app.dart';
import '../support/journey_fixture.dart';
import '../support/journey_income_fixture.dart';
import '../support/journey_tops_fixture.dart';
import '../support/overview_lens_fixture.dart';

class _Portfolio extends Mock implements PortfolioBloc {}

class _Alerts extends Mock implements PriceAlertsBloc {}

/// Os espaços que a Visão geral e Proventos cedem à Travessia.
void main() {
  late HeldMarket market;
  late FakeJourneySettings settings;
  late SharedDevicePreferences preferences;
  late GoRouter router;

  setUp(() async {
    await getIt.reset();
    addTearDown(getIt.reset);
    SharedPreferences.setMockInitialValues({});
    preferences = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    market = HeldMarket();
    settings = FakeJourneySettings([incomeStep('s1', 'Conta de luz', 1000)]);
  });

  Future<void> show(
    WidgetTester tester,
    Widget page,
    PortfolioState state,
  ) async {
    tester.view
      ..physicalSize = const Size(1440, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final portfolio = _Portfolio();
    when(() => portfolio.state).thenReturn(state);
    when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
    final alerts = _Alerts();
    when(() => alerts.state).thenReturn(const PriceAlertsState());
    when(() => alerts.stream).thenAnswer((_) => const Stream.empty());
    final privacy = PrivacyCubit(preferences);
    addTearDown(privacy.close);
    router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(body: page),
        ),
        GoRoute(path: '/travessia', builder: (_, _) => const SizedBox()),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiBlocProvider(
        key: UniqueKey(),
        providers: [
          AppPortfolioScope.value(value: portfolio),
          BlocProvider<PrivacyCubit>.value(value: privacy),
          BlocProvider<PriceAlertsBloc>.value(value: alerts),
        ],
        child: MaterialApp.router(theme: CntTheme.dark(), routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a lembrança fica acima do valor principal e, dispensada, não '
      'deixa vão', (tester) async {
    final base = overviewLensSnapshot();
    final bought = DateTime(2025, 12, 28);
    AppPortfolioOverview overview() =>
        AppPortfolioOverview(now: () => journeyNow);
    final state = journeyPortfolio(
      PortfolioSnapshot(
        revision: 7,
        assets: base.assets,
        transactions: [
          topsBuy(bought.toIso8601String().substring(0, 10), ticker: 'ITUB4'),
        ],
        consolidatedHistory: base.consolidatedHistory,
        returnReport: base.returnReport,
        dividendsSummary: base.dividendsSummary,
      ),
    ).copyWith(quotesSettled: true);
    final strip = find.byType(ExecutiveKpiStrip);
    await show(tester, overview(), state);
    final bare = tester.getTopLeft(strip).dy;
    registerJourney(
      market: market,
      settings: settings,
      preferences: preferences,
    );
    await show(tester, overview(), state);
    final line = find.byType(JourneyRecallLine);
    expect(line, findsOneWidget);
    expect(tester.getTopLeft(line).dy, bare);
    expect(
      tester.getTopLeft(strip).dy,
      greaterThan(tester.getBottomLeft(line).dy),
    );
    await tester.tap(find.text('Ver na Travessia'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/travessia');
    router.go('/');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Dispensar'));
    await tester.pumpAndSettle();
    expect(line, findsNothing);
    expect(tester.getTopLeft(strip).dy, bare);
    // Fora dos dez primeiros dias, a Visão geral não lê velas nem a conta.
    expect(market.requests, isEmpty);
    expect(settings.reads, 0);
  });

  group('Proventos', () {
    Future<void> open(WidgetTester tester, {bool showMap = false}) => show(
      tester,
      DividendsLedgerPage(
        history: () => null,
        showMap: showMap,
        nextStep: AppJourneyNextStep(
          onOpen: () => router.go('/travessia?tab=renda'),
          padding: const EdgeInsets.only(top: 24),
        ),
      ),
      journeyPortfolio(journeySnapshot()),
    );

    setUp(() {
      registerJourney(market: market, settings: settings);
      getIt.registerFactory(
        () => DividendsLedgerBloc.withoutMarket(
          const DividendLedgerService(DividendsAnalyticsService()),
        ),
      );
    });

    testWidgets('o cartão fica abaixo dos indicadores e leva à aba Renda', (
      tester,
    ) async {
      await open(tester);
      final card = find.byType(JourneyNextStepCard);
      expect(card, findsOneWidget);
      expect(
        tester.getTopLeft(card).dy,
        closeTo(
          tester.getBottomLeft(find.byType(CntStatStrip).first).dy + 24,
          .01,
        ),
      );
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(router.state.uri.toString(), '/travessia?tab=renda');
      await open(tester, showMap: true);
      expect(card, findsNothing);
      expect(market.requests, isEmpty);
    });

    testWidgets('sem a leitura dos degraus, some com o seu espaço', (
      tester,
    ) async {
      settings.failRead = const NetworkFailure();
      await open(tester);
      expect(find.byType(JourneyNextStepCard), findsNothing);
      expect(tester.getSize(find.byType(AppJourneyNextStep)).height, 0);
      expect(find.textContaining('indisponíveis'), findsNothing);
    });
  });
}
