import 'package:alchemist/alchemist.dart';
import 'package:clock/clock.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_scope.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/stories.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Imagens de referência: uma prancha por componente e tema.
///
///     flutter test --update-goldens --tags golden test/golden
void main() {
  const width = 800.0;
  // A imagem não pode depender do dia nem da hora em que o teste roda.
  final day = Clock.fixed(DateTime.utc(2027, 1, 2, 12));
  setUp(() => SharedPreferences.setMockInitialValues({}));
  for (final story in catalogStories) {
    for (final (name, theme) in [
      ('escuro', CntTheme.dark),
      ('claro', CntTheme.light),
    ]) {
      goldenTest(
        '${story.component} · $name',
        fileName: '${story.image}_$name',
        constraints: const BoxConstraints(maxWidth: width),
        builder: () => MediaQuery(
          data: const MediaQueryData(
            size: Size(width, 900),
            disableAnimations: true,
          ),
          child: Theme(
            data: theme(),
            child: CatalogScope(
              child: Material(
                type: MaterialType.transparency,
                child: StoryBoard(story),
              ),
            ),
          ),
        ),
        pumpWidget: (tester, widget) =>
            withClock(day, () => tester.pumpWidget(widget)),
        // O escopo do catálogo abre num quadro e as camadas no seguinte.
        // Esperar o fim das animações travaria nos indicadores de carga.
        pumpBeforeTest: (tester) => withClock(day, () async {
          for (var i = 0; i < 6; i++) {
            await tester.pump(CntMotion.regular.deliberate);
          }
        }),
      );
    }
  }
}
