// Capturas de todas as telas do catálogo, para a conferência do responsável
// (tarefa 16.7 de `cume-todas-as-telas`). Fora do conjunto padrão:
// flutter test test/widgetbook/cume_telas_capture.dart
//   --dart-define=CAPTURE_DIR=<pasta absoluta>
// Com `--dart-define=CAPTURE_ONLY=risco` sai só o que tiver o trecho no nome.
//
// Com `--dart-define=CAPTURE_FULL=true`, todos os estados saem em 2560, 1440 e
// 390, nos dois temas.
//
// 2560 nos dois temas, em todos os estados, e 1440 e 390 no escuro, só nas
// telas e abas prontas. A imagem cresce até o fim da página.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_scope.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/ativos.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/questions_copy.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/bussola_perguntas.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/entrada.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/moldura.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/risco.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screens.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _folder = String.fromEnvironment(
  'CAPTURE_DIR',
  defaultValue: 'build/cume-telas',
);
const _only = String.fromEnvironment('CAPTURE_ONLY');
const _full = bool.fromEnvironment('CAPTURE_FULL');

/// Pasta, nome da tela e rota de cada história. Sem rota, a tela fica fora da
/// moldura, ou a história já traz a dela (Visão geral e Pendências).
const _places = <String, (String, String, AppDestination?)>{
  'Visão geral, tela': ('visao-geral', 'visao-geral', null),
  'Bússola · Achados': ('bussola', 'bussola-achados', AppDestination.bussola),
  'Bússola · Carta': ('bussola', 'bussola-carta', AppDestination.bussola),
  'Bússola · Perguntas': (
    'bussola',
    'bussola-perguntas',
    AppDestination.bussola,
  ),
  'Bússola · Espelho': ('bussola', 'bussola-espelho', AppDestination.bussola),
  'Bússola · E se': ('bussola', 'bussola-e-se', AppDestination.bussola),
  'Raio-X: tese': ('raio-x', 'tese', null),
  'Raio-X: último balanço': ('raio-x', 'ultimo-balanco', null),
  'Antes de comprar': ('registro-e-produtos', 'antes-de-comprar', null),
  'Pendências, tela': ('pendencias', 'pendencias', null),
  'Meus ativos, tela': ('meus-ativos', 'meus-ativos', AppDestination.ativos),
  'Tabela de Meus ativos (a partir de 1200)': (
    'tabela',
    'tabela',
    AppDestination.ativos,
  ),
  'Raio-X': ('raio-x', 'raio-x', AppDestination.ativos),
  'Registro': ('registro-e-produtos', 'registro', null),
  'Produtos sem código': ('registro-e-produtos', 'produtos-sem-codigo', null),
  'Proventos · Análise': (
    'proventos',
    'proventos-analise',
    AppDestination.proventos,
  ),
  'Proventos · Mapa anual': (
    'proventos',
    'proventos-mapa-anual',
    AppDestination.proventos,
  ),
  'Extrato': ('extrato', 'extrato', AppDestination.extrato),
  'Risco e metas': ('risco-e-metas', 'risco-e-metas', AppDestination.risco),
  'Mercado': ('mercado', 'mercado', AppDestination.mercado),
  'Panorama, Notícias': (
    'panorama',
    'panorama-noticias',
    AppDestination.noticias,
  ),
  'Panorama, Boletim Focus': (
    'panorama',
    'panorama-focus',
    AppDestination.noticias,
  ),
  'Panorama, Indicadores e juros': (
    'panorama',
    'panorama-indicadores',
    AppDestination.noticias,
  ),
  'Panorama, Tesouro': (
    'panorama',
    'panorama-tesouro',
    AppDestination.noticias,
  ),
  'Panorama, Fluxo B3': (
    'panorama',
    'panorama-fluxo-b3',
    AppDestination.noticias,
  ),
  'Panorama, Calendário': (
    'panorama',
    'panorama-calendario',
    AppDestination.noticias,
  ),
  'Explorar: Buscar ativos': (
    'explorar',
    'explorar-buscar',
    AppDestination.explorar,
  ),
  'Explorar: Fundos imobiliários': (
    'explorar',
    'explorar-fundos',
    AppDestination.explorar,
  ),
  'Explorar: Comparador': (
    'explorar',
    'explorar-comparador',
    AppDestination.explorar,
  ),
  'Explorar: Alertas de preço': (
    'explorar',
    'explorar-alertas',
    AppDestination.explorar,
  ),
  'Avisos': ('avisos', 'avisos', null),
  'Avisos: sino': ('avisos', 'sino', null),
  'Avisos: notificações do aparelho': ('avisos', 'notificacoes', null),
  'Independência financeira': (
    'independencia-financeira',
    'independencia',
    AppDestination.fire,
  ),
  'Imposto de Renda': ('imposto-de-renda', 'imposto', AppDestination.ir),
  'Travessia': ('travessia', 'travessia', AppDestination.travessia),
  'Entrada e acesso': ('entrada-e-conta', 'entrada', null),
  'Conta': ('entrada-e-conta', 'conta', null),
  'Administração': ('moldura', 'administracao', AppDestination.administracao),
  'Arquivos da carteira': ('moldura', 'arquivos', null),
  'Extrato da previdência': ('moldura', 'extrato-da-previdencia', null),
  'Análise e resumo por IA': (
    'moldura',
    'textos-da-ia',
    AppDestination.noticias,
  ),
  'Plataforma, manutenção': ('moldura', 'manutencao', null),
  'Plataforma, recursos desligados': (
    'moldura',
    'recursos-desligados',
    AppDestination.visaoGeral,
  ),
  'Plataforma, importação pausada': ('moldura', 'importacao-pausada', null),
  'Barra de comandos': ('moldura', 'barra-de-comandos', null),
  'Página não encontrada': (
    'moldura',
    'pagina-nao-encontrada',
    AppDestination.visaoGeral,
  ),
};

