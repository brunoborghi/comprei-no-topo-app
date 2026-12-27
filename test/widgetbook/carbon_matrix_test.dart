import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/widgetbook/analysis_preview.dart';

import 'dart:io';
import 'dart:ui' as ui;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';

import '../../widgetbook/main.dart' as catalog;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:widgetbook/widgetbook.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final sans = FontLoader('IBM Plex Sans');
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      sans.addFont(rootBundle.load('assets/fonts/IBMPlexSans-$weight.ttf'));
    }
    await sans.load();
    await (FontLoader('BricolageGrotesque')..addFont(
          rootBundle.load('assets/fonts/BricolageGrotesque-Variable.ttf'),
        ))
        .load();
    for (final font in ['Lucide', 'Lucide400']) {
      final file = font == 'Lucide'
          ? 'lucide.ttf'
          : 'build_font/LucideVariable-w400.ttf';
      await (FontLoader('packages/lucide_icons_flutter/$font')..addFont(
            rootBundle.load('packages/lucide_icons_flutter/assets/$file'),
          ))
          .load();
    }
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));
  final folders = catalog.catalogDirectories.take(8);
  var n = 0;
  for (final folder in folders) {
    for (final component in folder.children!.cast<WidgetbookComponent>()) {
      for (final entry in component.useCases) {
        final id = ++n;
        for (final dark in [false, true]) {
          for (final width in [
            390.0,
            1200.0,
            if (const bool.fromEnvironment("PHASE2_LIMITS")) ...[
              320.0,
              360.0,
              679.0,
              680.0,
              1039.0,
              1040.0,
              1440.0,
            ],
          ]) {
            final name = '${folder.name} / ${component.name} / ${entry.name}';
            testWidgets('$id · $name · $width dark=$dark', (tester) async {
              final size = Size(width, width == 390 ? 844 : 900);
              tester.view.physicalSize = size;
              tester.view.devicePixelRatio = 1;
              addTearDown(tester.view.reset);
              if (width == 320) {
                tester.platformDispatcher.textScaleFactorTestValue = 2;
                addTearDown(
                  tester.platformDispatcher.clearTextScaleFactorTestValue,
                );
              }
              final key = GlobalKey();
              await tester.pumpWidget(
                MaterialApp(
                  theme: dark ? CntTheme.dark() : CntTheme.light(),
                  home: RepaintBoundary(
                    key: key,
                    child: Builder(builder: entry.builder),
                  ),
                ),
              );
              for (var i = 0; i < 5; i++) {
                await tester.pump(const Duration(milliseconds: 100));
              }
              expect(tester.takeException(), isNull);
              expect(find.byType(ErrorWidget), findsNothing);
              if (component.name == 'Carregamento por componente') {
                expect(find.byType(CntTopProgress), findsOneWidget);
              }
              expect(
                find.byType(Scaffold).evaluate().isNotEmpty ||
                    find.byType(ListView).evaluate().isNotEmpty,
                isTrue,
              );
              if (find.byType(CatalogAdaptiveDrawer).evaluate().isNotEmpty) {
                await tester.tap(find.text('Abrir filtros'));
                await tester.pumpAndSettle();
                expect(find.text('Filtrar extrato'), findsOneWidget);
                expect(
                  find.byType(BottomSheet),
                  width < 768 ? findsOneWidget : findsNothing,
                );
              }
              if (const bool.fromEnvironment('CAPTURE_CATALOG')) {
                final boundary =
                    key.currentContext!.findRenderObject()!
                        as RenderRepaintBoundary;
                await tester.runAsync(() async {
                  final image = await boundary.toImage();
                  final bytes = await image.toByteData(
                    format: ui.ImageByteFormat.png,
                  );
                  image.dispose();
                  final dir = Directory('build/carbon-matrix')
                    ..createSync(recursive: true);
                  File(
                    '${dir.path}/$id-${width.toInt()}-${dark ? 'dark' : 'light'}.png',
                  ).writeAsBytesSync(bytes!.buffer.asUint8List());
                  File('${dir.path}/$id.txt').writeAsStringSync(name);
                });
              }
              if (find.byType(CntChartFrame).evaluate().isNotEmpty) {
                Future<void> tap(String hint) async {
                  final target = find.byTooltip(hint);
                  await tester.ensureVisible(target);
                  await tester.pumpAndSettle();
                  await tester.tap(target);
                  await tester.pumpAndSettle();
                }

                if (find
                    .byTooltip('Ampliar seis pontos')
                    .evaluate()
                    .isNotEmpty) {
                  await tap('Ampliar seis pontos');
                  expect(
                    find.textContaining('Janela de 6 pontos'),
                    findsOneWidget,
                  );
                  await tap('Ponto anterior');
                  await tap('Restaurar escala');
                  expect(
                    find.textContaining('Janela de 6 pontos'),
                    findsNothing,
                  );
                }
                await tap('Ponto anterior');
                await tap('Próximo ponto');
                await tap('Ver dados do gráfico');
                expect(find.textContaining('Dados ·'), findsOneWidget);
                await tap('Voltar ao gráfico');
                if (find.byTooltip('Ocultar valores').evaluate().isNotEmpty) {
                  await tap('Ocultar valores');
                  await tap('Ver dados do gráfico');
                  expect(find.textContaining('•••'), findsWidgets);
                }
              }
              expect(tester.takeException(), isNull);
            });
          }
        }
      }
    }
  }
  test(
    'Matriz completa dos oito grupos, incluindo Abertura, Pendências e Extrato',
    () => expect(n, 67),
  );
}
