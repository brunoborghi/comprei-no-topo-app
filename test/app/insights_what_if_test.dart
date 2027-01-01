import 'dart:async';

import 'package:comprei_no_topo_app/app/insights/what_if.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/what_if.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/what_if_cubit.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/what_if_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/pages/compass_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/benchmark_history.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

import '../support/cnt_app.dart';
import '../support/journey_fixture.dart';

class _Portfolio extends Cubit<PortfolioState> {
  _Portfolio(super.initialState);
}

class _Refresh extends Mock implements PortfolioRefresh {}

class _View extends Fake implements PortfolioView {}

/// 1.000 em janeiro e 100 em fevereiro, com CDI de 10% ao mês.
PortfolioSnapshot _snapshot({
  int? revision = 7,
  double flow = 1000,
  double? cdi = 10,
  double march = 1331,
  double marchFlow = 0,
}) => PortfolioSnapshot(
  revision: revision,
  returnReport: ReturnReport(
    revision: '7',
    through: '2026-03-31',
    legacy: false,
    management: const ManagementReport.empty(),
    portfolio: ReturnSeries(
      points: [
        for (final (month, balance, added) in [
          ('2026-01', 1000.0, flow),
          ('2026-02', 1150.0, flow / 10),
          ('2026-03', march, marchFlow),
        ])
          ReturnPoint(
            input: ReturnInput(
              month: month,
              balance: balance,
              capital: 1000,
              flow: added,
              cdiPct: cdi,
            ),
          ),
      ],
    ),
  ),
);

BenchmarkHistory _ibov(Map<String, double> rates) => {
  '^BVSP': (currency: 'BRL', returnsPct: rates),
};

