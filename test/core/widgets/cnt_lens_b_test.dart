import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_business_years.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_dividend_years.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_cells.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_items.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_dividend_ladder.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_magic_number.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_payout_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_provenance.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_small_multiples.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_valuation_strip.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';

const _origin = CntOrigin(status: CntOriginStatus.current, source: 'CVM');
final _years = [
  for (var i = 0; i < 10; i++)
    CntBusinessYear(
      2016 + i,
      revenue: 40e9 + i * 4e9,
      netIncome: i == 2 ? -1e9 : 3e9 + i * 5e8,
      ebitda: 9e9 + i * 1e9,
      equity: 28e9 + i * 2e9,
      netDebt: 12e9 - i * 2e9,
      freeCashFlow: 2e9 + i * 6e8,
    ),
];
const _dividends = [
  CntDividendYear(2022, 1),
  CntDividendYear(2023, 0),
  CntDividendYear(2025, 1.2),
  CntDividendYear(2026, .5, expected: .4, open: true),
];

CntValuationStrip _strip({double? pl = 8.42, bool loading = false}) =>
    CntValuationStrip(
      priceEarnings: pl,
      priceBook: 1.31,
      evEbitda: null,
      dividendYieldPct: 6.84,
      marketCap: 72.4e9,
      origin: _origin,
      loading: loading,
    );

