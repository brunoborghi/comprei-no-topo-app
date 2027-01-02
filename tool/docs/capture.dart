/// Desenha as imagens da documentação a partir das histórias do catálogo, com
/// as fontes do produto. Não são versionadas: o workflow do site as gera.
///
///     flutter test tool/docs/capture.dart
///     flutter test tool/docs/capture.dart --plain-name acoes/cnt-button
///
/// Grava em `build/docs-img/`:
///
/// - `<família>/<componente>-claro.png` e `-escuro.png`;
/// - `telas/<área>-390.png` e `-1440.png`, no tema claro;
/// - `catalogo.json`, com o endereço de cada história, que
///   `tool/docs/ds_check.cjs --built` confere.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:clock/clock.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_scope.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screens.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/stories.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../test/flutter_test_config.dart' show testExecutable;
import '../../widgetbook/main.dart' show catalogDirectories;

const _out = 'build/docs-img';

/// A largura do texto do site no computador: a imagem sai perto do tamanho
/// natural.
const _boardWidth = 720.0;

/// O dia das imagens de referência: a frase que conta dias não muda sozinha.
final _day = Clock.fixed(DateTime.utc(2027, 1, 2, 12));

/// Telas da ajuda: o nome do arquivo e a história, com o primeiro estado dela.
const _screens = {
  'visao-geral': 'Visão geral, tela',
  'bussola': 'Bússola · Achados',
  'meus-ativos': 'Meus ativos, tela',
  'raio-x': 'Raio-X',
  'registro': 'Registro',
  'extrato': 'Extrato',
  'proventos': 'Proventos · Análise',
  'pendencias': 'Pendências, tela',
  'risco-e-metas': 'Risco e metas',
  'mercado': 'Mercado',
  'panorama-de-mercado': 'Panorama, Notícias',
  'explorar-ativos': 'Explorar: Buscar ativos',
  'independencia-financeira': 'Independência financeira',
  'imposto-de-renda': 'Imposto de Renda',
  'travessia': 'Travessia',
  'avisos': 'Avisos',
  'minha-conta': 'Conta',
  'entrada': 'Entrada',
  'administracao': 'Administração',
};

/// `CntKpiCard` → `cnt-kpi-card`. O mesmo nome da página do componente.
String _kebab(String name) => name
    .replaceAllMapped(RegExp('[A-Z]'), (m) => '-${m[0]!.toLowerCase()}')
    .replaceFirst(RegExp('^-'), '');

void main() {
  // As mesmas fontes dos testes, sem uma segunda lista delas.
  setUpAll(() => testExecutable(() {}));
  setUpAll(() => initializeDateFormatting('pt_BR'));
  // Só existe nos testes, e este arquivo roda em `flutter test`.
  // ignore: invalid_use_of_visible_for_testing_member
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('catalogo.json', () {
    final root = WidgetbookRoot(children: catalogDirectories);
    File('$_out/catalogo.json')
      ..createSync(recursive: true)
      ..writeAsStringSync(
        jsonEncode([for (final leaf in root.leaves) leaf.path]),
      );
  });

  for (final story in catalogStories) {
    for (final (name, theme) in [
      ('claro', CntTheme.light),
      ('escuro', CntTheme.dark),
    ]) {
      final file = '${story.family.folder}/${_kebab(story.component)}-$name';
      testWidgets(
        file,
        (tester) => _capture(
          tester,
          file,
          const Size(_boardWidth, 900),
          theme(),
          (target) => SingleChildScrollView(
            child: RepaintBoundary(key: target, child: StoryBoard(story)),
          ),
        ),
      );
    }
  }

  for (final MapEntry(key: area, value: title) in _screens.entries) {
    for (final (size, ratio) in [
      (const Size(390, 844), 2.0),
      (const Size(1440, 900), 1.0),
    ]) {
      final file = 'telas/$area-${size.width.toInt()}';
      testWidgets(file, (tester) {
        final screen = screenStories.singleWhere((s) => s.name == title);
        return _capture(
          tester,
          file,
          size,
          CntTheme.light(),
          (target) => RepaintBoundary(
            key: target,
            // No app, quem pinta o fundo é a moldura, e não a tela.
            child: ColoredBox(
              color: CntTheme.light().scaffoldBackgroundColor,
              child: Builder(builder: screen.states.first.builder),
            ),
          ),
          ratio: ratio,
        );
      });
    }
  }
}

Future<void> _capture(
  WidgetTester tester,
  String file,
  Size size,
  ThemeData theme,
  Widget Function(Key target) page, {
  double ratio = 2,
}) async {
  final target = GlobalKey();
  tester.view
    ..devicePixelRatio = ratio
    ..physicalSize = size * ratio;
  addTearDown(tester.view.reset);
  // Nos testes a sombra vira um contorno preto.
  debugDisableShadows = false;
  try {
    await withClock(_day, () async {
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: CatalogScope(
            child: Material(
              color: theme.scaffoldBackgroundColor,
              child: page(target),
            ),
          ),
        ),
      );
      // O escopo abre num quadro e as camadas no seguinte. Esperar o fim das
      // animações travaria nos indicadores de carga. No meio, o que vem de
      // arquivo termina de carregar.
      for (var i = 0; i < 6; i++) {
        await tester.pump(CntMotion.regular.deliberate);
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      }
    });
    final boundary =
        target.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: ratio);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      File('$_out/$file.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  } finally {
    debugDisableShadows = true;
  }
}