void main() {
  late _Portfolio portfolio;
  late _Refresh refresh;
  late List<(String, Completer<BenchmarkHistory>)> asked;

  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
    registerFallbackValue(_View());
  });
  setUp(() {
    refresh = _Refresh();
    asked = [];
  });

  Future<void> show(
    WidgetTester tester, {
    PortfolioSnapshot? snapshot,
    PortfolioState? state,
    InsightTab tab = InsightTab.eSe,
    bool masked = false,
    bool playful = false,
  }) async {
    tester.view
      ..physicalSize = const Size(1440, 2000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final privacy = await testPrivacy();
    addTearDown(privacy.close);
    await privacy.setMasked(masked);
    portfolio = _Portfolio(state ?? journeyPortfolio(snapshot ?? _snapshot()));
    addTearDown(portfolio.close);
    final open = ValueNotifier(tab);
    addTearDown(open.dispose);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          BlocProvider<PrivacyCubit>.value(value: privacy),
          // Como em `AppPortfolioScope`: quem observa é avisado.
          InheritedProvider<PortfolioFeed>.value(
            value: PortfolioFeed(portfolio),
            startListening: (element, feed) => feed.stream
                .listen((_) => element.markNeedsNotifyDependents())
                .cancel,
          ),
          RepositoryProvider<PortfolioRefresh>.value(value: refresh),
        ],
        child: CntVoice(
          playful: playful,
          child: MaterialApp(
            theme: CntTheme.dark(),
            home: Scaffold(
              body: WhatIfHost(
                now: () => DateTime(2026, 4, 2),
                create: () => WhatIfCubit((owner) {
                  final answer = Completer<BenchmarkHistory>();
                  asked.add((owner, answer));
                  return answer.future;
                }),
                child: ValueListenableBuilder(
                  valueListenable: open,
                  builder: (_, tab, _) => CompassPage(
                    tab: tab,
                    onTabChanged: (tab) => open.value = tab,
                    sources: const InsightSources(whatIf: whatIfSource),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
  }

  Future<void> answer(WidgetTester tester, Map<String, double> rates) async {
    asked.last.$2.complete(_ibov(rates));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
  }

  testWidgets('o CDI não espera o Ibovespa, que entra quando chega', (
    tester,
  ) async {
    await show(tester);
    expect(asked.single.$1, 'uid');
    // 1.331 contra 1.320.
    expect(find.text('+0,8%'), findsOneWidget);
    expect(find.text('Desde jan/2026, até mar/2026.'), findsOneWidget);
    expect(find.text('Ibovespa'), findsNothing);
    await answer(tester, {'2026-02': 10});
    await tester.tap(find.text('Ibovespa'));
    await tester.pump(const Duration(seconds: 2));
    // 1.150 contra 1.200, só até o último mês fechado do índice.
    expect(find.text('−4,2%'), findsOneWidget);
    expect(find.text('Desde jan/2026, até fev/2026.'), findsOneWidget);
  });

  testWidgets('a falha do Ibovespa mantém o CDI e tenta de novo', (
    tester,
  ) async {
    await show(tester);
    asked.last.$2.completeError(const FormatException());
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('+0,8%'), findsOneWidget);
    final notice = find.text(
      'Não foi possível carregar o Ibovespa. A comparação com o CDI está em '
      'dia.',
    );
    expect(notice, findsOneWidget);
    await tester.tap(find.text('Tentar de novo'));
    await tester.pump();
    // O aviso não muda de texto durante a nova tentativa.
    expect(notice, findsOneWidget);
    expect(asked, hasLength(2));
    verifyNever(() => refresh.retry(any()));
    await answer(tester, {'2026-02': 10, '2026-03': 10});
    expect(find.text('Tentar de novo'), findsNothing);
    expect(find.text('Ibovespa'), findsOneWidget);
  });

  testWidgets('outra aba não pede o índice; a carteira nova refaz a conta', (
    tester,
  ) async {
    await show(tester, tab: InsightTab.carta);
    portfolio.emit(journeyPortfolio(_snapshot(march: 1452)));
    await tester.pump();
    expect(asked, isEmpty);
    await tester.tap(find.text('E se'));
    await tester.pump(const Duration(seconds: 2));
    expect(asked, hasLength(1));
    expect(find.text('+10%'), findsOneWidget);
    portfolio.emit(journeyPortfolio(_snapshot()));
    await tester.pump();
    await tester.pump();
    expect(find.text('+0,8%'), findsOneWidget);
    expect(asked, hasLength(1));
  });

  testWidgets('troca de titular descarta a resposta da conta anterior', (
    tester,
  ) async {
    await show(tester);
    portfolio.emit(journeyPortfolio(_snapshot(march: 1452), ownerId: 'outra'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect([for (final (owner, _) in asked) owner], ['uid', 'outra']);
    asked.first.$2.complete(_ibov({'2026-02': 1, '2026-03': 1}));
    await tester.pump();
    await tester.pump();
    expect(find.text('Ibovespa'), findsNothing);
    expect(find.text('+10%'), findsOneWidget);
  });

  testWidgets('a retirada do relatório sai também do cenário', (tester) async {
    await show(tester, snapshot: _snapshot(march: 726, marchFlow: -660));
    // 726 contra 1.200 × 1,1 - 660.
    expect(find.text('+10%'), findsOneWidget);
  });

  testWidgets('sem aporte, vazio; sem história inteira, parcial', (
    tester,
  ) async {
    await show(tester, snapshot: _snapshot(flow: 0));
    expect(find.text(WhatIfCopy.emptyTitle), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await show(tester, snapshot: _snapshot(revision: null));
    expect(find.byType(CntChartFrame), findsNothing);
    await tester.tap(find.text('Tentar de novo'));
    verify(() => refresh.retry(any())).called(1);
  });

  testWidgets('sem índice nenhum, falha com nova tentativa', (tester) async {
    await show(tester, snapshot: _snapshot(cdi: null));
    expect(find.byType(CntChartFrame), findsNothing);
    expect(find.text('Tentar de novo'), findsNothing);
    asked.last.$2.completeError(const FormatException());
    await tester.pump();
    await tester.pump();
    await tester.tap(find.text('Tentar de novo'));
    expect(asked, hasLength(2));
    verify(() => refresh.retry(any())).called(1);
  });

  testWidgets('a máscara cobre os reais, também no leitor de tela', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    // "1.331" na tela e "R$ 1,3 mil" por extenso.
    final money = RegExp(r'1[.,]?3(31|20)|R\$\s?\d');
    final spokenMoney = find.byWidgetPredicate(
      (widget) =>
          widget is Semantics &&
          '${widget.properties.label} ${widget.properties.value} '
                  '${widget.properties.decreasedValue}'
              .contains(money),
    );
    await show(tester);
    expect(spokenMoney, findsWidgets);
    // A frase acompanha o gráfico para quem ouve a tela.
    final spoken = find.byWidgetPredicate(
      (widget) =>
          widget is Semantics &&
          (widget.properties.hint?.startsWith('Use as setas') ?? false) &&
          widget.properties.label!.contains('0,8% acima dos mesmos aportes'),
    );
    expect(spoken, findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await show(tester, masked: true);
    expect(find.text('+0,8%'), findsOneWidget);
    expect(find.textContaining(money), findsNothing);
    expect(find.bySemanticsLabel(money), findsNothing);
    expect(spokenMoney, findsNothing);
    expect(spoken, findsOneWidget);
    handle.dispose();
  });

  test('o cenário interrompido diz o período em que vale', () {
    final scenario = WhatIf(
      id: WhatIfId.ibov,
      months: [
        for (final month in [7, 8])
          (month: DateTime(2025, month), portfolioBrl: 1, scenarioBrl: 1),
      ],
      differencePct: 0,
      partial: true,
    );
    expect(
      WhatIfCopy.since(scenario),
      'Vale de jul/2025 a ago/2025, depois de um mês sem comparação.',
    );
  });

  test('as duas vozes trazem os mesmos números e não aconselham', () {
    final advice = RegExp(
      r'\b(compre|venda|vender|deveria|recomend\w+|aproveite|evite)\b',
      caseSensitive: false,
    );
    List<String?> numbers(String text) => [
      for (final m in RegExp(r'\d+(?:,\d+)?%?').allMatches(text)) m[0],
    ];
    for (final id in WhatIfId.values) {
      for (final gap in [-12.34, -0.01, 0.0, 3.0]) {
        final scenario = WhatIf(id: id, months: const [], differencePct: gap);
        final plain = WhatIfCopy.lead(scenario);
        final playful = WhatIfCopy.lead(scenario, playful: true);
        expect(playful.text, isNot(plain.text));
        expect(numbers(playful.text), numbers(plain.text));
        expect(playful.strong, plain.strong);
        for (final text in [plain.text, playful.text]) {
          expect(text, isNot(matches(advice)));
          expect(text, isNot(contains(r'R$')));
        }
      }
    }
  });
}
