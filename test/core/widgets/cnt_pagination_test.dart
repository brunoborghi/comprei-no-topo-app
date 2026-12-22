import 'package:comprei_no_topo_app/core/presentation/cubit/page_size_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final items = List<String>.generate(47, (i) => 'Item ${i + 1}');

  Widget wrap(
    Widget child, {
    required Size size,
    ThemeData? theme,
    PageSizeCubit? pageSizeCubit,
  }) {
    final body = MaterialApp(
      theme: theme ?? CntTheme.light(),
      home: MediaQuery(
        data: MediaQueryData(size: size),
        child: Scaffold(body: child),
      ),
    );
    if (pageSizeCubit == null) return body;
    return BlocProvider<PageSizeCubit>.value(
      value: pageSizeCubit,
      child: body,
    );
  }

  testWidgets('pager desktop mostra página 1 de 5, botões numerados e troca para 20',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 1300);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final cubit = PageSizeCubit(prefs);
    addTearDown(cubit.close);

    await tester.pumpWidget(
      wrap(
        CntPagedList<String>(
          items: items,
          itemBuilder: (context, item, index) =>
              SizedBox(height: 36, child: Text(item)),
        ),
        size: const Size(1200, 1300),
        pageSizeCubit: cubit,
      ),
    );

    expect(find.text('Item 1'), findsOneWidget);
    expect(find.text('Item 10'), findsOneWidget);
    expect(find.text('Item 11'), findsNothing);
    expect(find.text('Página 1 de 5'), findsOneWidget);
    expect(find.text('2'), findsWidgets);
    expect(find.text('5'), findsOneWidget);

    await tester.tap(find.byTooltip('Próxima página'));
    await tester.pump();

    expect(find.text('Item 11'), findsOneWidget);
    expect(find.text('Item 20'), findsOneWidget);
    expect(find.text('Item 1'), findsNothing);
    expect(find.text('Página 2 de 5'), findsOneWidget);

    await tester.tap(find.text('20'));
    await tester.pump();

    expect(cubit.state, 20);
    expect(find.text('Item 1'), findsOneWidget);
    expect(find.text('Item 20'), findsOneWidget);
    expect(find.text('Item 21'), findsNothing);
    expect(find.text('Página 1 de 3'), findsOneWidget);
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

    expect(find.text('Página 1 de 5'), findsOneWidget);
    expect(find.byTooltip('Página anterior'), findsOneWidget);

    final pagerText = tester.widget<Text>(find.text('Página 1 de 5'));
    final tableSize = CntTheme.lightTextStyles.tableValue.fontSize ?? 15;
    expect(pagerText.style?.fontSize, lessThan(tableSize));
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
    expect(find.text('Item 11'), findsNothing);
    expect(find.text('Página 1 de 5'), findsNothing);

    await tester.drag(find.byType(ListView), const Offset(0, -1200));
    await tester.pumpAndSettle();

    expect(find.text('Item 11', skipOffstage: false), findsOneWidget);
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

    expect(find.text('Página 1 de 5'), findsNothing);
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
