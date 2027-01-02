import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_term_help.dart';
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
/// alvo das histórias: dos quatro lados, o realce passa 8 px do conteúdo; a seta fica
/// a 8 px do texto e a 12 px da borda; a linha mostra uma seta só; e o realce não
/// encobre o texto vizinho.
///
/// O que desobedece de propósito entra aqui e na mesma lista de `componentes.md`.
///
/// Os casos são muitos e cada um monta uma história inteira. Por isso rodam em
/// [respiroParts] arquivos, `respiro_test.dart` e `respiro_<n>_test.dart`, que o
/// `flutter test` executa ao mesmo tempo. Cada caso pertence a uma parte só.
const _exceptions = {
  // A ilustração ocupa a moldura de borda a borda.
  'CntCrossingFrame',
};

/// A seta de `CntActionLink` anda 2 px no hover e para a 10 da borda. Parada,
/// está a 12.
const _linkSlide = CntSpace.x0_5;

/// Alvos que ficam a 8 px do texto vizinho: o nome de coluna que ordena e a
/// ajuda depois de um rótulo. No cabeçalho, a ajuda encosta no próprio nome,
/// para não tirar largura dele.
bool _apart(Element target) {
  final help = target.findAncestorWidgetOfExactType<CntTermHelpButton>();
  if (help != null) return help.beside;
  final heading = target.findAncestorWidgetOfExactType<CntSortHeading>();
  return heading != null && heading.term == null;
}

/// Folga para o arredondamento da largura dos textos.
const _slack = .25;

/// Altura da janela em que cada história é medida.
const _height = 6000.0;

/// Em quantos arquivos os casos são repartidos.
const respiroParts = 4;

/// Registra os casos da parte [part], de 0 a [respiroParts] - 1.
void respiroTests(int part) {
  assert(part >= 0 && part < respiroParts);
  var index = 0;
  setUpAll(() => initializeDateFormatting('pt_BR'));
  setUp(() => SharedPreferences.setMockInitialValues({}));

  void measure(
    String name,
    double width,
    WidgetBuilder build, {
    bool compact = false,
  }) {
    if (index++ % respiroParts != part) return;
    final density = compact ? ' · compacta' : '';
    testWidgets('$name · ${width.toInt()}$density', (tester) async {
      tester.view
        ..physicalSize = Size(width, _height)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.withDensity(CntTheme.dark(), compact: compact),
          builder: (context, app) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: CatalogScope(compact: compact, child: app!),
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
        // O fim da janela do teste corta o realce. Isso não é da tela.
        if (target.mounted) {
          final box = target.renderObject! as RenderBox;
          final end = box.localToGlobal(box.size.bottomLeft(Offset.zero)).dy;
          if (end > _height - CntSpace.x2) continue;
        }
        final at = target.mounted
            ? await breathOf(tester, mouse, target)
            : null;
        if (at == null) continue;
        String px(double value) => value.toStringAsFixed(1);
        problems.addAll([
          if (at.left < CntSpace.x2 - _slack || at.right < CntSpace.x2 - _slack)
            '"${at.name}": realce a ${px(at.left)} e ${px(at.right)} px',
          if (at.top < CntSpace.x2 - _slack || at.bottom < CntSpace.x2 - _slack)
            '"${at.name}": realce a ${px(at.top)} px acima e '
                '${px(at.bottom)} abaixo',
          for (final arrow in at.arrows)
            if (arrow.edge <
                    CntSpace.x3 -
                        _slack -
                        (target.widget is TextButton ? _linkSlide : 0) ||
                (arrow.text ?? CntSpace.x2) < CntSpace.x2 - _slack)
              '"${at.name}": seta a ${arrow.text} px do texto e '
                  '${px(arrow.edge)} da borda',
          if (at.arrows.length > 1) '"${at.name}": mais de uma seta',
          if (_apart(target) &&
              (at.beside ?? CntSpace.x2) < CntSpace.x2 - _slack)
            '"${at.name}": realce a ${px(at.beside!)} px do texto vizinho',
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
    for (final compact in [false, true]) {
      measure(story.component, 800, (_) => StoryPage(story), compact: compact);
    }
  }
  for (final story in screenStories) {
    for (final width in [390.0, 1440.0, 2560.0]) {
      measure(story.name, width, story.states.first.builder);
    }
    for (final width in [390.0, 1440.0]) {
      measure(story.name, width, story.states.first.builder, compact: true);
    }
  }
}
