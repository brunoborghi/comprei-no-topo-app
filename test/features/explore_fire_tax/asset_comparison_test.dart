import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/asset_comparison.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const rows = [
    ComparisonRow(
      group: 'Mercado',
      label: 'Preço',
      values: [r'R$ 1,20', r'R$ 28,00'],
    ),
    ComparisonRow(
      group: 'Rentabilidade',
      label: 'ROE',
      values: ['14,0%', 'N/D'],
      periods: ['Exercício 2025', null],
    ),
  ];
  testWidgets('Compara por métrica no celular e alinha valores no desktop', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    String? selected;
    Future<void> render(double width, {double scale = 1}) async {
      tester.view.physicalSize = Size(width, 840);
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.light(),
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(
                size: Size(width, 840),
                textScaler: TextScaler.linear(scale),
              ),
              child: AssetComparison(
                tickers: const ['AAA3', 'BBB4'],
                rows: rows,
                onMetricChanged: (value) => selected = value,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await render(360);
    expect(find.text(r'R$ 1,20'), findsOneWidget);
    expect(find.text('14,0%'), findsNothing);
    await tester.tap(find.byType(CntDropdown<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ROE').last);
    await tester.pumpAndSettle();
    expect(selected, 'ROE');
    expect(find.text('N/D'), findsOneWidget);
    expect(find.text('Exercício 2025'), findsOneWidget);
    await render(1440);
    expect(find.byType(CntDropdown<String>), findsNothing);
    expect(
      tester.getTopRight(find.text(r'R$ 1,20')).dx,
      tester.getTopRight(find.text('14,0%')).dx,
    );
    await render(320, scale: 2);
    expect(find.text('14,0%'), findsOneWidget);
    expect(find.text(r'R$ 1,20'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
