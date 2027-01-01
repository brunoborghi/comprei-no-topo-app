import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_contribution.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_data_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_drift_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_scope.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/ativos.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screens.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/breath.dart';

/// Hover, pressão e realce, conforme `padroes.md` 5.2 e a regra de respiro de
/// `componentes.md`.
void main() {
  const instant = Duration(milliseconds: 90);

  Future<void> show(
    WidgetTester tester,
    Widget child, {
    bool reduced = false,
    bool dark = true,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: dark ? CntTheme.dark() : CntTheme.light(),
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(800, 600),
          disableAnimations: reduced,
        ),
        child: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(CntSpace.x10),
            child: Align(alignment: Alignment.topLeft, child: child),
          ),
        ),
      ),
    ),
  );

  /// Quanto do véu de hover já entrou, de 0 a 1.
  double veil(WidgetTester tester, Finder target) {
    final element = tester.element(target);
    final full = element.cnt.hover;
    final colors = <Color>[];
    void visit(Element at) {
      if (at case RenderObjectElement(
        renderObject: RenderCustomPaint(:final foregroundPainter?, :final size),
      )) {
        foregroundPainter.paint(_Colors(colors), size);
      }
      if (at case RenderObjectElement(
        renderObject: RenderDecoratedBox(
          decoration: ShapeDecoration(:final color?),
        ),
      )) {
        colors.add(color);
      }
      at.visitChildren(visit);
    }

    visit(element);
    for (final color in colors) {
      if ((color.r - full.r).abs() < .02) return color.a / full.a;
    }
    return 0;
  }

  for (final (name, child, type) in <(String, Widget, Type)>[
    (
      'CntPressable',
      CntPressable(onTap: () {}, child: const SizedBox.square(dimension: 48)),
      CntPressable,
    ),
    (
      'CntDataRow',
      CntDataRow(onTap: () {}, child: const Text('ALFA3')),
      CntDataRow,
    ),
    (
      'CntFilterChip',
      CntFilterChip(label: 'FIIs', selected: false, onTap: () {}),
      CntFilterChip,
    ),
    (
      'CntSegmentedTabs',
      CntSegmentedTabs<int>(
        items: const [(id: 1, label: 'Um'), (id: 2, label: 'Dois')],
        selected: 2,
        onChanged: (_) {},
      ),
      CntTapTarget,
    ),
  ]) {
    testWidgets('Hover em 90 ms: $name', (tester) async {
      await show(tester, child);
      final target = find.byType(type).first;
      final mouse = await breathMouse(tester);
      expect(veil(tester, target), 0);
      await mouse.moveTo(tester.getCenter(target));
      await tester.pump();
      await tester.pump(instant ~/ 2);
      expect(veil(tester, target), inExclusiveRange(.1, .95));
      await tester.pump(instant ~/ 2);
      expect(veil(tester, target), closeTo(1, .01));
      await mouse.moveTo(const Offset(790, 590));
      await tester.pump();
      await tester.pump(instant ~/ 2);
      expect(veil(tester, target), inExclusiveRange(.05, .9));
      await tester.pump(instant ~/ 2);
      expect(veil(tester, target), closeTo(0, .01));
    });
  }

  /// Em Proventos e na Travessia, a aba escolhida põe ou tira um pai da página,
  /// e as abas mudam de lugar na árvore com o ponteiro em cima.
  for (final segmented in [false, true]) {
    final kind = segmented ? 'do controle segmentado' : 'das abas';
    testWidgets('o realce $kind sai mesmo se a troca muda a árvore', (
      tester,
    ) async {
      const items = [(id: 0, label: 'Análise'), (id: 1, label: 'Mapa anual')];
      final key = GlobalKey();
      var selected = 0;
      await show(
        tester,
        StatefulBuilder(
          builder: (_, set) {
            void go(int id) => set(() => selected = id);
            final tabs = segmented
                ? CntSegmentedTabs<int>(
                    key: key,
                    items: items,
                    selected: selected,
                    onChanged: go,
                  )
                : CntUnderlineTabs<int>.labels(
                    key: key,
                    items: items,
                    selected: selected,
                    onChanged: go,
                  );
            return selected == 0 ? Center(child: tabs) : tabs;
          },
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      for (final (i, label) in [(1, 'Mapa anual'), (0, 'Análise')]) {
        final at = tester.getCenter(find.text(label));
        await mouse.moveTo(at);
        await tester.pumpAndSettle();
        await mouse.down(at);
        await mouse.up();
        await tester.pumpAndSettle();
        expect(selected, i);
        await mouse.moveTo(Offset.zero);
        await tester.pumpAndSettle();
        for (final item in items) {
          final target = find.ancestor(
            of: find.text(item.label),
            matching: find.byType(segmented ? CntTapTarget : CntPressable),
          );
          expect(veil(tester, target), 0, reason: item.label);
        }
      }
    });
  }

  testWidgets('Hover na hora com o movimento reduzido', (tester) async {
    await show(
      tester,
      CntPressable(onTap: () {}, child: const SizedBox.square(dimension: 48)),
      reduced: true,
    );
    final target = find.byType(CntPressable);
    final mouse = await breathMouse(tester);
    await mouse.moveTo(tester.getCenter(target));
    await tester.pump();
    expect(veil(tester, target), closeTo(1, .01));
  });

  testWidgets('A borda do card e a do campo respondem em 90 ms', (
    tester,
  ) async {
    await show(
      tester,
      Column(
        children: [
          CntCardSurface(onTap: () {}, child: const Text('Card')),
          const CntFieldWell(label: 'Busca', child: Text('Campo')),
          CntCheckbox(label: 'Caixa', value: false, onChanged: (_) {}),
        ],
      ),
    );
    final c = tester.element(find.text('Card')).cnt;
    Color cardEdge() {
      final box = tester
          .widgetList<DecoratedBox>(
            find.ancestor(
              of: find.text('Card'),
              matching: find.byType(DecoratedBox),
            ),
          )
          .firstWhere((box) => box.decoration is ShapeDecoration);
      final shape = (box.decoration as ShapeDecoration).shape as OutlinedBorder;
      return shape.side.color;
    }

    final mouse = await breathMouse(tester);
    await mouse.moveTo(tester.getCenter(find.text('Card')));
    await tester.pump();
    await tester.pump(instant ~/ 2);
    expect(cardEdge(), isNot(c.borderStrong));
    expect(cardEdge(), isNot(c.borderSubtle));
    await tester.pump(instant ~/ 2);
    expect(cardEdge(), c.borderStrong);

    Duration field() => tester
        .widget<AnimatedContainer>(
          find.ancestor(
            of: find.text('Campo'),
            matching: find.byType(AnimatedContainer),
          ),
        )
        .duration;
    await mouse.moveTo(tester.getCenter(find.text('Campo')));
    await tester.pump();
    expect(field(), instant);
  });

  group('Pressionar', () {
    double scale(WidgetTester tester, Finder text, Finder target) {
      final found = find.ancestor(
        of: text,
        matching: find.descendant(
          of: target,
          matching: find.byType(ScaleTransition),
          matchRoot: true,
        ),
      );
      return found.evaluate().isEmpty
          ? 1
          : tester.widget<ScaleTransition>(found.first).scale.value;
    }

    for (final (name, child, type, shrinks) in <(String, Widget, Type, bool)>[
      (
        'card',
        CntCardSurface(onTap: () {}, child: const Text('Alvo')),
        CntCardSurface,
        true,
      ),
      (
        'linha de lista',
        CntLinkCard(
          flat: true,
          icon: LucideIcons.wallet,
          title: 'Alvo',
          onTap: () {},
        ),
        CntLinkCard,
        true,
      ),
      (
        'linha de tabela',
        CntDataRow(onTap: () {}, child: const Text('Alvo')),
        CntDataRow,
        false,
      ),
      ('botão', CntButton(label: 'Alvo', onPressed: () {}), CntButton, false),
      (
        'número de página',
        CntPager(
          page: 1,
          totalPages: 3,
          totalItems: 30,
          pageSize: 10,
          onPageChanged: (_) {},
        ),
        CntPager,
        false,
      ),
      (
        'trilha',
        CntBreadcrumbs(path: const ['Alvo', 'Fim'], onNavigate: (_) {}),
        CntBreadcrumbs,
        false,
      ),
      (
        'faixa de aviso do celular',
        SizedBox(
          width: 340,
          child: CntBanner(
            message: 'Alvo',
            actionLabel: 'Ver',
            onAction: () {},
          ),
        ),
        CntBanner,
        false,
      ),
    ]) {
      testWidgets('$name ${shrinks ? 'encolhe' : 'não encolhe'}', (
        tester,
      ) async {
        await show(tester, child);
        final text = find.text(type == CntPager ? '2' : 'Alvo');
        final press = await tester.startGesture(tester.getCenter(text));
        // Um alvo dentro de rolagem espera o toque se firmar.
        await tester.pump(kPressTimeout);
        await tester.pump(CntMotion.regular.fast);
        expect(
          scale(tester, text, find.byType(type)),
          shrinks ? closeTo(.985, .0001) : 1,
        );
        await press.up();
        await tester.pumpAndSettle();
      });
    }

    testWidgets('a posição em Meus ativos encolhe', (tester) async {
      await initializeDateFormatting('pt_BR');
      SharedPreferences.setMockInitialValues({});
      tester.view
        ..physicalSize = const Size(390, 3000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.dark(),
          home: CatalogScope(
            child: Scaffold(
              body: Builder(
                builder: ativosScreens
                    .singleWhere((story) => story.name == 'Meus ativos, tela')
                    .states
                    .first
                    .builder,
              ),
            ),
          ),
        ),
      );
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(CntMotion.regular.ripple);
      }
      final rows = find.ancestor(
        of: find.byType(CntDataRow),
        matching: find.byWidgetPredicate((w) => w is CntPressable),
      );
      expect(rows, findsWidgets);
      for (final row in tester.widgetList<CntPressable>(rows)) {
        expect(row.pressedScale, CntPressable.pressScale);
      }
    });

    testWidgets('a cor é imediata', (tester) async {
      await show(
        tester,
        CntPressable(onTap: () {}, child: const SizedBox.square(dimension: 48)),
      );
      final target = find.byType(CntPressable);
      final press = await tester.press(target);
      await tester.pump(kPressTimeout);
      final c = tester.element(target).cnt;
      final colors = <Color>[];
      for (final paint in tester.renderObjectList<RenderCustomPaint>(
        find.descendant(of: target, matching: find.byType(CustomPaint)),
      )) {
        paint.foregroundPainter?.paint(_Colors(colors), paint.size);
      }
      expect(
        colors.map((color) => color.toARGB32()),
        contains(c.pressed.toARGB32()),
      );
      await press.up();
      await tester.pumpAndSettle();
    });
  });

  for (final reduced in [true, false]) {
    testWidgets('A cor dos botões, movimento reduzido: $reduced', (
      tester,
    ) async {
      await show(
        tester,
        Row(
          children: [
            CntButton(label: 'Registrar', onPressed: () {}),
            CntIconButton(
              icon: CntIcons.close,
              tooltip: 'Fechar',
              onPressed: () {},
            ),
          ],
        ),
        reduced: reduced,
      );
      for (final type in [CntButton, CntIconButton]) {
        final button = find.byType(type);
        final surface = tester.widget<Material>(
          find.descendant(of: button, matching: find.byType(Material)).first,
        );
        expect(surface.animationDuration, reduced ? Duration.zero : instant);
      }
    });
  }

  test('O tema da densidade leva o movimento aos botões do Material', () {
    for (final (motion, time) in [
      (CntMotion.reduced, Duration.zero),
      (CntMotion.regular, instant),
    ]) {
      final theme = CntTheme.withDensity(
        CntTheme.dark(),
        compact: false,
        motion: motion,
      );
      expect(theme.textButtonTheme.style!.animationDuration, time);
      expect(theme.filledButtonTheme.style!.animationDuration, time);
    }
  });

  group('Sangria', () {
    const bleed = EdgeInsets.symmetric(horizontal: CntSpace.x3);
    final child = CntPressable(
      onTap: () {},
      bleed: bleed,
      borderRadius: CntRadius.tags,
      child: const SizedBox(width: 200, height: 48),
    );

    for (final dark in [true, false]) {
      testWidgets('não muda o layout nem o toque, escuro: $dark', (
        tester,
      ) async {
        await show(tester, child, dark: dark);
        final target = find.byType(CntPressable);
        final rect = tester.getRect(target);
        expect(rect.size, const Size(200, 48));
        final mouse = await breathMouse(tester);
        await mouse.moveTo(rect.centerLeft - const Offset(4, 0));
        await tester.pump(instant);
        expect(veilBox(tester.element(target)), isNull);
        await mouse.moveTo(rect.center);
        await tester.pump();
        await tester.pump(instant);
        expect(veilBox(tester.element(target)), bleed.inflateRect(rect));
      });
    }

    testWidgets('para na borda do card e no recorte', (tester) async {
      final mouse = await breathMouse(tester);
      for (final around in <Widget Function(Widget)>[
        (child) => CntCardSurface(
          padding: const EdgeInsets.all(CntSpace.x1),
          child: child,
        ),
        (child) => ClipRect(
          child: Padding(
            padding: const EdgeInsets.all(CntSpace.x1),
            child: child,
          ),
        ),
      ]) {
        await show(tester, SizedBox(width: 208, child: around(child)));
        final target = find.byType(CntPressable);
        final rect = tester.getRect(target);
        await mouse.moveTo(rect.center);
        await tester.pump();
        await tester.pump(instant);
        final veil = veilBox(tester.element(target))!;
        expect(rect.left - veil.left, closeTo(CntSpace.x1, .01));
        await mouse.moveTo(Offset.zero);
        await tester.pumpAndSettle();
      }
    });

    testWidgets('o anel de foco usa a mesma caixa', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await show(
        tester,
        CntPressable(
          focusNode: node,
          focusInset: true,
          onTap: () {},
          bleed: bleed,
          borderRadius: CntRadius.tags,
          child: const SizedBox(width: 200, height: 48),
        ),
      );
      await breathMouse(tester);
      node.requestFocus();
      await tester.pump();
      final paint = tester
          .renderObjectList<RenderCustomPaint>(
            find.descendant(
              of: find.byType(CntFocusRing),
              matching: find.byType(CustomPaint),
            ),
          )
          .firstWhere((p) => p.foregroundPainter is CntFocusRingPainter);
      final boxes = _Boxes();
      paint.foregroundPainter!.paint(boxes, paint.size);
      expect(
        boxes.found.single,
        bleed.inflateRect(Offset.zero & paint.size).deflate(1),
      );
    });

    testWidgets('a linha escolhida usa a caixa do realce', (tester) async {
      await show(
        tester,
        CntDataRow(selected: true, onTap: () {}, child: const Text('ALFA3')),
      );
      final row = find.byType(CntDataRow);
      final paint = tester.renderObject<RenderCustomPaint>(
        find.descendant(of: row, matching: find.byType(CustomPaint)).first,
      );
      final boxes = _Boxes();
      paint.painter!.paint(boxes, paint.size);
      expect(boxes.found.first, bleed.inflateRect(Offset.zero & paint.size));
    });

    testWidgets('a linha da contribuição tem 8 px de respiro', (tester) async {
      await show(
        tester,
        const CatalogScope(
          child: CntContribution(
            parts: [
              CntContributionPart('Ações BR', 100),
              CntContributionPart('FIIs', 60),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final name = find.text('Ações BR');
      final mouse = await breathMouse(tester);
      await mouse.moveTo(tester.getCenter(name));
      await tester.pump();
      await tester.pump(instant);
      final hover = tester.element(name).cnt.hover;
      final veil = find.byWidgetPredicate(
        (w) =>
            w is DecoratedBox &&
            w.decoration is BoxDecoration &&
            (w.decoration as BoxDecoration).color == hover,
      );
      expect(
        tester.getRect(name).left - tester.getRect(veil).left,
        closeTo(CntSpace.x2, .01),
      );
    });
  });

  group('Respiro acima e abaixo', () {
    for (final compact in [false, true]) {
      final theme = CntTheme.withDensity(CntTheme.dark(), compact: compact);

      testWidgets('item de menu, compacta: $compact', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: CntActionMenu<int>(
                label: 'Mais ações',
                actions: const {1: 'Editar', 2: 'Excluir'},
                onSelected: (_) {},
              ),
            ),
          ),
        );
        await tester.tap(find.byType(CntActionMenu<int>));
        await tester.pumpAndSettle();
        final mouse = await breathMouse(tester);
        final row = find.ancestor(
          of: find.text('Editar'),
          matching: find.byType(CntPressable),
        );
        final at = (await breathOf(tester, mouse, tester.element(row)))!;
        expect(at.top, greaterThanOrEqualTo(CntSpace.x2));
        expect(at.bottom, greaterThanOrEqualTo(CntSpace.x2));
      });

      testWidgets('linhas de gráfico, compacta: $compact', (tester) async {
        tester.view
          ..physicalSize = const Size(700, 900)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final mouse = await breathMouse(tester);
        for (final width in [300.0, 660.0]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: CatalogScope(
                compact: compact,
                child: Scaffold(
                  body: Center(
                    child: SizedBox(
                      width: width,
                      child: const Column(
                        children: [
                          CntContribution(
                            parts: [
                              CntContributionPart('Ações BR', 100),
                              CntContributionPart('FIIs', 60),
                            ],
                          ),
                          CntDriftChart(
                            title: 'Desvio',
                            items: [
                              CntDriftItem(
                                label: 'Stocks',
                                current: 34,
                                target: 25,
                              ),
                              CntDriftItem(
                                label: 'Cripto',
                                current: 5,
                                target: 14,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          for (final name in ['Ações BR', 'Stocks']) {
            await mouse.moveTo(tester.getCenter(find.text(name)));
            await tester.pump();
            await tester.pump(instant);
            final hover = tester.element(find.text(name)).cnt.hover;
            final veil = tester.getRect(
              find.byWidgetPredicate(
                (w) =>
                    w is DecoratedBox &&
                    w.decoration is BoxDecoration &&
                    (w.decoration as BoxDecoration).color == hover,
              ),
            );
            for (final text in find.byType(RichText).evaluate()) {
              final box = tester.getRect(
                find.byElementPredicate((element) => element == text),
              );
              if (!veil.contains(box.center)) continue;
              final above = box.top - veil.top,
                  below = veil.bottom - box.bottom;
              expect(above, greaterThanOrEqualTo(CntSpace.x2 - .01));
              expect(below, greaterThanOrEqualTo(CntSpace.x2 - .01));
            }
          }
        }
      });

      testWidgets('linha da Tabela, compacta: $compact', (tester) async {
        for (final scale in [1.0, 1.5]) {
          late double extent, line;
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                child: Builder(
                  builder: (context) {
                    extent = CntDataGrid.rowExtent(context);
                    return Center(
                      child: Text('ALFA3', style: CntDataGrid.style(context)),
                    );
                  },
                ),
              ),
            ),
          );
          line = tester.getSize(find.text('ALFA3')).height;
          final free = extent - math.max(line, CntSize.logoXs);
          // O parágrafo arredonda a altura para o pixel de cima.
          expect(free, greaterThanOrEqualTo(2 * CntSpace.x2 - 1));
        }
      });
    }
  });

  group('Seta da linha', () {
    for (final width in [390.0, 1366.0, 1440.0, 1920.0]) {
      testWidgets('maiores altas: percentual na linha do código a $width', (
        tester,
      ) async {
        tester.view
          ..physicalSize = Size(width, 6000)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final story = screenStories.singleWhere(
          (story) => story.name == 'Visão geral, tela',
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: CntTheme.dark(),
            home: CatalogScope(
              child: Scaffold(
                body: Builder(builder: story.states.first.builder),
              ),
            ),
          ),
        );
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 300));
        }
        final row = find
            .ancestor(
              of: find.textContaining('+1,20%', findRichText: true),
              matching: find.byType(CntDataRow),
            )
            .first;
        double middle(String text) => tester
            .getCenter(
              find
                  .descendant(
                    of: row,
                    matching: find.textContaining(text, findRichText: true),
                  )
                  .first,
            )
            .dy;
        expect(middle('+1,20%'), closeTo(middle('ABCD3'), 6));
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
    }

    final arrow = find.byIcon(LucideIcons.chevronRight);

    testWidgets('tem lugar reservado, e o cabeçalho acompanha', (tester) async {
      await show(
        tester,
        Column(
          children: [
            const CntTableHeader(
              arrow: true,
              child: Align(
                alignment: Alignment.centerRight,
                child: Text('Valor'),
              ),
            ),
            CntDataRow(
              onTap: () {},
              child: const Align(
                alignment: Alignment.centerRight,
                child: Text('10,00'),
              ),
            ),
          ],
        ),
      );
      final value = tester.getRect(find.text('10,00'));
      expect(value.right, closeTo(tester.getRect(find.text('Valor')).right, 1));
      expect(tester.getRect(arrow).left - value.right, CntSpace.x2);
      final row = find.byType(CntDataRow);
      final mouse = await breathMouse(tester);
      await mouse.moveTo(tester.getCenter(row));
      // Só a opacidade muda: nenhum objeto da linha volta ao layout.
      await tester.pump(Duration.zero, EnginePhase.build);
      final dirty = <RenderObject>[];
      void visit(RenderObject object) {
        if (object.debugNeedsLayout) dirty.add(object);
        object.visitChildren(visit);
      }

      visit(tester.renderObject(row));
      expect(dirty, isEmpty);
      await tester.pumpAndSettle();
      expect(tester.getRect(find.text('10,00')), value);
      final veil = veilBox(
        tester.element(
          find.descendant(of: row, matching: find.byType(CntPressable)),
        ),
      )!;
      expect(veil.right - tester.getRect(arrow).right, CntSpace.x3);
    });

    testWidgets('não aparece na linha com seta própria', (tester) async {
      await show(
        tester,
        CntDataRow(
          onTap: () {},
          arrow: false,
          child: const CntIcon(CntIcons.expand),
        ),
      );
      expect(arrow, findsOneWidget);
    });
  });
}

/// As cores pintadas.
class _Colors implements Canvas {
  _Colors(this.found);
  final List<Color> found;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    for (final value in invocation.positionalArguments) {
      if (value is Paint) found.add(value.color);
    }
  }
}

/// As caixas pintadas.
class _Boxes implements Canvas {
  final found = <Rect>[];

  @override
  dynamic noSuchMethod(Invocation invocation) {
    switch (invocation.positionalArguments.firstOrNull) {
      case final Rect rect:
        found.add(rect);
      case final RRect rect:
        found.add(rect.outerRect);
      case final RSuperellipse shape:
        found.add(shape.outerRect);
    }
  }
}