/// Uma história fora do mapa sai numa pasta com o nome dela, sem moldura.
(String, String, AppDestination?) _placeOf(ScreenStory story) =>
    _places[story.name] ?? (_slug(story.name), _slug(story.name), null);

/// Além do primeiro estado, o que também conta como tela pronta.
const _tabs = {
  'Técnica',
  'Venda',
  'Previdência e outros',
  'Metas',
  'Topos',
  'Renda',
  'Hábitos',
  'Retrospectiva',
  'Quatro ativos',
  'Boas-vindas',
  'Acesso restrito',
  'Revisar',
  'Prévia',
};

typedef _Shot = ({
  String area,
  String screen,
  String state,
  WidgetBuilder build,
  AppDestination? at,
  bool masked,
  bool main,
  bool collapsed,
  List<String> taps,
});

_Shot _shot(
  String area,
  String screen,
  String state,
  WidgetBuilder build, {
  AppDestination? at,
  bool masked = false,
  bool main = true,
  bool collapsed = false,
  List<String> taps = const [],
}) => (
  area: area,
  screen: screen,
  state: state,
  build: build,
  at: at,
  masked: masked,
  main: main,
  collapsed: collapsed,
  taps: taps,
);

WidgetBuilder _story(List<ScreenStory> area, String screen, String state) =>
    area
        .singleWhere((story) => story.name == screen)
        .states
        .singleWhere((item) => item.name == state)
        .builder;

String _slug(String text) {
  const from = 'áàâãéêíóôõúüç', to = 'aaaaeeiooouuc';
  final plain = text.toLowerCase().split('').map((letter) {
    final at = from.indexOf(letter);
    return at < 0 ? letter : to[at];
  }).join();
  return plain
      .replaceAll(RegExp('[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-|-$'), '');
}

