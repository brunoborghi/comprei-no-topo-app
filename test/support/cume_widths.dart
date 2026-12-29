import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_data_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'cnt_app.dart';

/// As seis larguras em que toda tela é conferida.
const cumeWidths = [390.0, 768.0, 1200.0, 1440.0, 1920.0, 2560.0];

/// Janela, tamanho do texto, tema e valores ocultos.
typedef CumeCase = ({double width, double scale, bool dark, bool masked});

/// Os 32 casos de uma tela: as seis larguras, mais 1920 a 150% e 2560 a 200%,
/// nos dois temas, com e sem valores ocultos.
final cumeCases = <CumeCase>[
  for (final (width, scale) in [
    for (final width in cumeWidths) (width, 1.0),
    (1920.0, 1.5),
    (2560.0, 2.0),
  ])
    for (final dark in [true, false])
      for (final masked in [false, true])
        (width: width, scale: scale, dark: dark, masked: masked),
];

/// A página fica ao lado da barra lateral, como no app.
const _page = ValueKey('cume-página');

/// Confere uma tela nos [cumeCases]. [build] devolve a página com os próprios
/// provedores. O tema, a janela e os valores ocultos vêm daqui. [settle] espera o
/// que a tela precisa. Sem ele, passam dois segundos.
void testCume(
  String screen, {
  required Widget Function(CumeCase at) build,
  Future<void> Function(WidgetTester tester)? settle,
  double height = 1000,
}) {
  for (final at in cumeCases) {
    testWidgets(
      '$screen · ${at.width.toInt()}, texto ${at.scale}, '
      '${at.dark ? 'escuro' : 'claro'}${at.masked ? ', valores ocultos' : ''}',
      (tester) async {
        await showCume(tester, build(at), at, height: height);
        await (settle?.call(tester) ?? tester.pump(const Duration(seconds: 2)));
        expect(tester.takeException(), isNull, reason: 'Sem estouro');
        expect(cumeProblems(tester, at), isEmpty);
      },
    );
  }
}

/// Uma área que ainda não tem tela conferida.
void cumePending(String screen, {required int wave}) => test(
  '$screen nas seis larguras',
  () {},
  skip:
      'Entra com a onda $wave de cume-todas-as-telas, que liga `fill` e troca '
      'esta linha por testCume.',
);

Future<void> showCume(
  WidgetTester tester,
  Widget page,
  CumeCase at, {
  double height = 1000,
}) async {
  final size = Size(at.width, height);
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final privacy = await testPrivacy();
  addTearDown(privacy.close);
  await privacy.setMasked(at.masked);
  await tester.pumpWidget(
    BlocProvider<PrivacyCubit>.value(
      value: privacy,
      child: MaterialApp(
        theme: at.dark ? CntTheme.dark() : CntTheme.light(),
        builder: (context, app) => MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(at.scale),
            disableAnimations: true,
          ),
          child: app!,
        ),
        home: Scaffold(
          body: Row(
            children: [
              SizedBox(
                width: switch (at.width) {
                  >= 1200 => CntSize.sidebar,
                  >= 768 => CntSize.sidebarRail,
                  _ => 0,
                },
              ),
              Expanded(key: _page, child: page),
            ],
          ),
        ),
      ),
    ),
  );
}

/// O que a tela aberta descumpre: algum bloco chega à margem direita, nenhum
/// passa dela e a prosa para em [CntSize.readingMax]. Vazio, está tudo certo.
List<String> cumeProblems(WidgetTester tester, CumeCase at) {
  final page = find.byKey(_page);
  final edge = tester.getRect(page).right - CntPageScaffold.marginFor(at.width);
  Finder inside(bool Function(Widget) test) =>
      find.descendant(of: page, matching: find.byWidgetPredicate(test));
  final blocks = [
    for (final element in inside(
      (w) => w is CntCardSurface || w is CntDataGrid || w is CntMetricGrid,
    ).evaluate())
      tester.getRect(find.byElementPredicate((e) => e == element)).right,
  ];
  final last = blocks.fold(0.0, (a, b) => a > b ? a : b);
  final prose = {
    for (final element in inside((w) => w is RichText).evaluate())
      if (element.renderObject case final RenderParagraph paragraph
          when paragraph.hasSize &&
              paragraph.text.toPlainText().length >= 80 &&
              paragraph.textSize.width > CntSize.readingMax)
        paragraph.text.toPlainText(),
  };
  return [
    if (blocks.isEmpty)
      'nenhum card, grade ou tabela na tela'
    else if (last < edge - 1)
      'o conteúdo para em ${last.round()} e a margem direita está em '
          '${edge.round()}'
    else if (last > edge + 1)
      'o conteúdo passa da margem direita: ${last.round()} de ${edge.round()}',
    for (final text in prose)
      'prosa com mais de ${CntSize.readingMax.round()}: $text',
  ];
}
