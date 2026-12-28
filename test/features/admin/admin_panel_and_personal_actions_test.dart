import 'dart:async';

import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';
import 'package:comprei_no_topo_app/app/admin_panel.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/network/cnt_auth_client.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/a11y_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/api_health_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/pages/admin_panel_page.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/app/account_tools.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/app/portfolio_overview.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/tap_tab.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

class _MockPortfolioBloc extends MockBloc<PortfolioEvent, PortfolioState>
    implements PortfolioBloc {}

class _MockPriceAlertsBloc extends MockBloc<PriceAlertsEvent, PriceAlertsState>
    implements PriceAlertsBloc {}

class _MockApiHealthCubit extends MockCubit<ApiHealthState>
    implements ApiHealthCubit {}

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

void main() {
  late SharedPreferences prefs;
  setUpAll(() {
    registerFallbackValue(const PortfolioReconcileRequested());
    registerFallbackValue(const PortfolioLiveQuotesRequested());
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  test('A administração é exclusiva do perfil autorizado', () {
    expect(
      AppDestination.mobileOverflowFor(isAdmin: false),
      isNot(contains(AppDestination.administracao)),
    );
    expect(
      AppDestination.mobileOverflowFor(isAdmin: true),
      contains(AppDestination.administracao),
    );
    expect(AppDestination.values.where((d) => d.path.startsWith('/admin')), [
      AppDestination.administracao,
    ]);
  });

  testWidgets(
    'admin follows verification and revocation without reopening the route',
    (tester) async {
      final auth = _MockAuthBloc();
      final health = _MockApiHealthCubit();
      final changes = StreamController<AuthState>();
      addTearDown(changes.close);
      whenListen(auth, changes.stream, initialState: AuthState.initial());
      when(() => health.state)
          .thenReturn(const ApiHealthState(status: HealthLoadStatus.offline));
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.light(),
          home: Scaffold(
            body: MultiBlocProvider(
              providers: [
                BlocProvider<AuthBloc>.value(value: auth),
                BlocProvider<ApiHealthCubit>.value(value: health),
              ],
              child: const AppAdminPanelPage(),
            ),
          ),
        ),
      );
      expect(find.text('Verificando acesso à administração'), findsOneWidget);
      final allowed = _auth(isAdmin: true);
      changes.add(allowed);
      await tester.pumpAndSettle();
      expect(find.text('Verificar conexão'), findsOneWidget);
      changes.add(allowed.copyWith(status: AuthStatus.forbidden));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('admin_page_restricted')), findsOneWidget);
      expect(find.byType(AdminStatusCard), findsNothing);
      verifyNever(() => health.checkHealth());
    },
  );

  for (final width in [390.0, 768.0, 1200.0, 1440.0]) {
    for (final dark in [false, true]) {
      testWidgets('Administração mostra saúde sem ações manuais $width $dark', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final auth = _MockAuthBloc();
        final health = _MockApiHealthCubit();
        when(() => auth.state).thenReturn(_auth(isAdmin: true));
        when(() => health.state)
            .thenReturn(const ApiHealthState(status: HealthLoadStatus.offline));
        when(() => health.checkHealth()).thenAnswer((_) async {});
        await tester.pumpWidget(
          MaterialApp(
            theme: dark ? CntTheme.dark() : CntTheme.light(),
            home: Scaffold(
              body: MultiBlocProvider(
                providers: [
                  BlocProvider<AuthBloc>.value(value: auth),
                  BlocProvider<ApiHealthCubit>.value(value: health),
                ],
                child: const AppAdminPanelPage(),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(find.byType(AdminStatusCard), findsOneWidget);
        expect(find.text('Status da API'), findsOneWidget);
        expect(find.byKey(const Key('admin_page_restricted')), findsNothing);
        for (final key in [
          'admin_upload_dump_button',
          'admin_refresh_snapshots_button',
          'admin_dividend_reconciliation_card',
          'admin_dividend_confirm_button',
        ]) {
          expect(find.byKey(Key(key), skipOffstage: false), findsNothing);
        }
        await tester.tap(find.text('Verificar conexão'));
        verify(() => health.checkHealth()).called(1);
      });
    }
  }

  testWidgets('non-admin still sees restricted admin warning', (tester) async {
    final authBloc = _MockAuthBloc();
    when(() => authBloc.state).thenReturn(_auth(isAdmin: false));

    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: BlocProvider<AuthBloc>.value(
          value: authBloc,
          child: const AppAdminPanelPage(),
        ),
      ),
    );

    expect(find.byKey(const Key('admin_page_restricted')), findsOneWidget);
    expect(find.text('Acesso restrito'), findsOneWidget);
    expect(
      find.byKey(const Key('admin_dividend_reconciliation_card')),
      findsNothing,
    );
  });

  testWidgets(
    'overview shows TWR without selectors and masks personal figures',
    (tester) async {
      Future<void> pumpOverview(
        Size size, {
        bool withManagement = false,
      }) async {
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
            quotesSettled: true,
            snapshot: PortfolioSnapshot(
              returnReport: withManagement
                  ? decodeReturnReport({
                      'revision': 'demo',
                      'portfolio': {
                        'points': [
                          {
                            'input': {'month': '2026-12', 'cdiPct': 0.4},
                          },
                        ],
                      },
                      'through': '2026-12-14',
                      'dailyTwr': {
                        'method': 'daily_twr',
                        'managementOnly': true,
                        'scope': 'portfolio_including_rdb',
                        'rdbSource': 'ledger',
                        'months': [
                          {
                            'month': '2026-12',
                            'returnPct': -2.25,
                            'linkedPct': -2.25,
                            'dietzPct': -2,
                            'provisional': true,
                            'quality': 'estimated',
                            'estimates': {'ledger_cost': 1},
                            'blockers': <String, int>{},
                          },
                        ],
                      },
                    })
                  : null,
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
              BlocProvider<PrivacyCubit>(
                create: (_) => PrivacyCubit(SharedDevicePreferences(prefs)),
              ),
              AppPortfolioScope.value(value: portfolioBloc),
              BlocProvider<PriceAlertsBloc>.value(value: alertsBloc),
            ],
            child: MediaQuery(
              data: MediaQueryData(size: size),
              child: MaterialApp(
                theme: CntTheme.dark(),
                home: const Scaffold(body: AppPortfolioOverview()),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
      }

      for (final size in [const Size(390, 844), const Size(1200, 900)]) {
        await tester.pumpWidget(const SizedBox.shrink());
        await pumpOverview(size);
        expect(find.text('Evolução do patrimônio'), findsOneWidget);
        expect(find.text('Rentabilidade'), findsWidgets);
        expect(find.text('Acumulado indisponível'), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
        await pumpOverview(size, withManagement: true);
        expect(find.text('Rentabilidade'), findsNWidgets(2));
        // The first one is the KPI; the second opens the history.
        await tester.ensureVisible(find.text('Rentabilidade').last);
        await tester.tap(find.text('Rentabilidade').last);
        await tester.pumpAndSettle();
        expect(find.text('Comparar com'), findsOneWidget);
        await tester.ensureVisible(find.text('CDI').first);
        await tester.tap(find.text('CDI').first);
        await tester.pumpAndSettle();
        expect(find.textContaining('Período comum'), findsOneWidget);
        await tapTab(tester, find.text('Evolução do patrimônio'));
        await tester.pumpAndSettle();
        expect(find.text('Comparar com'), findsNothing);
        expect(find.text('Saúde e risco da carteira'), findsOneWidget);
        expect(find.text('Metas por classe'), findsOneWidget);
        expect(find.text('−2,25%'), findsWidgets);
        expect(
          find.textContaining('Cálculo diário · Estimado'),
          findsOneWidget,
        );
        for (final text in [
          'Ver histórico',
          'Comparar:',
          'Retorno %',
          'Recalcular',
          'Histórico mensal e anual',
          'Memória da rentabilidade',
          'Dietz',
        ]) {
          expect(find.textContaining(text), findsNothing);
        }
        final privacy = tester
            .element(find.byType(AppPortfolioOverview))
            .read<PrivacyCubit>();
        await privacy.setMasked(true);
        await tester.pumpAndSettle();
        expect(find.textContaining('−2,25%'), findsNothing);
        expect(
          find.textContaining('110.000', findRichText: true),
          findsNothing,
        );
        // The shape stays without its values. The return has no shape to show.
        expect(find.byType(CntWealthEvolutionChart), findsOneWidget);
        await tapTab(tester, find.text('Rentabilidade').last);
        await tester.pumpAndSettle();
        expect(find.text('Rentabilidade oculta'), findsOneWidget);
        await privacy.setMasked(false);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    },
  );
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
          BlocProvider<ThemeCubit>(
            create: (_) => ThemeCubit(SharedDevicePreferences(prefs)),
          ),
          BlocProvider<PrivacyCubit>(
            create: (_) => PrivacyCubit(SharedDevicePreferences(prefs)),
          ),
          BlocProvider<A11yCubit>(
            create: (_) => A11yCubit(SharedDevicePreferences(prefs)),
          ),
          BlocProvider<AuthBloc>.value(value: authBloc),
          AppPortfolioScope.value(value: portfolioBloc),
          BlocProvider<ApiHealthCubit>.value(value: healthCubit),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showAccountTools(context),
                child: const Text('Abrir conta'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Abrir conta'));
    await tester.pumpAndSettle();
    expect(find.text('Preferências'), findsOneWidget);
    expect(find.text('Recalcular carteira'), findsNothing);
    await tester.tap(find.text('Carteira'));
    await tester.pumpAndSettle();
    expect(find.text('Atualizar cotações'), findsOneWidget);
    expect(find.text('Recalcular carteira'), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const Key('account_recalculate_portfolio_button')),
    );
    await tester.tap(
      find.byKey(const Key('account_recalculate_portfolio_button')),
    );
    await tester.pumpAndSettle();
    verify(() => portfolioBloc.add(const PortfolioReconcileRequested()))
        .called(1);
  });

  testWidgets('mobile Mais to Conta e preferências shows Recalcular carteira', (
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
          BlocProvider<ThemeCubit>(
            create: (_) => ThemeCubit(SharedDevicePreferences(prefs)),
          ),
          BlocProvider<PrivacyCubit>(
            create: (_) => PrivacyCubit(SharedDevicePreferences(prefs)),
          ),
          BlocProvider<A11yCubit>(
            create: (_) => A11yCubit(SharedDevicePreferences(prefs)),
          ),
          BlocProvider<AuthBloc>.value(value: authBloc),
          AppPortfolioScope.value(value: portfolioBloc),
          BlocProvider<ApiHealthCubit>.value(value: healthCubit),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: Builder(
            builder: (context) => AppShell(
              currentIndex: AppDestination.visaoGeral.index,
              onSelectDestination: (_) {},
              body: const SizedBox.shrink(),
              onOpenAccountSheet: () => showAccountTools(context),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mais'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Conta e preferências'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Carteira'));
    await tester.pumpAndSettle();
    expect(find.text('Recalcular carteira'), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const Key('account_recalculate_portfolio_button')),
    );
    await tester.tap(
      find.byKey(const Key('account_recalculate_portfolio_button')),
    );
    await tester.pumpAndSettle();
    verify(() => portfolioBloc.add(const PortfolioReconcileRequested()))
        .called(1);
  });
}
