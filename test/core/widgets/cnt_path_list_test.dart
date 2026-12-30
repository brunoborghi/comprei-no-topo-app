import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_path_list.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';

void main() {
  const tops = (text: '2 compras em travessia', target: CntPathTarget.tops);
  const asset = (
    text: 'ITSA4 é 34% da carteira',
    target: CntPathTarget.asset('ITSA4'),
  );
  final opened = <CntPathTarget>[];
  setUp(opened.clear);

  Future<void> show(
    WidgetTester tester,
    Widget child, {
    bool opener = true,
  }) async {
    final privacy = await testPrivacy();
    addTearDown(privacy.close);
    await tester.pumpWidget(
      cntApp(
        opener ? CntPathOpener(onOpen: opened.add, child: child) : child,
        privacy: privacy,
      ),
    );
  }

  testWidgets('cada linha abre o seu destino', (tester) async {
    await show(tester, const CntPathList([tops, asset]));
    expect(find.text('Caminhos'), findsOneWidget);
    for (final path in [tops, asset]) {
      await tester.tap(find.text(path.text));
    }
    expect(opened, [tops.target, asset.target]);
  });

  testWidgets('sem o opener, só fica o caminho na mesma tela', (tester) async {
    var here = 0;
    await show(
      tester,
      CntPathList([
        tops,
        (text: 'Aqui', target: CntPathTarget.here(() => here++)),
      ]),
      opener: false,
    );
    expect(find.text(tops.text), findsNothing);
    await tester.tap(find.text('Aqui'));
    expect(here, 1);
  });

  testWidgets('vazia ou sem como abrir, não ocupa espaço', (tester) async {
    for (final paths in <List<CntPath>>[
      const [],
      const [tops],
    ]) {
      await show(tester, CntPathList(paths), opener: false);
      expect(tester.getSize(find.byType(CntPathList)), Size.zero);
      final context = tester.element(find.byType(CntPathList));
      expect(CntPathList.optional(context, paths), isNull);
    }
    await show(tester, const CntPathList([tops]));
    final context = tester.element(find.byType(CntPathList));
    expect(CntPathList.optional(context, const [tops]), isNotNull);
  });

  testWidgets('mostra os três primeiros, com alvo de toque inteiro', (
    tester,
  ) async {
    await show(
      tester,
      CntPathList([
        for (var i = 1; i <= 4; i++) (text: 'Item $i', target: tops.target),
      ]),
    );
    expect(find.text('Item 3'), findsOneWidget);
    expect(find.text('Item 4'), findsNothing);
    for (final target in tester.widgetList(find.byType(CntPressable))) {
      expect(
        tester.getSize(find.byWidget(target)).height,
        greaterThanOrEqualTo(CntSize.touch),
      );
    }
  });

  testWidgets('título é cabeçalho e linha é botão', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(tester, const CntPathList([tops], title: 'Próximos passos'));
    expect(
      tester.getSemantics(find.text('Próximos passos')),
      isSemantics(isHeader: true),
    );
    expect(
      tester.getSemantics(find.text(tops.text)),
      isSemantics(label: tops.text, isButton: true, hasTapAction: true),
    );
    semantics.dispose();
  });
}
