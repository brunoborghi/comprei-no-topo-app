import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_readings.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_summit_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_issues.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/pages/portfolio_issues_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_lens_data.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_scope.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/visao_geral.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Portfolio extends Mock implements PortfolioBloc {}

const _overview = 'Visão geral, tela', _issues = 'Pendências, tela';

/// Um saldo por mês de 2026, a partir de janeiro.
PortfolioSnapshot _wallet(List<double> balances) => PortfolioSnapshot(
  assets: const [],
  consolidatedHistory: [
    for (final (i, balance) in balances.indexed)
      MonthlyWealthPointEntity(
        month: '2026-${'${i + 1}'.padLeft(2, '0')}',
        label: '2026-${'${i + 1}'.padLeft(2, '0')}',
        wealthBrl: balance,
        investedBrl: 1000,
      ),
  ],
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> show(
    WidgetTester tester,
    String story,
    String name, {
    double width = 1440,
    double height = 1000,
    bool readings = false,
  }) async {
    tester.view
      ..physicalSize = Size(width, height)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final state = visaoGeralScreens
        .singleWhere((item) => item.name == story)
        .states
        .singleWhere((item) => item.name == name);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: CatalogScope(
          masked: state.masked,
          child: CntReadings(
            shown: readings,
            child: Builder(builder: state.builder),
          ),
        ),
      ),
    );
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
    expect(tester.takeException(), isNull);
  }

  final line = find.byType(CntLeadLine);
  String lead(WidgetTester tester) =>
      tester.widget<CntLeadLine>(line).readout.text;

  for (final width in [390.0, 1440.0]) {
    testWidgets('Visão geral: aviso, frase e patrimônio · $width', (
      tester,
    ) async {
      await show(tester, _overview, 'Pronta', width: width);
      expect(lead(tester), matches(RegExp(r'abaixo do topo|^No topo')));
      final top = tester.getRect(line);
      expect(
        top.top,
        greaterThan(tester.getRect(find.byType(OverviewReviewBanner)).bottom),
      );
      final wealth = tester.getRect(
        find
            .descendant(
              of: find.byType(ExecutiveKpiStrip),
              matching: find.byType(CntAmount),
            )
            .first,
      );
      expect(wealth.top, greaterThan(top.bottom));
      // O patrimônio continua na primeira dobra.
      expect(wealth.bottom, lessThan(width == 390 ? 844 : 1000));
    });
  }

  for (final story in [_overview, _issues]) {
    testWidgets('$story: frase só com a carteira pronta', (tester) async {
      for (final name in ['Pronta', 'Dado antigo', 'Sem conexão']) {
        await show(tester, story, name);
        expect(line, findsOneWidget, reason: name);
        await tester.pumpWidget(const SizedBox());
      }
      for (final name in ['Carregando', 'Vazia', 'Falha']) {
        await show(tester, story, name);
        expect(line, findsNothing, reason: name);
        await tester.pumpWidget(const SizedBox());
      }
    });
  }

  testWidgets('a frase é cabeçalho para o leitor de tela', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final story in [_overview, _issues]) {
      await show(tester, story, 'Pronta');
      expect(
        tester.getSemantics(
          find.descendant(of: line, matching: find.byType(Text)),
        ),
        isSemantics(label: lead(tester), isHeader: true),
      );
      await tester.pumpWidget(const SizedBox());
    }
    semantics.dispose();
  });

  testWidgets('valores ocultos tiram só o valor do topo', (tester) async {
    await show(tester, _overview, 'Pronta');
    final open = lead(tester);
    await tester.pumpWidget(const SizedBox());
    await show(tester, _overview, 'Valores ocultos');
    expect(open, contains(r'R$'));
    expect(
      lead(tester),
      open.replaceFirst(RegExp(r' de R\$\s[\d.,]+( mil| milhões)?'), ''),
    );
  });

  for (final readings in [false, true]) {
    testWidgets('junto do gráfico, a frase segue a preferência · $readings', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      // Alta para o gráfico estar montado.
      await show(tester, _overview, 'Pronta', height: 2400, readings: readings);
      final sentence = lead(tester);
      final chart = find.byType(CntSummitChart);
      Finder inChart(Finder what) => find.descendant(of: chart, matching: what);
      expect(
        inChart(find.textContaining(sentence, findRichText: true)),
        readings ? findsOneWidget : findsNothing,
      );
      expect(
        inChart(find.bySemanticsLabel(RegExp(RegExp.escape(sentence)))),
        findsWidgets,
      );
      // A nota do último ponto não repete a distância que a frase já disse. As
      // dos outros pontos continuam com a deles.
      final frame = tester.widget<CntChartFrame>(
        inChart(find.byType(CntChartFrame)),
      );
      final last = frame.labels.length - 1;
      expect(sentence, contains('abaixo do topo'));
      expect(frame.note!(last) ?? '', isNot(contains('do topo')));
      expect([
        for (var i = 0; i < last; i++) frame.note!(i) ?? '',
      ], contains(contains('abaixo do topo')));
      semantics.dispose();
    });
  }

  group('modelo da Visão geral', () {
    OverviewLensData data(PortfolioSnapshot snapshot) => OverviewLensData.of(
      snapshot,
      const PortfolioValuationService().computeSummary(snapshot),
    );

    test('sem carteira, com série curta ou plana, não há frase', () {
      for (final balances in [
        <double>[],
        [1000.0, 1200.0],
        [1000.0, 1000.0, 1000.0],
      ]) {
        expect(data(_wallet(balances)).lead(masked: false).isEmpty, isTrue);
      }
    });

    test(
      'sem ativo na carteira, o gráfico tem topo e a tela não tem frase',
      () {
        final wallet = data(_wallet([1000, 1500, 1200]));
        expect(wallet.known?.top, 1500);
        expect(wallet.summit, isNull);
        expect(wallet.lead(masked: false).isEmpty, isTrue);
      },
    );
  });

  group('Pendências', () {
    PortfolioSnapshot income(List<String> exDates) => PortfolioSnapshot(
      dividendsSummary: DividendsConsolidatedSummaryEntity(
        totalAllTimeBrl: 0,
        total12mBrl: 0,
        monthlyAverage12mBrl: 0,
        yoyGrowthPct: 0,
        projectedAnnualBrl: 0,
        monthlySeries: const [],
        byTicker: const [],
        entries: const [],
        incomeBook: IncomeBook(
          through: '2026-12-28',
          complete: true,
          unresolved: [
            for (final date in exDates)
              IncomeRight(
                ticker: 'ABCD3',
                status: 'missing_payment',
                recordDate: date,
                exDate: date,
              ),
          ],
        ),
      ),
    );

    Future<void> view(
      WidgetTester tester,
      PortfolioSnapshot data, {
      bool failed = false,
    }) async {
      final portfolio = _Portfolio();
      when(() => portfolio.state).thenReturn(
        PortfolioState(
          isAuthenticated: true,
          status: PortfolioLoadStatus.ready,
          snapshot: data,
          readFailed: failed,
        ),
      );
      when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
      await tester.pumpWidget(
        AppPortfolioScope.value(
          value: portfolio,
          child: MaterialApp(
            theme: CntTheme.dark(),
            home: Scaffold(
              body: IssuesView(data: data, failed: failed),
            ),
          ),
        ),
      );
    }

    test('conta itens, e não grupos', () {
      final issues = PortfolioIssues(
        income(['2025-08-14', '2026-06-05', '2026-12-01']),
      );
      expect((issues.toCheck, issues.automatic), (2, 1));
    });

    testWidgets('a frase traz as duas contagens', (tester) async {
      await show(tester, _issues, 'Pronta');
      expect(lead(tester), '2 itens a conferir e 1 em atualização automática.');
      expect(
        tester.widget<CntPageScaffold>(find.byType(CntPageScaffold)).lead,
        [isA<CntLeadLine>()],
      );
    });

    testWidgets('sem item a conferir', (tester) async {
      await view(tester, income(['2026-12-01']));
      expect(lead(tester), 'Nada a conferir.');
    });

    testWidgets('uma falha não vira "Nada a conferir"', (tester) async {
      await view(tester, income(['2026-12-01']), failed: true);
      expect(line, findsNothing);
      await tester.pumpWidget(const SizedBox());
      await view(tester, income(['2025-08-14']), failed: true);
      expect(lead(tester), '1 item a conferir.');
    });
  });
}
