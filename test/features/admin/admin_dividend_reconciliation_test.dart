import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/network/cnt_auth_client.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/a11y_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/api_health_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_dividend_entities.dart';
import 'package:comprei_no_topo_app/features/admin/domain/repositories/admin_dividend_repository.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/cubit/dividend_reconciliation_cubit.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/pages/admin_panel_page.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/widgets/dividend_reconciliation_panel.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/auth_account_button.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/pages/portfolio_overview_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockPortfolioBloc extends MockBloc<PortfolioEvent, PortfolioState>
    implements PortfolioBloc {}

class _MockPriceAlertsBloc extends MockBloc<PriceAlertsEvent, PriceAlertsState>
    implements PriceAlertsBloc {}

class _MockApiHealthCubit extends MockCubit<ApiHealthState>
    implements ApiHealthCubit {}

class _MockAdminDividendDataSource extends Mock
    implements AdminDividendRepository {}

AuthState _auth({required bool isAdmin}) => AuthState(
  status: AuthStatus.authenticated,
  session: AuthSessionEntity(
    mode: AuthSessionMode.authenticated,
    profile: UserProfileEntity.guest(),
    backendAuth: CntAuthMe(
      uid: 'u1',
      email: isAdmin ? 'admin@test.com' : 'user@test.com',
      name: isAdmin ? 'Admin' : 'User',
      authProvider: 'firebase_oidc',
      serverRuntime: 'dotnet-10',
      serverVersion: '3.0.0',
      scalarUrl: '/scalar',
      roles: isAdmin ? const ['investor', 'admin'] : const ['investor'],
      isAdmin: isAdmin,
    ),
  ),
);

AdminDividendDiagnosis _petr4Diagnosis() {
  const yahooEvent = AdminCorporateEvent(
    id: 'y1',
    ticker: 'PETR4',
    kind: 'jcp',
    exDate: '2026-04-23',
    currency: 'BRL',
    source: 'yahoo',
    label: 'Provento',
    amountPerShare: 0.66,
  );
  return const AdminDividendDiagnosis(
    ticker: 'PETR4',
    sources: [
      AdminDividendSourceProbe(
        source: 'b3',
        status: 'timeout',
        elapsedMs: 12040,
        eventCount: 0,
        paymentDateCoveragePct: 0,
        events: [],
        error: 'Timeout ao ler a B3.',
      ),
      AdminDividendSourceProbe(
        source: 'yahoo',
        status: 'ok',
        elapsedMs: 210,
        eventCount: 1,
        paymentDateCoveragePct: 0,
        lastExDate: '2026-04-23',
        events: [yahooEvent],
      ),
      AdminDividendSourceProbe(
        source: 'brapi',
        status: 'empty',
        elapsedMs: 80,
        eventCount: 0,
        paymentDateCoveragePct: 0,
        events: [],
      ),
      AdminDividendSourceProbe(
        source: 'cvm',
        status: 'not_applicable',
        elapsedMs: 1,
        eventCount: 0,
        paymentDateCoveragePct: 0,
        events: [],
        applicable: false,
      ),
    ],
    dump: AdminDividendSourceProbe(
      source: 'dump',
      status: 'ok',
      elapsedMs: 2,
      eventCount: 1,
      paymentDateCoveragePct: 100,
      events: [
        AdminCorporateEvent(
          id: 'd1',
          ticker: 'PETR4',
          kind: 'jcp',
          exDate: '2026-04-22',
          paymentDate: '2026-05-20',
          currency: 'BRL',
          source: 'dump',
          label: 'JCP',
          amountPerShare: 0.31,
        ),
      ],
    ),
    cache: AdminDividendCacheDocument(
      ticker: 'PETR4',
      updatedAt: '2026-12-10T00:00:00Z',
      events: [yahooEvent],
    ),
  );
}

