import 'package:comprei_no_topo_app/app/portfolio_overview.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_issues.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/pages/portfolio_issues_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_lens_blocks.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_lens_cards.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_wealth_card.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_scope.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/visao_geral.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/cume_widths.dart';
import '../../support/overview_lens_fixture.dart';

class _Portfolio extends Mock implements PortfolioBloc {}

class _Alerts extends Mock implements PriceAlertsBloc {}

/// A carteira das duas visões, com um provento a conferir e um recente.
final _snapshot = () {
  final base = overviewLensSnapshot();
  return PortfolioSnapshot(
    assets: base.assets,
    consolidatedHistory: base.consolidatedHistory,
    returnReport: base.returnReport,
    dividendsSummary: DividendsConsolidatedSummaryEntity(
      totalAllTimeBrl: 6200,
      total12mBrl: 6200,
      monthlyAverage12mBrl: 516.67,
      yoyGrowthPct: 0,
      projectedAnnualBrl: 7812,
      upcomingTotalBrl: 640,
      monthlySeries: const [],
      byTicker: const [],
      entries: base.dividendsSummary!.entries,
      incomeBook: IncomeBook(
        through: '2026-12-28',
        complete: true,
        unresolved: const [
          IncomeRight(
            ticker: 'ITUB4',
            status: 'missing_payment',
            recordDate: '2025-08-14',
            exDate: '2025-08-14',
          ),
          IncomeRight(
            ticker: 'HGLG11',
            status: 'missing_payment',
            recordDate: '2026-12-01',
            exDate: '2026-12-01',
          ),
        ],
      ),
    ),
  );
}();

Widget _app(
  Widget page, {
  CntLens lens = CntLens.business,
  PortfolioState? state,
}) {
  final portfolio = _Portfolio();
  when(() => portfolio.state).thenReturn(
    state ??
        PortfolioState(
          ownerId: 'uid',
          isAuthenticated: true,
          status: PortfolioLoadStatus.ready,
          quotesSettled: true,
          lastQuotesUpdatedAt: DateTime(2026, 12, 28, 14, 2),
          snapshot: _snapshot,
          summary: const PortfolioValuationService().computeSummary(_snapshot),
        ),
  );
  when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
  final alerts = _Alerts();
  when(() => alerts.state).thenReturn(const PriceAlertsState());
  when(() => alerts.stream).thenAnswer((_) => const Stream.empty());
  return MultiBlocProvider(
    providers: [
      AppPortfolioScope.value(value: portfolio),
      BlocProvider<PriceAlertsBloc>.value(value: alerts),
      BlocProvider(create: (_) => LensCubit(_prefs)..setLens(lens)),
    ],
    child: page,
  );
}

late SharedDevicePreferences _prefs;

const CumeCase _at1440 = (width: 1440, scale: 1, dark: true, masked: false);

