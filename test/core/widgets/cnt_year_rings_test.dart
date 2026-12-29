import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_parts.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_year_rings.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _a = CntRingMonth.contribution, _f = CntRingMonth.grace;
const _s = CntRingMonth.missed, _n = CntRingMonth.outside;
const _years = [
  CntRingYear(2025, [_n, _n, _a, _a, _s, _s, _a, _a, _a, _a, _a, _a]),
  CntRingYear(2026, [_a, _a, _a, _a, _f, _a, _a, _a, _a, _a, _n, _n]),
];

/// Quanto da entrada já foi desenhado. Os anéis se redesenham por ela.
Animation<double> _reveal(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.byWidgetPredicate(
      (w) => w is CustomPaint && '${w.painter.runtimeType}' == '_RingsPainter',
    ),
  );
  return (paint.painter! as dynamic).reveal as Animation<double>;
}

void main() {
  Future<void> show(
    WidgetTester tester, {
    List<CntRingYear> years = _years,
    double width = 700,
    double scale = 1,
    bool still = true,
    bool dark = false,
    bool animate = true,
    CntYearRingsView? view,
    ValueChanged<CntYearRingsView>? onViewChanged,
  }) async {
    tester.view.physicalSize = Size(width, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.light(),
        themeAnimationDuration: Duration.zero,
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(width, 1600),
            textScaler: TextScaler.linear(scale),
            disableAnimations: still,
          ),
          child: Theme(
            data: dark ? CntTheme.dark() : CntTheme.light(),
            child: Scaffold(
              body: SingleChildScrollView(
                child: CntYearRings(
                  years: years,
                  streak: 14,
                  streakLabel: 'meses',
                  view: view,
                  onViewChanged: onViewChanged,
                  animate: animate,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  final asRings = find.text('Ver como lista'), asList = find.text('Ver anéis');

  for (final view in CntYearRingsView.values) {
    testWidgets('Cada mês é lido com nome e situação: ${view.name}', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await show(tester, view: view);
      final expected = <String>[];
      for (final year in _years) {
        for (final (i, state) in year.months.indexed) {
          final name = monthNames[i];
          final label =
              '${name[0].toUpperCase()}${name.substring(1)} de ${year.year}: '
              '${state.spoken}';
          if (state == _n) {
            expect(find.semantics.byLabel(label), findsNothing);
          } else {
            expect(find.semantics.byLabel(label), findsOne);
            expected.add(label);
          }
        }
      }
      expect(expected, contains('Março de 2026: aporte'));
      expect(expected, contains('Maio de 2026: folga'));
      expect(expected, contains('Maio de 2025: sem aporte'));
      expect(
        find.semantics.byLabel(
          RegExp(
            r'2025 a 2026.*17 de 20 meses com aporte, 1 folga\. '
            r'Sequência atual: 14 meses\.',
          ),
        ),
        findsOne,
      );
      // A leitura segue o calendário, e não a posição no desenho.
      final read = tester.semantics
          .simulatedAccessibilityTraversal()
          .map((node) => node.label)
          .where(expected.contains)
          .toList();
      expect(read, expected);
      handle.dispose();
    });
  }

  testWidgets('A lista é o padrão abaixo de 480 px e com texto a 200%', (
    tester,
  ) async {
    await show(tester, width: 480);
    expect(asRings, findsOneWidget);
    await show(tester, width: 479);
    expect(asList, findsOneWidget);
    await show(tester, scale: 1.9);
    expect(asRings, findsOneWidget);
    await show(tester, scale: 2);
    expect(asList, findsOneWidget);
  });

  testWidgets('O botão alterna, avisa e tem alvo de 44 px', (tester) async {
    final seen = <CntYearRingsView>[];
    await show(tester, width: 390, onViewChanged: seen.add);
    expect(
      tester.getSize(find.byType(CntButton)).height,
      greaterThanOrEqualTo(CntSize.touch),
    );
    await tester.tap(asList);
    await tester.pump();
    expect(asRings, findsOneWidget);
    await tester.tap(asRings);
    await tester.pump();
    expect(asList, findsOneWidget);
    expect(seen, [CntYearRingsView.rings, CntYearRingsView.list]);
  });

  testWidgets('Oito anos: quatro anéis, e a lista com todos', (tester) async {
    final handle = tester.ensureSemantics();
    final years = [
      for (var y = 2019; y <= 2026; y++) CntRingYear(y, List.filled(12, _a)),
    ];
    await show(tester, years: years);
    expect(find.semantics.byLabel('Janeiro de 2022: aporte'), findsNothing);
    expect(find.semantics.byLabel('Janeiro de 2023: aporte'), findsOne);
    expect(
      find.text('Os 4 anos mais recentes. A lista mostra todos.'),
      findsOneWidget,
    );
    await tester.tap(asRings);
    await tester.pump();
    expect(find.semantics.byLabel('Janeiro de 2019: aporte'), findsOne);
    expect(find.text('2019'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('Sem estouro em tela estreita', (tester) async {
    for (final width in [320.0, 390.0]) {
      for (final scale in [1.0, 2.0]) {
        for (final view in CntYearRingsView.values) {
          for (final years in [_years, <CntRingYear>[]]) {
            await show(
              tester,
              width: width,
              scale: scale,
              view: view,
              years: years,
            );
            expect(tester.takeException(), isNull);
          }
        }
      }
    }
  });

  testWidgets('A entrada acontece uma vez', (tester) async {
    await show(tester, still: false);
    await tester.pump();
    expect(_reveal(tester).value, 0);
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    // Dados novos e troca de tema não repetem. O botão anima a própria cor.
    await show(tester, still: false, years: [_years.last]);
    await tester.pump();
    expect(_reveal(tester).value, 1);
    await show(tester, still: false, dark: true);
    await tester.pump();
    expect(_reveal(tester).value, 1);
    // Ir à lista e voltar também não.
    await tester.tap(asRings);
    await tester.pumpAndSettle();
    await tester.tap(asList);
    await tester.pump();
    expect(_reveal(tester).value, 1);
    await tester.pumpAndSettle();
  });

  testWidgets('Nada anima com movimento reduzido ou sem entrada', (
    tester,
  ) async {
    await show(tester);
    expect(_reveal(tester).value, 1);
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pumpWidget(const SizedBox());
    await show(tester, still: false, animate: false);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
