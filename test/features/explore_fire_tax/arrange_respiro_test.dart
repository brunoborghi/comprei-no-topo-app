import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_term_help.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_scope.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/arrange_explore_fire_tax.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/breath.dart';

/// Folga para o arredondamento da largura dos textos.
const _slack = .25;

/// Alvos que ficam a 8 px do texto vizinho: a ajuda depois de um rótulo.
bool _apart(Element target) =>
    target.findAncestorWidgetOfExactType<CntTermHelpButton>()?.beside ?? false;

/// O respiro de `componentes.md` em cada arranjo das histórias, na página de
/// 1440 px em tamanho real. Nas histórias ela aparece reduzida.
void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final (label, _, page) in exploreFireTaxArrangements) {
    testWidgets('${page.runtimeType} · $label', (tester) async {
      tester.view
        ..physicalSize = const Size(1440, 6000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.dark(),
          builder: (context, app) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: CatalogScope(child: app!),
          ),
          home: Scaffold(body: page),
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
      var measured = 0;
      for (final target in breathTargets()) {
        final at = target.mounted
            ? await breathOf(tester, mouse, target)
            : null;
        if (at == null) continue;
        measured++;
        final inside = [at.left, at.right, at.top, at.bottom];
        problems.addAll([
          if (inside.any((side) => side < CntSpace.x2 - _slack))
            '"${at.name}": realce a $inside px do conteúdo',
          if ((at.beside ?? CntSpace.x2) < CntSpace.x2 - _slack &&
              _apart(target))
            '"${at.name}": realce a ${at.beside} px do texto vizinho',
          for (final text in at.covered)
            '"${at.name}": o realce encobre "$text"',
        ]);
      }
      tester.takeException();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      expect(measured, isPositive);
      expect(problems, isEmpty);
    });
  }
}
