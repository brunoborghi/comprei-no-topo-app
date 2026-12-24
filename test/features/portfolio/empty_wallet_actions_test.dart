import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/pages/assets_page.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/pages/dividends_ledger_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/price_alerts_bloc.dart';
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

class _MockPortfolioBloc extends Mock implements PortfolioBloc {}

class _MockPriceAlertsBloc extends Mock implements PriceAlertsBloc {}

void main() {
  setUpAll(() {
    registerFallbackValue(const PortfolioLiveQuotesRequested());
    registerFallbackValue(
      const PortfolioSubscriptionRequested(
        ownerId: 'fixture',
        isAuthenticated: true,
      ),
    );
  });

  testWidgets('Loading layouts fit a narrow phone with text at 200%', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final privacy = PrivacyCubit(await SharedPreferences.getInstance());
    addTearDown(privacy.close);
    await tester.pumpWidget(
      BlocProvider<PrivacyCubit>.value(
        value: privacy,
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const MediaQuery(
            data: MediaQueryData(
              size: Size(320, 800),
              textScaler: TextScaler.linear(2),
            ),
            child: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ExecutiveKpiStrip(
                      summary: null,
                      assetCount: 0,
                      activeAlertsCount: 0,
                      columns: 1,
                    ),
                    AssetPositionRow(byClass: true),
                    AssetPositionRow(byClass: false),
                    DividendKpiCard(topLeft: 'Recebido em 2026', compact: true),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(CntAreaSkeleton), findsWidgets);
  });

  testWidgets(
    'Resumo em leitura mantém cards e períodos em 320 px com texto a 200%',
    (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      SharedPreferences.setMockInitialValues({});
      final privacy = PrivacyCubit(await SharedPreferences.getInstance());
      addTearDown(privacy.close);
      final portfolio = _MockPortfolioBloc();
      when(() => portfolio.state).thenReturn(
        const PortfolioState(
          ownerId: 'fixture',
          isAuthenticated: true,
          status: PortfolioLoadStatus.loading,
          readInProgress: true,
        ),
      );
      when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
      final alerts = _MockPriceAlertsBloc();
      when(() => alerts.state).thenReturn(const PriceAlertsState());
      when(() => alerts.stream).thenAnswer((_) => const Stream.empty());
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<PrivacyCubit>.value(value: privacy),
            BlocProvider<PortfolioBloc>.value(value: portfolio),
            BlocProvider<PriceAlertsBloc>.value(value: alerts),
          ],
          child: MaterialApp(
            theme: CntTheme.dark(),
            home: const Scaffold(body: PortfolioOverviewPage()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      for (final label in [
        'Patrimônio total',
        'Evolução Patrimonial',
        'Retorno %',
        'Volatilidade anual',
        'Maiores altas',
        'Próximos proventos',
        'Metas e rebalanceamento',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      await tester.ensureVisible(find.text('Retorno %'));
      await tester.tap(find.text('Retorno %'));
      await tester.pumpAndSettle();
      expect(find.byType(CntAreaSkeleton), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );

  for (final dark in [false, true]) {
    for (final width in [390.0, 1200.0]) {
      testWidgets(
        'unavailable and closed wallet are not first access ($width dark=$dark)',
        (tester) async {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          SharedPreferences.setMockInitialValues({});
          final privacy = PrivacyCubit(await SharedPreferences.getInstance());
          addTearDown(privacy.close);
          final portfolio = _MockPortfolioBloc();
          when(() => portfolio.state).thenReturn(
            const PortfolioState(
              ownerId: 'fixture',
              isAuthenticated: true,
              status: PortfolioLoadStatus.failure,
              readFailed: true,
            ),
          );
          when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
          final alerts = _MockPriceAlertsBloc();
          when(() => alerts.state).thenReturn(const PriceAlertsState());
          when(() => alerts.stream).thenAnswer((_) => const Stream.empty());
          Future<void> pump(Key key, {bool assets = false}) =>
              tester.pumpWidget(
                MultiBlocProvider(
                  providers: [
                    BlocProvider<PrivacyCubit>.value(value: privacy),
                    BlocProvider<PortfolioBloc>.value(value: portfolio),
                    BlocProvider<PriceAlertsBloc>.value(value: alerts),
                  ],
                  child: MaterialApp(
                    key: key,
                    theme: dark ? CntTheme.dark() : CntTheme.light(),
                    home: Scaffold(
                      body: assets
                          ? const AssetsPage()
                          : const PortfolioOverviewPage(),
                    ),
                  ),
                ),
              );
          for (final assets in [true, false]) {
            when(() => portfolio.state).thenReturn(
              const PortfolioState(
                isAuthenticated: true,
                ownerId: 'fixture',
                status: PortfolioLoadStatus.loading,
                readInProgress: true,
              ),
            );
            await pump(UniqueKey(), assets: assets);
            await tester.pump(const Duration(seconds: 6));
            expect(
              tester
                  .widgetList<CntAreaSkeleton>(find.byType(CntAreaSkeleton))
                  .map((e) => e.area),
              contains(assets ? SkeletonArea.assets : SkeletonArea.overview),
            );
            if (!assets) {
              expect(find.text('Resumo da carteira'), findsOneWidget);
              expect(find.text('Evolução Patrimonial'), findsOneWidget);
              expect(find.text('Saúde e Risco da Carteira'), findsOneWidget);
              expect(find.text('Patrimônio total'), findsOneWidget);
              expect(find.text('Retorno %'), findsOneWidget);
              expect(find.byType(LinearProgressIndicator), findsNothing);
            }
            expect(find.text('Importar'), findsNothing);
            when(() => portfolio.state).thenReturn(
              const PortfolioState(
                isAuthenticated: true,
                ownerId: 'fixture',
                status: PortfolioLoadStatus.failure,
                readFailed: true,
              ),
            );
            await pump(UniqueKey(), assets: assets);
            expect(find.byType(CntAreaSkeleton), findsNothing);
            expect(find.text('Tentar novamente'), findsOneWidget);
          }
          await pump(const ValueKey('failed'));
          await tester.pump();
          expect(find.text('Tentar novamente'), findsOneWidget);
          expect(find.text('Importar'), findsNothing);
          const summary = PortfolioSummaryEntity(
            totalBalanceBrl: 0,
            totalInvestedBrl: 0,
            totalProfitBrl: 0,
            totalProfitPct: 0,
            weightedDy12mPct: 0,
            projectedAnnualDividendsBrl: 0,
            top3ConcentrationPct: 0,
            allocations: [],
            topGainers: [],
            topLosers: [],
            topPositions: [],
          );
          when(() => portfolio.state).thenReturn(
            const PortfolioState(
              ownerId: 'fixture',
              isAuthenticated: true,
              status: PortfolioLoadStatus.ready,
              summary: summary,
              snapshot: PortfolioSnapshot(
                consolidatedHistory: [
                  MonthlyWealthPointEntity(
                    month: '2026-01',
                    label: 'Jan/26',
                    wealthBrl: 100,
                    investedBrl: 100,
                  ),
                ],
              ),
            ),
          );
          await pump(const ValueKey('closed'));
          await tester.pump();
          expect(find.text('Consultar extrato'), findsOneWidget);
          await pump(UniqueKey(), assets: true);
          expect(find.text('Consultar extrato'), findsOneWidget);
          expect(find.text('Importar'), findsNothing);
          when(() => portfolio.state).thenReturn(
            const PortfolioState(
              isAuthenticated: true,
              ownerId: 'fixture',
              status: PortfolioLoadStatus.ready,
              summary: summary,
            ),
          );
          for (final assets in [true, false]) {
            await pump(UniqueKey(), assets: assets);
            for (final action in ['Lançar', 'Importar', 'Explorar']) {
              expect(find.text(action), findsOneWidget);
            }
            expect(find.byType(TextField), findsNothing);
            expect(tester.takeException(), isNull);
          }
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('conta sem posição oferece importar, lançar ou explorar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final privacy = PrivacyCubit(prefs);
    addTearDown(privacy.close);

    const summary = PortfolioSummaryEntity(
      totalBalanceBrl: 0,
      totalInvestedBrl: 0,
      totalProfitBrl: 0,
      totalProfitPct: 0,
      weightedDy12mPct: 0,
      projectedAnnualDividendsBrl: 0,
      top3ConcentrationPct: 0,
      allocations: [],
      topGainers: [],
      topLosers: [],
      topPositions: [],
    );

    final portfolio = _MockPortfolioBloc();
    when(() => portfolio.state).thenReturn(
      const PortfolioState(
        status: PortfolioLoadStatus.ready,
        snapshot: PortfolioSnapshot(),
        summary: summary,
      ),
    );
    when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
    when(() => portfolio.close()).thenAnswer((_) async {});
    when(() => portfolio.add(any())).thenReturn(null);

    final alerts = _MockPriceAlertsBloc();
    when(() => alerts.state).thenReturn(const PriceAlertsState());
    when(() => alerts.stream).thenAnswer((_) => const Stream.empty());
    when(() => alerts.close()).thenAnswer((_) async {});

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<PrivacyCubit>.value(value: privacy),
          BlocProvider<PortfolioBloc>.value(value: portfolio),
          BlocProvider<PriceAlertsBloc>.value(value: alerts),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const Scaffold(body: PortfolioOverviewPage()),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Carregando carteira...'), findsNothing);
    expect(find.text('Importar'), findsOneWidget);
    expect(find.text('Lançar'), findsOneWidget);
    expect(find.text('Explorar'), findsOneWidget);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<PrivacyCubit>.value(value: privacy),
          BlocProvider<PortfolioBloc>.value(value: portfolio),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const Scaffold(body: AssetsPage()),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Nenhum ativo encontrado.'), findsNothing);
    expect(find.text('Importar'), findsOneWidget);
    expect(find.text('Lançar'), findsOneWidget);
    expect(find.text('Explorar'), findsOneWidget);
  });
}