Rect _of(WidgetTester tester, OverviewBlock block) =>
    tester.getRect(find.byKey(ValueKey(block)));

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    _prefs = SharedDevicePreferences(await SharedPreferences.getInstance());
  });

  for (final lens in CntLens.values) {
    testCume(
      'Visão geral, ${lens.label}',
      build: (_) => _app(const AppPortfolioOverview(), lens: lens),
    );
  }
  testCume('Pendências', build: (_) => _app(const PortfolioIssuesPage()));

  for (final story in visaoGeralScreens) {
    for (final state in story.states) {
      for (final width in [390.0, 1440.0, 2560.0]) {
        testWidgets('${story.name} · ${state.name} · $width', (tester) async {
          tester.view
            ..physicalSize = Size(width, 1000)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            MaterialApp(
              theme: CntTheme.dark(),
              home: CatalogScope(
                masked: state.masked,
                child: Builder(builder: state.builder),
              ),
            ),
          );
          for (var i = 0; i < 8; i++) {
            await tester.pump(const Duration(milliseconds: 250));
          }
          expect(tester.takeException(), isNull);
          if (state.masked) {
            expect(
              find.textContaining(RegExp(r'R\$\s*[−+]?\d'), findRichText: true),
              // Só a cotação do dólar, que é pública.
              story.name.startsWith('Visão') ? findsOneWidget : findsNothing,
            );
          }
          if (state.name == 'Sem conexão') {
            expect(find.text('Você está sem conexão'), findsOneWidget);
          }
          // A hora é a da carteira. A das cotações, 14:02, é outra.
          final stale = state.name.startsWith('Dado antigo');
          if (stale || state.name.startsWith('Falha')) {
            expect(
              find.textContaining('Você está sem conexão'),
              state.name.endsWith('sem conexão')
                  ? findsOneWidget
                  : findsNothing,
            );
            expect(find.text('Tentar de novo'), findsOneWidget);
            expect(
              find.textContaining('Exibindo os dados de 28/12/2026 13:40.'),
              stale ? findsOneWidget : findsNothing,
            );
          }
        });
      }
    }
  }

  testWidgets('os pares dividem a linha a partir da largura de cada par', (
    tester,
  ) async {
    const pairs = {
      CntLens.price: [
        (OverviewBlock.monthlyReturns, OverviewBlock.riskReturn),
        (OverviewBlock.health, OverviewBlock.income),
      ],
      CntLens.business: [
        (OverviewBlock.income, OverviewBlock.health),
        (OverviewBlock.returns, OverviewBlock.riskReturn),
        (OverviewBlock.monthlyReturns, OverviewBlock.contribution),
      ],
    };
    for (final width in [1440.0, 1920.0, 2560.0]) {
      for (final lens in CntLens.values) {
        await tester.pumpWidget(const SizedBox());
        await showCume(tester, _app(const AppPortfolioOverview(), lens: lens), (
          width: width,
          scale: 1,
          dark: false,
          masked: false,
        ));
        await tester.pump(const Duration(seconds: 2));
        for (final (left, right) in pairs[lens]!) {
          final a = _of(tester, left), b = _of(tester, right);
          // As faixas de indicadores só com os nomes inteiros.
          if (width < (left.isChart ? 1920 : 2560)) {
            expect(b.top, greaterThan(a.bottom), reason: '$left em $width');
          } else {
            expect((b.top, b.height), (a.top, a.height), reason: '$left');
            expect(b.left, greaterThan(a.right));
            expect(a.width, moreOrLessEquals(b.width));
          }
        }
      }
    }
  });

  testWidgets('Renda passiva e Risco enchem a linha em 2560', (tester) async {
    for (final lens in CntLens.values) {
      await tester.pumpWidget(const SizedBox());
      await showCume(tester, _app(const AppPortfolioOverview(), lens: lens), (
        width: 2560,
        scale: 1,
        dark: true,
        masked: false,
      ));
      await tester.pump(const Duration(seconds: 2));
      final page = tester.getRect(find.byType(OverviewLensBlocks).last);
      final cards = [
        _of(tester, OverviewBlock.income),
        _of(tester, OverviewBlock.health),
      ]..sort((a, b) => a.left.compareTo(b.left));
      expect(cards.first.left, page.left);
      expect(cards.last.right, moreOrLessEquals(page.right));
      for (final block in [OverviewBlock.income, OverviewBlock.health]) {
        final card = find.byKey(ValueKey(block));
        final metrics = find.descendant(
          of: card,
          matching: find.byType(CntMetric),
        );
        // Uma linha só, com os indicadores até o fim do card.
        final rects = [
          for (var i = 0; i < metrics.evaluate().length; i++)
            tester.getRect(metrics.at(i)),
        ];
        expect({for (final rect in rects) rect.top}, hasLength(1));
        expect(
          tester.getRect(card).right - rects.last.right,
          lessThan(CntSpace.x5 + CntSpace.x6 + 1),
          reason: '$block em ${lens.label}',
        );
      }
    }
  });

  /// Os indicadores numa linha só, com o nome inteiro, e a ação ao lado do título.
  bool whole(WidgetTester tester, Finder card) {
    Finder inside(Finder what) => find.descendant(of: card, matching: what);
    final metrics = inside(find.byType(CntMetric));
    final tops = {
      for (var i = 0; i < metrics.evaluate().length; i++)
        tester.getRect(metrics.at(i)).top,
    };
    final title = tester
        .widget<CntSectionCard>(inside(find.byType(CntSectionCard)))
        .title!;
    final heading = tester.getRect(inside(find.text(title)));
    final action = tester.getRect(inside(find.byType(CntActionLink)));
    return tops.length == 1 &&
        tester
            .widgetList<CntMetric>(metrics)
            .every((m) => inside(find.text(m.label)).evaluate().isNotEmpty) &&
        action.top < heading.bottom &&
        heading.top < action.bottom;
  }

  testWidgets('o mínimo do par é o menor card que mostra tudo', (tester) async {
    const at = (width: 2560.0, scale: 1.0, dark: true, masked: false);
    for (final lens in CntLens.values) {
      await tester.pumpWidget(const SizedBox());
      await showCume(
        tester,
        _app(const AppPortfolioOverview(), lens: lens),
        at,
      );
      await tester.pump(const Duration(seconds: 2));
      final cards = [
        tester.widget(find.byType(OverviewIncomeCard)),
        tester.widget(find.byType(PortfolioHealthRiskCard)),
      ];
      const key = ValueKey('card');
      var widest = 0.0;
      for (final card in cards) {
        Future<bool> fits(double width) async {
          final alone = Align(
            alignment: Alignment.topLeft,
            child: SizedBox(key: key, width: width, child: card),
          );
          await showCume(tester, _app(alone, lens: lens), at);
          await tester.pump(const Duration(seconds: 1));
          return whole(tester, find.byKey(key));
        }

        var low = 480.0, high = 1400.0;
        expect(await fits(low), isFalse);
        expect(await fits(high), isTrue);
        while (high - low > 1) {
          final middle = ((low + high) / 2).roundToDouble();
          await fits(middle) ? high = middle : low = middle;
        }
        if (high > widest) widest = high;
      }
      expect(OverviewBlock.stripWidth(lens), (widest / 8).ceil() * 8);
    }
  });

  testWidgets('Renda passiva e Risco só ficam lado a lado inteiros', (
    tester,
  ) async {
    // Com a barra lateral aberta.
    const around = CntSize.sidebar + 2 * CntSpace.x8;
    for (final lens in CntLens.values) {
      final first = 2 * OverviewBlock.stripWidth(lens) + CntSpace.x8 + around;
      for (final (width, scale) in [
        (1920.0, 1.0),
        (first - 1, 1.0),
        (first, 1.0),
        (2560.0, 1.0),
        (2560.0, 1.3),
        (2560.0, 1.5),
      ]) {
        await tester.pumpWidget(const SizedBox());
        await showCume(tester, _app(const AppPortfolioOverview(), lens: lens), (
          width: width,
          scale: scale,
          dark: true,
          masked: false,
        ));
        await tester.pump(const Duration(seconds: 2));
        final beside =
            _of(tester, OverviewBlock.income).top ==
            _of(tester, OverviewBlock.health).top;
        final reason = '${lens.label} em $width, texto $scale';
        expect(beside, switch (scale) {
          1.0 => width >= first,
          1.3 => lens == CntLens.business,
          _ => false,
        }, reason: reason);
        if (!beside) continue;
        for (final block in [OverviewBlock.income, OverviewBlock.health]) {
          final card = find.byKey(ValueKey(block));
          expect(whole(tester, card), isTrue, reason: '$block, $reason');
        }
      }
    }
  });

  testWidgets('Proventos a receber aparece sem legenda repetida', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final summary = const PortfolioValuationService().computeSummary(_snapshot);
    await showCume(
      tester,
      _app(
        SingleChildScrollView(
          child: ExecutiveKpiStrip(
            summary: summary,
            assetCount: _snapshot.assets.length,
            announcedOnly: true,
          ),
        ),
      ),
      (width: 2560, scale: 1, dark: true, masked: false),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Proventos a receber'), findsOneWidget);
    expect(find.text('A receber'), findsNothing);
    // O nome e o valor continuam na leitura falada.
    final metric = find.ancestor(
      of: find.text('Proventos a receber'),
      matching: find.byType(CntMetric),
    );
    expect(
      find.descendant(
        of: metric,
        matching: find.bySemanticsLabel(
          RegExp(r'Proventos a receber\s.*reais'),
        ),
      ),
      findsWidgets,
    );
    expect(
      tester
          .widget<CntAmount>(
            find.descendant(of: metric, matching: find.byType(CntAmount)),
          )
          .value,
      summary.projectedAnnualDividendsBrl,
    );
    semantics.dispose();
  });

  testWidgets('alargar a janela mantém período, estado e desenho', (
    tester,
  ) async {
    await showCume(tester, _app(const AppPortfolioOverview()), _at1440);
    await tester.pump(const Duration(seconds: 2));
    final wealth = find.byType(OverviewWealthCard);
    final returns = find.byType(OverviewReturnsCard);
    for (final (card, period) in [(wealth, '1A'), (returns, '6M')]) {
      final tab = find.descendant(of: card, matching: find.text(period));
      await tester.ensureVisible(tab);
      await tester.pump();
      await tester.tap(tab);
      await tester.pump(const Duration(seconds: 1));
    }
    final chart = tester.element(find.byType(CntSummitChart));
    final states = {
      for (final card in [wealth, returns]) card: tester.state(card),
    };
    for (final width in [2560.0, 900.0, 1440.0]) {
      final size = Size(width, 1000);
      tester.view.physicalSize = size;
      await showCume(tester, _app(const AppPortfolioOverview()), (
        width: width,
        scale: 1,
        dark: true,
        masked: false,
      ));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(tester.element(find.byType(CntSummitChart)), same(chart));
      OverviewHorizon chosen(Finder card) => tester
          .widget<OverviewHorizonTabs>(
            find.descendant(
              of: card,
              matching: find.byType(OverviewHorizonTabs),
            ),
          )
          .selected;
      expect(chosen(wealth), OverviewHorizon.m12);
      expect(chosen(returns), OverviewHorizon.m6);
      states.forEach((card, state) => expect(tester.state(card), same(state)));
    }
  });

  testWidgets('com texto ampliado o painel de mercado empilha', (tester) async {
    for (final (width, scale) in [(1920.0, 1.5), (2560.0, 2.0)]) {
      await showCume(tester, _app(const AppPortfolioOverview()), (
        width: width,
        scale: scale,
        dark: true,
        masked: false,
      ));
      await tester.pump(const Duration(seconds: 2));
      expect(
        tester.getTopLeft(find.text('Últimas notícias')).dy,
        greaterThan(tester.getBottomLeft(find.text('Boletim Focus')).dy),
      );
    }
  });

  testWidgets('valor e indicadores na mesma linha, com até 392 cada', (
    tester,
  ) async {
    for (final width in [1440.0, 2560.0]) {
      await showCume(tester, _app(const AppPortfolioOverview()), (
        width: width,
        scale: 1,
        dark: true,
        masked: false,
      ));
      await tester.pump(const Duration(seconds: 2));
      final hero = tester.getRect(
        find.descendant(
          of: find.byType(ExecutiveKpiStrip),
          matching: find.text('Patrimônio'),
        ),
      );
      final metric = find.ancestor(
        of: find.text(width < 1920 ? 'Investido' : 'Valor investido'),
        matching: find.byType(CntMetric),
      );
      final first = tester.getRect(metric);
      expect(first.left, greaterThan(hero.right));
      expect((first.top - hero.top).abs(), lessThan(CntSpace.x4));
      expect(first.width, lessThanOrEqualTo(392));
    }
  });

  group('Pendências', () {
    testWidgets('a falha sem dado ocupa a página', (tester) async {
      await showCume(
        tester,
        _app(
          const PortfolioIssuesPage(),
          state: const PortfolioState(
            isAuthenticated: true,
            status: PortfolioLoadStatus.failure,
            readFailed: true,
          ),
        ),
        _at1440,
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Tentar de novo'), findsOneWidget);
      final area = tester.getRect(find.byType(CntLoadFailure));
      expect(area.height, greaterThan(500));
    });

    testWidgets('o dado antigo diz de quando é', (tester) async {
      await showCume(
        tester,
        _app(
          const PortfolioIssuesPage(),
          state: PortfolioState(
            isAuthenticated: true,
            status: PortfolioLoadStatus.ready,
            readFailed: true,
            snapshot: _snapshot,
            lastQuotesUpdatedAt: DateTime(2026, 12, 28, 14, 2),
            lastReadAt: DateTime(2026, 12, 28, 13, 40),
          ),
        ),
        _at1440,
      );
      await tester.pump(const Duration(seconds: 1));
      expect(
        find.textContaining('Exibindo os dados de 28/12/2026 13:40.'),
        findsOneWidget,
      );
      expect(find.text(IssueKind.paymentReview.title), findsOneWidget);
    });

    testWidgets('em 2560 o texto da pendência cabe em uma linha', (
      tester,
    ) async {
      await showCume(tester, _app(const PortfolioIssuesPage()), (
        width: 2560,
        scale: 1,
        dark: true,
        masked: false,
      ));
      await tester.pump(const Duration(seconds: 1));
      final kind = IssueKind.paymentReview;
      for (final text in [kind.effect, kind.step, kind.secondStep!]) {
        final line = tester.renderObject<RenderParagraph>(find.text(text));
        expect(line.size.height, line.getMaxIntrinsicHeight(double.infinity));
      }
    });
  });
}
