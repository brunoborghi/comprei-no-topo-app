import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_board.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_combobox.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_quote_tile.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/market_news_surfaces.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/brazil_market_strip.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/live_market_macro_strip.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/live_market_portfolio_chips.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_chart.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/mercado.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/cume_widths.dart';
import 'arrange_screen.dart';

final _canvas = find.byKey(const Key('live-market-candlestick'));
const _phone = CntLayoutForm.phone, _large = CntLayoutForm.large;
const _gap = CntSpace.x8;

double _top(WidgetTester tester, Type block) =>
    tester.getTopLeft(find.byType(block)).dy;

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  Future<ArrangedPage> open(
    WidgetTester tester,
    CumeCase at, {
    ScreenLayout? mine,
    MercadoState state = MercadoState.ready,
    double height = 1000,
  }) async {
    final saved = {marketSurface.id: ?mine};
    final page = await ArrangedPage.create(
      phone: at.width < 768 ? saved : const {},
      large: at.width < 768 ? const {} : saved,
    );
    await page.show(tester, MercadoStory(state), at, height: height);
    expect(tester.takeException(), isNull, reason: 'Sem estouro');
    return page;
  }

  ScreenLayout ordered(
    CntLayoutForm form,
    List<String> first, {
    Set<String> hidden = const {},
    Map<String, CntSpan> spans = const {},
  }) => arrangedAs(
    marketSurface,
    form,
    order: [
      ...first,
      for (final id in marketSurface.defaults(null, form))
        if (!first.contains(id)) id,
    ],
    hidden: hidden,
    spans: spans,
  );

  test('cada forma tem a ordem de hoje como padrão', () {
    expect(marketSurface.defaults(null, _phone), [
      'chart',
      'search',
      'watchlist',
      'references',
      'paths',
      'abroad',
    ]);
    expect(marketSurface.defaults(null, _large), [
      'references',
      'paths',
      'search',
      'chart',
      'abroad',
    ]);
    // O gráfico de velas só ocupa a largura toda.
    for (final form in CntLayoutForm.values) {
      final chart = marketSurface.specsBy!(null, form).firstWhere(
        (spec) => spec.id == 'chart',
      );
      expect(chart.spans, {CntSpan.full});
      expect(chart.span, CntSpan.full);
    }
  });

  test('as velas ocupam a sobra só como último bloco da primeira dobra', () {
    expect(chartEndsFold(['references', 'search', 'chart', 'abroad']), isTrue);
    expect(chartEndsFold(['references', 'search', 'chart']), isTrue);
    expect(chartEndsFold(['abroad', 'search', 'chart']), isTrue);
    expect(chartEndsFold(['references', 'chart', 'search']), isFalse);
    expect(chartEndsFold(['chart', 'abroad', 'references']), isFalse);
    expect(chartEndsFold(['references', 'search']), isFalse);
  });

  for (final it in cumeCases) {
    testWidgets(
      'arranjo próprio · ${it.width.toInt()}, texto ${it.scale}, '
      '${it.dark ? 'escuro' : 'claro'}${it.masked ? ', valores ocultos' : ''}',
      (tester) async {
        final form = CntLayoutForm.forWidth(it.width);
        await open(
          tester,
          it,
          mine: ordered(
            form,
            ['abroad', 'references'],
            spans: const {'abroad': CntSpan.half, 'references': CntSpan.half},
          ),
        );
        expect([
          for (final problem in cumeProblems(tester, it))
            if (problem != 'nenhum card, grade ou tabela na tela') problem,
        ], isEmpty);
        expect(
          tester.getRect(find.byType(BrazilMarketStrip)).top,
          lessThanOrEqualTo(_top(tester, LiveMarketMacroStrip)),
        );
        expect(
          _top(tester, LiveMarketMacroStrip),
          lessThan(tester.getTopLeft(_canvas).dy),
        );
        final beside = it.width >= 1440 && it.scale <= 1.5;
        expect(
          _top(tester, BrazilMarketStrip) == _top(tester, LiveMarketMacroStrip),
          beside,
          reason: 'Meia largura divide a linha quando cabe',
        );
      },
    );

    testWidgets('tudo oculto · ${it.width.toInt()}, texto ${it.scale}, '
        '${it.dark ? 'escuro' : 'claro'}'
        '${it.masked ? ', valores ocultos' : ''}', (tester) async {
      final form = CntLayoutForm.forWidth(it.width);
      final page = await open(
        tester,
        it,
        mine: ordered(
          form,
          const [],
          hidden: marketSurface.defaults(null, form).toSet(),
        ),
      );
      expect(find.text('Todos os blocos estão ocultos'), findsOneWidget);
      expect(find.byType(CntLeadLine), findsOneWidget, reason: 'A frase fica');
      expect(_canvas, findsNothing);
      await tapOn(tester, find.text('Restaurar padrão'));
      expect(page.layouts.state.document.isEmpty, isTrue);
      expect(_canvas, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final width in [390.0, 768.0, 1440.0]) {
    testWidgets('mover não recarrega as velas · $width', (tester) async {
      final form = CntLayoutForm.forWidth(width);
      final page = await open(tester, cumeAt(width));
      final chart = tester.state(find.byType(CntTradingViewChart));
      final element = tester.element(find.byType(CntTradingViewChart));
      void unchanged(String when) {
        expect(
          tester.state(find.byType(CntTradingViewChart)),
          same(chart),
          reason: when,
        );
        expect(
          tester.element(find.byType(CntTradingViewChart)),
          same(element),
          reason: when,
        );
      }

      await page.start(tester);
      unchanged('ao entrar no modo');
      final title = form == _phone ? 'Gráfico' : 'Gráfico e carteira';
      await chooseIn(
        tester,
        title,
        form == _phone ? 'Mover para baixo' : 'Mover para o início',
      );
      unchanged('ao mover');
      // Na barra estreita, a ação é só o ícone.
      final undo = find.text('Desfazer');
      await tapOn(
        tester,
        undo.evaluate().isEmpty ? find.byTooltip('Desfazer') : undo,
      );
      unchanged('ao desfazer');
      await chooseIn(
        tester,
        title,
        form == _phone ? 'Mover para baixo' : 'Mover para cima',
      );
      await tapOn(tester, find.text('Concluir'));
      unchanged('ao concluir');
      expect(find.byType(CntArrangeBar), findsNothing);
      expect(
        page.read('mercado', form)!.order.indexOf('chart'),
        isNot(marketSurface.defaults(null, form).indexOf('chart')),
      );
      final other = form == _phone ? _large : _phone;
      expect(page.read('mercado', other), isNull);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('no modo, o quadro das velas não recebe o ponteiro', (
    tester,
  ) async {
    final page = await open(tester, cumeAt(1440));
    bool covered() => tester
        .widget<CntTradingViewChart>(find.byType(CntTradingViewChart))
        .disablePointerEvents;
    expect(covered(), isFalse);
    await page.start(tester);
    expect(covered(), isTrue);
    await tapOn(tester, find.text('Cancelar'));
    expect(covered(), isFalse);
  });

  group('altura das velas', () {
    double height(WidgetTester tester) => tester.getSize(_canvas).height;

    testWidgets('a busca depois delas: a altura fixa do celular', (
      tester,
    ) async {
      await open(
        tester,
        cumeAt(1440),
        mine: ordered(_large, ['references', 'chart', 'search']),
        height: 1500,
      );
      expect(height(tester), 380);
      // A carteira acompanha.
      expect(
        tester.getRect(find.byKey(const Key('live-market-watchlist'))).bottom,
        tester.getRect(_canvas).bottom,
      );
    });

    testWidgets('com tudo antes delas, vão até o fim da janela', (
      tester,
    ) async {
      await open(
        tester,
        cumeAt(1440),
        mine: ordered(_large, ['abroad', 'search', 'references', 'chart']),
        height: 1700,
      );
      expect(
        tester.getRect(_canvas).bottom,
        moreOrLessEquals(1700 - CntSpace.x8, epsilon: 1),
      );
    });

    testWidgets('ocultar um bloco acima delas aumenta as velas', (
      tester,
    ) async {
      await open(tester, cumeAt(1440), height: 1500);
      final before = height(tester);
      await open(
        tester,
        cumeAt(1440),
        mine: ordered(_large, const [], hidden: {'references'}),
        height: 1500,
      );
      expect(height(tester), greaterThan(before));
      expect(
        tester.getRect(_canvas).bottom,
        moreOrLessEquals(1500 - CntSpace.x8, epsilon: 1),
      );
    });

    testWidgets('a janela baixa não espreme as velas', (tester) async {
      await open(
        tester,
        cumeAt(1440),
        mine: ordered(_large, ['abroad']),
        height: 600,
      );
      expect(height(tester), 540);
    });

    testWidgets('entrar e sair do modo não muda a altura', (tester) async {
      final page = await open(tester, cumeAt(1440), height: 1500);
      // O bloco, e não o quadro: a faixa acima das velas muda com a hora.
      Rect block() => tester.getRect(find.byType(LiveMarketPortfolioChips));
      final before = block();
      await page.start(tester);
      expect(block().size, before.size);
      await tapOn(tester, find.text('Cancelar'));
      expect(block().bottom, before.bottom);
    });

    testWidgets('a altura acompanha a janela e o que vem antes', (
      tester,
    ) async {
      await open(tester, cumeAt(1440), height: 1500);
      tester.view.physicalSize = const Size(1440, 1300);
      await settle(tester);
      await open(tester, cumeAt(1440), height: 1300);
      expect(
        tester.getRect(_canvas).bottom,
        moreOrLessEquals(1300 - CntSpace.x8, epsilon: 1),
      );
    });
  });

  testWidgets('a linha entre a busca e as velas só existe com as duas juntas', (
    tester,
  ) async {
    double between() =>
        tester.getTopLeft(find.byType(CntCombobox<String>)).dy -
        tester.getBottomLeft(find.byType(LiveMarketMacroStrip)).dy;
    await open(
      tester,
      cumeAt(390),
      mine: ordered(_phone, ['references', 'search', 'chart']),
    );
    expect(between(), _gap);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a busca que divide a linha fica alinhada ao vizinho', (
    tester,
  ) async {
    await open(
      tester,
      cumeAt(1440),
      mine: ordered(
        _large,
        ['chart', 'search', 'references'],
        spans: const {'search': CntSpan.half, 'references': CntSpan.half},
      ),
      height: 1500,
    );
    expect(
      _top(tester, LiveMarketMacroStrip),
      tester.getBottomLeft(find.byKey(const Key('live-market-watchlist'))).dy +
          _gap,
    );
    expect(
      tester.getTopLeft(find.byType(CntCombobox<String>)).dy,
      greaterThanOrEqualTo(_top(tester, LiveMarketMacroStrip)),
    );
  });

  testWidgets('sem carteira, o bloco vazio não aparece no modo', (
    tester,
  ) async {
    final page = await open(tester, cumeAt(390), state: MercadoState.empty);
    await page.start(tester);
    expect(find.byTooltip('Opções de Gráfico'), findsOneWidget);
    expect(find.byTooltip('Opções de Carteira'), findsNothing);
    // Nem o caminho para o Raio-X, que o índice não tem.
    expect(find.byTooltip('Opções de Caminhos'), findsNothing);
  });

  testWidgets('a carteira vazia e oculta não conta entre os ocultos', (
    tester,
  ) async {
    await open(
      tester,
      cumeAt(390),
      state: MercadoState.empty,
      mine: ordered(_phone, const [], hidden: {'watchlist'}),
    );
    expect(find.textContaining('oculto'), findsNothing);
  });

  testWidgets('a carteira oculta conta entre os ocultos', (tester) async {
    await open(
      tester,
      cumeAt(390),
      mine: ordered(_phone, const [], hidden: {'watchlist'}),
    );
    expect(find.text('1 bloco oculto'), findsOneWidget);
    expect(find.byType(LiveMarketPortfolioChips), findsNothing);
  });

  testWidgets('escolher em Brasil no exterior leva às velas onde estiverem', (
    tester,
  ) async {
    await open(
      tester,
      cumeAt(390),
      mine: ordered(_phone, [
        'abroad',
        'references',
        'watchlist',
        'search',
        'paths',
        'chart',
      ]),
      height: 600,
    );
    final tile = find.descendant(
      of: find.byType(BrazilMarketStrip),
      matching: find.byType(CntQuoteTile),
    );
    await tester.tap(tile.first);
    await settle(tester);
    expect(tester.getRect(_canvas).top, lessThan(600));
    expect(tester.getRect(_canvas).bottom, greaterThan(0));
  });

  testWidgets('roteiro de teclado: erguer, mover, devolver e soltar', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final page = await open(tester, cumeAt(1440));
    await page.start(tester);
    Future<void> press(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await settle(tester);
    }

    bool focused() =>
        FocusManager.instance.primaryFocus?.debugLabel?.contains('Alça') ??
        false;
    for (var i = 0; i < 12 && !focused(); i++) {
      await press(LogicalKeyboardKey.tab);
    }
    List<String> order() => tester
        .widget<CntArrangeBoard>(find.byType(CntArrangeBoard))
        .layout
        .visible({'references', 'search', 'chart', 'abroad'});
    final before = order();
    await press(LogicalKeyboardKey.space);
    await press(LogicalKeyboardKey.arrowDown);
    await press(LogicalKeyboardKey.arrowDown);
    await press(LogicalKeyboardKey.escape);
    expect(order(), before);
    expect(find.byType(CntArrangeBar), findsOneWidget);
    await press(LogicalKeyboardKey.space);
    await press(LogicalKeyboardKey.arrowDown);
    await press(LogicalKeyboardKey.space);
    expect(order(), isNot(before));
    await press(LogicalKeyboardKey.escape);
    expect(find.text('Descartar organização?'), findsOneWidget);
    await press(LogicalKeyboardKey.escape);
    expect(find.byType(CntArrangeBar), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('segurar o título no celular entra no modo', (tester) async {
    await open(tester, cumeAt(390));
    await tester.ensureVisible(find.byType(LiveMarketMacroStrip));
    await settle(tester);
    final finger = await tester.startGesture(
      tester.getCenter(find.text('Referências')),
      kind: PointerDeviceKind.touch,
    );
    await tester.pump(const Duration(milliseconds: 450));
    await finger.up();
    await settle(tester);
    expect(find.byType(CntArrangeBar), findsOneWidget);
  });

  for (final block in marketSurface.specsBy!(null, _large)) {
    for (final span in CntSpan.values.where(block.allows)) {
      for (final width in [1440.0, 2560.0]) {
        testWidgets('${block.title} em ${span.label} · $width', (tester) async {
          final others = {
            for (final spec in marketSurface.specsBy!(null, _large))
              if (spec.id != block.id) spec.id,
          };
          await open(
            tester,
            cumeAt(width),
            mine: ordered(
              _large,
              [block.id],
              hidden: others,
              spans: {if (span != block.span) block.id: span},
            ),
          );
          expect(CntPageScaffold.marginFor(width), CntSpace.x8);
        });
      }
    }
  }
}
