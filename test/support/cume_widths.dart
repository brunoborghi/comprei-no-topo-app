import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_data_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stage.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/ativos.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/bussola_achados.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/bussola_carta.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/bussola_e_se.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/bussola_espelho.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/bussola_perguntas.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/entrada.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/explorar.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/imposto.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/independencia.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/mercado.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/moldura.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/panorama.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/proventos_extrato.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x_tese.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/registro.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/registro_antes.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/risco.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/travessia.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/visao_geral.dart';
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

/// Uma área que ainda não tem tela conferida. O CI recusa teste pulado, então este
/// confere que ela também não tem tela no catálogo: a onda que a entregar troca a
/// linha por [testCume].
void cumePending(String screen, {required int wave}) => test(
  '$screen ainda sem conferência nas seis larguras (onda $wave)',
  () => expect(
    _areas[wave],
    isEmpty,
    reason: 'A tela já está no catálogo. Troque cumePending por testCume.',
  ),
);

/// Onda de `cume-todas-as-telas` e as telas da área dela no catálogo.
const _areas = <int, List<ScreenStory>>{
  2: visaoGeralScreens,
  3: ativosScreens,
  4: raioXScreens,
  5: registroScreens,
  6: proventosExtratoScreens,
  7: riscoScreens,
  8: mercadoScreens,
  9: panoramaScreens,
  10: explorarScreens,
  11: independenciaScreens,
  12: impostoScreens,
  13: travessiaScreens,
  14: entradaScreens,
  15: molduraScreens,
  // A Bússola veio depois, em `jornada-de-ia`.
  16: [
    ...bussolaAchadosScreens,
    ...bussolaCartaScreens,
    ...bussolaPerguntasScreens,
    ...bussolaEspelhoScreens,
    ...bussolaESeScreens,
    ...raioXTeseScreens,
    ...registroAntesScreens,
  ],
};

Future<void> showCume(
  WidgetTester tester,
  Widget page,
  CumeCase at, {
  double height = 1000,
  bool still = true,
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
            disableAnimations: still,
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

/// A falha é tudo o que há na tela: título de página, no meio da área.
void expectPageFailure(WidgetTester tester, String reason) {
  expect(tester.takeException(), isNull, reason: reason);
  expect(
    tester.widget<CntStateLayout>(find.byType(CntStateLayout)).size,
    CntStateSize.page,
    reason: reason,
  );
  final page = tester.getRect(find.byType(CntPageScaffold));
  final title = find.text('Não foi possível carregar a carteira');
  final top = tester.getRect(title).top;
  final bottom = tester.getRect(find.text('Tentar de novo')).bottom;
  expect(top, greaterThan(page.height / 4), reason: reason);
  expect(bottom, lessThan(page.height * 3 / 4), reason: reason);
}

/// O que a tela aberta descumpre: algum bloco chega à margem direita, nenhum
/// passa dela e nenhum texto curto fica preso em [CntSize.readingMax]. Vazio,
/// está tudo certo.
List<String> cumeProblems(WidgetTester tester, CumeCase at) {
  final page = find.byKey(_page);
  final edge = tester.getRect(page).right - CntPageScaffold.marginFor(at.width);
  Finder inside(bool Function(Widget) test) =>
      find.descendant(of: page, matching: find.byWidgetPredicate(test));
  final blocks = [
    for (final element in inside(
      (w) =>
          w is CntCardSurface ||
          w is CntStage ||
          w is CntDataGrid ||
          w is CntMetricGrid,
    ).evaluate())
      tester.getRect(find.byElementPredicate((e) => e == element)).right,
  ];
  final last = blocks.fold(0.0, (a, b) => a > b ? a : b);
  // Aviso e texto de apoio usam a largura da área. Só a leitura longa, em corpo
  // de texto, para na largura de leitura.
  final body = tester.element(page).cntText.body.fontSize!;
  final prose = {
    for (final element in inside((w) => w is CntReadingWidth).evaluate())
      if ((element.widget as CntReadingWidth).child case final Widget child)
        if (child is CntNotice)
          child.message
        else if (child is Text && (child.style?.fontSize ?? body) < body)
          child.data ?? child.textSpan!.toPlainText(),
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
      'prosa curta presa em ${CntSize.readingMax.round()}: $text',
  ];
}
