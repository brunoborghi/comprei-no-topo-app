import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/widgetbook/component_library.dart';
import 'package:comprei_no_topo_app/widgetbook/main.dart' as catalog;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:widgetbook/widgetbook.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() => SharedPreferences.setMockInitialValues({}));
  final folders = catalog.catalogDirectories;
  test('Biblioteca separa oito grupos, buscas e skeletons oficiais', () {
    expect(folders.map((f) => f.name), [
      '01 Fundamentos',
      '02 Ações',
      '03 Formulários',
      '04 Dados financeiros',
      '05 Visualização',
      '06 Navegação',
      '07 Feedback',
      '08 Sobreposições',
      '09 Busca e filtros',
    ]);
    expect(
      folders.expand((f) => f.children!).whereType<WidgetbookComponent>(),
      hasLength(38),
    );
    expect(folders[8].children, hasLength(5));
    expect(
      folders[6].children!.last.children!.map((entry) => entry.name),
      containsAll([
        "Visão Geral",
        "Explorar Ativos",
        "Meus Ativos",
        "Proventos e Extrato",
        "Notícias",
        "Calendário",
      ]),
    );
  });
  for (final dark in [false, true]) {
    for (final width in [320.0, 390.0, 1200.0]) {
      for (final example in LibraryCase.values) {
        testWidgets('${example.title} $width dark=$dark', (tester) async {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final entry = folders
              .expand((f) => f.children!)
              .whereType<WidgetbookComponent>()
              .singleWhere((e) => e.name == example.title)
              .useCases
              .single;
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
              await tap(find.text('Escolher data'));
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
              expect(find.text('Abrir Meus Ativos'), findsOneWidget);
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
            default:
              expect(find.text(example.title), findsOneWidget);
          }
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