final _shots = <_Shot>[
  for (final story in screenStories)
    for (final (index, state) in story.states.indexed)
      _shot(
        _placeOf(story).$1,
        _placeOf(story).$2,
        switch (_slug(state.name)) {
          'pronto' || 'pronta' || 'com-produtos' => 'principal',
          final name when index == 0 => 'principal-$name',
          final name => name,
        },
        state.builder,
        at: _placeOf(story).$3,
        masked: state.masked,
        main: index == 0 || _tabs.contains(state.name),
      ),
  // As abas e as respostas que as histórias não abrem.
  for (final question in QuestionId.values.skip(1))
    _shot(
      'bussola',
      'bussola-perguntas',
      'resposta-${_slug(question.name)}',
      _story(bussolaPerguntasScreens, 'Bússola · Perguntas', 'Pronto'),
      at: AppDestination.bussola,
      taps: [QuestionsCopy.text(question)],
    ),
  _shot(
    'meus-ativos',
    'meus-ativos',
    'aba-lista',
    _story(ativosScreens, 'Meus ativos, tela', 'Pronto'),
    at: AppDestination.ativos,
    taps: ['Lista'],
  ),
  for (final tab in ['Notas por ativo', 'Simulações'])
    _shot(
      'risco-e-metas',
      'risco-e-metas',
      'aba-${_slug(tab)}',
      _story(riscoScreens, 'Risco e metas', 'Pronto'),
      at: AppDestination.risco,
      taps: [tab],
    ),
  for (final tab in ['Proventos', 'Movimentações'])
    _shot(
      'raio-x',
      'raio-x',
      'aba-${_slug(tab)}',
      _story(raioXScreens, 'Raio-X', 'Fundamentos'),
      at: AppDestination.ativos,
      taps: [tab],
    ),
  _shot(
    'entrada-e-conta',
    'conta',
    'aba-carteira',
    _story(entradaScreens, 'Conta', 'Pronta'),
    taps: ['Carteira'],
  ),
  _shot(
    'moldura',
    'arquivos',
    'aba-exportar',
    _story(molduraScreens, 'Arquivos da carteira', 'Escolher'),
    taps: ['Exportar'],
  ),
  // A moldura em si, com Meus ativos dentro.
  _shot(
    'moldura',
    'moldura',
    'principal',
    _story(ativosScreens, 'Meus ativos, tela', 'Pronto'),
    at: AppDestination.ativos,
  ),
  _shot(
    'moldura',
    'moldura',
    'barra-recolhida',
    _story(ativosScreens, 'Meus ativos, tela', 'Pronto'),
    at: AppDestination.ativos,
    collapsed: true,
  ),
  _shot(
    'moldura',
    'moldura',
    'menu-mais',
    _story(ativosScreens, 'Meus ativos, tela', 'Pronto'),
    at: AppDestination.ativos,
    taps: ['Mais'],
  ),
];

typedef _Case = ({_Shot shot, double width, bool dark});

final _cases = <_Case>[
  for (final shot in _shots)
    for (final (width, dark) in [
      (2560.0, true),
      (2560.0, false),
      if (shot.main || _full) ...[(1440.0, true), (390.0, true)],
      if (_full) ...[(1440.0, false), (390.0, false)],
    ])
      // A Tabela só existe a partir de 1200, a barra recolhida é do computador
      // e o "Mais" é do celular.
      if (!(width == 390 &&
              (shot.screen == 'tabela' || shot.state == 'barra-recolhida')) &&
          !(width > 390 && shot.state == 'menu-mais'))
        (shot: shot, width: width, dark: dark),
];

String _file(_Case at) =>
    '${at.shot.area}/${at.shot.screen}-${at.shot.state}-'
    '${at.width.toInt()}-${at.dark ? 'escuro' : 'claro'}.png';

const _frame = ValueKey('captura');

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  for (final at in _cases) {
    if (!_file(at).contains(_only)) continue;
    testWidgets(_file(at), (tester) async {
      final shadows = debugDisableShadows;
      debugDisableShadows = false;
      try {
        await _capture(tester, at);
      } finally {
        debugDisableShadows = shadows;
      }
    });
  }

  tearDownAll(() {
    final index = [
      for (final at in _cases)
        if (File('$_folder/${_file(at)}').existsSync())
          {
            'area': at.shot.area,
            'tela': at.shot.screen,
            'estado': at.shot.state,
            'largura': at.width.toInt(),
            'tema': at.dark ? 'escuro' : 'claro',
            'arquivo': _file(at),
          },
    ];
    File('$_folder/indice.json')
      ..createSync(recursive: true)
      ..writeAsStringSync(const JsonEncoder.withIndent('  ').convert(index));
  });
}

