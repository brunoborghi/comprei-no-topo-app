import 'package:comprei_no_topo_app/widgetbook/stories/screens/administracao.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cume_widths.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  // As larguras das telas, mais o celular estreito e o tablet deitado.
  final cases = <CumeCase>[
    ...cumeCases.where((at) => !at.masked),
    for (final width in [375.0, 1024.0])
      for (final dark in [true, false])
        (width: width, scale: 1.0, dark: dark, masked: false),
    (width: 375.0, scale: 2.0, dark: true, masked: false),
  ];

  for (final story in administracaoScreens) {
    for (final state in story.states) {
      testWidgets('${story.name}, ${state.name}: sem estouro', (tester) async {
        for (final at in cases) {
          await showCume(tester, Builder(builder: state.builder), at);
          for (var i = 0; i < 4; i++) {
            await tester.pump(const Duration(milliseconds: 500));
          }
          expect(tester.takeException(), isNull, reason: '$at');
          // As falhas e os vazios da aba inteira não têm card.
          final problems = cumeProblems(tester, at)
            ..remove('nenhum card, grade ou tabela na tela');
          expect(problems, isEmpty, reason: '$at');
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 1));
        }
      });
    }
  }
}
