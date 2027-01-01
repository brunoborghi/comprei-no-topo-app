import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_issues.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/issues_surfaces.dart';
import 'package:comprei_no_topo_app/widgetbook/portfolio_issues_preview.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/arrange_app.dart';
import '../../support/cume_widths.dart';

const _review = 'A conferir',
    _updates = 'Atualizações automáticas',
    _history = 'Histórico de rentabilidade';

ScreenLayout _mine({
  List<String> order = const [
    IssuesBlock.history,
    IssuesBlock.updates,
    IssuesBlock.review,
  ],
  Set<String> hidden = const {},
  Map<String, CntSpan> spans = const {},
}) => ScreenLayout(order: order, hidden: hidden, spans: spans, side: const {});

void main() {
  Offset at(WidgetTester tester, String title) =>
      tester.getTopLeft(find.text(title));

  testWidgets(
    'padrão: conferências ao lado das atualizações, histórico abaixo',
    (tester) async {
      await showArranged(tester, const CatalogIssues());
      expect(
        at(tester, _updates).dx,
        greaterThan(at(tester, _review).dx + 600),
      );
      expect(at(tester, _history).dx, lessThan(at(tester, _updates).dx));
      expect(at(tester, _history).dy, greaterThan(at(tester, _updates).dy));
      await showArranged(
        tester,
        const CatalogIssues(key: ValueKey(1)),
        size: const Size(1024, 2400),
      );
      expect(at(tester, _updates).dy, greaterThan(at(tester, _review).dy));
      expect(at(tester, _history).dy, greaterThan(at(tester, _updates).dy));
    },
  );

  testWidgets('só as três seções se movem; os itens são uma sequência', (
    tester,
  ) async {
    final app = await showArranged(tester, const CatalogIssues());
    final items = [
      for (final kind in IssueKind.values)
        if (find.text(kind.title).evaluate().isNotEmpty) kind.title,
    ];
    expect(items.length, greaterThan(1));
    List<String> order() =>
        [...items]
          ..sort((a, b) => at(tester, a).dy.compareTo(at(tester, b).dy));
    final before = order();
    await startArranging(tester, app);
    expect(find.byTooltip(RegExp('^Opções de ')), findsNWidgets(3));
    for (final title in [_review, _updates, _history]) {
      expect(find.byTooltip('Opções de $title'), findsOneWidget);
    }
    await chooseOption(tester, _updates, 'Mover para a área principal');
    await chooseOption(tester, _updates, 'Mover para o início');
    await tapShown(tester, find.text('Concluir'));
    expect(at(tester, _updates).dy, lessThan(at(tester, _review).dy));
    expect(
      order().where((title) => before.contains(title)).toSet(),
      before.toSet(),
    );
    final saved = app.layouts.state.read('pendencias', CntLayoutForm.large)!;
    expect(saved.order.first, IssuesBlock.updates);
    expect(saved.side, isEmpty);
  });

  testWidgets('um aviso aberto continua aberto depois de mover a seção', (
    tester,
  ) async {
    final app = await showArranged(tester, const CatalogIssues());
    final step = find.text(IssueKind.sourceDivergence.step);
    expect(step, findsNothing);
    await tapShown(tester, find.text(IssueKind.sourceDivergence.title));
    expect(step, findsOneWidget);
    await startArranging(tester, app);
    await chooseOption(tester, _updates, 'Mover para a área principal');
    await tapShown(tester, find.text('Concluir'));
    expect(step, findsOneWidget);
  });

  testWidgets('todos ocultos: a frase de abertura fica, e restaurar volta', (
    tester,
  ) async {
    final app = await showArranged(
      tester,
      const CatalogIssues(),
      mine: {
        'pendencias': _mine(
          hidden: {
            IssuesBlock.review,
            IssuesBlock.updates,
            IssuesBlock.history,
          },
        ),
      },
    );
    expect(find.byType(CntLeadLine), findsOneWidget);
    expect(find.text('Todos os blocos estão ocultos'), findsOneWidget);
    await tapShown(tester, find.text('Restaurar padrão'));
    expect(
      app.layouts.state.document.forms.keys,
      isNot(contains(CntLayoutForm.large)),
    );
    expect(find.text(_review), findsOneWidget);
  });

  testWidgets('teclado: ergue, move, devolve e solta', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = await showArranged(
      tester,
      const CatalogIssues(),
      size: const Size(1024, 1400),
    );
    await startArranging(tester, app);
    Future<void> key(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    double y(String title) =>
        tester.getTopLeft(find.byTooltip('Opções de $title')).dy;
    await focusHandle(tester, _review);
    await key(LogicalKeyboardKey.space);
    await key(LogicalKeyboardKey.arrowDown);
    expect(y(_updates), lessThan(y(_review)));
    await key(LogicalKeyboardKey.escape);
    expect(y(_review), lessThan(y(_updates)));
    expect(find.byType(CntArrangeBar), findsOneWidget);
    await key(LogicalKeyboardKey.space);
    await key(LogicalKeyboardKey.arrowDown);
    await key(LogicalKeyboardKey.enter);
    await tapShown(tester, find.text('Concluir'));
    expect(app.layouts.state.read('pendencias', CntLayoutForm.large)!.order, [
      IssuesBlock.updates,
      IssuesBlock.review,
      IssuesBlock.history,
    ]);
    semantics.dispose();
  });

  testWidgets('no celular, segurar o título abre o modo', (tester) async {
    final app = await showArranged(
      tester,
      const CatalogIssues(),
      size: const Size(390, 844),
    );
    await tester.ensureVisible(find.text(_updates));
    await tester.pumpAndSettle();
    final finger = await tester.startGesture(
      tester.getCenter(find.text(_updates)),
    );
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pump();
    expect(find.byType(CntArrangeBar), findsOneWidget);
    await finger.up();
    await tester.pumpAndSettle();
    await chooseOption(tester, _updates, 'Mover para o início');
    await tapShown(tester, find.text('Concluir'));
    expect(app.layouts.state.document.forms.keys, [CntLayoutForm.phone]);
    expect(tester.takeException(), isNull);
  });

  for (final (name, mine) in [
    ('na ordem inversa', _mine()),
    (
      'em meia largura',
      _mine(
        order: const [
          IssuesBlock.review,
          IssuesBlock.updates,
          IssuesBlock.history,
        ],
        spans: {
          IssuesBlock.review: CntSpan.half,
          IssuesBlock.updates: CntSpan.half,
        },
      ),
    ),
    ('sem as conferências', _mine(hidden: {IssuesBlock.review})),
  ]) {
    testCume(
      'Pendências organizada, $name',
      height: 2400,
      build: (_) => arrangeScope(
        mine: {'pendencias': mine},
        child: const CatalogIssues(),
      ),
    );
  }
}
