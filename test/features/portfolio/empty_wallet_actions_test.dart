import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_treemap.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/pages/assets_page.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/pages/dividends_ledger_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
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

import '../../support/pump_loading.dart';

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

  testWidgets(
    'Os rankings compartilham linhas e o risco alinha seis métricas',
    (tester) async {
      tester.view.physicalSize = const Size(1900, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final privacy = PrivacyCubit(
        SharedDevicePreferences(await SharedPreferences.getInstance()),
      );
      addTearDown(privacy.close);
      PortfolioAssetEntity asset(String ticker, double change) =>
          PortfolioAssetEntity(
            id: ticker,
            ownerId: 'guest',
            ticker: ticker,
            name: ticker,
            assetClass: AssetClass.acoesBr,
            sector: change < 0 ? '' : 'Outros',
            currency: CurrencyCode.brl,
            quantity: 10,
            avgPrice: 10,
            currentPrice: 12,
            fxRate: 1,
            balanceBrl: 120,
            investedBrl: 100,
            dailyChangePct: change,
            createdAt: DateTime(2026),
            updatedAt: DateTime(2026),
          );
      final summary = PortfolioSummaryEntity(
        totalBalanceBrl: 240,
        totalInvestedBrl: 200,
        totalProfitBrl: 40,
        totalProfitPct: 20,
        weightedDy12mPct: 0,
        projectedAnnualDividendsBrl: 0,
        top3ConcentrationPct: 100,
        allocations: const [],
        topGainers: [asset('ALTA1', 1), asset('ALTA2', .5)],
        topLosers: [asset('BAIXA1', -1), asset('BAIXA2', -.5)],
        topPositions: [asset('TOP1', 0), asset('TOP2', 0)],
      );
      await tester.pumpWidget(
        BlocProvider.value(
          value: privacy,
          child: MaterialApp(
            theme: CntTheme.dark(),
            home: Scaffold(
              body: Column(
                children: [
                  MoversAndTopPositionsGrid(summary: summary, isWide: true),
                  PortfolioHealthRiskCard(
                    summary: summary,
                    assets: summary.topPositions,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      Rect bounds(String ticker) => tester.getRect(
        find.ancestor(
          of: find.text(ticker).first,
          matching: find.byType(CntDataRow),
        ),
      );
      for (final rank in [1, 2]) {
        final reference = bounds('ALTA$rank');
        for (final other in [bounds('BAIXA$rank'), bounds('TOP$rank')]) {
          expect(other.top, closeTo(reference.top, .5));
          expect(other.bottom, closeTo(reference.bottom, .5));
        }
      }
      final y = tester.getTopLeft(find.text('Diversificação')).dy;
      for (final label in ['Oscilação anual', 'Perda em mês ruim']) {
        expect(tester.getTopLeft(find.text(label)).dy, closeTo(y, .5));
      }
      // The other signals stay in Risco e metas.
      expect(find.text('Retorno pelo risco'), findsNothing);
      expect(find.text('Reação à bolsa'), findsNothing);
      await privacy.setMasked(true);
      await tester.pump();
      expect(find.textContaining('•', findRichText: true), findsWidgets);
      expect(find.textContaining('120,00', findRichText: true), findsNothing);
      expect(find.textContaining('20,00%'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('O mapa é a segunda visão das posições e só nas telas largas', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1300, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final privacy = PrivacyCubit(
      SharedDevicePreferences(await SharedPreferences.getInstance()),
    );
    addTearDown(privacy.close);
    final position = PortfolioAssetEntity(
      id: 'wege3',
      ownerId: 'fixture',
      ticker: 'WEGE3',
      name: 'WEG',
      sector: 'Bens industriais',
      assetClass: AssetClass.acoesBr,
      currency: CurrencyCode.brl,
      quantity: 10,
      avgPrice: 10,
      currentPrice: 12,
      fxRate: 1,
      balanceBrl: 120,
      investedBrl: 100,
      dailyChangePct: 1,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );
    Future<void> pump({required bool wide}) => tester.pumpWidget(
      BlocProvider.value(
        value: privacy,
        child: MaterialApp(
          theme: CntTheme.dark(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: MoversAndTopPositionsGrid(
                summary: null,
                isWide: wide,
                positions: [position],
              ),
            ),
          ),
        ),
      ),
    );
    await pump(wide: true);
    expect(find.text('Maiores altas'), findsOneWidget);
    expect(find.byType(CntTreemap), findsNothing);
    await tester.tap(find.text('Mapa'));
    await tester.pumpAndSettle();
    final map = tester.widget<CntTreemap>(find.byType(CntTreemap));
    expect(map.items.single.change, 1);
    expect(find.text('Maiores altas'), findsNothing);
    await tester.tap(find.text('Listas'));
    await tester.pumpAndSettle();
    expect(find.text('Maiores altas'), findsOneWidget);
    await pump(wide: false);
    expect(find.text('Mapa'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Loading layouts fit a narrow phone with text at 200%', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final privacy = PrivacyCubit(
      SharedDevicePreferences(await SharedPreferences.getInstance()),
    );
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
                    ExecutiveKpiStrip(summary: null, assetCount: 0),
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
      final privacy = PrivacyCubit(
        SharedDevicePreferences(await SharedPreferences.getInstance()),
      );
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
            AppPortfolioScope.value(value: portfolio),
            BlocProvider<PriceAlertsBloc>.value(value: alerts),
          ],
          child: MaterialApp(
            theme: CntTheme.dark(),
            home: const Scaffold(body: AppPortfolioOverview()),
          ),
        ),
      );
      await pumpLoading(tester);
      expect(tester.takeException(), isNull);
      for (final label in [
        'Patrimônio total',
        'Evolução do patrimônio',
        'Maiores altas',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.text('Retorno %'), findsNothing);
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
          final privacy = PrivacyCubit(
            SharedDevicePreferences(await SharedPreferences.getInstance()),
          );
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
                    AppPortfolioScope.value(value: portfolio),
                    BlocProvider<PriceAlertsBloc>.value(value: alerts),
                  ],
                  child: MaterialApp(
                    key: key,
                    theme: dark ? CntTheme.dark() : CntTheme.light(),
                    home: Scaffold(
                      body: assets
                          ? const AssetsPage()
                          : const AppPortfolioOverview(),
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
              expect(find.text('Evolução do patrimônio'), findsOneWidget);
              expect(find.text('Saúde e risco da carteira'), findsOneWidget);
              expect(find.text('Patrimônio total'), findsOneWidget);
              expect(find.text('Rentabilidade'), findsWidgets);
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
            expect(find.text('Tentar de novo'), findsOneWidget);
          }
          await pump(const ValueKey('failed'));
          await tester.pump();
          expect(find.text('Tentar de novo'), findsOneWidget);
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
            for (final action in ['Registrar', 'Importar', 'Explorar']) {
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
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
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
          AppPortfolioScope.value(value: portfolio),
          BlocProvider<PriceAlertsBloc>.value(value: alerts),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const Scaffold(body: AppPortfolioOverview()),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Carregando carteira...'), findsNothing);
    expect(find.text('Importar'), findsOneWidget);
    expect(find.text('Registrar'), findsOneWidget);
    expect(find.text('Explorar'), findsOneWidget);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<PrivacyCubit>.value(value: privacy),
          AppPortfolioScope.value(value: portfolio),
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
    expect(find.text('Registrar'), findsOneWidget);
    expect(find.text('Explorar'), findsOneWidget);
  });
}
