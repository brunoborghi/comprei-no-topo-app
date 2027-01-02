import 'package:comprei_no_topo_app/app/cnt_command_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../support/nav_app.dart';

void main() {
  setUpAll(registerNavFallbacks);

  testWidgets('a busca leva os termos do modo rua à aba Segurança', (
    tester,
  ) async {
    await openNav(tester);
    await tester.tap(find.byIcon(LucideIcons.search).first);
    await tester.pumpAndSettle();
    final bar = find.byType(CntCommandBar);
    expect(bar, findsOneWidget);
    for (final term in [
      'modo rua',
      'bloqueio',
      'biometria',
      'rede segura',
      'redes seguras',
      'ponto de acesso',
      'Segurança',
    ]) {
      await tester.enterText(
        find.descendant(of: bar, matching: find.byType(EditableText)),
        term,
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: bar,
          matching: find.text('Bloqueio por biometria fora das redes seguras'),
        ),
        findsOneWidget,
        reason: term,
      );
    }
  });
}