void main() {
  late PrivacyCubit privacy;
  setUp(() async => privacy = await testPrivacy());
  tearDown(() => privacy.close());

  Future<void> show(
    WidgetTester tester,
    Widget child, {
    double width = 760,
    double scale = 1,
    ThemeData? theme,
    bool readings = false,
  }) => tester.pumpWidget(
    cntApp(
      child,
      privacy: privacy,
      width: width,
      scale: scale,
      still: true,
      readings: readings,
      theme: theme,
    ),
  );
  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pump();
  }

  Finder text(String value) => find.textContaining(value, findRichText: true);

  final pieces = <String, Widget Function(bool loading)>{
    'CntValuationStrip': (v) => _strip(loading: v),
    'CntDividendLadder': (v) => CntDividendLadder(
      years: _dividends,
      yieldPct: 6,
      costYieldPct: 9,
      loading: v,
    ),
    'CntPayoutBar': (v) =>
        CntPayoutBar(dividendsPerShare: 3, earningsPerShare: 2, loading: v),
    'CntSmallMultiples': (v) => CntSmallMultiples(years: _years, loading: v),
    'CntMagicNumber': (v) =>
        CntMagicNumber(price: 160, dividendYield12m: 9, held: 50, loading: v),
  };
  for (final MapEntry(key: name, value: build) in pieces.entries) {
    testWidgets('$name cabe em 280 px a 200%, em alto contraste e na carga', (
      tester,
    ) async {
      for (final width in [280.0, 440.0, 760.0, 1100.0]) {
        await show(tester, build(false), width: width, scale: 2);
        expect(tester.takeException(), isNull, reason: '$width');
      }
      for (final theme in [
        CntTheme.dark(highContrast: true),
        CntTheme.light(highContrast: true),
      ]) {
        await show(tester, build(false), theme: theme);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      await show(tester, const SizedBox());
      await show(tester, build(true), width: 280, scale: 2);
      expect(tester.takeException(), isNull);
      await tester.pump(CntMotion.skeletonDelay + CntMotion.skeletonHold);
    });
  }

  testWidgets('Quadros: o cursor não reconstrói quadro nem pai', (
    tester,
  ) async {
    await show(tester, CntSmallMultiples(years: _years));
    final frame = find.byWidgetPredicate((w) => '${w.runtimeType}' == '_Frame');
    expect(frame, findsNWidgets(6));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);

    final built = <String>{};
    debugOnRebuildDirtyWidget = (element, _) =>
        built.add('${element.widget.runtimeType}');
    addTearDown(() => debugOnRebuildDirtyWidget = null);
    int? active() =>
        tester.widget<CntChartItems>(find.byType(CntChartItems)).active;
    final box = tester.getRect(frame.at(3));
    await mouse.moveTo(box.centerLeft + const Offset(4, 0));
    await tester.pump();
    expect(active(), 0);
    await mouse.moveTo(box.centerRight - const Offset(4, 0));
    await tester.pump();
    expect(active(), 9);
    expect(built, isNotEmpty);
    for (final name in [
      '_Frame',
      '_Grid',
      '_Multiples',
      'CntSmallMultiples',
      'CntChartData',
    ]) {
      expect(built, isNot(contains(name)));
    }
    // Fora do gráfico, que agora começa no canto da tela.
    await mouse.moveTo(const Offset(1100, 5));
    await tester.pump();
    expect(active(), isNull);
    debugOnRebuildDirtyWidget = null;
  });

  testWidgets('Quadros: teclado, leitor de tela, toque e tabela', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(tester, CntSmallMultiples(years: _years));
    SemanticsNode node() => tester.getSemantics(
      find
          .descendant(
            of: find.byType(CntChartItems),
            matching: find.byWidgetPredicate(
              (w) => w is Semantics && w.properties.value != null,
            ),
          )
          .first,
    );
    expect(node().label, contains('2016 a 2025'));
    expect(node().label, contains('Crescimento ao ano: Receita'));
    expect(node().value, startsWith('2025, Receita'));
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.home);
    expect(node().value, startsWith('2016, Receita 40 bilhões'));
    await press(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(node().value, contains('Lucro líquido menos 1 bilhão'));
    await press(tester, LogicalKeyboardKey.escape);
    expect(node().value, startsWith('2025'));
    await tester.tapAt(
      tester.getTopLeft(find.text('Receita')) + const Offset(2, 40),
    );
    await tester.pump();
    expect(node().value, startsWith('2016'));

    await tester.tap(find.byTooltip('Ver dados do gráfico'));
    await tester.pump();
    expect(find.text('2016'), findsOneWidget);
    expect(find.text('Margem EBITDA'), findsOneWidget);
    expect(find.text('22,5%'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('Quadros: a dívida em milhões tem as casas da receita', (
    tester,
  ) async {
    await show(
      tester,
      const CntSmallMultiples(
        years: [CntBusinessYear(2025, revenue: 11e9, netDebt: 630e6)],
      ),
    );
    await tester.tap(find.byTooltip('Ver dados do gráfico'));
    await tester.pump();
    expect(text('630,0\u00A0mi'), findsOneWidget);
    expect(text('11,0\u00A0bi'), findsOneWidget);
  });

  testWidgets('Quadros: medida sem série, dívida neutra e sem demonstrativo', (
    tester,
  ) async {
    await show(
      tester,
      const CntSmallMultiples(
        years: [
          CntBusinessYear(2024, revenue: 10e9, netDebt: 2e9),
          CntBusinessYear(2025, revenue: 11e9, netDebt: 3e9),
        ],
      ),
    );
    expect(find.text('Indisponível'), findsNWidgets(4));
    expect(text('ao ano em 1 ano'), findsWidgets);
    await show(
      tester,
      const CntSmallMultiples(
        years: [
          CntBusinessYear(2024, revenue: 10e9, ebitda: 2e9),
          CntBusinessYear(2025, revenue: 10e9, ebitda: 2.5e9),
        ],
      ),
    );
    // De 20% para 25% são cinco pontos, não 25% de crescimento.
    expect(text('+5,0'), findsOneWidget);
    expect(text('25,0% ao ano'), findsNothing);
    await show(tester, const CntSmallMultiples(years: []));
    expect(
      text('Demonstrativos indisponíveis para este ativo.'),
      findsOneWidget,
    );
    expect(find.byType(CntChartItems), findsNothing);
  });

  testWidgets('Proventos: teclado, leitura, tabela e custo só com posição', (
    tester,
  ) async {
    await show(
      tester,
      const CntDividendLadder(years: _dividends, yieldPct: 6, costYieldPct: 9),
    );
    ChartCellBoard board() => tester.widget(find.byType(ChartCellBoard));
    expect(board().cells, hasLength(5));
    expect(board().describe(1), '2023, R\$\u00A00,00 por ação');
    expect(board().describe(2), '2024, sem dado');
    expect(board().describe(4), contains('a receber por ação'));
    expect(find.text('9,0%'), findsOneWidget);
    await privacy.setMasked(true);
    await tester.pump();
    expect(find.text('9,0%'), findsOneWidget);
    await tester.tap(find.byTooltip('Ver dados do gráfico'));
    await tester.pump();
    expect(text(CntFormat.missing), findsNWidgets(3));
    expect(text('A receber'), findsOneWidget);

    await show(tester, const CntDividendLadder(years: [], yieldPct: null));
    expect(text('Menos de dois anos de proventos.'), findsOneWidget);
    expect(find.text('Rendimento sobre o meu custo'), findsNothing);
  });

  testWidgets('Lucro distribuído: normal, acima, prejuízo e sem dado', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    Future<void> pay(double? dividends, double? earnings) => show(
      tester,
      CntPayoutBar(
        dividendsPerShare: dividends,
        earningsPerShare: earnings,
        origin: _origin,
      ),
    );
    await pay(1.42, 2.29);
    expect(
      find.bySemanticsLabel('Distribuiu 62% do lucro e reteve 38%'),
      findsOneWidget,
    );
    await privacy.setMasked(true);
    await tester.pump();
    expect(find.text('38%'), findsOneWidget);
    await pay(2.84, 2.29);
    expect(text('Distribuiu 124% do lucro, com reservas'), findsOneWidget);
    expect(
      tester.widget<CntProgress>(find.byType(CntProgress)).target,
      closeTo(2.29 / 2.84, 1e-9),
    );
    await pay(.3, -1);
    expect(find.text('—'), findsOneWidget);
    expect(find.text('Prejuízo no período'), findsOneWidget);
    expect(find.byType(CntSplitBar), findsNothing);
    await pay(null, 2);
    expect(find.text('—'), findsOneWidget);
    await tester.tap(find.text('—'));
    await tester.pumpAndSettle();
    expect(text('Falta o lucro ou o provento'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('Quanto custa: formato, prejuízo e motivo', (tester) async {
    await privacy.setMasked(true);
    await show(tester, _strip());
    for (final value in ['8,4x', '1,31x', '6,8%', '72,4']) {
      expect(text(value), findsWidgets, reason: value);
    }
    await tester.tap(find.text('—'));
    await tester.pumpAndSettle();
    expect(find.text('A fonte não informou este número.'), findsOneWidget);
    expect(find.text('CVM'), findsOneWidget);

    await show(tester, const SizedBox());
    await show(tester, _strip(pl: -3));
    expect(find.text('Prejuízo nos últimos 12 meses'), findsOneWidget);
    expect(text('−3'), findsNothing);

    // Sem a situação do dado, a métrica não promete origem. O que a fonte não
    // traz sai da faixa.
    await show(tester, const SizedBox());
    await show(
      tester,
      const CntValuationStrip(
        priceEarnings: 8.42,
        priceBook: .96,
        evEbitda: null,
        dividendYieldPct: 6.84,
        marketCap: null,
        without: {CntTerm.valorSobreEbitda},
      ),
    );
    expect(text('0,96x'), findsOneWidget);
    expect(find.text('Sem dado na fonte'), findsOneWidget);
    expect(find.text('EV/EBITDA'), findsNothing);
    expect(find.byType(CntProvenance), findsNothing);
  });

  testWidgets('Número mágico: falta, máscara, alcançado e fora da carteira', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    Future<void> magic({double? held, double? rate = 12, int months = 0}) =>
        show(
          tester,
          CntMagicNumber(
            price: 160,
            dividendYield12m: rate,
            held: held,
            monthsMissing: months,
          ),
          readings: true,
        );
    await magic(held: 67);
    expect(text('Faltam 33 cotas'), findsOneWidget);
    expect(text('R\$\u00A01,60'), findsOneWidget);
    expect(find.bySemanticsLabel('67% do caminho'), findsOneWidget);
    await privacy.setMasked(true);
    await tester.pump();
    expect(text('33'), findsNothing);
    // As cotas necessárias são públicas: 67% diria quantas a pessoa tem.
    expect(text('67'), findsNothing);
    expect(find.byType(CntProgress), findsNothing);
    expect(text('do caminho'), findsOneWidget);
    await magic();
    expect(text('São necessárias 100 cotas'), findsOneWidget);
    expect(find.byType(CntProgress), findsNothing);
    await privacy.setMasked(false);
    await magic(held: 100);
    expect(text('já compra uma cota por mês'), findsOneWidget);
    expect(find.bySemanticsLabel('100% do caminho'), findsOneWidget);
    await magic(held: 99.9);
    expect(find.bySemanticsLabel('99% do caminho'), findsOneWidget);
    await magic(held: 10, months: 4);
    expect(text('Faltam 4 meses de proventos'), findsOneWidget);
    expect(find.byType(CntProgress), findsNothing);
    await magic(held: 10, rate: null);
    expect(text('Sem proventos para calcular.'), findsOneWidget);
    semantics.dispose();
  });
}
