import 'package:clock/clock.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/app/risk_cerrado.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_portfolio_state.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/asset_class_summary_service.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/asset_class_row.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividend_ledger_service.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/bloc/dividends_ledger_bloc.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/pages/dividends_ledger_page.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/live_refresh_status.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/quote_validity.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_types.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_history.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/bloc/risk_cerrado_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_cerrado_notes_repository.dart';

class _Portfolio extends Mock implements PortfolioBloc {}

final _day = DateTime.utc(2026);

PortfolioAssetEntity _asset(
  String ticker, {
  double? value = 1200,
  double? cost = 1000,
  double? profitability,
  double? variation,
  String? method,
}) => PortfolioAssetEntity(
  id: ticker,
  ownerId: 'u',
  ticker: ticker,
  name: ticker,
  assetClass: AssetClass.acoesBr,
  sector: 'Teste',
  currency: CurrencyCode.brl,
  quantity: 1,
  avgPrice: cost ?? 0,
  currentPrice: value ?? 0,
  fxRate: 1,
  balanceBrl: value ?? 0,
  investedBrl: cost ?? 0,
  variationPct: variation,
  profitabilityPct: profitability,
  profitabilityMethod: method,
  pricing: {'valueBrl': value, 'costBrl': cost},
  createdAt: _day,
  updatedAt: _day,
);

PortfolioTransactionEntity _tx(
  String date,
  double amount, {
  bool income = true,
}) => PortfolioTransactionEntity(
  id: '$date-$income',
  ownerId: 'u',
  date: date,
  group: income ? TransactionGroup.renda : TransactionGroup.negociacao,
  type: income ? TransactionType.dividendo : TransactionType.compra,
  ticker: 'ITUB4',
  assetClass: AssetClass.acoesBr,
  totalBrl: amount,
  feesBrl: 0,
  status: 'Confirmado',
  notes: '',
  createdAt: _day,
  updatedAt: _day,
);

DividendsSummaryEntity _compare(
  List<PortfolioTransactionEntity> txs, {
  required DateTime now,
  int? year,
  int? compareYear,
  bool partial = false,
}) => const DividendsAnalyticsService().computeSummary(
  assets: const [],
  transactions: txs,
  now: now,
  year: year,
  compareYear: compareYear,
  partialIncome: partial,
);

