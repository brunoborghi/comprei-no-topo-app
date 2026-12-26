import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';

import 'dart:async';

import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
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
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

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
  test('Cancelar consulta descarta resposta atrasada', () async {
    final repo = _MockAdminDividendDataSource();
    final pending = Completer<Result<AdminDividendDiagnosis>>();
    when(() => repo.fetchSources('PETR4', cancelled: any(named: 'cancelled')))
        .thenAnswer((_) => pending.future);
    final cubit = DividendReconciliationCubit(repo);
    final result = cubit.diagnose('PETR4');
    cubit.cancelDiagnosis();
    pending.complete(Success(_petr4Diagnosis()));
    await result;
    expect(cubit.state.status, DividendReconciliationStatus.idle);
    expect(cubit.state.diagnosis, isNull);
    await cubit.close();
  });

  setUpAll(() {
    registerFallbackValue(const PortfolioReconcileRequested());
    registerFallbackValue(const PortfolioLiveQuotesRequested());
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  test(
    'Conciliação descarta diagnóstico alterado e fonte indisponível',
    () async {
      final repo = _MockAdminDividendDataSource();
      when(() => repo.fetchSources('PETR4', cancelled: any(named: 'cancelled')))
          .thenAnswer((_) async => Success(_petr4Diagnosis()));
      final cubit = DividendReconciliationCubit(repo);
      await cubit.diagnose('  ');
      expect(cubit.state.status, DividendReconciliationStatus.failure);
      await cubit.diagnose('petr4');
      cubit.selectSource('b3');
      expect(cubit.state.selectedSource, isNull);
      cubit.selectSource('yahoo');
      expect(cubit.state.selectedSource, 'yahoo');
      cubit.editTicker('VALE3');
      expect(cubit.state.diagnosis, isNull);
      expect(cubit.state.selectedSource, isNull);
      await cubit.confirmSelected();
      verifyNever(
        () => repo.confirm(
          ticker: any(named: 'ticker'),
          chosenSource: any(named: 'chosenSource'),
          version: 'version1',
          acceptEventCap: any(named: 'acceptEventCap'),
        ),
      );
      await cubit.close();
    },
  );
  for (final width in [
    320.0,
    360.0,
    390.0,
    600.0,
    679.0,
    680.0,
    1039.0,
    1040.0,
    1200.0,
    1440.0,
  ]) {
    for (final dark in [false, true]) {
      testWidgets(
        'Consulta administrativa com atraso e nova tentativa $width $dark',
        (tester) async {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final repo = _MockAdminDividendDataSource();
          final pending = Completer<Result<AdminDividendDiagnosis>>();
          when(
            () =>
                repo.fetchSources('PETR4', cancelled: any(named: 'cancelled')),
          ).thenAnswer((_) => pending.future);
          final cubit = DividendReconciliationCubit(repo);
          addTearDown(cubit.close);
          await tester.pumpWidget(
            MaterialApp(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(width == 1040 ? 2 : 1),
                ),
                child: child!,
              ),
              theme: dark ? CntTheme.dark() : CntTheme.light(),
              home: Scaffold(
                body: BlocProvider.value(
                  value: cubit,
                  child: const SingleChildScrollView(
                    child: DividendReconciliationPanel(),
                  ),
                ),
              ),
            ),
          );
          void checkAlignment() {
            final button = tester.getRect(
              find.byKey(const Key('admin_dividend_consult_button')),
            );
            final input = tester.getRect(
              find
                  .descendant(
                    of: find.byType(CntFieldWell),
                    matching: find.byType(AnimatedContainer),
                  )
                  .first,
            );
            if (width < 600 || width == 1040) {
              expect(button.top - input.bottom, closeTo(12, 0.1));
              expect(button.width, input.width);
            } else {
              expect(button.bottom, input.bottom);
              expect(button.height, greaterThanOrEqualTo(44));
              expect(button.height, closeTo(input.height, 4));
            }
          }

          checkAlignment();
          await tester.tap(
            find.byKey(const Key('admin_dividend_consult_button')),
          );
          await tester.pump();
          expect(find.byType(CntAreaSkeleton), findsOneWidget);
          checkAlignment();
          await cubit.diagnose('PETR4');
          verify(
            () =>
                repo.fetchSources('PETR4', cancelled: any(named: 'cancelled')),
          ).called(1);
          pending.complete(
            const Err(
              ServerFailure(
                message:
                    'Não foi possível consultar as fontes. Confira a conexão e o ticker.',
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('Consultar novamente'), findsOneWidget);
          checkAlignment();
          expect(find.textContaining('internal'), findsNothing);
          when(
            () =>
                repo.fetchSources('PETR4', cancelled: any(named: 'cancelled')),
          ).thenAnswer((_) async => Success(_petr4Diagnosis()));
          await tester.tap(find.text('Consultar novamente'));
          await tester.pumpAndSettle();
          expect(find.textContaining('B3 · timeout'), findsOneWidget);
          await tester.enterText(
            find.byKey(const Key('admin_dividend_ticker_field')),
            'VALE3',
          );
          await tester.pump();
          expect(find.textContaining('B3 · timeout'), findsNothing);
        },
      );
    }
  }
  testWidgets(
    'admin diagnosis shows B3 timeout and Yahoo without paymentDate',
    (tester) async {
      final datasource = _MockAdminDividendDataSource();
      final portfolioBloc = _MockPortfolioBloc();
      when(() => portfolioBloc.state).thenReturn(const PortfolioState());
      when(
        () => datasource.fetchSources(
          'PETR4',
          cancelled: any(named: 'cancelled'),
        ),
      ).thenAnswer((_) async => Success(_petr4Diagnosis()));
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
      verify(
        () => datasource.fetchSources(
          'PETR4',
          cancelled: any(named: 'cancelled'),
        ),
      ).called(1);
      verifyNever(
        () => datasource.confirm(
          ticker: any(named: 'ticker'),
          chosenSource: any(named: 'chosenSource'),
          version: 'version1',
          acceptEventCap: any(named: 'acceptEventCap'),
        ),
      );
    },
  );

  testWidgets('preview does not write and confirm calls confirm endpoint', (
    tester,
  ) async {
    final datasource = _MockAdminDividendDataSource();
    final portfolioBloc = _MockPortfolioBloc();
    when(() => portfolioBloc.state).thenReturn(const PortfolioState());
    when(
      () =>
          datasource.fetchSources('PETR4', cancelled: any(named: 'cancelled')),
    ).thenAnswer((_) async => Success(_petr4Diagnosis()));
    when(() => datasource.preview(ticker: 'PETR4', chosenSource: 'yahoo'))
        .thenAnswer(
          (_) async => Success(
            AdminDividendPreview(
              ticker: 'PETR4',
              chosenSource: 'yahoo',
              windowStart: '2026-04-20',
              windowEnd: '2026-12-22',
              proposedEvents: [],
              keptEvents: [],
              removedEvents: [],
              unreplacedExits: [],
              version: 'version1',
              expiresAt: DateTime.utc(2099),
              exceedsEventCap: false,
              proposedCount: 0,
            ),
          ),
        );
    when(
      () => datasource.confirm(
        ticker: 'PETR4',
        chosenSource: 'yahoo',
        version: 'version1',
        acceptEventCap: false,
      ),
    ).thenAnswer((_) async => const Success(null));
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
    await tester.ensureVisible(
      find.byKey(const Key('admin_dividend_choose_yahoo')),
    );
    await tester.tap(find.byKey(const Key('admin_dividend_choose_yahoo')));
    await tester.pump();
    await tester.ensureVisible(
      find.byKey(const Key('admin_dividend_preview_button')),
    );
    await tester.tap(find.byKey(const Key('admin_dividend_preview_button')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('admin_dividend_preview_block')),
      findsOneWidget,
    );
    verify(() => datasource.preview(ticker: 'PETR4', chosenSource: 'yahoo'))
        .called(1);
    verifyNever(
      () => datasource.confirm(
        ticker: any(named: 'ticker'),
        chosenSource: any(named: 'chosenSource'),
        version: 'version1',
        acceptEventCap: any(named: 'acceptEventCap'),
      ),
    );

    await tester.ensureVisible(
      find.byKey(const Key('admin_dividend_confirm_button')),
    );
    await tester.tap(find.byKey(const Key('admin_dividend_confirm_button')));
    await tester.pumpAndSettle();
    verify(
      () => datasource.confirm(
        ticker: 'PETR4',
        chosenSource: 'yahoo',
        version: 'version1',
        acceptEventCap: false,
      ),
    ).called(1);
  });

  testWidgets('confirm reconciles only the admin wallet once', (tester) async {
    final datasource = _MockAdminDividendDataSource();
    final portfolioBloc = _MockPortfolioBloc();
    when(() => portfolioBloc.state).thenReturn(const PortfolioState());
    when(
      () =>
          datasource.fetchSources('PETR4', cancelled: any(named: 'cancelled')),
    ).thenAnswer((_) async => Success(_petr4Diagnosis()));
    when(() => datasource.preview(ticker: 'PETR4', chosenSource: 'yahoo'))
        .thenAnswer(
          (_) async => Success(
            AdminDividendPreview(
              ticker: 'PETR4',
              chosenSource: 'yahoo',
              windowStart: '2026-04-20',
              windowEnd: '2026-12-22',
              proposedEvents: [],
              keptEvents: [],
              removedEvents: [],
              unreplacedExits: [],
              version: 'version1',
              expiresAt: DateTime.utc(2099),
              exceedsEventCap: false,
              proposedCount: 0,
            ),
          ),
        );
    when(
      () => datasource.confirm(
        ticker: 'PETR4',
        chosenSource: 'yahoo',
        version: 'version1',
        acceptEventCap: false,
      ),
    ).thenAnswer((_) async => const Success(null));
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
    await tester.ensureVisible(
      find.byKey(const Key('admin_dividend_confirm_button')),
    );
    await tester.tap(find.byKey(const Key('admin_dividend_confirm_button')));
    await tester.pumpAndSettle();

    verify(() => portfolioBloc.add(const PortfolioReconcileRequested()))
        .called(1);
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
            snapshot: PortfolioSnapshot(
              returnReport: withManagement
                  ? {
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
                    }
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
        expect(tester.takeException(), isNull);
      }

      for (final size in [const Size(390, 844), const Size(1200, 900)]) {
        await tester.pumpWidget(const SizedBox.shrink());
        await pumpOverview(size);
        expect(find.text('Evolução Patrimonial'), findsOneWidget);
        expect(find.text('Rentabilidade acumulada'), findsOneWidget);
        expect(find.text('Acumulado indisponível'), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
        await pumpOverview(size, withManagement: true);
        expect(find.text('Rentabilidade'), findsOneWidget);
        await tester.ensureVisible(find.text('Rentabilidade'));
        await tester.tap(find.text('Rentabilidade'));
        await tester.pumpAndSettle();
        expect(find.text('Comparar com'), findsOneWidget);
        await tester.ensureVisible(find.text('CDI').first);
        await tester.tap(find.text('CDI').first);
        await tester.pumpAndSettle();
        expect(find.textContaining('Período comum'), findsOneWidget);
        await tester.ensureVisible(find.text('Evolução Patrimonial'));
        await tester.tap(find.text('Evolução Patrimonial'));
        await tester.pumpAndSettle();
        expect(find.text('Comparar com'), findsNothing);
        expect(find.text('Saúde e Risco da Carteira'), findsOneWidget);
        expect(find.text('Metas e rebalanceamento'), findsOneWidget);
        expect(find.text('-2,25%'), findsWidgets);
        expect(
          find.textContaining('TWR diário · com RDB · Estimado'),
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
            .element(find.byType(PortfolioOverviewPage))
            .read<PrivacyCubit>();
        await privacy.setMasked(true);
        await tester.pumpAndSettle();
        expect(find.textContaining('-2,25%'), findsNothing);
        expect(find.text('Patrimônio oculto'), findsOneWidget);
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
