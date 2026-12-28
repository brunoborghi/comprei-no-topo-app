import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/market_search_bloc.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/position_insights.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/position_reference.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/asset_perspectives.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/allocation_goals_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Portfolio extends MockBloc<PortfolioEvent, PortfolioState>
    implements PortfolioBloc {}

class _Search extends MockBloc<MarketSearchEvent, MarketSearchState>
    implements MarketSearchBloc {}

final _day = DateTime.utc(2026);

PortfolioAssetEntity _asset(
  String ticker, {
  AssetClass assetClass = AssetClass.acoesBr,
  String? asOf,
  String method = 'quote',
  double value = 1200,
}) => PortfolioAssetEntity(
  id: ticker,
  ownerId: 'u',
  ticker: ticker,
  name: ticker,
  assetClass: assetClass,
  sector: 'Teste',
  currency: CurrencyCode.brl,
  quantity: 1,
  avgPrice: 1000,
  currentPrice: value,
  fxRate: 1,
  balanceBrl: value,
  investedBrl: 1000,
  pricing: asOf == null
      ? null
      : {'valueBrl': value, 'costBrl': 1000, 'asOf': asOf, 'method': method},
  createdAt: _day,
  updatedAt: _day,
);

/// O valor da leitura do gráfico, que é um [CntAmount].
Finder _amount(double value) => find.byWidgetPredicate(
  (widget) => widget is CntAmount && widget.value == value,
);

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget body, {
    double width = 390,
  }) async {
    tester.view.physicalSize = Size(width, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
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
          home: Scaffold(body: body),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('O gráfico do patrimônio abre com o último valor lido', (
    tester,
  ) async {
    await pump(
      tester,
      CntWealthEvolutionChart(
        isMasked: false,
        data: [
          for (var i = 1; i < 6; i++)
            WealthPoint(label: 'M$i', invested: 50, wealth: i * 25),
        ],
      ),
    );
    expect(_amount(125), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('cnt-plot')));
    await tester.pumpAndSettle();
    expect(find.text(AppFormatters.brl(50)), findsWidgets);
  });

  testWidgets('Sem limite de linhas, o valor quebra em vez de ser cortado', (
    tester,
  ) async {
    await pump(
      tester,
      const Center(
        child: SizedBox(
          width: 110,
          child: CntMaskedValue('Rentabilidade +12,21%', maxLines: null),
        ),
      ),
    );
    expect(tester.widget<Text>(find.byType(Text)).overflow, isNull);
    expect(tester.getSize(find.byType(Text)).height, greaterThan(30));
  });

  group('Data da cotação', () {
    final list = [
      _asset('A', asOf: '2026-12-18T15:00:00Z'),
      _asset('B', asOf: '2026-12-18T15:00:00Z'),
      _asset('C', asOf: '2026-12-11T15:00:00Z'),
    ];
    final data = PositionInsights(PortfolioSnapshot(assets: list), list);

    test('o topo informa o dia mais comum', () {
      expect(data.quotesDay, DateTime(2026, 12, 18));
      expect(
        quotesLabel(data, DateTime(2026, 12, 18, 16, 5)),
        'Cotações de 18/12/2026 às 16h05',
      );
      // Read on another day: that time would not describe the quotes.
      expect(
        quotesLabel(data, DateTime(2026, 12, 20, 9)),
        'Cotações de 18/12/2026',
      );
    });

    test('a linha só repete a data quando é outra', () {
      expect(list.first.pricingNote(data.quotesDay), isNull);
      expect(
        list.last.pricingNote(data.quotesDay),
        startsWith('Cotação de 11/12/2026'),
      );
    });
  });

  testWidgets('O topo do celular soma, conta e avisa o que ficou de fora', (
    tester,
  ) async {
    final list = [
      _asset('A', asOf: '2026-12-18T15:00:00Z'),
      _asset('B', value: 800),
    ];
    final data = PositionInsights(PortfolioSnapshot(assets: list), list);
    await pump(
      tester,
      MarketSnapshotHeader(
        data: data,
        classes: const [],
        onOpen: (_) {},
        count: 2,
        all: 3,
        quotedAt: 'Cotações de 18/12/2026',
      ),
    );
    expect(find.textContaining('2.000', findRichText: true), findsWidgets);
    expect(find.textContaining('2 de 3 ativos'), findsOneWidget);
    expect(find.text('Cotações de 18/12/2026'), findsOneWidget);
  });

  testWidgets('O resumo mostra só as metas mais distantes', (tester) async {
    final snapshot = PortfolioSnapshot(assets: [_asset('A')]);
    final summary = const PortfolioValuationService().computeSummary(snapshot);
    await pump(
      tester,
      AllocationGaps(
        summary: summary,
        limit: 3,
        targets: const {
          AssetClass.acoesBr: 40,
          AssetClass.fiis: 30,
          AssetClass.etfs: 20,
          AssetClass.cripto: 10,
        },
      ),
    );
    expect(find.text(AssetClass.acoesBr.label), findsOneWidget);
    expect(find.text(AssetClass.fiis.label), findsOneWidget);
    expect(find.text(AssetClass.etfs.label), findsOneWidget);
    expect(find.text(AssetClass.cripto.label), findsNothing);
    await pump(
      tester,
      AllocationGaps(
        summary: summary,
        limit: 3,
        targets: const {AssetClass.acoesBr: 100},
      ),
    );
    expect(find.text('Todas as classes estão na meta.'), findsOneWidget);
  });

  group('Registro', () {
    Future<void> open(
      WidgetTester tester, {
      List<PortfolioAssetEntity> held = const [],
      TransactionType type = TransactionType.compra,
      MarketSearchState? found,
      double width = 390,
    }) async {
      final bloc = _Portfolio();
      when(() => bloc.state).thenReturn(
        PortfolioState(
          ownerId: 'u',
          isAuthenticated: true,
          status: PortfolioLoadStatus.ready,
          snapshot: PortfolioSnapshot(assets: held),
        ),
      );
      when(() => bloc.newAttemptId()).thenReturn('a');
      final search = _Search();
      whenListen(
        search,
        found == null
            ? const Stream<MarketSearchState>.empty()
            : Stream.fromFuture(
                Future.delayed(const Duration(seconds: 2), () => found),
              ),
        initialState: const MarketSearchState(),
      );
      await pump(
        tester,
        AppPortfolioScope.value(
          value: bloc,
          child: BlocProvider<MarketSearchBloc>.value(
            value: search,
            child: QuickComposerSheet(initialTxType: type),
          ),
        ),
        width: width,
      );
    }

    final ticker = find.byWidgetPredicate(
      (w) =>
          w is TextField && w.decoration?.hintText?.contains('ITUB4') == true,
    );

    testWidgets('reconhece o ativo da carteira e usa o tipo no título', (
      tester,
    ) async {
      await open(tester, held: [_asset('HGLG11', assetClass: AssetClass.fiis)]);
      expect(find.text('Registrar compra'), findsNWidgets(2));
      expect(find.text(AssetClass.fiis.label), findsNothing);
      await tester.enterText(ticker, 'hglg11');
      await tester.pumpAndSettle();
      expect(find.text(AssetClass.fiis.label), findsOneWidget);
      // Another ticker drops the class that was filled in.
      await tester.enterText(ticker, 'XXXX3');
      // A busca no mercado segue em andamento, com o arco girando.
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(AssetClass.fiis.label), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('reconhece o resultado exato da busca', (tester) async {
      await open(
        tester,
        found: const MarketSearchState(
          status: MarketSearchStatus.ready,
          query: 'HGLG11',
          results: [
            MarketSearchItemEntity(
              symbol: 'HGLG11.SA',
              displayTicker: 'HGLG11',
              name: 'Pátria Logística',
              exchange: 'B3',
              quoteType: 'FII',
              assetClass: 'FIIs',
            ),
          ],
        ),
      );
      await tester.enterText(ticker, 'HGLG11');
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text(AssetClass.fiis.label), findsWidgets);
    });

    testWidgets('fecha pelo canto superior direito no desktop', (tester) async {
      await open(tester, type: TransactionType.jcp, width: 1100);
      expect(find.text('Registrar JCP'), findsNWidgets(2));
      final close = tester.getTopRight(find.byTooltip('Cancelar'));
      final sheet = tester.getTopRight(find.byType(QuickComposerSheet));
      expect(sheet.dx - close.dx, lessThan(40));
      expect(close.dy - sheet.dy, lessThan(40));
    });
  });
}
