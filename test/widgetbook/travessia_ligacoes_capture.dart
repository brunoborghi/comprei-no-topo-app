// As telas ligadas aos motores, com uma carteira de teste. Fora do conjunto
// padrão:
// flutter test --update-goldens test/widgetbook/travessia_ligacoes_capture.dart
import 'package:comprei_no_topo_app/app/journey.dart';
import 'package:comprei_no_topo_app/app/journey_income.dart';
import 'package:comprei_no_topo_app/app/portfolio_overview.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_raiox_pane.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividend_ledger_service.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/bloc/dividends_ledger_bloc.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/pages/dividends_ledger_page.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/journey_app.dart';
import '../support/journey_fixture.dart';
import '../support/journey_income_fixture.dart';
import '../support/journey_tops_fixture.dart';
import '../support/overview_lens_fixture.dart';
import '../support/raiox_fixture.dart';

const _changes = '../../openspec/changes';
const _links =
    '$_changes/archive/2026-12-29-travessia-1-motor-e-retrospectiva/evidencias/ligacoes';
const _raiox =
    '$_changes/archive/2026-12-29-travessia-2-topos/evidencias/raio-x';
const _capture = Key('capture');

class _Portfolio extends Mock implements PortfolioBloc {}

class _Alerts extends Mock implements PriceAlertsBloc {}

class _Analyst extends Mock implements AiAnalystBloc {}

/// Fechamentos diários em linha reta entre os pontos de [turns].
Map<String, double> _path(Map<String, double> turns) {
  final closes = <String, double>{};
  final points = [
    for (final MapEntry(:key, :value) in turns.entries)
      (DateTime.parse('${key}T00:00:00Z'), value),
  ];
  for (var i = 1; i < points.length; i++) {
    final (from, start) = points[i - 1];
    final (to, end) = points[i];
    final days = to.difference(from).inDays;
    for (var d = i == 1 ? 0 : 1; d <= days; d++) {
      final at = from.add(Duration(days: d));
      closes[at.toIso8601String().substring(0, 10)] =
          start + (end - start) * d / days;
    }
  }
  return closes;
}

/// Três topos: um superado em 2024, um superado em 2026 e um em aberto.
final _closes = {
  'WEGE3': _path({
    '2023-01-02': 70,
    '2023-07-10': 100,
    '2023-11-01': 72,
    '2024-08-20': 104,
    '2025-07-10': 140,
    '2025-12-01': 104,
    '2026-09-12': 143,
    '2026-12-28': 151,
  }),
  'ITSA4': _path({
    '2023-01-02': 80,
    '2026-02-05': 120,
    '2026-07-01': 96,
    '2026-12-28': 106,
  }),
};

/// Responde na hora com as velas do ativo.
class _ReadyMarket extends HeldMarket {
  @override
  Future<Result<CandleSeriesEntity>> fetchCandles({
    required String symbol,
    String range = '6mo',
    String interval = '1d',
    MarketRead? read,
  }) async => Success(topsSeries(symbol, _closes[symbol] ?? const {}));
}

PortfolioState _wallet() {
  final base = journeySnapshot();
  return journeyPortfolio(
    PortfolioSnapshot(
      revision: 7,
      transactions: [
        ...base.transactions.where((tx) => tx.ticker == 'MXRF11'),
        journeyTx('2023-03-15', ticker: null, type: TransactionType.aporte),
        topsBuy('2023-07-10'),
        topsBuy('2025-07-10', price: 140),
        topsBuy('2026-02-05', ticker: 'ITSA4', price: 120),
      ],
      assets: [
        topsAsset('WEGE3', quantity: 420, price: 151),
        topsAsset('ITSA4', quantity: 300, price: 106),
        incomeAsset('MXRF11', quantity: 72, dy: 11.8, totalDividends: 58),
        incomeAsset('KNCR11', quantity: 41, dy: 12.4, totalDividends: 152),
      ],
      consolidatedHistory: base.consolidatedHistory,
      returnReport: base.returnReport,
      dividendsSummary: base.dividendsSummary,
    ),
  );
}

