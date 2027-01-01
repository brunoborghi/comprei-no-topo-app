import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_handle.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_choice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_step_heading.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/explore_fire_tax_surfaces.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/imposto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/arrange_page.dart';
import '../../support/cume_widths.dart';

final _checks = find.byWidgetPredicate(
  (w) => w is CntCheckbox && w.label.startsWith('Conferido, '),
);

final _ledger = find.byWidgetPredicate((w) => '${w.runtimeType}' == '_Ledger');

void main() {
  Map<String, ScreenLayout> mine({
    List<String>? order,
    Set<String> hidden = const {},
  }) => {taxSurface.id: arrangement(taxSurface, order: order, hidden: hidden)};

  testWidgets('a conferência em andamento não se perde ao mover um bloco', (
    tester,
  ) async {
    final page = ArrangedPage(tester);
    await page.show(const TaxStory(), height: 7000);
    // Outra seção, com um item conferido e um aberto.
    await page.tap(find.text('Rendimentos'));
    await page.tap(_checks.first);
    final progress = find.textContaining('itens conferidos');
    final text = tester.widget<Text>(progress).data;
    expect(text, startsWith('1 de '));
    final tabs = find.byWidgetPredicate((w) => w is CntUnderlineTabs<int>);
    int tab() => tester.widget<CntUnderlineTabs<int>>(tabs).selected;
    final chosen = tab();
    final ledger = tester.state(_ledger);

    void unchanged(String after) {
      expect(tester.widget<Text>(progress).data, text, reason: after);
      expect(tab(), chosen, reason: after);
      expect(
        tester.widget<CntCheckbox>(_checks.first).value,
        isTrue,
        reason: after,
      );
      expect(tester.state(_ledger), same(ledger), reason: after);
    }

    await page.start();
    unchanged('entrar no modo');
    await page.menu('Período', 'Mover para baixo');
    unchanged('mover o período');
    await page.menu('Recursos da Receita', 'Mover para o início');
    unchanged('mover os recursos');
    await page.menu('Passos da declaração', 'Mover para o início');
    unchanged('mover os passos');
    await page.menu('Recursos da Receita', 'Ocultar');
    unchanged('ocultar os recursos');
    await page.conclude();
    unchanged('concluir');
    expect(page.top(TaxBlock.steps), lessThan(page.top(TaxBlock.period)));
    final saved = page.saved(taxSurface)!.order;
    expect(
      saved.indexOf(TaxBlock.steps),
      lessThan(saved.indexOf(TaxBlock.period)),
    );
    expect(page.saved(taxSurface)!.hidden, {TaxBlock.resources});
    expect(tester.takeException(), isNull);
  });

  testWidgets('com os caminhos abaixo dos passos, o mês escolhido fica e o '
      'caminho leva ao mês da guia', (tester) async {
    final page = ArrangedPage(tester);
    await page.show(const TaxStory(), height: 7000);
    await page.tap(find.bySemanticsLabel(RegExp('^Novembro')).first);
    final path = find.text('Dezembro tem DARF a pagar');
    expect(path, findsOneWidget);
    await page.start();
    await page.menu('Caminhos', 'Mover para baixo');
    await page.conclude();
    expect(page.top(TaxBlock.steps), lessThan(page.top(TaxBlock.paths)));
    await page.tap(path);
    // Com a guia à vista, não há aonde levar.
    expect(path, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cancelar e a janela menor também mantêm a conferência', (
    tester,
  ) async {
    final page = ArrangedPage(
      tester,
      mine: mine(order: const ['steps', 'period', 'paths', 'resources']),
    );
    await page.show(const TaxStory(), height: 7000);
    await page.tap(_checks.first);
    await page.start();
    await page.menu('Período', 'Mover para o início');
    page.hub.state.host!.cancel();
    await page.settle();
    expect(find.textContaining('1 de '), findsWidgets);
    await page.show(const TaxStory(), width: 390, height: 9000);
    expect(tester.widget<CntCheckbox>(_checks.first).value, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('os três passos ficam juntos, em sequência e sem alça própria', (
    tester,
  ) async {
    final page = ArrangedPage(tester);
    await page.show(const TaxStory(), height: 7000);
    await page.start();
    for (final spec in taxSurface.specs) {
      expect(
        find.byTooltip('Opções de ${spec.title}'),
        find.byKey(ValueKey(spec.id)).evaluate().isEmpty
            ? findsNothing
            : findsOneWidget,
      );
    }
    final steps = find.byKey(const ValueKey(TaxBlock.steps));
    expect(
      find.descendant(of: steps, matching: find.byType(CntArrangeHandle)),
      findsOneWidget,
    );
    await page.tap(find.byTooltip('Opções de Passos da declaração'));
    expect(find.text('Ocultar'), findsNothing);
    expect(find.text('Meia'), findsNothing);
  });

  testWidgets('o arranjo guardado muda a ordem no computador e no celular', (
    tester,
  ) async {
    const order = ['resources', 'steps', 'paths', 'period'];
    final page = ArrangedPage(tester, mine: mine(order: order));
    for (final width in [390.0, 1440.0]) {
      await page.show(const TaxStory(), width: width, height: 9000);
      final tops = page.tops(order);
      expect(tops.length, greaterThan(2), reason: '$width');
      expect(tops, [...tops]..sort(), reason: '$width');
      expect(tester.takeException(), isNull, reason: '$width');
    }
  });

  testWidgets('o aviso da Receita só recua logo depois dos passos', (
    tester,
  ) async {
    for (final (order, indented) in [
      (['period', 'paths', 'steps', 'resources'], true),
      (['steps', 'period', 'paths', 'resources'], false),
      (['resources', 'period', 'paths', 'steps'], false),
    ]) {
      final page = ArrangedPage(tester, mine: mine(order: order));
      await page.show(const TaxStory(), height: 7000);
      final block = find.byKey(const ValueKey(TaxBlock.resources));
      final notice = find.descendant(
        of: block,
        matching: find.byType(CntNotice),
      );
      final recess = tester.getTopLeft(notice).dx - tester.getTopLeft(block).dx;
      expect(
        recess,
        indented ? CntStepHeading.indentOf(tester.element(notice)) : 0,
        reason: '$order',
      );
    }
  });

  testWidgets('tudo o que se oculta, oculto: os passos continuam', (
    tester,
  ) async {
    final page = ArrangedPage(
      tester,
      mine: mine(hidden: const {'period', 'paths', 'resources'}),
    );
    await page.show(const TaxStory(), height: 7000);
    expect(find.byKey(const ValueKey(TaxBlock.steps)), findsOneWidget);
    expect(find.textContaining('blocos ocultos'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('valores ocultos', () {
    final notice = find.text('Valores ocultos');

    testWidgets('no padrão, o aviso segue abaixo do período', (tester) async {
      final page = ArrangedPage(tester);
      await page.show(const TaxStory(), height: 7000, masked: true);
      final top = tester.getTopLeft(notice).dy;
      expect(top, greaterThan(page.top(TaxBlock.period)));
      expect(top, lessThan(tester.getTopLeft(_checks.first).dy));
    });

    testWidgets('num arranjo próprio, ele vem antes dos blocos', (
      tester,
    ) async {
      final page = ArrangedPage(
        tester,
        mine: mine(order: const ['steps', 'period', 'paths', 'resources']),
      );
      await page.show(const TaxStory(), height: 7000, masked: true);
      expect(notice, findsOneWidget);
      expect(tester.getTopLeft(notice).dy, lessThan(page.top(TaxBlock.steps)));
      await page.start();
      expect(tester.takeException(), isNull);
      expect(
        find.textContaining(RegExp(r'R\$\s?\d'), findRichText: true),
        findsNothing,
      );
    });
  });

  testWidgets('a falha ao trocar de ano não some com os blocos ocultos', (
    tester,
  ) async {
    final page = ArrangedPage(
      tester,
      mine: mine(hidden: const {'period', 'paths', 'resources'}),
    );
    await page.show(
      const TaxStory(state: TaxStoryState.yearFailed),
      height: 1000,
    );
    expect(find.byType(CntLoadFailure), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final (label, order, spans) in const [
    (
      'meia',
      ['period', 'resources', 'steps', 'paths'],
      {'period': CntSpan.half, 'resources': CntSpan.half},
    ),
    (
      'um e dois terços',
      ['period', 'resources', 'steps', 'paths'],
      {'period': CntSpan.third, 'resources': CntSpan.twoThirds},
    ),
    (
      'dois e um terço',
      ['period', 'resources', 'steps', 'paths'],
      {'period': CntSpan.twoThirds, 'resources': CntSpan.third},
    ),
  ]) {
    testWidgets('$label cabe nas seis larguras', (tester) async {
      final page = ArrangedPage(
        tester,
        mine: {
          taxSurface.id: arrangement(taxSurface, order: order, spans: spans),
        },
      );
      for (final (width, scale) in [
        for (final width in cumeWidths) (width, 1.0),
        (1440.0, 1.5),
        (1920.0, 1.5),
        (2560.0, 2.0),
      ]) {
        for (final (dark, masked) in [(true, false), (false, true)]) {
          await page.show(
            const TaxStory(),
            width: width,
            height: 9000,
            scale: scale,
            dark: dark,
            masked: masked,
          );
          expect(
            tester.takeException(),
            isNull,
            reason: '$width, texto $scale',
          );
        }
      }
    });
  }

  testWidgets('o modo Organizar cabe nas seis larguras', (tester) async {
    final page = ArrangedPage(tester);
    for (final width in cumeWidths) {
      await page.show(const TaxStory(), width: width, height: 1000);
      await page.start();
      expect(find.byType(CntArrangeBar), findsOneWidget, reason: '$width');
      expect(tester.takeException(), isNull, reason: '$width');
      page.hub.state.host!.cancel();
      await page.settle();
    }
  });
}
