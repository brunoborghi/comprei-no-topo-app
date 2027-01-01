import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_summit_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_distribution.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_dividend_ladder.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lens_switch.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_magic_number.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_payout_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_period_returns.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_returns_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_small_multiples.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_valuation_strip.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/position_candles.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/position_summit.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_raiox_pane.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/asset_display_profile_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/raiox_fixture.dart';

class _Portfolio extends Mock implements PortfolioBloc {}

class _Analyst extends Mock implements AiAnalystBloc {}

void main() {
  late PrivacyCubit privacy;
  late LensCubit lens;
  late RaioXCalls calls;

  setUpAll(() => initializeDateFormatting('pt_BR'));
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    privacy = PrivacyCubit(prefs);
    lens = LensCubit(prefs);
    addTearDown(privacy.close);
    addTearDown(lens.close);
    calls = registerRaioX();
    getIt.registerFactory<AiAnalystBloc>(() {
      final analyst = _Analyst();
      when(() => analyst.state).thenReturn(const AiAnalystState());
      when(() => analyst.stream).thenAnswer((_) => const Stream.empty());
      when(analyst.close).thenAnswer((_) async {});
      return analyst;
    });
    addTearDown(() => getIt.unregister<AiAnalystBloc>());
  });

  Future<void> show(
    WidgetTester tester,
    PortfolioAssetEntity asset, {
    double width = 900,
    bool withLens = true,
    bool marketOnly = false,
    bool still = false,
    bool settle = true,
    Key? key,
    PortfolioSnapshot? snapshot,
  }) async {
    tester.view
      ..physicalSize = Size(width, 1000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bloc = _Portfolio();
    when(() => bloc.state).thenReturn(
      PortfolioState(
        ownerId: 'uid',
        isAuthenticated: true,
        status: PortfolioLoadStatus.ready,
        snapshot: snapshot ?? raioxSnapshot(),
      ),
    );
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          AppPortfolioScope.value(value: bloc),
          BlocProvider<PrivacyCubit>.value(value: privacy),
          if (withLens) BlocProvider<LensCubit>.value(value: lens),
        ],
        child: MaterialApp(
          theme: CntTheme.dark(),
          builder: (context, app) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: still),
            child: app!,
          ),
          home: Scaffold(
            body: SecurityRaioXPane(
              key: key ?? UniqueKey(),
              asset: asset,
              marketOnly: marketOnly,
            ),
          ),
        ),
      ),
    );
    if (settle) await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  /// Os textos dados, de cima para baixo.
  void inOrder(WidgetTester tester, List<String> titles) {
    final tops = [
      for (final title in titles) tester.getTopLeft(find.text(title).first).dy,
    ];
    expect(tops, [...tops]..sort(), reason: '$titles');
  }

  Finder tab(String label) => find.descendant(
    of: find.byWidgetPredicate((w) => w is CntUnderlineTabs).first,
    matching: find.text(label),
  );
  Future<void> open(WidgetTester tester, String label) async {
    await tester.ensureVisible(tab(label));
    await tester.tap(tab(label));
    await tester.pumpAndSettle();
  }

  testWidgets('ação: cada lente abre na sua ordem, e sem cubit é Negócio', (
    tester,
  ) async {
    const business = [
      'Valuation',
      'Preço-teto',
      'Dividendos',
      'Resultados',
      'Qualidade',
      'Checklist fundamentalista',
      'Documentos',
    ];
    await show(tester, raioxAsset(raioxStock), withLens: false);
    inOrder(tester, business);
    await show(tester, raioxAsset(raioxStock));
    inOrder(tester, business);
    expect(find.byType(CntValuationStrip), findsOneWidget);
    expect(find.byType(CntDividendLadder), findsOneWidget);
    expect(find.byType(CntSmallMultiples), findsOneWidget);
    // Não dá para afirmar que provento e lucro são do mesmo período.
    expect(find.byType(CntPayoutBar), findsNothing);
    expect(find.byType(CntMagicNumber), findsNothing);
    expect(find.text('1,31x'), findsOneWidget);
    expect(find.textContaining('EV/EBITDA'), findsNothing);
    expect(
      tester.getTopLeft(tab('Fundamentos')).dx,
      lessThan(tester.getTopLeft(tab('Técnica')).dx),
    );

    await lens.setLens(CntLens.price);
    await tester.pumpAndSettle();
    inOrder(tester, const [
      'Cotação',
      'Compras',
      'Rentabilidade por período',
      'Risco',
      'Rentabilidade mensal',
      'Distribuição de retornos',
      'Valor da posição',
    ]);
    expect(find.byType(PositionCandles), findsOneWidget);
    expect(find.byType(CntPeriodReturns), findsOneWidget);
    expect(find.byType(CntReturnsTable), findsOneWidget);
    expect(find.byType(CntDistribution), findsOneWidget);
    for (final label in [
      'Meses positivos',
      'Pior mês',
      'Faixa central (50%)',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(find.byType(CntSummitChart), findsOneWidget);
    expect(find.byType(CntValuationStrip), findsNothing);
    expect(
      tester.getTopLeft(tab('Técnica')).dx,
      lessThan(tester.getTopLeft(tab('Fundamentos')).dx),
    );
    // O mesmo dado continua a um toque.
    await open(tester, 'Fundamentos');
    expect(find.byType(CntValuationStrip), findsOneWidget);
  });

  testWidgets('fundo: indicadores e número mágico no lugar do negócio', (
    tester,
  ) async {
    await show(tester, raioxAsset(raioxFund));
    inOrder(tester, const [
      'Valuation',
      'Preço-teto',
      'Dividendos',
      'Magic Number',
    ]);
    expect(find.text('0,96x'), findsOneWidget);
    expect(find.byType(CntSmallMultiples), findsNothing);
    expect(find.text('Qualidade'), findsNothing);
    expect(find.text('Vacância'), findsNothing);
    // 1200 / 9,2 = 131 cotas, e a carteira tem 67.
    expect(find.text('Cotas necessárias'), findsOneWidget);
    expect(find.text('131'), findsOneWidget);
    expect(find.text('64'), findsOneWidget);
    expect(calls.statements, 0);
  });

  testWidgets('renda fixa, Tesouro e cripto têm uma ordem só', (tester) async {
    await lens.setLens(CntLens.price);
    for (final kind in [
      AssetClass.rendaFixa,
      AssetClass.tesouro,
      AssetClass.cripto,
    ]) {
      final asset = PortfolioAssetEntity(
        id: 'X',
        ownerId: 'uid',
        ticker: raioxStock,
        name: 'X',
        assetClass: kind,
        sector: '',
        currency: CurrencyCode.brl,
        quantity: 1,
        avgPrice: 10,
        currentPrice: 12,
        fxRate: 1,
        balanceBrl: 12,
        investedBrl: 10,
        weightPct: 1,
        displayProfile: AssetDisplayProfileEntity.fallbackForAssetClass(kind),
        createdAt: raioxToday,
        updatedAt: raioxToday,
      );
      await show(tester, asset);
      expect(find.byType(CntLensSwitch), findsNothing, reason: '$kind');
      expect(tab('Técnica'), findsNothing);
      expect(tab('Fundamentos'), findsNothing);
      expect(tab('Movimentações'), findsOneWidget);
      // O gráfico do saldo continua junto da posição.
      expect(find.byType(PositionSummit), findsOneWidget);
    }
  });

  testWidgets('a troca não reconstrói o resto, não rola nem busca de novo', (
    tester,
  ) async {
    await show(tester, raioxAsset(raioxStock));
    final scroll = tester.state<ScrollableState>(find.byType(Scrollable).first);
    scroll.position.jumpTo(320);
    await tester.pumpAndSettle();
    final built = <String>{};
    debugOnRebuildDirtyWidget = (element, _) =>
        built.add('${element.widget.runtimeType}');
    addTearDown(() => debugOnRebuildDirtyWidget = null);
    await lens.setLens(CntLens.price);
    await tester.pumpAndSettle();
    await lens.setLens(CntLens.business);
    await tester.pumpAndSettle();
    await lens.setLens(CntLens.price);
    await tester.pumpAndSettle();
    debugOnRebuildDirtyWidget = null;
    expect(built, contains('_RaioXBody'));
    for (final still in [
      'SecurityRaioXPane',
      '_SecurityHeader',
      '_OwnedPosition',
      'CntActionGroup',
    ]) {
      expect(built, isNot(contains(still)));
    }
    expect(scroll.position.pixels, 320);
    expect(calls.candles, 1);
    expect(calls.statements, 1);
    expect(calls.benchmarks, 1);
    expect(calls.profiles, 1);
  });

  /// As abas do Raio-X. Com duas versões na tela, falha.
  final tabs = find.byWidgetPredicate(
    (w) => '${w.runtimeType}' == '_RaioXTabs',
  );
  double opacity(WidgetTester tester) => tester
      .widget<FadeTransition>(
        find
            .descendant(
              of: find.byType(CntLensFade),
              matching: find.byType(FadeTransition),
            )
            .first,
      )
      .opacity
      .value;

  testWidgets('a troca de visão esmaece as mesmas abas, em base', (
    tester,
  ) async {
    await show(tester, raioxAsset(raioxStock));
    final before = tester.state(tabs);
    await open(tester, 'Movimentações');
    expect(opacity(tester), 1);

    await lens.setLens(CntLens.price);
    await tester.pump();
    await tester.pump(CntMotion.regular.base ~/ 2);
    expect(tester.state(tabs), same(before));
    expect(opacity(tester), inExclusiveRange(0, 1));
    // A troca abre a aba da visão, como antes.
    expect(find.byType(PositionCandles), findsOneWidget);
    await tester.pump(CntMotion.regular.base ~/ 2);
    expect(opacity(tester), 1);
    await tester.pumpAndSettle();
  });

  testWidgets('com movimento reduzido, a troca de visão é direta', (
    tester,
  ) async {
    await show(tester, raioxAsset(raioxStock), still: true);
    final before = tester.state(tabs);
    await lens.setLens(CntLens.price);
    await tester.pump();
    expect(tester.state(tabs), same(before));
    expect(opacity(tester), 1);
    expect(find.byType(PositionCandles), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('trocar de ativo não anima', (tester) async {
    await lens.setLens(CntLens.price);
    const key = Key('raio-x');
    await show(tester, raioxAsset(raioxStock), key: key);
    await open(tester, 'Movimentações');
    await show(tester, raioxAsset(raioxFund), key: key, settle: false);
    await tester.pump();
    await tester.pump();
    expect(tabs, findsOneWidget);
    expect(opacity(tester), 1);
    // O outro ativo abre na aba da visão.
    expect(find.byType(PositionCandles), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('valores ocultos: percentual fica, dinheiro e quantidade não', (
    tester,
  ) async {
    await privacy.setMasked(true);
    await show(tester, raioxAsset(raioxFund));
    expect(find.byType(CntProgress), findsNothing);
    expect(find.textContaining('do caminho'), findsOneWidget);
    expect(find.text('Faltam'), findsOneWidget);
    expect(find.text('64'), findsNothing);
    expect(find.text('0,96x'), findsOneWidget);
    await open(tester, 'Técnica');
    expect(find.byType(CntPeriodReturns), findsOneWidget);
    expect(find.textContaining('R\$ 139'), findsNothing);
    // As linhas ficam, com data e tipo. Só o dinheiro vira pontos.
    await open(tester, 'Movimentações');
    expect(find.text('Histórico oculto'), findsNothing);
    expect(find.text('Movimentações em HGLG11 (9)'), findsOneWidget);
    expect(find.text(TransactionType.compra.label), findsNWidgets(5));
    for (final value in tester.widgetList<CntMaskedValue>(
      find.descendant(
        of: find.byType(CntRecord),
        matching: find.byType(CntMaskedValue),
      ),
    )) {
      expect(find.text(value.value), findsNothing);
    }
    await open(tester, 'Proventos');
    expect(find.byType(CntDividendLadder), findsOneWidget);
    expect(find.text('Proventos recebidos de HGLG11 (4)'), findsOneWidget);

    // Preço público e percentual: a nota, o checklist e a IA continuam.
    await show(tester, raioxAsset(raioxStock));
    expect(find.text('Checklist fundamentalista'), findsOneWidget);
    expect(find.textContaining(RegExp(r'^Nota \d')), findsOneWidget);
    expect(find.text('Análise fundamentalista com IA'), findsOneWidget);
  });

  testWidgets('meses estimados preenchem a grade e o risco, com a marca', (
    tester,
  ) async {
    await lens.setLens(CntLens.price);
    await privacy.setMasked(true);
    for (final width in [390.0, 1024.0, 1440.0]) {
      await show(
        tester,
        raioxAsset(raioxStock),
        width: width,
        snapshot: raioxSnapshot(
          estimated: {1, 4, 5},
          metric: const RiskMetric(
            value: 18.4,
            n: 14,
            estimate: 'estimated_months',
            estimatedN: 5,
          ),
          sharpe: const RiskMetric(
            n: 11,
            reason: 'insufficient_overlap',
            estimate: 'estimated_months',
            estimatedN: 5,
          ),
        ),
      );
      final months = tester
          .widget<CntReturnsTable>(find.byType(CntReturnsTable))
          .months;
      expect(months.where((m) => m.estimated), hasLength(3));
      expect(months.every((m) => m.known), isTrue);
      expect(find.text('18,4%'), findsOneWidget);
      expect(find.text('Estimado · 14 meses em comum'), findsOneWidget);
      // O que falta continua sem selo.
      expect(find.text('Precisa de 12 meses. Há 11'), findsOneWidget);
      expect(find.textContaining('Estimado · do retorno'), findsOneWidget);
      // A janela de um mês, "Pior mês" fora dela, e as demais.
      expect(find.textContaining('Inclui 1 mês estimado'), findsWidgets);
      expect(find.textContaining('Inclui 3 meses estimados'), findsWidgets);
    }
    await tester.ensureVisible(find.text('18,4%'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('18,4%'));
    await tester.pumpAndSettle();
    expect(find.text('5 de 14 meses estimados'), findsOneWidget);
  });

  testWidgets('sem o último mês do ativo, o motivo é o do mês, não o índice', (
    tester,
  ) async {
    await lens.setLens(CntLens.price);
    for (final width in [390.0, 1440.0]) {
      await show(
        tester,
        raioxAsset(raioxStock),
        width: width,
        snapshot: raioxSnapshot(missing: {1}),
      );
      expect(
        find.textContaining(
          RegExp(r'^Sem dado em \w{3}/\d{4}: Sem preço de fechamento$'),
        ),
        findsWidgets,
      );
      expect(find.textContaining('agora.'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('Preço sem relatório não inventa retorno nem risco', (
    tester,
  ) async {
    await lens.setLens(CntLens.price);
    await show(
      tester,
      raioxAsset(raioxStock),
      snapshot: PortfolioSnapshot(assets: [raioxAsset(raioxStock)]),
    );
    expect(
      find.textContaining('Sem retorno mensal deste ativo'),
      findsOneWidget,
    );
    expect(find.byType(CntPeriodReturns), findsNothing);
    expect(find.byType(CntDistribution), findsNothing);
    for (final label in [
      'Meses positivos',
      'Pior mês',
      'Faixa central (50%)',
    ]) {
      expect(find.text(label), findsNothing, reason: label);
    }
    expect(find.text('Risco'), findsNothing);
    // Sem compra, as velas ainda vêm.
    expect(calls.candles, 1);
  });

  testWidgets('proventos sem ano provado: só os rendimentos e o motivo', (
    tester,
  ) async {
    registerRaioX(
      profile: (ticker) {
        final full = raioxProfile(ticker);
        return DynamicAssetProfileEntity(
          ticker: full.ticker,
          name: full.name,
          assetClass: full.assetClass,
          sector: full.sector,
          exchange: full.exchange,
          currency: full.currency,
          price: full.price,
          sparkline: full.sparkline,
          annualDps5y: full.annualDps5y,
          fundamentals: full.fundamentals,
          events: const [],
          source: full.source,
          brapiEnhanced: full.brapiEnhanced,
          fetchedAt: full.fetchedAt,
          dy12m: full.dy12m,
        );
      },
    );
    await show(tester, raioxAsset(raioxStock));
    final ladder = tester.widget<CntDividendLadder>(
      find.byType(CntDividendLadder),
    );
    expect(ladder.years, isEmpty);
    expect(ladder.yieldPct, 6.84);
    expect(find.textContaining('a fonte não informa o ano'), findsOneWidget);
  });

  testWidgets('consulta de mercado: velas e negócio, nada da carteira', (
    tester,
  ) async {
    await lens.setLens(CntLens.price);
    await show(tester, raioxAsset(raioxStock), marketOnly: true);
    expect(find.byType(PositionCandles), findsOneWidget);
    expect(find.text('Cotação'), findsOneWidget);
    expect(find.text('Compras'), findsNothing);
    expect(find.textContaining('Pontos: operações'), findsNothing);
    expect(find.byType(CntPeriodReturns), findsNothing);
    expect(find.byType(PositionSummit), findsNothing);
    expect(calls.benchmarks, 0);
    await open(tester, 'Fundamentos');
    expect(find.text('Rendimento sobre o meu custo'), findsNothing);
  });

  testWidgets('cabe no celular nas duas lentes, com texto a 200%', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final ticker in [raioxStock, raioxFund]) {
      for (final value in CntLens.values) {
        await lens.setLens(value);
        await show(tester, raioxAsset(ticker), width: 360);
      }
    }
  });
}
