import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_business_years.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_data_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_small_multiples.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';

/// O que a onda 1 de `cume-todas-as-telas` acrescentou a componentes que já
/// existiam.
void main() {
  late PrivacyCubit privacy;
  setUp(() async => privacy = await testPrivacy());
  tearDown(() => privacy.close());

  Future<void> show(
    WidgetTester tester,
    Widget child, {
    double width = 600,
    double scale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      cntApp(
        child,
        privacy: privacy,
        width: width,
        scale: scale,
        screen: Size(width, 900),
      ),
    );
  }

  List<Widget> items(int count) => [
    for (var i = 0; i < count; i++)
      SizedBox(key: ValueKey(i), height: 40, child: Text('i$i')),
  ];
  Rect at(WidgetTester tester, int i) =>
      tester.getRect(find.byKey(ValueKey(i)));

  test('Colunas que mantêm as linhas cheias', () {
    expect(
      [for (var fit = 0; fit < 7; fit++) cntEvenColumns(6, fit)],
      [
        1, 1, 2, 3, 3, 3, 6, //
      ],
    );
    expect(cntEvenColumns(5, 4), 3);
  });

  testWidgets('A faixa com limite fica à esquerda em área larga', (
    tester,
  ) async {
    await show(tester, CntStatStrip(children: items(3)), width: 2400);
    expect(at(tester, 2).left, 1600 + 20 + 1, reason: 'Mais o divisor');
    await show(
      tester,
      CntStatStrip(maxItemWidth: CntStatStrip.itemMax, children: items(3)),
      width: 2400,
    );
    expect(at(tester, 0).left, 0);
    expect(at(tester, 2).left, 392 * 2 + 20 + 1);
    await show(
      tester,
      CntStatStrip(maxItemWidth: CntStatStrip.itemMax, children: items(6)),
      width: 600,
    );
    expect(at(tester, 2).top, at(tester, 0).top, reason: 'Três por linha');
    expect(at(tester, 3).top, greaterThan(at(tester, 0).top));
  });

  testWidgets('A grade de indicadores com limite fica à esquerda', (
    tester,
  ) async {
    await show(tester, CntMetricGrid(children: items(4)), width: 1600);
    expect(at(tester, 3).right, 1600);
    await show(
      tester,
      CntMetricGrid(maxItemWidth: 200, children: items(4)),
      width: 1600,
    );
    expect(at(tester, 3).right, 200 * 4 + 12 * 3);
    await show(
      tester,
      CntMetricGrid(maxItemWidth: 200, children: items(4)),
      width: 300,
    );
    expect(at(tester, 1).right, lessThanOrEqualTo(300));
  });

  testWidgets('Seis quadros por linha só com 208 para cada um', (tester) async {
    final years = [
      for (var year = 2016; year < 2026; year++)
        CntBusinessYear(year, revenue: 10.0 * year),
    ];
    Set<double> rows() => {
      for (final measure in CntBusinessMeasure.values)
        tester.getTopLeft(find.text(measure.label).first).dy,
    };
    for (final (width, lines) in [(1368.0, 1), (1200.0, 2), (520.0, 3)]) {
      await show(tester, CntSmallMultiples(years: years), width: width);
      expect(rows(), hasLength(lines), reason: '$width');
      expect(tester.takeException(), isNull);
    }
    expect(find.text('N/D'), findsNothing);
  });

  testWidgets('A seção recebe tom e desce a ação pela própria largura', (
    tester,
  ) async {
    Future<bool> stacked(double width, {double? min, double scale = 1}) async {
      await show(
        tester,
        CntSectionCard(
          title: 'Título',
          tone: CntCardTone.featured,
          minInlineWidth: min,
          action: const Text('Ação'),
          child: const Text('Texto'),
        ),
        width: width,
        scale: scale,
      );
      return tester.getTopLeft(find.text('Ação')).dy >
          tester.getBottomLeft(find.text('Título')).dy - 1;
    }

    expect(await stacked(800), isTrue);
    expect(await stacked(800, min: 400), isFalse);
    expect(await stacked(390, min: 400), isTrue);
    expect(await stacked(790, min: 400, scale: 2), isTrue);
    expect(
      tester.widget<CntCardSurface>(find.byType(CntCardSurface)).tone,
      CntCardTone.featured,
    );
  });

  testWidgets('A falha oferece outra saída, com e sem dado anterior', (
    tester,
  ) async {
    for (final stale in [false, true]) {
      var other = 0;
      await show(
        tester,
        CntLoadFailure(
          subject: 'a leitura',
          title: 'A análise não terminou',
          stale: stale,
          onRetry: () {},
          secondary: CntButton.quiet(
            label: 'Importar sem IA',
            onPressed: () => other++,
          ),
        ),
      );
      expect(find.textContaining('A análise não terminou'), findsOneWidget);
      expect(find.text('Tentar de novo'), findsOneWidget);
      await tester.tap(find.text('Importar sem IA'));
      expect(other, 1);
    }
  });

  testWidgets('A frase de espera aparece depois de 4 s e mantém o foco', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    Widget bar(String? busy) => CntActionBar(
      busyMessage: busy,
      primary: Focus(focusNode: focus, child: const Text('Salvar')),
      secondary: const Text('Cancelar'),
    );
    await show(tester, bar(null));
    await tester.pump(const Duration(seconds: 5));
    await show(tester, bar('Consultando cotações…'));
    focus.requestFocus();
    await tester.pump(const Duration(milliseconds: 3900));
    expect(find.text('Consultando cotações…'), findsNothing);
    await show(tester, bar('Quase lá…'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Quase lá…'), findsOneWidget);
    expect(focus.hasFocus, isTrue);
    await show(tester, bar(null));
    expect(find.text('Quase lá…'), findsNothing);
    expect(focus.hasFocus, isTrue);
  });

  testWidgets('O paginador por cursor não inventa total', (tester) async {
    var next = 0;
    await show(
      tester,
      CntPager.cursor(page: 1, onPrevious: null, onNext: () => next++),
    );
    expect(find.text('Página 1'), findsOneWidget);
    final arrows = tester
        .widgetList<CntIconButton>(find.byType(CntIconButton))
        .toList();
    expect(arrows.first.onPressed, isNull);
    await tester.tap(find.byType(CntIconButton).last);
    expect(next, 1);
  });

  testWidgets('O período avisa quando uma data não vale', (tester) async {
    CntDateSpan value = (from: null, to: null);
    final reports = <bool>[];
    await show(
      tester,
      StatefulBuilder(
        builder: (context, set) => CntDateRange(
          value: value,
          onChanged: (next) => set(() => value = next),
          onValidityChanged: reports.add,
          firstDate: DateTime(2020),
          lastDate: DateTime(2026, 5, 20),
          today: DateTime(2026, 5, 20),
        ),
      ),
    );
    final fields = find.byType(EditableText);
    await tester.enterText(fields.first, '31/02/2026');
    await tester.pump();
    expect(reports, [false]);
    await tester.tap(fields.last);
    await tester.pump();
    expect(find.textContaining('data'), findsWidgets);
    await tester.tap(find.text('Este mês'));
    await tester.pump();
    await tester.pump();
    expect(reports, [false, true], reason: 'O atalho apaga o erro');
    expect(find.text('31/02/2026'), findsNothing);
    await tester.enterText(find.byType(EditableText).last, '01/04/2026');
    await tester.pump();
    await tester.pump();
    expect(reports, [false, true, false], reason: 'Fim antes do início');
  });

  testWidgets('"Mais colunas" recebe foco e abre pelo teclado', (tester) async {
    var opened = 0;
    final active = ValueNotifier<String?>(null);
    addTearDown(active.dispose);
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      SizedBox(
        height: 400,
        child: CntDataGrid<int>(
          label: 'Posições',
          rows: const [1],
          rowId: (row) => '$row',
          leadingLabel: 'Ativo',
          leading: (_, row) => Text('Ativo $row'),
          leadingSpoken: (row) => 'Ativo $row',
          columns: [
            for (var i = 0; i < 12; i++)
              CntGridColumn(
                id: 'c$i',
                label: 'Coluna $i',
                group: 'Preço',
                width: 120,
                cell: (_, _) => const Text('1'),
                spoken: (_) => '1',
              ),
          ],
          active: active,
          onSort: (_) {},
          onOpen: (_) {},
          onMore: () => opened++,
        ),
      ),
      width: 800,
    );
    await tester.pump();
    expect(find.text('Preço'), findsWidgets, reason: 'Sem maiúsculas forçadas');
    expect(find.text('PREÇO'), findsNothing);
    final more = find.textContaining('Mais ');
    Focus.of(tester.element(more)).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(opened, 1);
    await tester.tap(more);
    expect(opened, 2);
    semantics.dispose();
  });
}
