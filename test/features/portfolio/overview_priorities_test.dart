import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/class_colors_note.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_moment.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/app/portfolio_overview.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Portfolio extends Mock implements PortfolioBloc {}

class _Alerts extends Mock implements PriceAlertsBloc {}

Future<PrivacyCubit> _open(
  WidgetTester tester, {
  required double width,
  List<PriceAlertEntity> priceAlerts = const [],
  bool uncertain = false,
  bool dark = false,
  double upcoming = 0,
  double scale = 1,
  bool playful = true,
  bool longHistory = false,
}) async {
  tester.view.physicalSize = Size(width, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final privacy = PrivacyCubit(
    SharedDevicePreferences(await SharedPreferences.getInstance()),
  );
  addTearDown(privacy.close);
  final now = DateTime.utc(2026, 12, 1);
  final snapshot = PortfolioSnapshot(
    assets: [
      PortfolioAssetEntity(
        id: 'fixture',
        ownerId: 'test',
        ticker: 'ITUB4',
        name: 'Itaú',
        sector: 'Bancos',
        assetClass: AssetClass.acoesBr,
        currency: CurrencyCode.brl,
        quantity: 10000,
        avgPrice: 30,
        currentPrice: 35,
        fxRate: 1,
        balanceBrl: 350000,
        investedBrl: 300000,
        createdAt: now,
        updatedAt: now,
      ),
    ],
    totalProfitabilityPct: 14.4,
    consolidatedHistory: [
      if (longHistory)
        const MonthlyWealthPointEntity(
          month: '2026-09',
          label: 'Set/26',
          wealthBrl: 290000,
          investedBrl: 280000,
        ),
      const MonthlyWealthPointEntity(
        month: '2026-10',
        label: 'Out/26',
        wealthBrl: 303000,
        investedBrl: 290000,
      ),
      const MonthlyWealthPointEntity(
        month: '2026-11',
        label: 'Nov/26',
        wealthBrl: 350000,
        investedBrl: 300000,
      ),
    ],
    dividendsSummary: DividendsConsolidatedSummaryEntity(
      totalAllTimeBrl: 15000,
      total12mBrl: 15000,
      monthlyAverage12mBrl: 1250,
      yoyGrowthPct: 4,
      projectedAnnualBrl: 18000,
      upcomingTotalBrl: upcoming,
      monthlySeries: const [],
      byTicker: const [],
      entries: [
        if (upcoming > 0)
          for (final ticker in ['HGLG11', 'KNRI11', 'VISC11'])
            ConsolidatedDividendEntryEntity(
              id: ticker,
              ticker: ticker,
              date: ticker == 'KNRI11' ? '2099-01-05' : '2099-03-01',
              status: ticker == 'VISC11' ? 'Pago' : 'A receber',
              exDate: '',
              assetClass: AssetClass.fiis,
              type: 'Rendimento',
              quantity: 100,
              unitAmountNative: 1,
              currency: 'BRL',
              fxRate: 1,
              netTotalBrl: 100,
              source: 'market',
              label: '',
            ),
      ],
    ),
  );
  final portfolio = _Portfolio();
  when(() => portfolio.state).thenReturn(
    PortfolioState(
      ownerId: 'test',
      isAuthenticated: true,
      status: PortfolioLoadStatus.ready,
      quotesSettled: true,
      lastQuotesUpdatedAt: now,
      snapshot: snapshot,
      transactionStatus: uncertain
          ? PortfolioTransactionStatus.uncertain
          : PortfolioTransactionStatus.idle,
      summary: const PortfolioValuationService().computeSummary(snapshot),
    ),
  );
  when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
  final alerts = _Alerts();
  when(() => alerts.state)
      .thenReturn(PriceAlertsState(ownerId: 'test', alerts: priceAlerts));
  when(() => alerts.stream).thenAnswer((_) => const Stream.empty());
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: AppPortfolioOverview()),
      ),
      GoRoute(
        path: '/pendencias',
        builder: (_, _) => const Text('Pendências abertas'),
      ),
      GoRoute(
        path: '/proventos',
        builder: (_, _) => const Text('Agenda aberta'),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        AppPortfolioScope.value(value: portfolio),
        BlocProvider<PrivacyCubit>.value(value: privacy),
        BlocProvider<PriceAlertsBloc>.value(value: alerts),
      ],
      child: MaterialApp.router(
        theme: dark ? CntTheme.dark() : CntTheme.light(),
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: CntVoice(playful: playful, child: child!),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return privacy;
}

