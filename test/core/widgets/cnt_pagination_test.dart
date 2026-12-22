import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final items = List<String>.generate(47, (i) => 'Item ${i + 1}');

  Widget wrap(Widget child, {required Size size, ThemeData? theme}) {
    return MaterialApp(
      theme: theme ?? CntTheme.light(),
      home: MediaQuery(
        data: MediaQueryData(size: size),
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets('pager desktop mostra página 1 de 3 e avança', (tester) async {
    tester.view.physicalSize = const Size(1200, 1300);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      wrap(
        CntPagedList<String>(
          items: items,
          itemBuilder: (context, item, index) =>
              SizedBox(height: 36, child: Text(item)),
        ),
        size: const Size(1200, 1300),
      ),
    );

    expect(find.text('Item 1'), findsOneWidget);
    expect(find.text('Item 20'), findsOneWidget);
    expect(find.text('Item 21'), findsNothing);
    expect(find.text('Página 1 de 3'), findsOneWidget);

    await tester.tap(find.byTooltip('Próxima página'));
    await tester.pump();

    expect(find.text('Item 21'), findsOneWidget);
    expect(find.text('Item 40'), findsOneWidget);
    expect(find.text('Item 1'), findsNothing);
    expect(find.text('Página 2 de 3'), findsOneWidget);
  });

  testWidgets('pager permanece legível no tema escuro', (tester) async {
    tester.view.physicalSize = const Size(1200, 1300);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      wrap(
        CntPagedList<String>(
          items: items,
          itemBuilder: (context, item, index) => Text(item),
        ),
        size: const Size(1200, 1300),
        theme: CntTheme.dark(),
      ),
    );

    expect(find.text('Página 1 de 3'), findsOneWidget);
    expect(find.byTooltip('Página anterior'), findsOneWidget);
  });

  testWidgets('lazy load mobile anexa o segundo lote ao rolar', (tester) async {
    tester.view.physicalSize = const Size(390, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      wrap(
        CntPagedList<String>(
          items: items,
          itemBuilder: (context, item, index) =>
              SizedBox(height: 48, child: Text(item)),
        ),
        size: const Size(390, 640),
      ),
    );

    expect(find.text('Item 1'), findsOneWidget);
    expect(find.text('Item 21'), findsNothing);
    expect(find.text('Página 1 de 3'), findsNothing);

    await tester.drag(find.byType(ListView), const Offset(0, -1200));
    await tester.pumpAndSettle();

    expect(find.text('Item 21', skipOffstage: false), findsOneWidget);
  });

  testWidgets('empty state esconde o pager e limpa filtros', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    var cleared = false;
    await tester.pumpWidget(
      wrap(
        CntPagedList<String>(
          items: const [],
          onClearFilters: () => cleared = true,
          itemBuilder: (context, item, index) => Text(item),
        ),
        size: const Size(1200, 900),
      ),
    );

    expect(find.text('Página 1 de 3'), findsNothing);
    expect(find.byType(CntPager), findsNothing);
    expect(
      find.text('Nenhum item encontrado para os filtros atuais.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Limpar filtros'));
    await tester.pump();
    expect(cleared, isTrue);
  });
}
