import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_scope.dart';
import 'package:comprei_no_topo_app/widgetbook/direcao_cume.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> show(
    WidgetTester tester, {
    bool dark = false,
    bool highContrast = false,
    bool masked = false,
    double width = 1440,
    double scale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: dark
            ? CntTheme.dark(highContrast: highContrast)
            : CntTheme.light(highContrast: highContrast),
        home: CatalogScope(
          masked: masked,
          textScale: scale,
          child: const DirecaoCume(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  bool paints(WidgetTester tester, Color color) => tester
      .widgetList<ColoredBox>(find.byType(ColoredBox))
      .any((box) => box.color == color);

  for (final dark in [false, true]) {
    for (final width in [320.0, 390.0, 768.0, 1200.0, 1440.0]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('cabe em $width dark=$dark escala=$scale', (tester) async {
          await show(
            tester,
            dark: dark,
            highContrast: scale == 2,
            width: width,
            scale: scale,
          );
          expect(tester.takeException(), isNull);
          expect(find.text('Patrimônio total'), findsOneWidget);
        });
      }
    }
  }

  testWidgets('controles trocam o chrome e as cores de classe', (tester) async {
    const light = Color(0xFFE7E7EC), graphite = Color(0xFF131318);
    await show(tester);
    expect(paints(tester, light), isTrue);
    await tester.tap(find.text('Grafite'));
    await tester.pumpAndSettle();
    expect(paints(tester, light), isFalse);
    expect(paints(tester, graphite), isTrue);

    final current = CntColors.lightAssetClassColors['FIIs']!;
    expect(paints(tester, current), isFalse);
    await tester.tap(find.text('Atual'));
    await tester.pumpAndSettle();
    expect(paints(tester, current), isTrue);
  });

  testWidgets('no escuro o controle de chrome dá lugar ao aviso', (
    tester,
  ) async {
    await show(tester, dark: true);
    expect(find.text('Grafite'), findsNothing);
    expect(find.text('Chrome: só muda no tema claro'), findsOneWidget);
  });

  testWidgets('cursor do gráfico troca a leitura e o período recorta a série', (
    tester,
  ) async {
    await show(tester);
    expect(find.textContaining('acima do investido'), findsOneWidget);
    final chart = find.bySemanticsLabel(RegExp('^Evolução do patrimônio de'));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getTopLeft(chart) + const Offset(2, 80));
    await tester.pump();
    expect(find.textContaining('jan 25 ·'), findsOneWidget);
    await mouse.moveTo(Offset.zero);
    await tester.pump();
    expect(find.textContaining('acima do investido'), findsOneWidget);

    await tester.tap(find.text('6M'));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel(RegExp('^Evolução do patrimônio de jun 26')),
      findsOneWidget,
    );
  });

  testWidgets('valores ocultos somem do texto e do leitor de tela', (
    tester,
  ) async {
    await show(tester, masked: true);
    expect(find.textContaining('428.750'), findsNothing);
    expect(find.textContaining('440,6'), findsNothing);
    expect(find.textContaining('67,6'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('440,6|428')), findsNothing);
    expect(find.textContaining('2,7% abaixo do topo'), findsOneWidget);
  });
}
