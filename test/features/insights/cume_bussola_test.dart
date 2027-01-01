import 'package:comprei_no_topo_app/widgetbook/stories/screens/bussola_achados.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/bussola_carta.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/bussola_e_se.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/bussola_espelho.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/bussola_perguntas.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x_tese.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/registro_antes.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/questions_copy.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cume_widths.dart';

/// Estados que são só um aviso ou um vazio, sem card que chegue à margem.
const _plain = {
  'Falha',
  'Nada fora do lugar',
  'Histórico parcial',
  'Aba sem fonte',
  'Nenhuma resposta',
  'Sem compras',
  'Sem aportes',
};

const _stories = [
  ...bussolaAchadosScreens,
  ...bussolaCartaScreens,
  ...bussolaPerguntasScreens,
  ...bussolaEspelhoScreens,
  ...bussolaESeScreens,
  ...raioXTeseScreens,
  ...registroAntesScreens,
];

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  for (final question in QuestionId.values.skip(1)) {
    testCume(
      'Bússola · Perguntas, resposta ${question.name}',
      height: 3000,
      build: (_) =>
          Builder(builder: bussolaPerguntasScreens.single.states.first.builder),
      settle: (tester) async {
        await tester.pump(const Duration(seconds: 1));
        final target = find.text(QuestionsCopy.text(question));
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pump(const Duration(seconds: 2));
      },
    );
  }

  // Os blocos do Raio-X e do registro não têm card com fundo próprio que meça a
  // margem: a largura deles é a do painel.
  for (final (stories, panel) in [
    (bussolaAchadosScreens, false),
    (bussolaCartaScreens, false),
    (bussolaPerguntasScreens, false),
    (bussolaEspelhoScreens, false),
    (bussolaESeScreens, false),
    (raioXTeseScreens, true),
    (registroAntesScreens, true),
  ]) {
    for (final story in stories) {
      for (final state in story.states) {
        if (state.masked) continue;
        final name = '${story.name}, ${state.name}';
        if (!panel && !_plain.contains(state.name)) {
          testCume(
            name,
            height: 3000,
            build: (_) => Builder(builder: state.builder),
          );
          continue;
        }
        for (final at in cumeCases) {
          testWidgets('$name · $at', (tester) async {
            await showCume(tester, Builder(builder: state.builder), at);
            await tester.pump(const Duration(seconds: 2));
            expect(tester.takeException(), isNull);
            expect(
              cumeProblems(tester, at).where((p) => p.contains('prosa')),
              isEmpty,
            );
          });
        }
      }
    }
  }

  // A acessibilidade do app vai até 200%, e é no celular e no notebook que ela
  // mais aperta.
  group('Texto em 200%', () {
    for (final story in _stories) {
      for (final state in story.states) {
        for (final width in [390.0, 768.0, 1440.0]) {
          testWidgets('${story.name}, ${state.name} · ${width.toInt()}', (
            tester,
          ) async {
            final at = (
              width: width,
              scale: 2.0,
              dark: false,
              masked: state.masked,
            );
            await showCume(
              tester,
              Builder(builder: state.builder),
              at,
              height: 3000,
            );
            await tester.pump(const Duration(seconds: 2));
            expect(tester.takeException(), isNull);
            expect(
              cumeProblems(tester, at).where((p) => p.contains('prosa')),
              isEmpty,
            );
          });
        }
      }
    }
  });

  group('Toque e contraste', () {
    for (final story in _stories) {
      for (final state in story.states) {
        for (final dark in [true, false]) {
          testWidgets(
            '${story.name}, ${state.name} · ${dark ? 'escuro' : 'claro'}',
            (tester) async {
              final semantics = tester.ensureSemantics();
              await showCume(tester, Builder(builder: state.builder), (
                width: 390,
                scale: 1,
                dark: dark,
                masked: state.masked,
              ), height: 3000);
              await tester.pump(const Duration(seconds: 2));
              await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
              await expectLater(
                tester,
                meetsGuideline(labeledTapTargetGuideline),
              );
              // Com um algarismo só, o medidor compara o selo do contador com o
              // card, e não o número com o selo.
              if (state.name != 'Escrevendo') {
                await expectLater(
                  tester,
                  meetsGuideline(textContrastGuideline),
                );
              }
              semantics.dispose();
            },
          );
        }
      }
    }
  });
}
