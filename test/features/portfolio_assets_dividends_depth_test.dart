import 'package:comprei_no_topo_app/core/widgets/cnt_chart_cells.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_heat_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';

import 'dart:async';

import 'package:comprei_no_topo_app/features/portfolio/domain/entities/income_report.dart';

import 'package:comprei_no_topo_app/features/dividends/domain/services/dividend_ledger_service.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/ai_asset_analysis_card.dart';
import 'package:comprei_no_topo_app/shared/portfolio/asset_destinations.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_catalog_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_comparison_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/app/cnt_command_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_web_refresh.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/asset_class_row.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/market_search_bloc.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';

import '../widgetbook/rapid_search_checks.dart';

import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/custom_curve_engine.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/security_valuation_service.dart';
import 'package:comprei_no_topo_app/features/assets/domain/usecases/compute_valuation_usecase.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/pages/assets_page.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/asset_perspectives.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_raiox_pane.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/bloc/dividends_ledger_bloc.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/pages/dividends_ledger_page.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/widgets/statement_widgets.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_command_coordinator.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/record_transaction_usecase.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/save_class_targets_usecase.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../support/cvm_stub.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../support/tap_tab.dart';

class _FlowAlerts extends MockBloc<PriceAlertsEvent, PriceAlertsState>
    implements PriceAlertsBloc {}

class _FlowCatalog extends MockBloc<ExploreCatalogEvent, ExploreState>
    implements ExploreCatalogBloc {}

class _FlowComparison extends MockBloc<ComparisonEvent, ComparisonState>
    implements ExploreComparisonBloc {}

class _FlowSearch extends MockBloc<MarketSearchEvent, MarketSearchState>
    implements MarketSearchBloc {}

class _MockPortfolioBloc extends Mock implements PortfolioBloc {}

class _MockAiAnalystBloc extends Mock implements AiAnalystBloc {}

class _MockPortfolioRepository extends Mock implements PortfolioRepository {}

class _MockMarketQuotesRepository extends Mock
    implements MarketQuotesRepository {}

/// The tab with its count.
Finder _list(int count) => find.descendant(
  of: find.byWidgetPredicate(
    (w) =>
        w is CntUnderlineTabs &&
        w.items.any((item) => item.label == 'Lista' && item.count == count),
  ),
  matching: find.text('Lista'),
);

Finder _amount(double value) => find.byWidgetPredicate(
  (widget) => widget is CntAmount && widget.value == value,
);