void main() {
  late SharedPreferences prefs;

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    registerFallbackValue(const PortfolioReconcileRequested());
    registerFallbackValue(const PortfolioLiveQuotesRequested());
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  testWidgets('admin diagnosis shows B3 timeout and Yahoo without paymentDate', (
    tester,
  ) async {
    final datasource = _MockAdminDividendDataSource();
    final portfolioBloc = _MockPortfolioBloc();
    when(() => portfolioBloc.state).thenReturn(const PortfolioState());
    when(() => datasource.fetchSources('PETR4')).thenAnswer(
      (_) async => _petr4Diagnosis(),
    );
    final cubit = DividendReconciliationCubit(datasource);

    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: Scaffold(
          body: MultiBlocProvider(
            providers: [
              BlocProvider<DividendReconciliationCubit>.value(value: cubit),
              BlocProvider<PortfolioBloc>.value(value: portfolioBloc),
            ],
            child: const SingleChildScrollView(
              child: DividendReconciliationPanel(),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('admin_dividend_consult_button')));
    await tester.pumpAndSettle();

    expect(find.textContaining('B3 · timeout · 12040 ms'), findsOneWidget);
    expect(find.textContaining('sem paymentDate'), findsWidgets);
    verify(() => datasource.fetchSources('PETR4')).called(1);
    verifyNever(
      () => datasource.confirm(
        ticker: any(named: 'ticker'),
        chosenSource: any(named: 'chosenSource'),
        acceptEventCap: any(named: 'acceptEventCap'),
      ),
    );
  });

  testWidgets('preview does not write and confirm calls confirm endpoint', (
    tester,
  ) async {
    final datasource = _MockAdminDividendDataSource();
    final portfolioBloc = _MockPortfolioBloc();
    when(() => portfolioBloc.state).thenReturn(const PortfolioState());
    when(() => datasource.fetchSources('PETR4')).thenAnswer(
      (_) async => _petr4Diagnosis(),
    );
    when(
      () => datasource.preview(ticker: 'PETR4', chosenSource: 'yahoo'),
    ).thenAnswer(
      (_) async => const AdminDividendPreview(
        ticker: 'PETR4',
        chosenSource: 'yahoo',
        windowStart: '2026-04-20',
        windowEnd: '2026-12-22',
        proposedEvents: [],
        keptEvents: [],
        removedEvents: [],
        unreplacedExits: [],
        exceedsEventCap: false,
        proposedCount: 4,
      ),
    );
    when(
      () => datasource.confirm(
        ticker: 'PETR4',
        chosenSource: 'yahoo',
        acceptEventCap: false,
      ),
    ).thenAnswer((_) async {});
    final cubit = DividendReconciliationCubit(datasource);

    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: Scaffold(
          body: MultiBlocProvider(
            providers: [
              BlocProvider<DividendReconciliationCubit>.value(value: cubit),
              BlocProvider<PortfolioBloc>.value(value: portfolioBloc),
            ],
            child: const SingleChildScrollView(
              child: DividendReconciliationPanel(),
            ),
          ),
        ),
      ),
    );

    await cubit.diagnose('PETR4');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('admin_dividend_choose_yahoo')));
    await tester.tap(find.byKey(const Key('admin_dividend_choose_yahoo')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('admin_dividend_preview_button')));
    await tester.tap(find.byKey(const Key('admin_dividend_preview_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('admin_dividend_preview_block')), findsOneWidget);
    verify(
      () => datasource.preview(ticker: 'PETR4', chosenSource: 'yahoo'),
    ).called(1);
    verifyNever(
      () => datasource.confirm(
        ticker: any(named: 'ticker'),
        chosenSource: any(named: 'chosenSource'),
        acceptEventCap: any(named: 'acceptEventCap'),
      ),
    );

    await tester.ensureVisible(find.byKey(const Key('admin_dividend_confirm_button')));
    await tester.tap(find.byKey(const Key('admin_dividend_confirm_button')));
    await tester.pumpAndSettle();
    verify(
      () => datasource.confirm(
        ticker: 'PETR4',
        chosenSource: 'yahoo',
        acceptEventCap: false,
      ),
    ).called(1);
  });

  testWidgets('confirm reconciles only the admin wallet once', (tester) async {
    final datasource = _MockAdminDividendDataSource();
    final portfolioBloc = _MockPortfolioBloc();
    when(() => portfolioBloc.state).thenReturn(const PortfolioState());
    when(() => datasource.fetchSources('PETR4')).thenAnswer(
      (_) async => _petr4Diagnosis(),
    );
    when(
      () => datasource.preview(ticker: 'PETR4', chosenSource: 'yahoo'),
    ).thenAnswer(
      (_) async => const AdminDividendPreview(
        ticker: 'PETR4',
        chosenSource: 'yahoo',
        windowStart: '2026-04-20',
        windowEnd: '2026-12-22',
        proposedEvents: [],
        keptEvents: [],
        removedEvents: [],
        unreplacedExits: [],
        exceedsEventCap: false,
        proposedCount: 4,
      ),
    );
    when(
      () => datasource.confirm(
        ticker: 'PETR4',
        chosenSource: 'yahoo',
        acceptEventCap: false,
      ),
    ).thenAnswer((_) async {});
    final cubit = DividendReconciliationCubit(datasource);

    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: Scaffold(
          body: MultiBlocProvider(
            providers: [
              BlocProvider<DividendReconciliationCubit>.value(value: cubit),
              BlocProvider<PortfolioBloc>.value(value: portfolioBloc),
            ],
            child: const SingleChildScrollView(
              child: DividendReconciliationPanel(),
            ),
          ),
        ),
      ),
    );

    await cubit.diagnose('PETR4');
    cubit.selectSource('yahoo');
    await cubit.previewSelected();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('admin_dividend_confirm_button')));
    await tester.tap(find.byKey(const Key('admin_dividend_confirm_button')));
    await tester.pumpAndSettle();

    verify(
      () => portfolioBloc.add(const PortfolioReconcileRequested()),
    ).called(1);
  });

  testWidgets('non-admin still sees restricted admin warning', (tester) async {
    final authBloc = _MockAuthBloc();
    when(() => authBloc.state).thenReturn(_auth(isAdmin: false));

    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: BlocProvider<AuthBloc>.value(
          value: authBloc,
          child: const AdminPanelPage(),
        ),
      ),
    );

    expect(find.byKey(const Key('admin_page_restricted')), findsOneWidget);
    expect(find.text('Acesso Restrito'), findsOneWidget);
    expect(find.byKey(const Key('admin_dividend_reconciliation_card')), findsNothing);
  });

  testWidgets('overview chart has no Recalcular on desktop and mobile', (
    tester,
  ) async {
    Future<void> pumpOverview(Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final portfolioBloc = _MockPortfolioBloc();
      final alertsBloc = _MockPriceAlertsBloc();
      when(() => alertsBloc.state).thenReturn(const PriceAlertsState());
      when(() => portfolioBloc.state).thenReturn(
        PortfolioState(
          status: PortfolioLoadStatus.ready,
          snapshot: PortfolioSnapshot(
            assets: [
              PortfolioAssetEntity(
                id: 'wege3',
                ownerId: 'uid',
                ticker: 'WEGE3',
                name: 'WEG',
                assetClass: AssetClass.acoesBr,
                sector: 'Bens Industriais',
                currency: CurrencyCode.brl,
                quantity: 10,
                avgPrice: 30,
                currentPrice: 38.4,
                fxRate: 1,
                balanceBrl: 384,
                investedBrl: 300,
                createdAt: DateTime(2026, 1, 1),
                updatedAt: DateTime(2026, 12, 1),
              ),
            ],
            consolidatedHistory: const [
              MonthlyWealthPointEntity(
                month: '2026-11',
                label: 'Nov/26',
                wealthBrl: 100000,
                investedBrl: 90000,
              ),
              MonthlyWealthPointEntity(
                month: '2026-12',
                label: 'Dez/26',
                wealthBrl: 110000,
                investedBrl: 95000,
              ),
            ],
          ),
          summary: const PortfolioSummaryEntity(
            totalBalanceBrl: 110000,
            totalInvestedBrl: 95000,
            totalProfitBrl: 15000,
            totalProfitPct: 15.7,
            weightedDy12mPct: 8,
            projectedAnnualDividendsBrl: 8000,
            weightedFundamentalScore: 70,
            estimatedVolatilityPct: 12,
            estimatedSharpe: 1.1,
            top3ConcentrationPct: 40,
            allocations: [
              ClassAllocationEntry(
                assetClass: AssetClass.acoesBr,
                balanceBrl: 40000,
                actualPct: 36,
                targetPct: 45,
                deviationPp: -9,
              ),
            ],
            topGainers: [],
            topLosers: [],
            topPositions: [],
          ),
        ),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<PrivacyCubit>(create: (_) => PrivacyCubit(prefs)),
            BlocProvider<PortfolioBloc>.value(value: portfolioBloc),
            BlocProvider<PriceAlertsBloc>.value(value: alertsBloc),
          ],
          child: MediaQuery(
            data: MediaQueryData(size: size),
            child: MaterialApp(
              theme: CntTheme.dark(),
              home: const Scaffold(body: PortfolioOverviewPage()),
            ),
          ),
        ),
      );
      await tester.pump();
      while (tester.takeException() != null) {}
    }

    await pumpOverview(const Size(1200, 900));
    expect(find.text('Evolução Patrimonial'), findsOneWidget);
    expect(find.text('Patrimônio'), findsWidgets);
    expect(find.text('Retorno %'), findsWidgets);
    expect(find.textContaining('Rebalancear'), findsWidgets);
    expect(find.text('Recalcular'), findsNothing);

    await pumpOverview(const Size(390, 844));
    expect(find.text('Evolução Patrimonial'), findsOneWidget);
    expect(find.text('Patrimônio'), findsWidgets);
    expect(find.text('Retorno %'), findsWidgets);
    expect(find.textContaining('Rebalancear'), findsWidgets);
    expect(find.text('Recalcular'), findsNothing);
  });

  testWidgets('account menu Recalcular carteira dispatches reconcile', (
    tester,
  ) async {
    final authBloc = _MockAuthBloc();
    final portfolioBloc = _MockPortfolioBloc();
    final healthCubit = _MockApiHealthCubit();
    when(() => authBloc.state).thenReturn(
      AuthState(status: AuthStatus.guest, session: AuthSessionEntity.guest()),
    );
    when(() => portfolioBloc.state).thenReturn(const PortfolioState());
    when(() => healthCubit.state).thenReturn(const ApiHealthState());

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>(create: (_) => ThemeCubit(prefs)),
          BlocProvider<PrivacyCubit>(create: (_) => PrivacyCubit(prefs)),
          BlocProvider<A11yCubit>(create: (_) => A11yCubit(prefs)),
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<PortfolioBloc>.value(value: portfolioBloc),
          BlocProvider<ApiHealthCubit>.value(value: healthCubit),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => AuthControlSheet.show(context),
                child: const Text('Abrir conta'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Abrir conta'));
    await tester.pumpAndSettle();
    expect(find.text('Forçar sincronização de cotações'), findsOneWidget);
    expect(find.text('Recalcular carteira'), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const Key('account_recalculate_portfolio_button')),
    );
    await tester.tap(find.byKey(const Key('account_recalculate_portfolio_button')));
    await tester.pumpAndSettle();
    verify(
      () => portfolioBloc.add(const PortfolioReconcileRequested()),
    ).called(1);
  });

  testWidgets('mobile Mais to Conta e Nuvem shows Recalcular carteira', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final authBloc = _MockAuthBloc();
    final portfolioBloc = _MockPortfolioBloc();
    final healthCubit = _MockApiHealthCubit();
    when(() => authBloc.state).thenReturn(
      AuthState(status: AuthStatus.guest, session: AuthSessionEntity.guest()),
    );
    when(() => portfolioBloc.state).thenReturn(const PortfolioState());
    when(() => healthCubit.state).thenReturn(const ApiHealthState());

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>(create: (_) => ThemeCubit(prefs)),
          BlocProvider<PrivacyCubit>(create: (_) => PrivacyCubit(prefs)),
          BlocProvider<A11yCubit>(create: (_) => A11yCubit(prefs)),
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<PortfolioBloc>.value(value: portfolioBloc),
          BlocProvider<ApiHealthCubit>.value(value: healthCubit),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: Builder(
            builder: (context) => AppShell(
              currentIndex: AppDestination.visaoGeral.index,
              onSelectDestination: (_) {},
              body: const SizedBox.shrink(),
              onOpenAccountSheet: () => AuthControlSheet.show(context),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mais'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Conta e Nuvem'));
    await tester.pumpAndSettle();
    expect(find.text('Recalcular carteira'), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const Key('account_recalculate_portfolio_button')),
    );
    await tester.tap(find.byKey(const Key('account_recalculate_portfolio_button')));
    await tester.pumpAndSettle();
    verify(
      () => portfolioBloc.add(const PortfolioReconcileRequested()),
    ).called(1);
  });
}