void main() {
  late SharedDevicePreferences preferences;

  Future<void> shoot(
    WidgetTester tester,
    String file,
    Widget page,
    PortfolioState state, {
    required double width,
    bool dark = true,
    bool masked = false,
    AppDestination? shell,
    String? open,
  }) async {
    final portfolio = _Portfolio();
    when(() => portfolio.state).thenReturn(state);
    when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
    final alerts = _Alerts();
    when(() => alerts.state).thenReturn(const PriceAlertsState());
    when(() => alerts.stream).thenAnswer((_) => const Stream.empty());
    final privacy = PrivacyCubit(preferences);
    await privacy.setMasked(masked);
    addTearDown(privacy.close);
    final theme = ThemeCubit(preferences);
    addTearDown(theme.close);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<void> lay(double height) async {
      tester.view.physicalSize = Size(width, height);
      await tester.pumpWidget(
        RepaintBoundary(
          key: _capture,
          child: MultiBlocProvider(
            providers: [
              AppPortfolioScope.value(value: portfolio),
              BlocProvider<PrivacyCubit>.value(value: privacy),
              BlocProvider<ThemeCubit>.value(value: theme),
              BlocProvider<PriceAlertsBloc>.value(value: alerts),
            ],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: dark ? CntTheme.dark() : CntTheme.light(),
              builder: (context, app) => MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: app!,
              ),
              home: shell == null
                  ? Scaffold(body: page)
                  : AppShell(
                      currentIndex: shell.index,
                      onSelectDestination: (_) {},
                      onOpenComposer: () {},
                      body: page,
                    ),
            ),
          ),
        ),
      );
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await lay(1000);
    if (open != null) {
      await tester.ensureVisible(find.text(open));
      await tester.pumpAndSettle();
      await tester.tap(find.text(open));
      await tester.pumpAndSettle();
    }
    final scroll = tester
        .stateList<ScrollableState>(find.byType(Scrollable))
        .where((s) => s.position.axis == Axis.vertical)
        .map((s) => s.position)
        .reduce((a, b) => a.maxScrollExtent >= b.maxScrollExtent ? a : b);
    while (scroll.pixels < scroll.maxScrollExtent) {
      scroll.jumpTo(scroll.maxScrollExtent);
      await tester.pump();
    }
    final height = 1000 + scroll.maxScrollExtent;
    scroll.jumpTo(0);
    await lay(height.ceilToDouble());
    await expectLater(find.byKey(_capture), matchesGoldenFile(file));
  }

  setUp(() async {
    await getIt.reset();
    addTearDown(getIt.reset);
    SharedPreferences.setMockInitialValues({});
    preferences = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    registerJourney(
      market: _ReadyMarket(),
      settings: FakeJourneySettings([
        incomeStep('s1', 'Internet', 120),
        incomeStep('s2', 'Conta de luz', 280),
      ]),
      preferences: preferences,
    );
  });

  for (final width in [390.0, 1440.0]) {
    for (final tab in JourneyTab.values) {
      if (tab == JourneyTab.habits) continue;
      testWidgets('${tab.id} $width', (tester) async {
        await shoot(
          tester,
          '$_links/${tab.id}-${width.toInt()}-escuro.png',
          AppJourneyPage(tab: tab, now: () => journeyNow),
          _wallet(),
          width: width,
          shell: AppDestination.travessia,
        );
      });
    }

    testWidgets('visão geral $width', (tester) async {
      final base = overviewLensSnapshot();
      final today = DateTime.now();
      final bought = DateTime(today.year - 1, today.month, today.day);
      await shoot(
        tester,
        '$_links/visao-geral-${width.toInt()}-escuro.png',
        const AppPortfolioOverview(),
        journeyPortfolio(
          PortfolioSnapshot(
            revision: 7,
            assets: base.assets,
            transactions: [
              topsBuy(
                bought.toIso8601String().substring(0, 10),
                ticker: 'ITUB4',
                price: 520,
              ),
            ],
            consolidatedHistory: base.consolidatedHistory,
            returnReport: base.returnReport,
            dividendsSummary: base.dividendsSummary,
          ),
        ).copyWith(quotesSettled: true),
        width: width,
        shell: AppDestination.visaoGeral,
      );
    });

    testWidgets('proventos $width', (tester) async {
      getIt.registerFactory(
        () => DividendsLedgerBloc.withoutMarket(
          const DividendLedgerService(DividendsAnalyticsService()),
        ),
      );
      await shoot(
        tester,
        '$_links/proventos-${width.toInt()}-escuro.png',
        DividendsLedgerPage(
          history: () => null,
          nextStep: Builder(
            builder: (context) => AppJourneyNextStep(
              onOpen: () {},
              padding: EdgeInsets.only(top: context.cntDensity.sectionGap),
            ),
          ),
        ),
        _wallet(),
        width: width,
        shell: AppDestination.proventos,
      );
    });

    for (final buys in [1, 4]) {
      for (final dark in [true, false]) {
        for (final masked in [false, true]) {
          final name =
              '$buys-${buys == 1 ? 'compra' : 'compras'}-${width.toInt()}-'
              '${dark ? 'escuro' : 'claro'}${masked ? '-oculto' : ''}';
          testWidgets('raio-x $name', (tester) async {
            registerRaioX();
            await getIt.unregister<LoadMarketCandles>();
            getIt
              ..registerFactory(() => LoadMarketCandles(_RaioXMarket()))
              ..registerFactory<AiAnalystBloc>(() {
                final analyst = _Analyst();
                when(() => analyst.state).thenReturn(const AiAnalystState());
                when(() => analyst.stream)
                    .thenAnswer((_) => const Stream.empty());
                when(analyst.close).thenAnswer((_) async {});
                return analyst;
              });
            final base = raioxSnapshot();
            final bought = <PortfolioTransactionEntity>[
              for (final (date, price) in const [
                ('2025-07-10', 30.0),
                ('2024-09-02', 27.0),
                ('2024-02-05', 24.0),
                ('2026-09-01', 36.0),
              ].take(buys))
                topsBuy(date, ticker: raioxStock, price: price),
            ];
            final asset = raioxAsset(raioxStock);
            await shoot(
              tester,
              '$_raiox/$name.png',
              SecurityRaioXPane(asset: asset),
              journeyPortfolio(
                PortfolioSnapshot(
                  revision: 7,
                  assets: <PortfolioAssetEntity>[asset],
                  transactions: bought,
                  returnReport: base.returnReport,
                ),
              ),
              width: width,
              dark: dark,
              masked: masked,
              open: 'Técnica',
            );
          });
        }
      }
    }
  }
}

/// Uma compra que nunca caiu, uma superada rápido, uma superada em 14 meses e
/// uma em travessia.
class _RaioXMarket extends HeldMarket {
  @override
  Future<Result<CandleSeriesEntity>> fetchCandles({
    required String symbol,
    String range = '6mo',
    String interval = '1d',
    MarketRead? read,
  }) async => Success(
    topsSeries(
      symbol,
      _path({
        '2023-01-02': 18,
        '2024-02-05': 24,
        '2024-09-02': 27,
        '2024-11-20': 23,
        '2025-03-10': 27.5,
        '2025-07-10': 30,
        '2025-12-01': 23,
        '2026-08-20': 31,
        '2026-09-01': 36,
        '2026-12-28': 32,
      }),
    ),
  );
}