Future<void> _capture(WidgetTester tester, _Case at) async {
  SharedPreferences.setMockInitialValues({});
  final base = switch (at.width) {
    >= 2560 => 1440.0,
    >= 1440 => 900.0,
    _ => 844.0,
  };
  void resize(double height) => tester.view
    ..physicalSize = Size(at.width, height)
    ..devicePixelRatio = 1;
  resize(base);
  addTearDown(tester.view.reset);

  final page = Builder(builder: at.shot.build);
  // As boas-vindas somem sozinhas e não aparecem com movimento reduzido.
  final passing = at.shot.state == 'boas-vindas';
  // No celular, o Raio-X é uma página própria, sem a moldura.
  final framed =
      at.shot.at != null && !(at.shot.screen == 'raio-x' && at.width < 768);
  await tester.pumpWidget(
    RepaintBoundary(
      key: _frame,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: at.dark ? CntTheme.dark() : CntTheme.light(),
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: !passing),
          child: CatalogScope(masked: at.shot.masked, child: app!),
        ),
        home: framed
            ? AppShell(
                currentIndex: at.shot.at!.index,
                onSelectDestination: (_) {},
                profileName: 'Marina Duarte',
                profileInitials: 'MD',
                isAccountConnected: true,
                isAdmin: at.shot.at == AppDestination.administracao,
                sidebarCollapsed: at.shot.collapsed,
                onOpenComposer: () {},
                onOpenAccountSheet: () {},
                onOpenCommandSearch: () {},
                onRefreshQuotes: () {},
                onToggleTheme: () {},
                body: page,
              )
            : Scaffold(body: page),
      ),
    ),
  );
  if (passing) {
    for (var step = 0; step < 13; step++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  } else {
    await _settle(tester);
  }
  for (final label in at.shot.taps) {
    // A página vem depois da moldura, que repete alguns nomes.
    final target = find.text(label).last;
    await tester.ensureVisible(target);
    await tester.pump();
    await tester.tap(target);
    await _settle(tester);
  }

  // Cresce até caber a página inteira. Camada com altura própria não muda.
  var height = base;
  for (var step = 0; step < 6; step++) {
    final rest = _hidden(tester);
    if (rest < 1 || height >= 9000) break;
    height = (height + rest).ceilToDouble().clamp(base, 9000);
    resize(height);
    await _settle(tester);
    if (_hidden(tester) >= rest) {
      height = base;
      resize(base);
      await _settle(tester);
      break;
    }
  }

  final problem = tester.takeException();
  await tester.runAsync(() async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(_frame),
    );
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    final file = File('$_folder/${_file(at)}');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
  });
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
  expect(problem, isNull, reason: 'A captura saiu, com erro de desenho');
}

/// Espera as respostas fictícias, as imagens e as entradas.
Future<void> _settle(WidgetTester tester) async {
  for (var step = 0; step < 4; step++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 600));
  }
}

/// Quanto falta rolar na maior área com rolagem vertical.
double _hidden(WidgetTester tester) {
  var size = 0.0, rest = 0.0;
  for (final state in tester.stateList<ScrollableState>(
    find.byType(Scrollable),
  )) {
    final box = state.context.findRenderObject();
    if (state.axisDirection != AxisDirection.down ||
        box is! RenderBox ||
        !box.hasSize ||
        !state.position.hasContentDimensions) {
      continue;
    }
    final area = box.size.width * box.size.height;
    if (box.size.width >= 300 && area > size) {
      size = area;
      rest = state.position.maxScrollExtent;
    }
  }
  return rest;
}