void main() {
  for (final playful in [true, false]) {
    testWidgets(
      'O aviso de novo topo segue o tom e aparece uma vez · $playful',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        getIt.registerSingleton<DevicePreferences>(
          SharedDevicePreferences(await SharedPreferences.getInstance()),
        );
        addTearDown(() => getIt.unregister<DevicePreferences>());
        final notice = find.byType(CntMoment);
        await _open(tester, width: 1200, playful: playful, longHistory: true);
        expect(notice, findsOneWidget);
        expect(
          find.descendant(
            of: notice,
            matching: find.textContaining('Novo topo', findRichText: true),
          ),
          findsWidgets,
        );
        expect(
          find.textContaining('Desta vez ele é seu.', findRichText: true),
          playful ? findsOneWidget : findsNothing,
        );
        // O valor do topo vai junto, no lugar próprio do aviso.
        expect(tester.widget<CntMoment>(notice).amount, isNotNull);
        // Outra abertura da tela, no mesmo mês de topo.
        await tester.pumpWidget(const SizedBox());
        await _open(tester, width: 1200, playful: playful, longHistory: true);
        expect(notice, findsNothing);
      },
    );
  }

  testWidgets('a nota das cores de classe aparece uma vez por aparelho', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    getIt.registerSingleton<DevicePreferences>(preferences);
    addTearDown(() => getIt.unregister<DevicePreferences>());
    final note = find.byType(ClassColorsNote);
    await _open(tester, width: 390, playful: false);
    expect(note, findsOneWidget);
    expect(find.text('As cores das classes mudaram.'), findsOneWidget);
    await tester.tap(
      find.descendant(of: note, matching: find.byTooltip('Fechar')),
    );
    await tester.pumpAndSettle();
    expect(note, findsNothing);
    await tester.pumpWidget(const SizedBox());
    await _open(tester, width: 390);
    expect(note, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a carteira recebe apenas alertas ativos do próprio titular', (
    tester,
  ) async {
    PriceAlertEntity alert(String owner, String ticker, bool active) =>
        PriceAlertEntity(
          id: ticker,
          ownerId: owner,
          ticker: ticker,
          ruleType: AlertRuleType.belowPrice,
          targetValue: 10,
          active: active,
          note: '',
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
        );
    await _open(
      tester,
      width: 1200,
      priceAlerts: [
        alert('test', 'MINE3', true),
        alert('test', 'OFF4', false),
        alert('previous', 'OTHER3', true),
      ],
    );
    expect(find.text('Alertas monitorados'), findsOneWidget);
    expect(find.text('1 ativo'), findsWidgets);
    expect(find.text('MINE3'), findsOneWidget);
    expect(find.textContaining('OTHER3'), findsNothing);
    expect(find.textContaining('OFF4'), findsNothing);
  });

  for (final width in [390.0, 1200.0]) {
    testWidgets(
      'A agenda acompanha a evolução sem expor dados ocultos · $width',
      (tester) async {
        final privacy = await _open(
          tester,
          width: width,
          upcoming: 617.26,
          dark: width < 600,
        );
        final chart = find.byType(CntSummitChart);
        final agenda = find.text('Próximos proventos');
        Finder shown(String text) =>
            find.textContaining(text, findRichText: true);
        expect(shown('617,26'), findsOneWidget);
        expect(
          find.textContaining(RegExp(r'^KNRI11 · R\$\s100,00 · 05/01/2099')),
          findsOneWidget,
        );
        expect(shown('HGLG11'), findsNothing);
        expect(shown('1.250,00'), findsNothing);
        expect(find.text('Confirme a última movimentação'), findsNothing);
        if (width < 600) {
          expect(
            tester.getTopLeft(agenda).dy,
            greaterThan(tester.getBottomLeft(chart).dy),
          );
        } else {
          expect(
            tester.getTopLeft(agenda).dx,
            greaterThan(tester.getTopRight(chart).dx),
          );
        }
        await privacy.setMasked(true);
        await tester.pumpAndSettle();
        // The structure stays; whom, when and how much do not.
        expect(agenda, findsOneWidget);
        expect(chart, findsOneWidget);
        for (final private in ['KNRI11', '2099', '617,26', '100,00']) {
          expect(shown(private), findsNothing);
        }
        await privacy.setMasked(false);
        await tester.pumpAndSettle();
        await tester.ensureVisible(agenda);
        await tester.pump();
        await tester.tap(agenda);
        await tester.pumpAndSettle();
        expect(find.text('Agenda aberta'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'A média histórica é distinta dos anúncios e o aviso abre Pendências',
    (tester) async {
      final privacy = await _open(
        tester,
        width: 320,
        scale: 2,
        uncertain: true,
      );
      expect(find.text('Média de 12 meses'), findsOneWidget);
      expect(
        find.textContaining('1.250,00', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('Próximos proventos'), findsNothing);
      final review = find.text('Confirme a última movimentação');
      expect(review, findsOneWidget);
      await privacy.setMasked(true);
      await tester.pumpAndSettle();
      // O aviso não traz valor, então fica com os valores ocultos.
      expect(review, findsOneWidget);
      expect(find.textContaining('1.250,00', findRichText: true), findsNothing);
      await privacy.setMasked(false);
      await tester.pumpAndSettle();
      // No celular a faixa inteira é a ação.
      final check = review;
      await tester.ensureVisible(check);
      await tester.pump();
      await tester.tap(check);
      await tester.pumpAndSettle();
      expect(find.text('Pendências abertas'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
