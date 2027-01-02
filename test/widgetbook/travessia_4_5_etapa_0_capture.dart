// Capturas da etapa 0 de `travessia-4-habitos` e `travessia-5-narracao`, com os
// dados fictícios do protótipo. Fora do conjunto padrão:
// flutter test --update-goldens test/widgetbook/travessia_4_5_etapa_0_capture.dart
import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/shared/showcase/journey_habitos_fixture.dart';
import 'package:comprei_no_topo_app/widgetbook/journey_habitos_prototype.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/cnt_app.dart';

const _changes = String.fromEnvironment(
  'CAPTURE_DIR',
  defaultValue: '../../openspec/changes',
);
const _habits =
    '$_changes/archive/2026-12-29-travessia-4-habitos/evidencias/etapa-0';
const _note =
    '$_changes/archive/2026-12-29-travessia-5-narracao/evidencias/etapa-0';
const _capture = Key('capture');

void main() {
  Future<void> show(
    WidgetTester tester,
    Widget child, {
    required Size size,
    bool dark = true,
    bool playful = false,
    bool masked = false,
    double scale = 1,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final privacy = await testPrivacy();
    await privacy.setMasked(masked);
    addTearDown(privacy.close);
    await tester.pumpWidget(
      RepaintBoundary(
        key: _capture,
        child: BlocProvider.value(
          value: privacy,
          child: CntVoice(
            playful: playful,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: dark ? CntTheme.dark() : CntTheme.light(),
              home: child,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> shoot(String path) =>
      expectLater(find.byKey(_capture), matchesGoldenFile('$path.png'));

  String tag(double width, bool dark, bool playful) => [
    '${width.toInt()}',
    dark ? 'escuro' : 'claro',
    playful ? 'descontraido' : 'seco',
  ].join('-');

  for (final dark in [true, false]) {
    for (final playful in [false, true]) {
      for (final (width, height) in [
        (390.0, 1500.0),
        (768.0, 1330.0),
        (1440.0, 860.0),
      ]) {
        for (final closed in [false, true]) {
          final name =
              'habitos-${tag(width, dark, playful)}-'
              '${closed ? 'fechado' : 'aberto'}';
          testWidgets(name, (tester) async {
            await show(
              tester,
              CatalogJourneyHabits(closed: closed),
              size: Size(width, height),
              dark: dark,
              playful: playful,
            );
            await shoot('$_habits/$name');
          });
        }
      }
      for (final (width, height) in [
        (390.0, 560.0),
        (768.0, 470.0),
        (1440.0, 330.0),
      ]) {
        for (final (state, note, steps) in [
          ('completo', true, true),
          ('sem-nota', false, true),
          ('sem-passos', true, false),
        ]) {
          final name = 'cabecalho-${tag(width, dark, playful)}-$state';
          testWidgets(name, (tester) async {
            await show(
              tester,
              CatalogJourneyNote(withNote: note, withSteps: steps),
              size: Size(width, height),
              dark: dark,
              playful: playful,
            );
            await shoot('$_note/$name');
          });
        }
        final name = 'boletim-${tag(width, dark, playful)}';
        testWidgets(name, (tester) async {
          await show(
            tester,
            const CatalogBriefingJourneyNote(),
            size: Size(width, width < 768 ? 480 : 350),
            dark: dark,
            playful: playful,
          );
          await shoot('$_note/$name');
        });
      }
    }

    // A lista com o texto em 200%.
    for (final (width, height) in [
      (390.0, 2580.0),
      (768.0, 1880.0),
      (1440.0, 1700.0),
    ]) {
      final name = 'lista-200-${width.toInt()}-${dark ? 'escuro' : 'claro'}';
      testWidgets(name, (tester) async {
        await show(
          tester,
          const CatalogJourneyHabits(),
          size: Size(width, height),
          dark: dark,
          scale: 2,
        );
        await shoot('$_habits/$name');
      });
    }
  }

  // O outro modo da constância em cada largura.
  for (final (width, height, button) in [
    (390.0, 1680.0, 'Ver anéis'),
    (1440.0, 860.0, 'Ver como lista'),
  ]) {
    testWidgets('alternado ${width.toInt()}', (tester) async {
      await show(
        tester,
        const CatalogJourneyHabits(),
        size: Size(width, height),
      );
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
      await shoot('$_habits/alternado-${width.toInt()}');
    });
  }

  for (final (name, width, height, gaps, masked) in [
    ('roteiro-1440', 1440.0, 900.0, false, false),
    ('roteiro-390', 390.0, 844.0, false, false),
    ('roteiro-390-oculto', 390.0, 844.0, false, true),
    ('roteiro-390-sem-dado', 390.0, 844.0, true, false),
  ]) {
    testWidgets(name, (tester) async {
      await show(
        tester,
        CatalogJourneyHabits(closing: gaps ? journeyClosingWithGaps : null),
        size: Size(width, height),
        masked: masked,
      );
      await tester.ensureVisible(find.text('Fechar novembro'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fechar novembro'));
      await tester.pumpAndSettle();
      for (final (i, step) in const [
        'proventos', 'aporte', 'alocacao', 'imposto', 'resumo', //
      ].indexed) {
        if (i > 0) {
          await tester.tap(find.text('Continuar'));
          await tester.pumpAndSettle();
        }
        // Só o que muda com a máscara: o dinheiro.
        if (masked && i > 0 && i < 4) continue;
        await shoot('$_habits/$name-${i + 1}-$step');
      }
    });
  }
}
