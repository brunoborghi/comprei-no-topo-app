import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_story.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_scope.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/entrada.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/cume_widths.dart';

/// A entrada e a conta ficam fora da moldura: não há barra lateral nem margem
/// de página, e por isso `testCume` não serve. Os 32 casos são os mesmos.
void main() {
  Future<void> open(
    WidgetTester tester,
    WidgetBuilder build,
    CumeCase at,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view
      ..physicalSize = Size(at.width, 1000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: at.dark ? CntTheme.dark() : CntTheme.light(),
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(at.scale),
            disableAnimations: true,
          ),
          child: app!,
        ),
        home: CatalogScope(
          masked: at.masked,
          child: Builder(builder: build),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
  }

  List<String> longProse(WidgetTester tester) => [
    for (final paragraph in tester.renderObjectList<RenderParagraph>(
      find.byType(RichText),
    ))
      if (paragraph.text.toPlainText().length >= 80 &&
          paragraph.textSize.width > CntSize.readingMax)
        paragraph.text.toPlainText(),
  ];

  for (final screen in entradaScreens) {
    for (final state in screen.states) {
      testWidgets('${screen.name} · ${state.name} nas seis larguras', (
        tester,
      ) async {
        for (final at in cumeCases) {
          await open(tester, state.builder, (
            width: at.width,
            scale: at.scale,
            dark: at.dark,
            masked: at.masked || state.masked,
          ));
          expect(tester.takeException(), isNull, reason: '$at');
          expect(longProse(tester), isEmpty, reason: '$at');
          if (screen.name == 'Conta') {
            expect(find.text('Minha conta'), findsOneWidget, reason: '$at');
          }
          await tester.pumpWidget(const SizedBox.shrink());
        }
      });
    }
  }

  for (final width in [390.0, 1440.0, 2560.0]) {
    testWidgets('A entrada ocupa a janela inteira em ${width.toInt()}', (
      tester,
    ) async {
      await open(tester, entradaScreens.first.states.first.builder, (
        width: width,
        scale: 1,
        dark: true,
        masked: false,
      ));
      final chart = tester.getRect(find.byType(CntPinChart));
      final action = tester.getRect(find.text('Continuar com Google'));
      expect(chart.left, 0);
      expect(action.bottom, lessThanOrEqualTo(1000));
      if (width < 768) {
        expect(chart.right, width);
        expect(action.top, greaterThan(chart.bottom));
        return;
      }
      // A história vai de ponta a ponta, e o acesso fica acima dela, à
      // direita, na margem da página.
      expect(chart.right, width);
      expect(action.bottom, lessThan(chart.top));
      final card = tester.getRect(find.byType(CntCardSurface));
      expect(card.width, 400);
      expect(card.right, width - CntSpace.x12);
      // Os cinco momentos ficam sob a ilustração, na largura de cada um.
      final strip = tester.getRect(find.text('Novo topo'));
      expect(strip.top, greaterThanOrEqualTo(chart.bottom));
      expect(
        strip.left,
        closeTo(
          CntPinStory.moments.last.from *
                  (width - CntPinChart.defaultEndInset) +
              CntSpace.x3,
          1,
        ),
      );
    });
  }
}