void main() {
  setUp(registerEmptyCvm);
  final now = DateTime.utc(2026, 12, 18);

  PortfolioAssetEntity asset({
    required String ticker,
    AssetClass assetClass = AssetClass.acoesBr,
    double? dy12m,
    double daily = 0,
  }) {
    return PortfolioAssetEntity(
      id: 'asset_$ticker',
      ownerId: 'guest',
      ticker: ticker,
      name: ticker,
      assetClass: assetClass,
      sector: 'Teste',
      currency: CurrencyCode.brl,
      quantity: 10,
      avgPrice: 10,
      currentPrice: 12,
      fxRate: 1,
      balanceBrl: 120,
      investedBrl: 100,
      dy12m: dy12m,
      dailyChangePct: daily,
      createdAt: now,
      updatedAt: now,
    );
  }

  setUpAll(() {
    if (!getIt.isRegistered<ComputeValuationUseCase>()) {
      getIt.registerLazySingleton<ComputeValuationUseCase>(
        () => ComputeValuationUseCase(const SecurityValuationService()),
      );
    }
    if (!getIt.isRegistered<AiAnalystBloc>()) {
      final mockAi = _MockAiAnalystBloc();
      when(() => mockAi.state).thenReturn(const AiAnalystState());
      when(() => mockAi.stream)
          .thenAnswer((_) => const Stream<AiAnalystState>.empty());
      when(() => mockAi.close()).thenAnswer((_) async {});
      getIt.registerLazySingleton<AiAnalystBloc>(() => mockAi);
    }
  });

  testWidgets(
    'a composição mantém posição, referência e ações de cada Raio-X',
    (tester) async {
      final bloc = _MockPortfolioBloc();
      late AssetDestinations actions;
      late AssetAnalysisBuilder analysis;
      await tester.pumpWidget(
        AppPortfolioScope.value(
          value: bloc,
          child: Builder(
            builder: (context) {
              actions = context.read<AssetDestinations>();
              analysis = context.read<AssetAnalysisBuilder>();
              return const SizedBox();
            },
          ),
        ),
      );
      final position = asset(ticker: 'TEST3');
      final card = analysis(asset: position) as AiAssetAnalysisCard;
      expect(card.asset, same(position));
      final calls = <String>[];
      for (final marketOnly in [true, false]) {
        final pane = actions.details(
          asset: position,
          marketOnly: marketOnly,
          embedInDrawer: !marketOnly,
          showBackHeader: marketOnly,
          onAlert: () => calls.add('alert'),
          onChart: () => calls.add('chart'),
        ) as SecurityRaioXPane;
        expect(pane.asset, same(position));
        expect(pane.marketOnly, marketOnly);
        expect(pane.embedInDrawer, !marketOnly);
        expect(pane.showBackHeader, marketOnly);
        pane.onChart!();
        pane.onAlert!();
      }
      expect(calls, ['chart', 'alert', 'chart', 'alert']);
    },
  );

  testWidgets('pulse de cotação reordena o top 5 sem refresh manual', (
    tester,
  ) async {
    final first = [
      asset(ticker: 'AAA3', daily: 5),
      asset(ticker: 'BBB3', daily: 4),
      asset(ticker: 'CCC3', daily: 3),
      asset(ticker: 'DDD3', daily: 2),
      asset(ticker: 'EEE3', daily: 1),
      asset(ticker: 'FFF3', daily: 0.5),
    ];
    final summary = const PortfolioValuationService().computeSummary(
      PortfolioSnapshot(assets: first),
    );
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    final privacy = PrivacyCubit(prefs);

    await tester.pumpWidget(
      BlocProvider<PrivacyCubit>.value(
        value: privacy,
        child: MaterialApp(
          theme: CntTheme.light(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: MoversAndTopPositionsGrid(summary: summary, isWide: true),
            ),
          ),
        ),
      ),
    );
    expect(find.text('FFF3'), findsNothing);
    expect(find.text(AppFormatters.percent(5)), findsWidgets);

    final updated = [
      asset(ticker: 'AAA3', daily: 0.2),
      asset(ticker: 'BBB3', daily: 4),
      asset(ticker: 'CCC3', daily: 3),
      asset(ticker: 'DDD3', daily: 2),
      asset(ticker: 'EEE3', daily: 1),
      asset(ticker: 'FFF3', daily: 6),
    ];
    final next = const PortfolioValuationService().computeSummary(
      PortfolioSnapshot(assets: updated),
    );
    await tester.pumpWidget(
      BlocProvider<PrivacyCubit>.value(
        value: privacy,
        child: MaterialApp(
          theme: CntTheme.light(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: MoversAndTopPositionsGrid(summary: next, isWide: true),
            ),
          ),
        ),
      ),
    );
    expect(find.text('FFF3'), findsWidgets);
    expect(find.text(AppFormatters.percent(6)), findsWidgets);
    expect(find.text(AppFormatters.percent(5)), findsNothing);
  });

  for (final dark in [false, true]) {
    for (final width in [360.0, 390.0, 1200.0, 1440.0]) {
      testWidgets(
        'Primeiro registro confirmado e busca transversal $width dark=$dark',
        (tester) async {
          tester.view.physicalSize = Size(width, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          SharedPreferences.setMockInitialValues({});
          final privacy = PrivacyCubit(
            SharedDevicePreferences(await SharedPreferences.getInstance()),
          );
          addTearDown(privacy.close);
          final bloc = _MockPortfolioBloc();
          final events = StreamController<PortfolioState>.broadcast();
          addTearDown(events.close);
          var state = const PortfolioState(
            ownerId: 'guest',
            isAuthenticated: true,
            status: PortfolioLoadStatus.ready,
          );
          when(() => bloc.state).thenAnswer((_) => state);
          when(() => bloc.stream).thenAnswer((_) => events.stream);
          when(() => bloc.isClosed).thenReturn(false);
          when(() => bloc.newAttemptId()).thenReturn('primeira');
          final alerts = _FlowAlerts();
          when(() => alerts.state).thenReturn(const PriceAlertsState());
          final catalog = _FlowCatalog();
          when(() => catalog.state)
              .thenReturn(const ExploreState(isLoading: false));
          registerFallbackValue(const CatalogRequested());
          final comparison = _FlowComparison();
          when(() => comparison.state).thenReturn(const ComparisonState());
          getIt.registerFactory<ExploreComparisonBloc>(() => comparison);
          addTearDown(() => getIt.unregister<ExploreComparisonBloc>());
          getIt.registerFactory<ExploreCatalogBloc>(() => catalog);
          addTearDown(() => getIt.unregister<ExploreCatalogBloc>());
          final search = _FlowSearch();
          when(() => search.state).thenReturn(const MarketSearchState());
          getIt.registerFactory<MarketSearchBloc>(() => search);
          addTearDown(() => getIt.unregister<MarketSearchBloc>());
          await tester.pumpWidget(
            MultiBlocProvider(
              providers: [
                BlocProvider<PriceAlertsBloc>.value(value: alerts),
                AppPortfolioScope.value(value: bloc),
                BlocProvider<PrivacyCubit>.value(value: privacy),
              ],
              child: MaterialApp(
                theme: dark ? CntTheme.dark() : CntTheme.light(),
                home: Scaffold(
                  body: Builder(
                    builder: (ctx) => Column(
                      children: [
                        TextButton(
                          onPressed: () => QuickComposerSheet.show(
                            ctx,
                            initialTicker: 'ITUB4',
                            initialAssetClass: AssetClass.acoesBr,
                          ),
                          child: const Text('Primeira compra'),
                        ),
                        TextButton(
                          onPressed: () => CntCommandBar.show(ctx),
                          child: const Text('Buscar'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.tap(find.text('Primeira compra'));
          await tester.pumpAndSettle();
          final shortcut = find.text('10 un');
          final inactiveColor = tester.widget<Text>(shortcut).style!.color;
          final quantity = find.descendant(
            of: find.byKey(const Key('composer_quantity')),
            matching: find.byType(TextField),
          );
          expect(tester.widget<TextField>(quantity).controller!.text, isEmpty);
          await tester.enterText(quantity, '1');
          await tester.pump();
          expect(tester.widget<Text>(shortcut).style!.color, inactiveColor);
          await tester.enterText(quantity, '10');
          await tester.pump();
          expect(
            tester.widget<Text>(shortcut).style!.color,
            isNot(inactiveColor),
          );
          await tester.enterText(
            find.byKey(const Key('composer_unit_price')),
            '10',
          );
          final submit = find.text('Registrar compra').last;
          await tester.ensureVisible(submit);
          await tester.pumpAndSettle();
          await tester.tap(submit);
          await tester.pump();
          state = state.copyWith(
            transactionStatus: PortfolioTransactionStatus.pending,
            transactionAttemptId: 'primeira',
          );
          events.add(state);
          await tester.pump();
          expect(find.byType(SecurityRaioXPane), findsNothing);
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pump();
          expect(find.byType(QuickComposerSheet), findsOneWidget);
          state = state.copyWith(
            transactionStatus: PortfolioTransactionStatus.confirmed,
            snapshot: PortfolioSnapshot(assets: [asset(ticker: 'ITUB4')]),
          );
          events.add(state);
          await tester.pumpAndSettle();
          expect(find.byType(SecurityRaioXPane), findsOneWidget);
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          await tester.tap(find.text('Buscar'));
          await tester.pumpAndSettle();
          await tester.enterText(find.byType(TextField).first, ' itub4 ');
          await tester.pumpAndSettle();
          expect(find.text('Buscar ITUB4 no mercado'), findsOneWidget);
          await tester.tap(find.text('ITUB4 · Minha posição'));
          await tester.pumpAndSettle();
          expect(find.byType(SecurityRaioXPane), findsOneWidget);
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          expect(find.text('Buscar'), findsOneWidget);
          await tester.tap(find.text('Buscar'));
          await tester.pumpAndSettle();
          await tester.enterText(find.byType(TextField).first, ' itub4 ');
          await tester.pumpAndSettle();
          await tester.tap(find.text('Buscar ITUB4 no mercado'));
          await tester.pumpAndSettle();
          verify(
            () => catalog.add(
              any(
                that: isA<CatalogRequested>().having(
                  (e) => e.query,
                  'query',
                  'ITUB4',
                ),
              ),
            ),
          ).called(1);
          await tester.tap(find.byTooltip('Voltar à origem'));
          await tester.pumpAndSettle();
          expect(find.text('Buscar'), findsOneWidget);
        },
      );
      testWidgets(
        'Meus ativos · pesquisa, retorno e vazio · $width dark=$dark',
        (tester) async {
          tester.view.physicalSize = Size(width, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          SharedPreferences.setMockInitialValues({});
          final privacy = PrivacyCubit(
            SharedDevicePreferences(await SharedPreferences.getInstance()),
          );
          addTearDown(privacy.close);
          final bloc = _MockPortfolioBloc();
          when(() => bloc.state).thenReturn(
            PortfolioState(
              status: PortfolioLoadStatus.ready,
              isAuthenticated: true,
              snapshot: PortfolioSnapshot(
                assets: [
                  asset(ticker: 'ITUB4'),
                  asset(ticker: 'TAEE11'),
                ],
              ),
            ),
          );
          when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
          await tester.pumpWidget(
            MultiBlocProvider(
              providers: [
                AppPortfolioScope.value(value: bloc),
                BlocProvider<PrivacyCubit>.value(value: privacy),
              ],
              child: MaterialApp(
                theme: dark ? CntTheme.dark() : CntTheme.light(),
                home: const Scaffold(body: AssetsPage()),
              ),
            ),
          );
          await tapTab(tester, _list(2));
          await tester.pumpAndSettle();
          await tester.enterText(find.byType(TextField).first, 'ITUB');
          await tester.pumpAndSettle(const Duration(milliseconds: 400));
          expect(_list(1), findsOneWidget);
          if (width < 768) {
            expect(
              find.byTooltip('Registrar movimentação · ITUB4'),
              findsNothing,
            );
            await tester.tap(find.byTooltip('Detalhes · ITUB4'));
            await tester.pumpAndSettle();
          }
          final launch = find.byTooltip('Registrar movimentação · ITUB4');
          expect(launch, findsOneWidget);
          final search = _FlowSearch();
          when(() => search.state).thenReturn(const MarketSearchState());
          getIt.registerFactory<MarketSearchBloc>(() => search);
          addTearDown(() => getIt.unregister<MarketSearchBloc>());
          await tester.ensureVisible(launch);
          await tester.tap(launch);
          await tester.pumpAndSettle();
          expect(find.byType(QuickComposerSheet), findsOneWidget);
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();
          expect(find.byType(QuickComposerSheet), findsNothing);
          final launchFocus = width < 768
              ? tester
                    .widget<CntButton>(
                      find.widgetWithText(CntButton, 'Registrar movimentação'),
                    )
                    .focusNode
              : tester
                    .widget<CntIconButton>(
                      find.byWidgetPredicate(
                        (w) =>
                            w is CntIconButton &&
                            w.tooltip == 'Registrar movimentação · ITUB4',
                      ),
                    )
                    .focusNode;
          expect(FocusManager.instance.primaryFocus, same(launchFocus));
          expect(_list(1), findsOneWidget);
          await tester.tap(find.text('ITUB4').first);
          await tester.pumpAndSettle();
          expect(find.byType(SecurityRaioXPane), findsOneWidget);
          Navigator.of(tester.element(find.byType(SecurityRaioXPane))).pop();
          await tester.pumpAndSettle();
          expect(_list(1), findsOneWidget);
          expect(
            tester
                .widget<TextField>(find.byType(TextField).first)
                .controller!
                .text,
            'ITUB',
          );
          await tester.enterText(find.byType(TextField).first, 'ZZZ404');
          await tester.pumpAndSettle(const Duration(milliseconds: 400));
          expect(find.text('Nenhuma posição neste filtro'), findsOneWidget);
          expect(find.text('Importar'), findsNothing);
          await tester.tap(find.text('Limpar busca'));
          await tester.pumpAndSettle();
          expect(_list(2), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
      for (final area in [0, 1, 2]) {
        final ledger = area != 0;
        final statement = area == 2;
        testWidgets(
          'Recuperação carteira ledger=$ledger extrato=$statement $width dark=$dark',
          (tester) async {
            tester.view.physicalSize = Size(width, 844);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            final bloc = _MockPortfolioBloc();
            final changes = StreamController<PortfolioState>.broadcast();
            addTearDown(changes.close);
            const request = PortfolioSubscriptionRequested(
              ownerId: 'fixture',
              isAuthenticated: true,
            );
            PortfolioState phase(
              PortfolioLoadStatus status, {
              bool data = false,
            }) => PortfolioState(
              ownerId: 'fixture',
              isAuthenticated: true,
              status: status,
              readInProgress:
                  status == PortfolioLoadStatus.loading ||
                  status == PortfolioLoadStatus.refreshing,
              readFailed:
                  status == PortfolioLoadStatus.failure ||
                  status == PortfolioLoadStatus.loading,
              snapshot: PortfolioSnapshot(
                assets: [if (data) asset(ticker: 'ITUB4')],
              ),
            );
            whenListen(
              bloc,
              changes.stream,
              initialState: phase(PortfolioLoadStatus.loading),
            );
            when(() => bloc.add(request)).thenReturn(null);
            SharedPreferences.setMockInitialValues({});
            final privacy = PrivacyCubit(
              SharedDevicePreferences(await SharedPreferences.getInstance()),
            );
            addTearDown(privacy.close);
            if (getIt.isRegistered<DividendsLedgerBloc>()) {
              await getIt.unregister<DividendsLedgerBloc>();
            }
            getIt.registerFactory<DividendsLedgerBloc>(
              () => DividendsLedgerBloc.withoutMarket(
                const DividendLedgerService(DividendsAnalyticsService()),
              ),
            );
            await tester.pumpWidget(
              MultiBlocProvider(
                providers: [
                  BlocProvider<PrivacyCubit>.value(value: privacy),
                  AppPortfolioScope.value(value: bloc),
                ],
                child: MaterialApp(
                  theme: dark ? CntTheme.dark() : CntTheme.light(),
                  home: Scaffold(
                    body: ledger
                        ? DividendsLedgerPage(openLedger: statement)
                        : const AssetsPage(),
                  ),
                ),
              ),
            );
            final skeleton = find.byKey(const Key('cnt-list-skeleton'));
            await tester.pump(const Duration(seconds: 6));
            expect(skeleton, findsWidgets);
            if (ledger) {
              expect(
                tester
                    .widgetList<CntAreaSkeleton>(find.byType(CntAreaSkeleton))
                    .map((e) => e.label),
                contains(
                  startsWith(
                    statement ? 'Carregando extrato' : 'Carregando Recebido',
                  ),
                ),
              );
              expect(find.text('Registrar aporte / provento'), findsNothing);
              if (statement) {
                expect(find.text('Mapa anual'), findsNothing);
                expect(find.text('Carregando extrato'), findsOneWidget);
                expect(find.text('Aportes − retiradas'), findsOneWidget);
              } else {
                expect(find.text('Mapa anual'), findsOneWidget);
                expect(
                  find.textContaining('Proventos mensais'),
                  findsOneWidget,
                );
                expect(find.textContaining('Média mensal'), findsOneWidget);
              }
            } else {
              expect(find.text('Por classe'), findsOneWidget);
              expect(find.text('Lista'), findsOneWidget);
              expect(find.textContaining('0 de 0'), findsNothing);
            }
            expect(find.text('Nenhuma posição na carteira'), findsNothing);
            Future<void> emitState(
              PortfolioLoadStatus status, {
              bool data = false,
            }) async {
              changes.add(phase(status, data: data));
              await tester.pump();
              await tester.pump(const Duration(milliseconds: 80));
            }

            await emitState(PortfolioLoadStatus.failure);
            expect(skeleton, findsNothing);
            expect(find.text('Nenhuma posição na carteira'), findsNothing);
            final retry = find.text('Tentar de novo');
            await tester.ensureVisible(retry);
            await tester.pumpAndSettle();
            await tester.tap(retry);
            verify(() => bloc.add(request)).called(1);
            await emitState(PortfolioLoadStatus.loading);
            expect(skeleton, findsWidgets);
            await emitState(PortfolioLoadStatus.ready, data: true);
            if (!ledger) {
              expect(find.byType(AssetPositionRow), findsNothing);
              await tester.tap(find.text(AssetClass.acoesBr.label).last);
              await tester.pumpAndSettle();
            }
            final content = ledger
                ? find.textContaining(
                    statement ? 'Todos os períodos' : 'Recebido em',
                  )
                : find.text('ITUB4');
            expect(content, findsWidgets);
            await emitState(PortfolioLoadStatus.refreshing, data: true);
            expect(skeleton, findsNothing);
            expect(content, findsWidgets);
            await emitState(PortfolioLoadStatus.failure, data: true);
            expect(
              find.textContaining('Falha ao atualizar a carteira'),
              findsOneWidget,
            );
            expect(content, findsWidgets);
            await emitState(PortfolioLoadStatus.ready);
            expect(retry, findsNothing);
            expect(skeleton, findsNothing);
            if (!ledger) {
              expect(find.text('Nenhuma posição na carteira'), findsOneWidget);
            }
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }

  testWidgets('Classes fechadas, busca temporária e Raio-X em largura útil', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final bloc = _MockPortfolioBloc();
    final snapshot = PortfolioSnapshot(
      assets: [
        asset(ticker: 'ITUB4'),
        asset(ticker: 'HGLG11', assetClass: AssetClass.fiis),
      ],
    );
    when(() => bloc.state).thenReturn(
      PortfolioState(status: PortfolioLoadStatus.ready, snapshot: snapshot),
    );
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => bloc.close()).thenAnswer((_) async {});
    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    final privacy = PrivacyCubit(prefs);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          AppPortfolioScope.value(value: bloc),
          BlocProvider<PrivacyCubit>.value(value: privacy),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const MediaQuery(
            data: MediaQueryData(size: Size(1200, 900)),
            child: Scaffold(body: AssetsPage()),
          ),
        ),
      ),
    );
    await tester.pump();

    final list = tester.getSize(find.byType(AssetsPage));
    expect(list.width, greaterThan(900));
    expect(
      find.text('Selecione um ativo para abrir o Raio-X Fundamentalista.'),
      findsNothing,
    );

    expect(find.text('ITUB4'), findsNothing);
    expect(find.text('HGLG11'), findsNothing);
    expect(find.text('Cotação · Pregão'), findsNothing);
    final positions = find.ancestor(
      of: find.byType(TextField),
      matching: find.byType(AssetSurface),
    );
    expect(positions, findsOneWidget);
    for (final label in ['% da carteira', 'Ações BR', 'FIIs']) {
      expect(
        find.descendant(of: positions, matching: find.text(label)),
        findsOneWidget,
      );
    }
    expect(
      find.descendant(of: positions, matching: find.byType(AssetSurface)),
      findsNothing,
    );
    final cards = find.descendant(
      of: find.byType(MarketSnapshotHeader),
      matching: find.byType(AssetSurface),
    );
    expect(cards, findsNWidgets(3));
    expect(
      tester.getRect(cards.at(0)).right,
      lessThan(tester.getRect(cards.at(1)).left),
    );
    expect(
      tester.getSize(cards.at(0)).height,
      tester.getSize(cards.at(2)).height,
    );
    await tester.tap(find.text(AssetClass.acoesBr.label).last);
    await tester.pumpAndSettle();
    expect(find.text('Cotação · Pregão'), findsOneWidget);
    expect(find.text('ITUB4'), findsOneWidget);
    expect(find.text('HGLG11'), findsNothing);

    await tester.enterText(find.byType(TextField), 'HGLG');
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('ITUB4'), findsNothing);
    expect(find.text('HGLG11'), findsOneWidget);
    await tester.tap(find.byTooltip('Limpar busca'));
    await tester.pumpAndSettle();
    expect(find.text('ITUB4'), findsOneWidget);
    expect(find.text('HGLG11'), findsNothing);
    await tester.tap(find.text(AssetClass.acoesBr.label).last);
    await tester.pumpAndSettle();
    expect(find.byType(AssetPositionRow), findsNothing);
    await tester.tap(find.text(AssetClass.acoesBr.label).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ITUB4').first);
    await tester.pumpAndSettle();
    expect(find.byType(SecurityRaioXPane), findsOneWidget);
    expect(find.text('ITUB4'), findsWidgets);
  });

  testWidgets('Meus ativos · uma rolagem até a última classe e posição', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 580);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bloc = _MockPortfolioBloc();
    final positions = [
      for (var i = 10; i < 48; i++) asset(ticker: 'AC${i}3'),
      asset(
        ticker: 'HGLG11',
        assetClass: AssetClass.fiis,
      ).copyWith(weightPct: 2.6, dailyChangePct: 1.25, profitabilityPct: 4.5),
    ];
    when(() => bloc.state).thenReturn(
      PortfolioState(
        status: PortfolioLoadStatus.ready,
        snapshot: PortfolioSnapshot(assets: positions),
      ),
    );
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    SharedPreferences.setMockInitialValues({});
    final privacy = PrivacyCubit(
      SharedDevicePreferences(await SharedPreferences.getInstance()),
    );
    addTearDown(privacy.close);
    var reloads = 0;
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          AppPortfolioScope.value(value: bloc),
          BlocProvider<PrivacyCubit>.value(value: privacy),
        ],
        child: MaterialApp(
          theme: CntTheme.dark(),
          home: Scaffold(
            body: CntWebRefresh(
              web: true,
              onRefresh: () async {
                reloads++;
              },
              child: const AssetsPage(),
            ),
          ),
        ),
      ),
    );
    final vertical = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    expect(vertical, findsOneWidget);
    // On a phone the summary has no cards of its own.
    expect(
      find.descendant(
        of: find.byType(MarketSnapshotHeader),
        matching: find.byType(AssetSurface),
      ),
      findsNothing,
    );
    expect(find.text('Saldo da seleção'), findsNothing);
    expect(find.byTooltip('Ordenar posições'), findsOneWidget);
    await tester.tap(find.text('Ações BR').last);
    await tester.pumpAndSettle();
    expect(find.byType(AssetPositionRow).evaluate().length, lessThan(38));
    await tester.scrollUntilVisible(
      find.descendant(
        of: find.byType(AssetClassRow),
        matching: find.text('FIIs'),
      ),
      360,
      scrollable: vertical,
    );
    await tester.pumpAndSettle();
    expect(find.text('Filtros').hitTestable(), findsNothing);
    expect(find.text('AC473').hitTestable(), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AssetClassRow),
        matching: find.text('FIIs'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('HGLG11').hitTestable(), findsOneWidget);
    Finder inRow(Finder matching) => find.descendant(
      of: find.ancestor(
        of: find.text('HGLG11'),
        matching: find.byType(AssetPositionRow),
      ),
      matching: matching,
    );
    expect(find.text('2,6% da carteira'), findsOneWidget);
    // The line itself carries the session and the return, so the details do
    // not repeat them.
    expect(inRow(find.textContaining('Pregão')), findsOneWidget);
    expect(inRow(find.text('+1,25%')), findsOneWidget);
    expect(find.text('+4,50%'), findsNWidgets(2));
    expect(find.text('Registrar movimentação'), findsNothing);
    await tester.tap(find.byTooltip('Detalhes · HGLG11'));
    await tester.pumpAndSettle();
    expect(inRow(find.textContaining('Pregão')), findsOneWidget);
    expect(find.text('Custo'), findsOneWidget);
    expect(find.text('Rentabilidade'), findsNothing);
    expect(find.text('Abrir Raio-X'), findsOneWidget);
    await tester.ensureVisible(find.text('Registrar movimentação'));
    await tester.pumpAndSettle();
    expect(find.text('Registrar movimentação').hitTestable(), findsOneWidget);
    await privacy.setMasked(true);
    await tester.pumpAndSettle();
    expect(find.text('2,6% da carteira'), findsWidgets);
    expect(find.textContaining('4,50%'), findsWidgets);
    expect(find.textContaining('120,00', findRichText: true), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Filtros'),
      -360,
      scrollable: vertical,
    );
    await tester.pumpAndSettle();
    await tester.drag(vertical, const Offset(0, 180));
    await tester.pumpAndSettle();
    expect(reloads, 0);
    await tapTab(tester, _list(39));
    await tester.pumpAndSettle();
    expect(vertical, findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('HGLG11'),
      360,
      scrollable: vertical,
    );
    await tester.pumpAndSettle();
    expect(find.text('HGLG11').hitTestable(), findsOneWidget);
    expect(find.text('Filtros').hitTestable(), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('mobile faz drill-in do Raio-X · escala $scale', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final bloc = _MockPortfolioBloc();
      when(() => bloc.state).thenReturn(
        PortfolioState(
          status: PortfolioLoadStatus.ready,
          snapshot: PortfolioSnapshot(
            assets: [
              asset(ticker: 'ITUB4'),
              asset(ticker: 'TAEE11'),
            ],
          ),
          hydratingTickers: const {'TAEE11'},
        ),
      );
      when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
      when(() => bloc.close()).thenAnswer((_) async {});
      SharedPreferences.setMockInitialValues({});
      final prefs = SharedDevicePreferences(
        await SharedPreferences.getInstance(),
      );
      final privacy = PrivacyCubit(prefs);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            AppPortfolioScope.value(value: bloc),
            BlocProvider<PrivacyCubit>.value(value: privacy),
          ],
          child: MaterialApp(
            theme: CntTheme.light(),
            home: MediaQuery(
              data: MediaQueryData(
                size: const Size(390, 844),
                textScaler: TextScaler.linear(scale),
              ),
              child: const Scaffold(body: AssetsPage()),
            ),
          ),
        ),
      );
      expect(find.byType(AssetPositionRow), findsNothing);
      await tester.tap(find.text(AssetClass.acoesBr.label).last);
      await tester.pumpAndSettle();
      final syncing = find.byType(CntRefreshMark);
      if (scale == 2) {
        await tester.scrollUntilVisible(
          syncing,
          200,
          scrollable: find.byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          ),
        );
        await tester.pumpAndSettle();
      }
      expect(syncing, findsOneWidget);
      if (scale == 2) {
        final ticker = find.text('ITUB4').first;
        await tester.ensureVisible(ticker);
        await tester.pumpAndSettle();
        expect(tester.widget<Text>(ticker).maxLines, isNull);
        expect(tester.takeException(), isNull);
        return;
      }
      await tester.tap(find.text('ITUB4').first);
      await tester.pumpAndSettle();
      expect(find.byType(SecurityRaioXPane), findsOneWidget);
    });
  }
  testWidgets('Raio-X pagina 35 movimentações e mostra o total', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    final privacy = PrivacyCubit(prefs);
    final bloc = _MockPortfolioBloc();
    final txs = [
      for (var i = 0; i < 35; i++)
        PortfolioTransactionEntity(
          id: 'tx$i',
          ownerId: 'guest',
          date: '2026-01-${(i % 28) + 1}'.padRight(10, '0'),
          group: TransactionGroup.negociacao,
          type: TransactionType.compra,
          ticker: 'ITUB4',
          assetClass: AssetClass.acoesBr,
          totalBrl: 10,
          feesBrl: 0,
          status: 'Confirmado',
          notes: 'Lote $i',
          createdAt: now,
          updatedAt: now,
        ),
    ];
    // Dates above may be invalid for day padding; rebuild cleanly.
    final cleanTxs = [
      for (var i = 0; i < 35; i++)
        PortfolioTransactionEntity(
          id: 'tx$i',
          ownerId: 'guest',
          date: '2026-06-${((i % 28) + 1).toString().padLeft(2, '0')}',
          group: TransactionGroup.negociacao,
          type: TransactionType.compra,
          ticker: 'ITUB4',
          assetClass: AssetClass.acoesBr,
          totalBrl: 10.0 + i,
          feesBrl: 0,
          status: 'Confirmado',
          notes: 'Lote $i',
          createdAt: now,
          updatedAt: now,
        ),
    ];
    when(() => bloc.state).thenReturn(
      PortfolioState(
        status: PortfolioLoadStatus.ready,
        snapshot: PortfolioSnapshot(
          assets: [asset(ticker: 'ITUB4')],
          transactions: cleanTxs,
        ),
      ),
    );
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => bloc.close()).thenAnswer((_) async {});

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          AppPortfolioScope.value(value: bloc),
          BlocProvider<PrivacyCubit>.value(value: privacy),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: MediaQuery(
            data: const MediaQueryData(size: Size(1200, 1600)),
            child: Scaffold(
              body: SecurityRaioXPane(asset: asset(ticker: 'ITUB4')),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.textContaining('Movimentações em ITUB4 (35)'), findsNothing);

    await tester.tap(find.text('Movimentações'));
    await tester.pumpAndSettle();
    expect(find.text('Movimentações em ITUB4 (35)'), findsOneWidget);
    expect(find.text('Página 1 de 4'), findsOneWidget);
    expect(find.textContaining('Lote 0'), findsOneWidget);
    expect(txs, isNotEmpty);
  });

  Future<void> pumpLedger(
    WidgetTester tester, {
    bool dark = false,
    String? month,
    bool openLedger = false,
    GoRouter? router,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    final privacy = PrivacyCubit(prefs);
    if (getIt.isRegistered<DividendsLedgerBloc>()) {
      await getIt.unregister<DividendsLedgerBloc>();
    }
    getIt.registerFactory<DividendsLedgerBloc>(
      () => DividendsLedgerBloc.withoutMarket(
        const DividendLedgerService(DividendsAnalyticsService()),
      ),
    );

    final income = <PortfolioTransactionEntity>[
      PortfolioTransactionEntity(
        id: 'd2023',
        ownerId: 'guest',
        date: '2023-05-10',
        group: TransactionGroup.renda,
        type: TransactionType.rendimento,
        ticker: 'HGLG11',
        assetClass: AssetClass.fiis,
        totalBrl: 200,
        feesBrl: 0,
        status: 'Confirmado',
        notes: 'FII',
        createdAt: now,
        updatedAt: now,
      ),
      PortfolioTransactionEntity(
        id: 'd2026',
        ownerId: 'guest',
        date: '2026-05-10',
        group: TransactionGroup.renda,
        type: TransactionType.dividendo,
        ticker: 'ITUB4',
        assetClass: AssetClass.acoesBr,
        totalBrl: 150,
        feesBrl: 0,
        status: 'Confirmado',
        notes: 'Ação',
        createdAt: now,
        updatedAt: now,
      ),
      for (var i = 0; i < 45; i++)
        PortfolioTransactionEntity(
          id: 'led$i',
          ownerId: 'guest',
          date: '2026-07-${((i % 28) + 1).toString().padLeft(2, '0')}',
          group: TransactionGroup.negociacao,
          type: TransactionType.compra,
          ticker: 'WEGE3',
          assetClass: AssetClass.acoesBr,
          totalBrl: 20,
          feesBrl: 0,
          status: 'Confirmado',
          notes: 'Extrato $i',
          createdAt: now,
          updatedAt: now,
        ),
    ];

    final bloc = _MockPortfolioBloc();
    when(() => bloc.state).thenReturn(
      PortfolioState(
        status: PortfolioLoadStatus.ready,
        snapshot: PortfolioSnapshot(
          assets: [
            asset(ticker: 'HGLG11', assetClass: AssetClass.fiis),
            asset(ticker: 'ITUB4'),
          ],
          transactions: income,
        ),
      ),
    );
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => bloc.close()).thenAnswer((_) async {});

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          AppPortfolioScope.value(value: bloc),
          BlocProvider<PrivacyCubit>.value(value: privacy),
        ],
        child: router != null
            ? MaterialApp.router(routerConfig: router, theme: CntTheme.light())
            : MaterialApp(
                theme: dark ? CntTheme.dark() : CntTheme.light(),
                home: Scaffold(
                  body: DividendsLedgerPage(
                    initialMonth: month,
                    openLedger: openLedger,
                  ),
                ),
              ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Proventos preserva o ano e alinha os meses ao redimensionar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpLedger(tester);
    void checkHeader() {
      expect(find.text('Extrato'), findsNothing);
      expect(find.text('Registrar aporte / provento'), findsNothing);
      expect(find.text('Análise'), findsOneWidget);
      expect(find.text('Mapa anual'), findsOneWidget);
    }

    checkHeader();
    await tester.tap(find.text('2023').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mapa anual'));
    await tester.pumpAndSettle();
    checkHeader();
    expect(find.text('Recebido em 2023'), findsOneWidget);
    final board = tester.widget<ChartCellBoard>(find.byType(ChartCellBoard));
    final cells = board.cells;
    // Células de 44 px alinhadas em coluna, com o mesmo vão nos dois sentidos.
    expect(cells.first.height, greaterThanOrEqualTo(44));
    expect(cells[12].left, cells.first.left);
    expect(
      cells[12].top - cells.first.bottom,
      closeTo(cells[1].left - cells.first.right, .1),
    );
    expect(cells[11].top, cells.first.top);
    final search = find.byType(EditableText);
    final searchTop = tester.getTopLeft(search).dy;
    await tester.enterText(search, 'ZZZ999');
    await tester.pumpAndSettle();
    expect(find.text('Nenhum ativo encontrado'), findsOneWidget);
    expect(tester.getTopLeft(search).dy, searchTop);
    expect(tester.widget<EditableText>(search).focusNode.hasFocus, isTrue);
    await tester.tap(find.byTooltip('Limpar busca'));
    await tester.pumpAndSettle();
    for (final width in [780.0, 390.0, 320.0]) {
      tester.view.physicalSize = Size(width, 900);
      await tester.pumpAndSettle();
      final cells = tester
          .widget<ChartCellBoard>(find.byType(ChartCellBoard))
          .cells;
      expect(cells.take(12).every((r) => r.top == cells.first.top), isTrue);
      expect(cells.first.width, greaterThanOrEqualTo(44));
      final grid = tester.getRect(find.byType(CntHeatGrid));
      expect(grid.right, lessThanOrEqualTo(width - 16));
      expect(tester.takeException(), isNull);
    }
    await tester.tap(find.text('Análise'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Proventos mensais · 2023'), findsOneWidget);
  });

  testWidgets(
    'Extrato ordena a seleção inteira e protege valores e observações',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 950);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpLedger(tester, openLedger: true);
      final records = find.byType(StatementRecord);
      String? firstTicker() =>
          tester.widget<StatementRecord>(records.first).tx.ticker;
      expect(firstTicker(), 'WEGE3');
      expect(find.text('Mapa anual'), findsNothing);
      expect(find.text('Registrar aporte / provento'), findsNothing);
      expect(find.textContaining('Extrato '), findsWidgets);
      expect(_amount(20), findsWidgets);
      await tester.tap(find.text('Valor'));
      await tester.pumpAndSettle();
      expect(firstTicker(), 'HGLG11');
      expect(find.text('Página 1 de 5'), findsOneWidget);
      expect(find.text('10/05/2023'), findsOneWidget);
      final privacy = BlocProvider.of<PrivacyCubit>(
        tester.element(records.first),
      );
      await privacy.setMasked(true);
      await tester.pumpAndSettle();
      expect(firstTicker(), 'WEGE3');
      expect(find.textContaining('Extrato '), findsNothing);
      expect(find.text(AppFormatters.brl(20)), findsNothing);
      expect(find.textContaining('•••••'), findsWidgets);
      await privacy.setMasked(false);
      await tester.pumpAndSettle();
      expect(firstTicker(), 'HGLG11');
      await tester.tap(find.text('Valor'));
      await tester.pumpAndSettle();
      expect(firstTicker(), 'WEGE3');
      await tester.tap(find.text('Data'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Data'));
      await tester.pumpAndSettle();
      expect(firstTicker(), 'HGLG11');
      tester.view.physicalSize = const Size(320, 780);
      await tester.pumpAndSettle();
      expect(firstTicker(), 'HGLG11');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Extrato aplica o grupo em uma seleção e preserva a pesquisa', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpLedger(tester, openLedger: true);
    final menu = find.byTooltip('Grupo da movimentação');
    Future<void> choose(String option) async {
      await tester.tap(menu);
      await tester.pumpAndSettle();
      await tester.tap(find.text(option).last);
      await tester.pumpAndSettle();
    }

    await choose('Renda');
    expect(find.text('Aplicar filtros'), findsNothing);
    expect(find.textContaining('2 movimentações'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'HGLG11');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 movimentação'), findsOneWidget);
    await choose('Negociação');
    expect(
      find.textContaining('Nenhuma movimentação corresponde'),
      findsOneWidget,
    );
    await choose('Todos');
    expect(find.textContaining('1 movimentação'), findsOneWidget);
    await tester.tap(find.byTooltip('Limpar busca'));
    await tester.pumpAndSettle();
    expect(find.textContaining('47 movimentações'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Proventos vincula a cobertura à revisão e reinicia a tela ao trocar de conta',
    (tester) async {
      final portfolio = _MockPortfolioBloc();
      final changes = StreamController<PortfolioState>.broadcast();
      addTearDown(changes.close);
      PortfolioState phase(
        String owner,
        int revision,
        bool? complete, {
        bool failed = false,
      }) => PortfolioState(
        ownerId: owner,
        isAuthenticated: true,
        status: PortfolioLoadStatus.ready,
        readFailed: failed,
        snapshot: PortfolioSnapshot(
          revision: revision,
          dividendsSummary: DividendsConsolidatedSummaryEntity(
            totalAllTimeBrl: 0,
            total12mBrl: 0,
            monthlyAverage12mBrl: 0,
            yoyGrowthPct: 0,
            projectedAnnualBrl: 0,
            monthlySeries: const [],
            byTicker: const [],
            entries: const [],
            incomeBook: IncomeBook(complete: complete),
          ),
        ),
      );
      whenListen(portfolio, changes.stream, initialState: phase('A', 7, false));
      SharedPreferences.setMockInitialValues({});
      final privacy = PrivacyCubit(
        SharedDevicePreferences(await SharedPreferences.getInstance()),
      );
      addTearDown(privacy.close);
      if (getIt.isRegistered<DividendsLedgerBloc>()) {
        await getIt.unregister<DividendsLedgerBloc>();
      }
      final created = <DividendsLedgerBloc>[];
      getIt.registerFactory<DividendsLedgerBloc>(() {
        final instance = DividendsLedgerBloc.withoutMarket(
          const DividendLedgerService(DividendsAnalyticsService()),
        );
        created.add(instance);
        return instance;
      });
      addTearDown(() => getIt.unregister<DividendsLedgerBloc>());
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            AppPortfolioScope.value(value: portfolio),
            BlocProvider<PrivacyCubit>.value(value: privacy),
          ],
          child: MaterialApp(
            theme: CntTheme.light(),
            home: const Scaffold(body: DividendsLedgerPage(openLedger: true)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Cobertura parcial de proventos'),
        findsOneWidget,
      );
      final original = created.single;
      original.add(const DividendSearchChanged('ABC3'));
      changes.add(phase('A', 8, true));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Cobertura parcial de proventos'),
        findsNothing,
      );
      expect(original.state.coverage, DividendCoverage.complete);
      expect(original.state.report!.revision, 8);
      expect(original.state.searchQuery, 'ABC3');
      changes.add(phase('A', 8, true, failed: true));
      await tester.pumpAndSettle();
      expect(original.state.coverage, DividendCoverage.partial);
      changes.add(phase('B', 8, null));
      await tester.pumpAndSettle();
      expect(original.isClosed, isTrue);
      expect(created, hasLength(2));
      expect(created.last.state.searchQuery, isEmpty);
      expect(created.last.state.coverage, DividendCoverage.unconfirmed);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Extrato sincroniza remoção de pagador e mês com o endereço', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/extrato?month=2023-05&ticker=HGLG11',
      routes: [
        GoRoute(
          path: '/extrato',
          builder: (_, state) => Scaffold(
            body: DividendsLedgerPage(
              openLedger: true,
              initialMonth: state.uri.queryParameters['month'],
              initialSearch: state.uri.queryParameters['q'],
              initialTicker: state.uri.queryParameters['ticker'],
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await pumpLedger(tester, router: router);
    expect(find.text('Proventos · HGLG11'), findsOneWidget);
    await tester.tap(find.byTooltip('Remover filtro de pagador'));
    await tester.pumpAndSettle();
    expect(router.state.uri.toString(), '/extrato?month=2023-05');
    await tester.tap(find.text('Limpar filtros'));
    await tester.pumpAndSettle();
    expect(router.state.uri.toString(), '/extrato');
    expect(
      find.textContaining('47 movimentações · Todos os períodos'),
      findsOneWidget,
    );
    router.go('/extrato?month=2023-05&ticker=HGLG11');
    await tester.pumpAndSettle();
    expect(find.textContaining('1 movimentação · mai/2023'), findsOneWidget);
    router.go('/extrato?month=2026-07&q=WEGE3');
    await tester.pumpAndSettle();
    expect(find.textContaining('45 movimentações · jul/2026'), findsOneWidget);
    expect(find.text('Proventos · WEGE3'), findsNothing);
    await tester.tap(find.byTooltip('Limpar busca'));
    await tester.pumpAndSettle();
    expect(router.state.uri.toString(), '/extrato?month=2026-07');
    router.go('/extrato?q=WEGE3');
    await tester.pumpAndSettle();
    expect(
      find.textContaining('45 movimentações · Todos os períodos'),
      findsOneWidget,
    );
    expect(
      tester.widget<TextField>(find.byType(TextField).first).controller!.text,
      'WEGE3',
    );
    router.go('/extrato');
    await tester.pumpAndSettle();
    expect(
      find.textContaining('47 movimentações · Todos os períodos'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  for (final dark in [false, true]) {
    for (final width in [320.0, 360.0, 390.0, 1200.0, 1440.0]) {
      if (width == 390 || width == 1200) {
        testWidgets(
          'Mapa mensal abre o extrato por pagador $width dark=$dark',
          (tester) async {
            tester.view.physicalSize = Size(width, 900);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            await pumpLedger(tester, dark: dark);
            await tester.tap(find.text('Mapa anual'));
            await tester.pumpAndSettle();
            if (width < 680) {
              await tester.tap(find.byTooltip('Ano de referência'));
              await tester.pumpAndSettle();
              await tester.tap(find.text('2023').last);
            } else {
              await tester.tap(find.text('2023').first);
            }
            await tester.pumpAndSettle();
            expect(find.textContaining('ou com cobertura incompleta'), findsOneWidget);
            final privacy = BlocProvider.of<PrivacyCubit>(
              tester.element(find.text('Mapa anual')),
            );
            await privacy.setMasked(true);
            await tester.pumpAndSettle();
            CntHeatGrid grid() => tester.widget(find.byType(CntHeatGrid));
            expect(grid().masked, isTrue);
            expect(find.text('Escala geral'), findsNothing);
            expect(
              find.textContaining('Valores ocultos.'),
              findsOneWidget,
            );
            await privacy.setMasked(false);
            await tester.pumpAndSettle();
            expect(grid().masked, isFalse);
            final payer = grid().rows.indexWhere((r) => r.label == 'HGLG11');
            expect(grid().rows[payer].values[4]?.value, 200);
            final cells = find.byKey(const ValueKey('chart-cells'));
            await tester.ensureVisible(cells);
            await tester.pumpAndSettle();
            await tester.tapAt(
              tester.getTopLeft(cells) +
                  tester
                      .widget<ChartCellBoard>(find.byType(ChartCellBoard))
                      .cells[payer * 12 + 4]
                      .center,
            );
            await tester.pumpAndSettle();
            expect(find.text('HGLG11 · mai/2023'), findsOneWidget);
            await tester.tap(find.text('Conferir no extrato'));
            await tester.pumpAndSettle();
            expect(find.text('Proventos · HGLG11'), findsOneWidget);
            expect(
              find.textContaining('1 movimentação · mai/2023'),
              findsOneWidget,
            );
            await tester.tap(find.byTooltip('Remover filtro de pagador'));
            await tester.pumpAndSettle();
            expect(find.text('Proventos · HGLG11'), findsNothing);
            expect(
              find.textContaining('1 movimentação · mai/2023'),
              findsOneWidget,
            );
            expect(tester.takeException(), isNull);
          },
        );
      }
      testWidgets('V02 recebidos e provisões adjacentes $width dark=$dark', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 1400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await pumpLedger(tester, dark: dark);
        final received = tester.getTopLeft(
          find.textContaining('Recebido ').first,
        );
        final pending = tester.getTopLeft(
          find.textContaining('A receber em').first,
        );
        final average = tester.getTopLeft(
          find.textContaining('Média mensal').first,
        );
        // O recebido é o número principal. A faixa fica abaixo dele ou, em
        // área larga, ao lado.
        if (width >= 1200) {
          expect(pending.dx, greaterThan(received.dx));
        } else {
          expect(pending.dy, greaterThan(received.dy));
        }
        if (width >= 680) expect(average.dy, pending.dy);
        expect(
          pending.dy < average.dy ||
              (pending.dy == average.dy && pending.dx < average.dx),
          isTrue,
        );
        expect(find.text('Nenhum pagamento a receber'), findsOneWidget);
        // No estimate exists. An empty series would read as zero income.
        expect(find.text('Estimado'), findsNothing);
        expect(tester.takeException(), isNull);
      });
      if (width == 320) continue;
      testWidgets('Extrato · período e detalhe $width dark=$dark', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, width == 390 ? 844 : 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await pumpLedger(tester, dark: dark, month: '2023-05');
        expect(
          find.textContaining('1 movimentação · mai/2023'),
          findsOneWidget,
        );
        expect(find.text('ITUB4'), findsNothing);
        await tester.ensureVisible(find.text('HGLG11').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('HGLG11').last);
        await tester.pumpAndSettle();
        expect(find.text('Valor do registro'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
      testWidgets('Extrato · limpeza rápida $width dark=$dark', (tester) async {
        tester.view.physicalSize = Size(width, width == 390 ? 844 : 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await pumpLedger(tester, dark: dark, openLedger: true);
        await checkRapidClear(
          tester,
          find.textContaining('47 movimentações', skipOffstage: false),
          find.textContaining('Nenhuma movimentação corresponde'),
        );
      });
    }
  }
  testWidgets('proventos mostram 2023, classe recebida e extrato paginado', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpLedger(tester);
    expect(find.text('2023'), findsWidgets);
    await tester.tap(find.text('Análise'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2023').first);
    await tester.pumpAndSettle();
    expect(find.text('Recebido · 2023'), findsOneWidget);
    expect(find.text('FIIs'), findsWidgets);

    await tester.tap(find.text('FIIs').first);
    await tester.pumpAndSettle();

    await pumpLedger(tester, openLedger: true);
    expect(find.text('47 itens'), findsOneWidget);
    expect(find.text('Página 1 de 5'), findsOneWidget);
  });

  for (final current in [false, true]) {
    final portfolioRepo = _MockPortfolioRepository();
    blocTest<PortfolioBloc, PortfolioState>(
      current
          ? 'hidrata ticker novo sem recarregar uma projeção atual sem eventos'
          : 'hidrata ticker novo com cotação, perfil, eventos e reconcile',
      build: () {
        final marketRepo = _MockMarketQuotesRepository();
        when(() => marketRepo.fetchQuotes(any())).thenAnswer(
          (_) async => Success(
            MarketQuotesBatchEntity(
              quotes: {
                'TAEE11': LiveQuoteEntity(
                  ticker: 'TAEE11',
                  price: 35,
                  changePct: 1.1,
                  currency: 'BRL',
                  source: 'brapi',
                  updatedAt: now,
                ),
              },
              liveCount: 1,
              requestedCount: 1,
              fetchedAt: now,
            ),
          ),
        );
        when(() => marketRepo.fetchAssetProfile('TAEE11')).thenAnswer(
          (_) async => Success(
            DynamicAssetProfileEntity(
              ticker: 'TAEE11',
              name: 'Taesa',
              assetClass: 'Ações BR',
              sector: 'Energia',
              exchange: 'B3',
              currency: 'BRL',
              price: 35,
              sparkline: const [],
              annualDps5y: const [],
              fundamentals: const AssetFundamentalsEntity(),
              events: const [],
              source: 'brapi',
              brapiEnhanced: false,
              fetchedAt: now,
              dy12m: 8.2,
            ),
          ),
        );
        when(() => marketRepo.fetchCorporateEvents(any())).thenAnswer(
          (_) async => Success(
            CorporateEventsBatchEntity(
              eventsByTicker: const {},
              tickersCount: 1,
              totalEvents: 0,
              range: '5y',
              brapiTokenConfigured: true,
              fetchedAt: now,
            ),
          ),
        );
        when(
          () => portfolioRepo.reconcilePortfolio(
            ownerId: any(named: 'ownerId'),
            isAuthenticated: any(named: 'isAuthenticated'),
          ),
        ).thenAnswer(
          (_) async => Success(
            PortfolioSnapshot(assets: [asset(ticker: 'TAEE11', dy12m: 8.2)]),
          ),
        );
        return PortfolioBloc(
          portfolioRepo,
          marketRepo,
          const PortfolioValuationService(),
          RecordTransactionUseCase(
            portfolioRepo,
            const PortfolioValuationService(),
            const CustomCurveEngine(),
          ),
          SaveClassTargetsUseCase(portfolioRepo),
          PortfolioCommandCoordinator(),
        );
      },
      seed: () => PortfolioState(
        status: PortfolioLoadStatus.ready,
        ownerId: current ? 'owner' : 'guest',
        isAuthenticated: current,
        snapshot: PortfolioSnapshot(
          revision: current ? 8 : null,
          projectionRevision: current ? 8 : null,
          assets: [asset(ticker: 'TAEE11')],
        ),
      ),
      act: (bloc) =>
          bloc.add(const PortfolioListedAssetsHydrationRequested(['TAEE11'])),
      wait: const Duration(milliseconds: 50),
      verify: (bloc) {
        expect(bloc.state.hydratingTickers.contains('TAEE11'), isFalse);
        if (current) {
          verifyNever(
            () => portfolioRepo.reconcilePortfolio(
              ownerId: 'owner',
              isAuthenticated: true,
            ),
          );
        } else {
          verify(
            () => portfolioRepo.reconcilePortfolio(
              ownerId: 'guest',
              isAuthenticated: false,
            ),
          ).called(1);
        }
      },
    );
  }
}