void main() {
  group('Rentabilidade ausente', () {
    test('não usa a variação, qualquer que seja o método', () {
      for (final method in [
        null,
        'unavailable',
        'twr_daily',
        'modified_dietz_monthly',
      ]) {
        final a = _asset('A', variation: 20, method: method);
        expect(a.observedReturn, isNull, reason: '$method');
        expect(a.effectiveVariationPct, 20);
      }
      expect(_asset('A', profitability: 0).observedReturn, 0);
    });

    test('fica fora da média da classe, inclusive da média da API', () {
      const bff = AssetClassPerformanceSummaryEntity(
        assetClass: AssetClass.acoesBr,
        assetCount: 2,
        balanceBrl: 1200,
        investedBrl: 2000,
        weightPct: 100,
        variationPct: -40,
        profitabilityPct: -15,
      );
      final group = const AssetClassSummaryService()
          .groupByClass(
            [
              _asset('A', profitability: 10),
              _asset('B', value: null, variation: -100, method: 'unavailable'),
            ],
            bffClassSummaries: const [bff],
          )
          .single;
      expect(group.profitabilityPct, 10);
      expect(group.profitPct, 20);
      expect(group.profitBrl, 200);
      expect(group.unpricedCount, 1);
    });

    test('classe sem preço não vira perda total', () {
      final group = const AssetClassSummaryService().groupByClass([
        _asset('B', value: null),
      ]).single;
      expect(group.hasValue, isFalse);
      expect(group.profitPct, isNull);
      expect(group.profitabilityPct, isNull);
    });
  });

  test('mês com ativo sem preço não desenha queda no patrimônio', () {
    MonthlyWealthPointEntity point(String month, double wealth) =>
        MonthlyWealthPointEntity(
          month: month,
          label: month,
          wealthBrl: wealth,
          investedBrl: 900,
        );
    final history = [point('2026-11', 1000), point('2026-12', 400)];
    const current = (month: '2026-12', balance: 400.0, invested: 900.0);
    expect(
      OverviewHistory.balances(
        history,
        null,
        null,
        current: current,
        omitCurrent: true,
      ).map((p) => p.label),
      ['nov/2026'],
    );
    expect(
      OverviewHistory.balances(history, null, null, current: current),
      hasLength(2),
    );
  });

  group('Comparação anual pelos mesmos meses', () {
    final base = _tx('2022-05-02', 1000, income: false);

    test('ano em andamento termina no mesmo dia nos dois anos', () {
      final s = _compare([
        base,
        _tx('2026-02-10', 150),
        _tx('2025-02-10', 100),
        _tx('2025-03-10', 0.5),
        _tx('2025-03-11', 900),
        _tx('2025-10-10', 900),
      ], now: DateTime.utc(2026, 3, 10));
      expect(s.comparisonGap, isNull);
      expect(s.yoyGrowthPct, closeTo((150 / 100.5 - 1) * 100, 1e-9));
      expect(s.comparedThrough, DateTime(2025, 3, 10));
      // The month by month chart still shows the whole previous year.
      expect(s.monthlyComparison[9].previousYearBrl, 900);
    });

    test('29 de fevereiro compara com 28', () {
      final s = _compare([
        base,
        _tx('2024-02-29', 200),
        _tx('2023-02-28', 100),
        _tx('2023-03-01', 500),
      ], now: DateTime.utc(2024, 2, 29));
      expect(s.yoyGrowthPct, 100);
      expect(s.comparedThrough, DateTime(2023, 2, 28));
    });

    test('dois anos encerrados usam o ano inteiro', () {
      final s = _compare(
        [base, _tx('2024-12-20', 300), _tx('2023-11-20', 200)],
        now: DateTime.utc(2026, 3, 10),
        year: 2024,
        compareYear: 2023,
      );
      expect(s.yoyGrowthPct, 50);
      expect(s.comparedThrough, isNull);
    });

    test(
      'carteira mais nova, dados parciais e ano zerado explicam o motivo',
      () {
        final now = DateTime.utc(2026, 12, 27);
        final late = _compare([
          _tx('2025-11-03', 1000, income: false),
          _tx('2025-12-10', 10),
          _tx('2026-05-10', 240),
        ], now: now);
        expect(late.yoyGrowthPct, isNull);
        expect(late.comparisonGap, AnnualComparisonGap.recordsStartLater);
        expect(late.recordsFrom, _tx('2025-11-03', 1).parsedDate);

        final txs = [base, _tx('2025-05-10', 10), _tx('2026-05-10', 20)];
        expect(
          _compare(txs, now: now, partial: true).comparisonGap,
          AnnualComparisonGap.partialIncome,
        );
        final zero = _compare([base, _tx('2026-05-10', 20)], now: now);
        expect(zero.yoyGrowthPct, isNull);
        expect(zero.comparisonGap, AnnualComparisonGap.noPreviousIncome);
      },
    );
  });

  group('Selo de atualização', () {
    LiveRefreshCondition at({
      bool paused = false,
      bool failed = false,
      bool series = true,
      QuoteCondition quote = QuoteCondition.current,
    }) => liveRefreshCondition(
      paused: paused,
      failed: failed,
      hasSeries: series,
      quote: quote,
    );

    test('depende da última resposta, do pregão e da pausa', () {
      expect(at(), LiveRefreshCondition.current);
      expect(at(failed: true), LiveRefreshCondition.stale);
      expect(at(failed: true, series: false), LiveRefreshCondition.absent);
      expect(at(series: false), LiveRefreshCondition.loading);
      expect(at(quote: QuoteCondition.closed), LiveRefreshCondition.closed);
      expect(
        at(quote: QuoteCondition.expired),
        LiveRefreshCondition.unconfirmed,
      );
      expect(at(paused: true, failed: true), LiveRefreshCondition.paused);
    });

    testWidgets('falha mostra o último horário e tenta de novo', (
      tester,
    ) async {
      final now = DateTime(2026, 12, 27, 15);
      var retries = 0, toggles = 0;
      Future<void> show(LiveRefreshCondition condition, [DateTime? at]) =>
          withClock(
            Clock.fixed(now),
            () => tester.pumpWidget(
              MaterialApp(
                theme: CntTheme.light(),
                home: Scaffold(
                  body: CntIsolatedLiveCountdown(
                    intervalSeconds: 15,
                    isPaused: false,
                    condition: condition,
                    reference: at,
                    onRetry: () => retries++,
                    onTogglePause: () => toggles++,
                    onRefreshTick: () {},
                  ),
                ),
              ),
            ),
          );

      await show(LiveRefreshCondition.stale, DateTime(2026, 12, 27, 14, 7));
      final stale = find.text('Sem atualização desde 14h07 · Tentar');
      expect(stale, findsOneWidget);
      await tester.tap(stale);
      expect((retries, toggles), (1, 0));

      await show(LiveRefreshCondition.stale, DateTime(2026, 12, 26, 9, 5));
      expect(
        find.text('Sem atualização desde 26/12 às 9h05 · Tentar'),
        findsOneWidget,
      );
      await show(LiveRefreshCondition.closed, DateTime(2026, 12, 26, 18));
      expect(find.text('Fechado · último preço de 26/12'), findsOneWidget);
      await show(LiveRefreshCondition.absent);
      expect(find.byType(Text), findsNothing);
      await show(LiveRefreshCondition.current);
      await tester.tap(find.text('Atualiza a cada 15 s'));
      expect((retries, toggles), (1, 1));
      expect(find.textContaining('Ao vivo'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('Telas', () {
    late PrivacyCubit privacy;
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      privacy = PrivacyCubit(
        SharedDevicePreferences(await SharedPreferences.getInstance()),
      );
    });
    tearDown(() => privacy.close());

    Future<void> page(
      WidgetTester tester,
      Widget body, {
      double width = 390,
      PortfolioSnapshot snapshot = const PortfolioSnapshot(),
    }) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final bloc = _Portfolio();
      when(() => bloc.state).thenReturn(
        PortfolioState(
          ownerId: 'u',
          isAuthenticated: true,
          status: PortfolioLoadStatus.ready,
          snapshot: snapshot,
          summary: const PortfolioValuationService().computeSummary(snapshot),
        ),
      );
      when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => Scaffold(body: body),
          ),
          GoRoute(
            path: '/pendencias',
            builder: (_, _) => const Text('Pendências abertas'),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            AppPortfolioScope.value(value: bloc),
            BlocProvider<PrivacyCubit>.value(value: privacy),
          ],
          child: MaterialApp.router(
            theme: CntTheme.light(),
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    for (final width in [320.0, 390.0, 1440.0]) {
      testWidgets('carteira vazia em Proventos orienta sem zeros · $width', (
        tester,
      ) async {
        if (getIt.isRegistered<DividendsLedgerBloc>()) {
          await getIt.unregister<DividendsLedgerBloc>();
        }
        getIt.registerFactory<DividendsLedgerBloc>(
          () => DividendsLedgerBloc.withoutMarket(
            const DividendLedgerService(DividendsAnalyticsService()),
          ),
        );
        addTearDown(() => getIt.unregister<DividendsLedgerBloc>());
        await page(tester, const DividendsLedgerPage(), width: width);
        expect(find.text('Seus proventos aparecem aqui'), findsOneWidget);
        expect(find.textContaining('0,00'), findsNothing);
      });

      testWidgets('carteira vazia em Risco não mostra concentração · $width', (
        tester,
      ) async {
        if (getIt.isRegistered<RiskCerradoBloc>()) {
          await getIt.unregister<RiskCerradoBloc>();
        }
        getIt.registerFactory<RiskCerradoBloc>(
          () => RiskCerradoBloc(
            const RiskCerradoService(),
            FakeCerradoNotesRepository(),
          ),
        );
        addTearDown(() => getIt.unregister<RiskCerradoBloc>());
        await page(tester, const AppRiskCerradoPage(), width: width);
        expect(find.byType(CntEmptyPortfolioState), findsOneWidget);
        expect(find.text('Ainda não há o que analisar'), findsOneWidget);
        expect(find.textContaining('0,0%'), findsNothing);
        expect(find.textContaining('0,00'), findsNothing);
      });

      testWidgets('patrimônio parcial diz o que ficou de fora · $width', (
        tester,
      ) async {
        final snapshot = PortfolioSnapshot(
          assets: [_asset('A'), _asset('B', value: null), _asset('C')],
        );
        await page(
          tester,
          SingleChildScrollView(
            child: ExecutiveKpiStrip(
              summary: const PortfolioValuationService().computeSummary(
                snapshot,
              ),
              assetCount: 3,
              unpricedCount: 1,
              partial: true,
              columns: width >= 1040 ? 4 : 2,
            ),
          ),
          width: width,
        );
        expect(
          find.text('1 de 3 ativos sem preço, fora deste valor'),
          findsOneWidget,
        );
        await tester.tap(find.text('Ver quais'));
        await tester.pumpAndSettle();
        expect(find.text('Pendências abertas'), findsOneWidget);
      });

      testWidgets('classe mostra a nota da rentabilidade declarada · $width', (
        tester,
      ) async {
        final group = const AssetClassSummaryService().groupByClass([
          _asset('A'),
        ]).single;
        await page(
          tester,
          Column(
            children: [
              for (final note in [
                'Rentabilidade estimada',
                'Rentabilidade com 2 meses sem dado',
                null,
              ])
                AssetClassRow(
                  group: group,
                  classReturn: 4,
                  returnNote: note,
                  masked: false,
                  expanded: false,
                  onToggle: () {},
                ),
            ],
          ),
          width: width,
        );
        expect(find.textContaining('Rentabilidade estimada'), findsOneWidget);
        expect(find.textContaining('2 meses sem dado'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('classe sem preço não mostra R\$ 0,00 · $width', (
        tester,
      ) async {
        AssetClassGroupSummary group(List<PortfolioAssetEntity> assets) =>
            const AssetClassSummaryService().groupByClass(assets).single;
        Widget row(AssetClassGroupSummary g) => AssetClassRow(
          group: g,
          classReturn: g.profitabilityPct,
          masked: false,
          expanded: false,
          onToggle: () {},
        );
        await page(
          tester,
          Column(
            children: [
              row(group([_asset('B', value: null)])),
              row(group([_asset('A'), _asset('C', value: null)])),
            ],
          ),
          width: width,
        );
        expect(find.text('Sem preço'), findsOneWidget);
        expect(find.textContaining('0,00'), findsWidgets);
        expect(find.text(r'R$ 0,00'), findsNothing);
        expect(find.textContaining('1 de 2 sem preço'), findsOneWidget);
        expect(find.textContaining('-100'), findsNothing);
      });
    }
  });
}
