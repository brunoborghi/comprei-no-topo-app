import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_board.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/market_news_surfaces.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/panorama_split.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/panorama.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/cume_widths.dart';
import 'arrange_screen.dart';

const _large = CntLayoutForm.large;

/// As abas com dois blocos, o título de cada um e um texto dele.
const _pairs = {
  PanoramaSection.noticias: (
    main: (id: 'list', title: 'Lista de notícias', text: 'Copom sinaliza'),
    support: (id: 'briefing', title: 'Resumo do dia', text: 'Resumo do dia'),
  ),
  PanoramaSection.focus: (
    main: (id: 'charts', title: 'Gráficos do indicador', text: 'Histórico'),
    support: (
      id: 'projections',
      title: 'Projeções do Boletim Focus',
      text: 'Projeções do Boletim Focus',
    ),
  ),
  PanoramaSection.indicadores: (
    main: (id: 'curve', title: 'Curva de juros', text: 'Curva de juros'),
    support: (
      id: 'rates',
      title: 'Indicadores macroeconômicos',
      text: 'Indicadores macroeconômicos',
    ),
  ),
};

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  Future<ArrangedPage> open(
    WidgetTester tester,
    PanoramaSection section,
    CumeCase at, {
    Map<String, ScreenLayout> mine = const {},
  }) async {
    final page = await ArrangedPage.create(
      phone: at.width < 768 ? mine : const {},
      large: at.width < 768 ? const {} : mine,
    );
    await page.show(tester, PanoramaPreview(section), at);
    expect(tester.takeException(), isNull, reason: 'Sem estouro');
    return page;
  }

  Offset at(WidgetTester tester, String text) =>
      tester.getTopLeft(find.textContaining(text).first);

  test('cada aba tem uma superfície, com a ordem de hoje', () {
    expect(
      [
        for (final section in PanoramaSection.values)
          panoramaSurface(section).id,
      ],
      [
        'noticias.noticias',
        'noticias.focus',
        'noticias.indicadores',
        'noticias.tesouro',
        'noticias.fluxo',
        'noticias.calendario',
      ],
    );
    expect(panoramaTabs.defaults(null, _large), [
      'noticias',
      'economia',
      'mercados',
      'calendario',
    ]);
    final ids = [
      for (final section in PanoramaSection.values)
        ...panoramaSurface(section).defaults(null, _large),
    ];
    expect(ids.toSet(), hasLength(ids.length), reason: 'Sem id repetido');
  });

  for (final MapEntry(key: section, value: pair) in _pairs.entries) {
    final surface = panoramaSurface(section);
    final swapped = surface.defaults(null, _large).reversed.toList();
    for (final it in cumeCases) {
      testWidgets('${section.label}, ordem trocada · ${it.width.toInt()}, '
          'texto ${it.scale}, ${it.dark ? 'escuro' : 'claro'}'
          '${it.masked ? ', valores ocultos' : ''}', (tester) async {
        final form = CntLayoutForm.forWidth(it.width);
        await open(
          tester,
          section,
          it,
          mine: {surface.id: arrangedAs(surface, form, order: swapped)},
        );
        final texts = {
          pair.main.id: at(tester, pair.main.text),
          pair.support.id: at(tester, pair.support.text),
        };
        final a = texts[swapped.first]!, b = texts[swapped.last]!;
        expect(a.dy < b.dy || a.dx < b.dx, isTrue, reason: '$texts');
        expect(
          cumeProblems(tester, it).where((p) => p.startsWith('prosa')),
          isEmpty,
        );
      });
    }

    testWidgets('${section.label}: o padrão é o par de hoje, e a grade '
        'assume no modo', (tester) async {
      final page = await open(tester, section, cumeAt(1440));
      expect(find.byType(PanoramaSplit), findsOneWidget);
      await page.start(tester);
      expect(find.byType(CntArrangeBoard), findsOneWidget);
      await chooseIn(tester, pair.main.title, 'Ocultar');
      await tapOn(tester, find.text('Concluir'));
      expect(find.text('1 bloco oculto'), findsOneWidget);
      expect(page.read(surface.id, _large)!.hidden, {pair.main.id});
      expect(tester.takeException(), isNull);
    });

    testWidgets('${section.label}: tudo oculto', (tester) async {
      await open(
        tester,
        section,
        cumeAt(1440),
        mine: {
          surface.id: arrangedAs(surface, _large, hidden: swapped.toSet()),
        },
      );
      expect(find.text('Todos os blocos estão ocultos'), findsOneWidget);
      await tapOn(tester, find.text('Restaurar padrão'));
      expect(find.byType(PanoramaSplit), findsOneWidget);
    });

    for (final block in surface.specs) {
      for (final span in CntSpan.values.where(block.allows)) {
        for (final width in [1200.0, 1440.0, 2560.0]) {
          testWidgets('${block.title} em ${span.label} · $width', (
            tester,
          ) async {
            await open(
              tester,
              section,
              cumeAt(width),
              mine: {
                surface.id: arrangedAs(
                  surface,
                  _large,
                  order: swapped,
                  spans: {if (span != block.span) block.id: span},
                ),
              },
            );
          });
        }
      }
    }
  }

  testWidgets('a busca digitada fica ao entrar, mover e concluir', (
    tester,
  ) async {
    final page = await open(tester, PanoramaSection.noticias, cumeAt(1440));
    await tester.enterText(find.byType(EditableText).first, 'WEG');
    await settle(tester);
    final field = tester.state(find.byType(EditableText).first);
    expect(find.textContaining('Copom sinaliza'), findsNothing);
    await page.start(tester);
    await chooseIn(tester, 'Resumo do dia', 'Mover para o início');
    await tapOn(tester, find.text('Concluir'));
    expect(tester.state(find.byType(EditableText).first), same(field));
    expect(find.textContaining('Copom sinaliza'), findsNothing);
    expect(
      at(tester, 'Resumo do dia').dx,
      lessThan(at(tester, 'WEG amplia').dx),
    );
  });

  testWidgets('a categoria do Tesouro fica ao ir ao Fluxo e voltar', (
    tester,
  ) async {
    await open(tester, PanoramaSection.tesouro, cumeAt(1440));
    String selected() => tester
        .widgetList<CntUnderlineTabs<String>>(
          find.byType(CntUnderlineTabs<String>),
        )
        .first
        .selected;
    await tapOn(tester, find.text('Prefixado').first);
    expect(selected(), 'Prefixado');
    await tapOn(tester, find.text('Fluxo B3').first);
    await tapOn(tester, find.text('Tesouro').first);
    expect(selected(), 'Prefixado');
  });

  for (final section in [
    PanoramaSection.tesouro,
    PanoramaSection.fluxo,
    PanoramaSection.calendario,
  ]) {
    testWidgets('${section.label}: o único bloco da aba não é ocultado', (
      tester,
    ) async {
      final page = await open(tester, section, cumeAt(1440));
      await page.start(tester);
      final title = panoramaSurface(section).specs.single.title;
      await tapOn(tester, find.byTooltip('Opções de $title'));
      expect(find.text('Ocultar'), findsNothing);
    });
  }

  for (final width in [390.0, 1440.0]) {
    testWidgets('mudar a ordem das abas · $width', (tester) async {
      final page = await open(tester, PanoramaSection.focus, cumeAt(width));
      await page.start(tester);
      await chooseIn(tester, 'Calendário', 'Mover para o início');
      await tapOn(tester, find.text('Concluir'));
      expect(find.byType(CntArrangeBar), findsNothing);
      expect(
        page.read('noticias.abas', CntLayoutForm.forWidth(width))!.order.first,
        'calendario',
      );
      expect(at(tester, 'Calendário').dx, lessThan(at(tester, 'Economia').dx));
      // A aba aberta continua a mesma.
      expect(find.text('Projeções do Boletim Focus'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('segurar o título numa tela larga de toque entra no modo', (
    tester,
  ) async {
    await open(tester, PanoramaSection.indicadores, cumeAt(1440));
    final finger = await tester.startGesture(
      at(tester, 'Curva de juros') + const Offset(10, 10),
      kind: PointerDeviceKind.touch,
    );
    await tester.pump(const Duration(milliseconds: 450));
    await finger.up();
    await settle(tester);
    expect(find.byType(CntArrangeBar), findsOneWidget);
  });

  testWidgets('movimento reduzido e texto grande empilham os blocos', (
    tester,
  ) async {
    final surface = panoramaSurface(PanoramaSection.indicadores);
    await open(
      tester,
      PanoramaSection.indicadores,
      cumeAt(1920, scale: 1.5),
      mine: {
        surface.id: arrangedAs(
          surface,
          _large,
          order: surface.defaults(null, _large).reversed.toList(),
        ),
      },
    );
    expect(
      at(tester, 'Indicadores macroeconômicos').dx,
      at(tester, 'Curva de juros').dx,
    );
    expect(CntSpace.x6, lessThan(CntSpace.x8));
  });
}
