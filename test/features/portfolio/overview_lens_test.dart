import 'package:comprei_no_topo_app/app/portfolio_overview.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_readings.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_lens_blocks.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_lens_cards.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_wealth_card.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/overview_lens_fixture.dart';

class _Portfolio extends Mock implements PortfolioBloc {}

class _Alerts extends Mock implements PriceAlertsBloc {}

Future<({LensCubit? lens, PrivacyCubit privacy})> _open(
  WidgetTester tester, {
  double width = 1440,
  double scale = 1,
  bool withLens = true,
  bool still = false,
  bool readings = false,
}) async {
  tester.view
    ..physicalSize = Size(width, 1000)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final prefs = SharedDevicePreferences(await SharedPreferences.getInstance());
  final privacy = PrivacyCubit(prefs);
  addTearDown(privacy.close);
  final lens = withLens ? LensCubit(prefs) : null;
  if (lens != null) addTearDown(lens.close);
  final snapshot = overviewLensSnapshot();
  final portfolio = _Portfolio();
  when(() => portfolio.state).thenReturn(
    PortfolioState(
      ownerId: 'uid',
      isAuthenticated: true,
      status: PortfolioLoadStatus.ready,
      quotesSettled: true,
      snapshot: snapshot,
      summary: const PortfolioValuationService().computeSummary(snapshot),
    ),
  );
  when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
  final alerts = _Alerts();
  when(() => alerts.state).thenReturn(const PriceAlertsState());
  when(() => alerts.stream).thenAnswer((_) => const Stream.empty());
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        AppPortfolioScope.value(value: portfolio),
        BlocProvider<PrivacyCubit>.value(value: privacy),
        BlocProvider<PriceAlertsBloc>.value(value: alerts),
        if (lens != null) BlocProvider<LensCubit>.value(value: lens),
      ],
      child: MaterialApp(
        theme: CntTheme.dark(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            disableAnimations: still,
          ),
          child: child!,
        ),
        home: Scaffold(
          body: CntReadings(
            shown: readings,
            child: const AppPortfolioOverview(),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (lens: lens, privacy: privacy);
}

/// Os blocos, na ordem de leitura.
List<OverviewBlock> _shown(WidgetTester tester) {
  final found = [
    for (final block in OverviewBlock.values)
      if (find.byKey(ValueKey(block)).evaluate().isNotEmpty) block,
  ];
  double top(OverviewBlock b) => tester.getTopLeft(find.byKey(ValueKey(b))).dy;
  double left(OverviewBlock b) => tester.getTopLeft(find.byKey(ValueKey(b))).dx;
  // De cima para baixo e, na mesma linha, da esquerda para a direita.
  return found..sort((a, b) {
    final row = top(a).compareTo(top(b));
    return row != 0 ? row : left(a).compareTo(left(b));
  });
}

void main() {
  for (final width in [390.0, 800.0, 1440.0, 2560.0]) {
    testWidgets('cada lente tem a sua ordem e todos os blocos · $width', (
      tester,
    ) async {
      final lens = (await _open(tester, width: width)).lens!;
      for (final view in CntLens.values) {
        await lens.setLens(view);
        await tester.pumpAndSettle();
        final shown = _shown(tester);
        expect(shown, OverviewBlock.order(view));
        expect(shown.toSet(), OverviewBlock.values.toSet());
        expect(tester.takeException(), isNull);
      }
    });
  }

  test('a ordem de cada visão', () {
    expect(OverviewBlock.order(CntLens.business), const [
      OverviewBlock.monthlyIncome,
      OverviewBlock.income,
      OverviewBlock.health,
      OverviewBlock.allocation,
      OverviewBlock.positions,
      OverviewBlock.returns,
      OverviewBlock.riskReturn,
      OverviewBlock.monthlyReturns,
      OverviewBlock.contribution,
    ]);
    expect(OverviewBlock.order(CntLens.price), const [
      OverviewBlock.returns,
      OverviewBlock.monthlyReturns,
      OverviewBlock.riskReturn,
      OverviewBlock.contribution,
      OverviewBlock.allocation,
      OverviewBlock.monthlyIncome,
      OverviewBlock.health,
      OverviewBlock.income,
      OverviewBlock.positions,
    ]);
  });

  testWidgets('sem LensCubit vale a lente Negócio', (tester) async {
    await _open(tester, withLens: false);
    expect(_shown(tester), OverviewBlock.order(CntLens.business));
    expect(find.text('Técnica'), findsNothing);
  });

  testWidgets('a troca mantém a rolagem, o estado e não refaz a tela', (
    tester,
  ) async {
    final lens = (await _open(tester)).lens!;
    final returns = find.byType(OverviewReturnsCard);
    // Um período escolhido em cada gráfico.
    await tester.tap(find.text('6M').first);
    final year = find.descendant(of: returns, matching: find.text('1A'));
    await tester.ensureVisible(year);
    await tester.pumpAndSettle();
    await tester.tap(year);
    await tester.pumpAndSettle();
    OverviewHorizon horizon(Finder of) => tester
        .widget<OverviewHorizonTabs>(
          find.descendant(
            of: of,
            matching: find.byType(OverviewHorizonTabs),
            matchRoot: true,
          ),
        )
        .selected;
    final scroll = tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byType(CntPageScaffold),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;
    scroll.jumpTo(600);
    await tester.pumpAndSettle();

    final page = tester.widget(find.byType(CntPageScaffold));
    final health = tester.widget(find.byType(PortfolioHealthRiskCard));
    final kept = tester.state(returns);
    final chart = tester.element(find.byType(CntSummitChart));
    await lens.setLens(CntLens.price);
    await tester.pumpAndSettle();

    expect(scroll.pixels, 600);
    expect(tester.widget(find.byType(CntPageScaffold)), same(page));
    expect(tester.widget(find.byType(PortfolioHealthRiskCard)), same(health));
    expect(tester.state(returns), same(kept));
    expect(tester.element(find.byType(CntSummitChart)), same(chart));
    expect(horizon(returns), OverviewHorizon.m12);
    expect(horizon(find.byType(OverviewHorizonTabs).first), OverviewHorizon.m6);
  });

  testWidgets('a ordem entra em 220 ms, ou na hora com movimento reduzido', (
    tester,
  ) async {
    double opacity() => tester
        .widget<FadeTransition>(
          find
              .descendant(
                of: find.byType(OverviewLensBlocks),
                matching: find.byType(FadeTransition),
              )
              .first,
        )
        .opacity
        .value;
    for (final still in [false, true]) {
      await tester.pumpWidget(const SizedBox.shrink());
      final lens = (await _open(tester, still: still)).lens!;
      await lens.setLens(CntLens.price);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(opacity(), still ? 1 : inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(opacity(), 1);
    }
  });

  testWidgets('o que sai da faixa continua num bloco', (tester) async {
    final lens = (await _open(tester)).lens!;
    for (final view in CntLens.values) {
      await lens.setLens(view);
      await tester.pumpAndSettle();
      for (final term in [
        CntTerm.valorInvestido,
        CntTerm.resultadoSobreCusto,
        CntTerm.rentabilidade,
        CntTerm.proventosEstimados,
      ]) {
        // Numa coluna estreita, o indicador usa o nome curto.
        final name = find.descendant(
          of: find.byType(CntMetric),
          matching: find.byWidgetPredicate(
            (w) => w is Text && {term.label, term.shortLabel}.contains(w.data),
          ),
        );
        expect(name, findsOneWidget, reason: '$view ${term.label}');
      }
      expect(find.text('Volatilidade anual'), findsWidgets);
    }
  });

  testWidgets('em Negócio, com "Tudo", o acumulado não se repete', (
    tester,
  ) async {
    await _open(tester);
    final block = find.byType(OverviewReturnsCard);
    final metric = find.descendant(of: block, matching: find.byType(CntMetric));
    String value() => tester
        .widget<Text>(
          find
              .descendant(
                of: metric,
                matching: find.byWidgetPredicate(
                  (w) => w is Text && (w.data ?? '').contains('%'),
                ),
              )
              .first,
        )
        .data!;
    expect(
      find.descendant(of: metric, matching: find.textContaining('Em ')),
      findsOneWidget,
    );
    final month = value();
    final year = find.descendant(of: block, matching: find.text('1A'));
    await tester.ensureVisible(year);
    await tester.pumpAndSettle();
    await tester.tap(year);
    await tester.pumpAndSettle();
    expect(value(), isNot(month));
    expect(
      find.descendant(of: metric, matching: find.textContaining('Em ')),
      findsNothing,
    );
  });

  testWidgets('com valores ocultos só dinheiro e quantidade somem', (
    tester,
  ) async {
    final (:lens, :privacy) = await _open(tester, readings: true);
    await privacy.setMasked(true);
    for (final view in CntLens.values) {
      await lens!.setLens(view);
      await tester.pumpAndSettle();
      // Reais com algarismos em qualquer lugar da página.
      expect(
        find.textContaining(RegExp(r'R\$\s*[−+]?\d'), findRichText: true),
        findsNothing,
      );
      expect(find.textContaining('dos ganhos'), findsWidgets);
      expect(find.textContaining('meses positivos'), findsOneWidget);
    }
  });

  for (final width in [320.0, 1200.0]) {
    testWidgets('texto a 200% em $width px', (tester) async {
      final lens = (await _open(tester, width: width, scale: 2)).lens!;
      for (final view in CntLens.values) {
        await lens.setLens(view);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('rolar move os blocos sem pintar, e o realce pinta só o bloco', (
    tester,
  ) async {
    await _open(tester, width: 2560);
    final painted = <RenderParagraph>{};
    // Zerado aqui dentro: o teste confere as variáveis de depuração no fim.
    Future<void> watch(Future<void> Function() act) async {
      painted.clear();
      debugOnProfilePaint = (object) {
        if (object is RenderParagraph) painted.add(object);
      };
      try {
        await act();
      } finally {
        debugOnProfilePaint = null;
      }
    }

    Iterable<RenderParagraph> textsOf(Finder block) => tester
        .renderObjectList(
          find.descendant(of: block, matching: find.byType(RichText)),
        )
        .cast<RenderParagraph>();

    final positions = find.byKey(const ValueKey(OverviewBlock.positions));
    final blocks = [
      find.byType(OverviewWealthCard),
      find.byType(ExecutiveKpiStrip),
      find.byType(OperationalTriad),
      find.byKey(const ValueKey('market')),
      positions,
      for (final block in OverviewBlock.values)
        if (block != OverviewBlock.positions) find.byKey(ValueKey(block)),
    ];
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    await watch(() async {
      position.jumpTo(40);
      await tester.pump();
    });
    for (final block in blocks) {
      expect(textsOf(block), isNotEmpty);
      expect(painted.intersection(textsOf(block).toSet()), isEmpty);
    }

    // Uma linha das posições muda de fundo sob o ponteiro.
    final row = find.descendant(
      of: positions,
      matching: find.byType(CntDataRow),
    );
    await tester.ensureVisible(row.first);
    await tester.pumpAndSettle();
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await watch(() async {
      await mouse.moveTo(tester.getCenter(row.first));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    });
    expect(painted, isNotEmpty);
    for (final block in blocks.where((block) => block != positions)) {
      expect(painted.intersection(textsOf(block).toSet()), isEmpty);
    }
  });
}
