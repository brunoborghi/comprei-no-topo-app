import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_scope.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screens.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/stories.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/breath.dart';

/// A regra de respiro de `componentes.md`, medida com o ponteiro em cima de cada
/// alvo das histórias: de cada lado, o realce passa 8 px do conteúdo; a seta fica
/// a 8 px do texto e a 12 px da borda; a linha mostra uma seta só; e o realce não
/// encobre o texto vizinho.
///
/// O que desobedece de propósito entra aqui e na mesma lista de `componentes.md`.
const _exceptions = {
  // A ilustração ocupa a moldura de borda a borda.
  'CntCrossingFrame',
};

/// Folga para o arredondamento da largura dos textos.
const _slack = .25;

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));
  setUp(() => SharedPreferences.setMockInitialValues({}));

  void measure(String name, double width, WidgetBuilder build) {
    testWidgets('$name · ${width.toInt()}', (tester) async {
      tester.view
        ..physicalSize = Size(width, 6000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.dark(),
          builder: (context, app) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: CatalogScope(child: app!),
          ),
          home: Scaffold(body: Builder(builder: build)),
        ),
      );
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(CntMotion.regular.ripple);
      }

      final mouse = await breathMouse(tester);
      final problems = <String>{};
      for (final target in breathTargets()) {
        final at = target.mounted
            ? await breathOf(tester, mouse, target)
            : null;
        if (at == null) continue;
        String px(double value) => value.toStringAsFixed(1);
        problems.addAll([
          if (at.left < CntSpace.x2 - _slack || at.right < CntSpace.x2 - _slack)
            '"${at.name}": realce a ${px(at.left)} e ${px(at.right)} px',
          for (final arrow in at.arrows)
            if (arrow.edge < CntSpace.x3 - _slack ||
                (arrow.text ?? CntSpace.x2) < CntSpace.x2 - _slack)
              '"${at.name}": seta a ${arrow.text} px do texto e '
                  '${px(arrow.edge)} da borda',
          if (at.arrows.length > 1) '"${at.name}": mais de uma seta',
          for (final text in at.covered)
            '"${at.name}": o realce encobre "$text"',
        ]);
      }
      tester.takeException();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      expect(problems, isEmpty);
    });
  }

  for (final story in catalogStories) {
    if (_exceptions.contains(story.component)) continue;
    measure(story.component, 800, (_) => StoryPage(story));
  }
  for (final story in screenStories) {
    for (final width in [390.0, 1440.0, 2560.0]) {
      measure(story.name, width, story.states.first.builder);
    }
  }
}
