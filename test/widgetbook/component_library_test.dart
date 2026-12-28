import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/widgetbook/component_library.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/stories.dart';

import '../../widgetbook/main.dart' as catalog;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'catalog_nodes.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  final cases = catalogCases();
  test('Catálogo em cinco grupos e oito famílias', () {
    final directories = catalog.catalogDirectories;
    expect(directories.map((f) => f.name), [
      'Fundamentos',
      'Componentes',
      'Gráficos',
      'Padrões',
      'Telas',
    ]);
    expect(directories[1].children!.map((f) => f.name), [
      'Ações',
      'Entrada',
      'Navegação',
      'Dados',
      'Superfície',
      'Retorno',
      'Camadas',
      'Marca',
    ]);
    expect(
      cases.where((c) => c.entry.name == catalog.boardCase),
      hasLength(catalogStories.length),
    );
    // Dois casos com o mesmo caminho abririam a mesma página.
    final paths = [
      for (final c in cases)
        [...c.folders, c.component, c.entry.name].join('/'),
    ];
    expect(paths.toSet(), hasLength(paths.length));
  });
  for (final dark in [false, true]) {
    for (final width in [320.0, 390.0, 1200.0]) {
      for (final example in LibraryCase.values) {
        testWidgets('${example.title} $width dark=$dark', (tester) async {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final entry = cases
              .singleWhere((c) => c.component == example.title)
              .entry;
          await tester.pumpWidget(
            MaterialApp(
              theme: dark ? CntTheme.dark() : CntTheme.light(),
              home: MediaQuery(
                data: MediaQueryData(
                  size: Size(width, 900),
                  textScaler: TextScaler.linear(width == 320 ? 2 : 1),
                ),
                child: Builder(builder: entry.builder),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          if (width == 320) return;
          Future<void> tap(Finder f) async {
            await tester.ensureVisible(f);
            await tester.pumpAndSettle();
            await tester.tap(f);
            await tester.pumpAndSettle();
          }

          switch (example) {
            case LibraryCase.fields:
              await tap(find.text('Continuar'));
              expect(find.text('Selecione uma data.'), findsOneWidget);
              await tap(find.byTooltip('Abrir calendário de Data da operação'));
              await tap(find.text('Selecionar'));
              expect(find.text('Selecione uma data.'), findsNothing);
              await tap(find.text('Ações').first);
              await tap(find.text('FIIs').last);
              expect(find.textContaining('FIIs · Data'), findsOneWidget);
            case LibraryCase.actions:
              await tap(find.byTooltip('Mais ações'));
              await tap(find.text('Ver detalhes'));
              expect(find.text('Detalhes'), findsOneWidget);
            case LibraryCase.choice:
              await tap(find.text('FIIs'));
              await tap(find.text('Data-com'));
              await tap(find.text('Avisos de pagamento'));
              expect(
                find.text('2 classes · Data-com · Avisos ativos'),
                findsOneWidget,
              );
            case LibraryCase.paths:
              await tap(find.text('Carteira').first);
              expect(find.text('Abrir Meus ativos'), findsOneWidget);
            case LibraryCase.layers:
              await tap(find.text('Abrir diálogo'));
              await tap(find.text('Cancelar'));
              expect(find.text('Rascunho preservado.'), findsOneWidget);
              await tap(find.text('Ações do ativo'));
              expect(
                find.byType(BottomSheet),
                width < 768 ? findsOneWidget : findsNothing,
              );
              await tap(find.text('Comparar'));
              await tap(find.text('Abrir painel'));
              expect(find.text('ALFA3 · Energia'), findsOneWidget);
            case LibraryCase.notices:
              await tap(find.text('Tentar novamente'));
              expect(find.text('Consulta atualizada.'), findsOneWidget);
            case LibraryCase.paging:
              expect(find.text('Itens 1 a 10 de 47'), findsOneWidget);
              await tap(find.byTooltip('Próxima página'));
              expect(find.text('Itens 11 a 20 de 47'), findsOneWidget);
          }
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
