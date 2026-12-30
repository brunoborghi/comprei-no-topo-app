import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_quote_tile.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/live_market_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_indices_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/brazil_market_strip.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/live_market_macro_strip.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_chart.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/mercado.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cume_widths.dart';

const _canvas = Key('live-market-candlestick');
const _watchlist = Key('live-market-watchlist');

/// `testCume` mede a margem direita pelos cards, e o Mercado não tem nenhum: as
/// velas e a carteira ficam no fundo da página. As outras conferências são as
/// dele, e a margem é medida no bloco que a alcança.
List<String> _problems(WidgetTester tester, CumeCase at) => [
  for (final problem in cumeProblems(tester, at))
    if (problem != 'nenhum card, grade ou tabela na tela') problem,
];

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  Future<void> open(
    WidgetTester tester,
    MercadoState state,
    CumeCase at, {
    double height = 1000,
  }) async {
    await showCume(tester, MercadoStory(state), at, height: height);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));
  }

  CumeCase at(double width, [double scale = 1]) =>
      (width: width, scale: scale, dark: true, masked: false);

  LiveMarketBloc bloc(WidgetTester tester) =>
      tester.element(find.byKey(_canvas)).read<LiveMarketBloc>();

  for (final it in cumeCases) {
    testWidgets(
      'Mercado · ${it.width.toInt()}, texto ${it.scale}, '
      '${it.dark ? 'escuro' : 'claro'}${it.masked ? ', valores ocultos' : ''}',
      (tester) async {
        await open(tester, MercadoState.ready, it);
        expect(tester.takeException(), isNull, reason: 'Sem estouro');
        expect(_problems(tester, it), isEmpty);
        final aside = find.byKey(_watchlist);
        expect(
          aside,
          it.width >= 1200 && it.scale <= 1.3 ? findsOneWidget : findsNothing,
        );
        final canvas = tester.getRect(find.byKey(_canvas));
        final right = aside.evaluate().isEmpty
            ? canvas.right
            : tester.getRect(aside).right;
        // O botão não fica escondido na rolagem da barra de controles.
        final fullscreen = tester.getRect(find.byTooltip('Tela cheia'));
        expect(fullscreen.right, lessThanOrEqualTo(canvas.right + .5));
        final margin = CntPageScaffold.marginFor(it.width);
        expect(right, moreOrLessEquals(it.width - margin, epsilon: 1));
        final strip = find.byType(LiveMarketMacroStrip);
        final indices = find
            .descendant(of: strip, matching: find.byType(CntQuoteTile))
            .evaluate()
            .toSet();
        expect(indices, hasLength(5));
        for (final tile in find.byType(CntQuoteTile).evaluate()) {
          // Cinco cartões de índice dividem a linha toda (R-25).
          if (indices.contains(tile)) continue;
          expect(
            (tile.renderObject! as RenderBox).size.width,
            lessThanOrEqualTo(CntStatStrip.itemMax * it.scale + .5),
          );
        }
      },
    );
  }

  for (final width in [1440.0, 1920.0, 2560.0]) {
    testWidgets('os preços da carteira têm o mesmo tamanho · $width', (
      tester,
    ) async {
      await open(tester, MercadoState.ready, at(width));
      final prices = find.descendant(
        of: find.byKey(_watchlist),
        matching: find.byType(CntRollingNumber),
      );
      expect(prices, findsNWidgets(6));
      final heights = {
        for (final element in prices.evaluate())
          tester
              .getRect(find.byElementPredicate((e) => e == element))
              .height
              .toStringAsFixed(2),
      };
      expect(heights, hasLength(1));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('os cartões de índice ocupam a linha toda com cinco ou mais', (
    tester,
  ) async {
    for (final width in [1440.0, 1920.0, 2560.0]) {
      await open(tester, MercadoState.ready, at(width));
      final strip = tester.getRect(find.byType(LiveMarketMacroStrip));
      final tiles = [
        for (final tile
            in find
                .descendant(
                  of: find.byType(LiveMarketMacroStrip),
                  matching: find.byType(CntQuoteTile),
                )
                .evaluate())
          tester.getRect(find.byElementPredicate((e) => e == tile)),
      ];
      expect(tiles, hasLength(5));
      expect(tiles.first.left, closeTo(strip.left, .5));
      expect(tiles.last.right, closeTo(strip.right, .5));
      final share = (strip.width - CntSpace.x2 * 4) / 5;
      for (final tile in tiles) {
        expect(tile.width, closeTo(share, .5));
      }
      expect(
        share,
        width == 2560
            ? closeTo(442.4, 1)
            : lessThanOrEqualTo(CntStatStrip.itemMax),
      );
    }
  });

  testWidgets('com menos de cinco índices, o cartão para no limite', (
    tester,
  ) async {
    await open(tester, MercadoState.ready, at(2560));
    tester
        .element(find.byType(LiveMarketMacroStrip))
        .read<MarketIndicesBloc>()
        .add(LiveMarketMacroStripChanged(const ['^BVSP', '^GSPC']));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));
    final tiles = find.descendant(
      of: find.byType(LiveMarketMacroStrip),
      matching: find.byType(CntQuoteTile),
    );
    expect(tiles, findsNWidgets(2));
    expect(tester.getSize(tiles.first).width, CntStatStrip.itemMax);
  });

  for (final state in MercadoState.values) {
    for (final width in [390.0, 1440.0]) {
      testWidgets('estado ${state.name} em ${width.toInt()}', (tester) async {
        await open(tester, state, at(width));
        expect(tester.takeException(), isNull);
        expect(
          find.text('Você está sem conexão'),
          state == MercadoState.offline ? findsOneWidget : findsNothing,
        );
        expect(
          find.text('Gráfico indisponível'),
          state == MercadoState.failed ? findsOneWidget : findsNothing,
        );
      });
    }
  }

  testWidgets('a carteira em leitura guarda o lugar da lista', (tester) async {
    await open(tester, MercadoState.loading, at(1440));
    final loading = tester.getRect(find.byKey(_canvas));
    await open(tester, MercadoState.ready, at(1440));
    expect(find.byKey(_watchlist), findsOneWidget);
    expect(tester.getRect(find.byKey(_canvas)).width, loading.width);
  });

  testWidgets(
    'só Brasil no exterior desce, e as velas vão até o fim da janela',
    (tester) async {
      await open(tester, MercadoState.ready, at(1440), height: 1500);
      final canvas = tester.getRect(find.byKey(_canvas));
      expect(canvas.bottom, moreOrLessEquals(1500 - CntSpace.x8, epsilon: 1));
      expect(canvas.height, greaterThan(460));
      expect(
        tester.getRect(find.byType(LiveMarketMacroStrip)).bottom,
        lessThan(canvas.top),
      );
      expect(
        tester.getRect(find.byType(BrazilMarketStrip)).top,
        greaterThan(canvas.bottom),
      );
      // A carteira acompanha a altura do bloco do gráfico.
      expect(tester.getRect(find.byKey(_watchlist)).bottom, canvas.bottom);

      await open(tester, MercadoState.ready, at(1440), height: 700);
      // O RSI já vem ligado.
      expect(tester.getSize(find.byKey(_canvas)).height, 540);
    },
  );

  for (final still in [false, true]) {
    testWidgets('escolher em Brasil no exterior volta ao alto '
        '${still ? 'direto, com movimento reduzido' : 'em slow'}', (
      tester,
    ) async {
      await showCume(
        tester,
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: still),
            child: const MercadoStory(MercadoState.ready),
          ),
        ),
        at(1440),
        height: 700,
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(seconds: 1));
      final scroll = tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byType(CustomScrollView),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position;
      scroll.jumpTo(scroll.maxScrollExtent);
      await tester.pump();
      final start = scroll.pixels;
      expect(start, greaterThan(0));

      final tile = find.descendant(
        of: find.byType(BrazilMarketStrip),
        matching: find.byType(CntQuoteTile),
      );
      tester.widget<CntQuoteTile>(tile.first).onTap!();
      await tester.pump();
      if (!still) {
        expect(scroll.pixels, start);
        await tester.pump(CntMotion.regular.slow ~/ 2);
        expect(scroll.pixels, inExclusiveRange(0, start));
        await tester.pump(CntMotion.regular.slow ~/ 2);
      }
      expect(scroll.pixels, 0);
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets('RSI ou MACD pedem velas de 540 em janela baixa', (tester) async {
    double height() => tester.getSize(find.byKey(_canvas)).height;
    Future<void> toggle(String key) async {
      bloc(tester).add(LiveMarketIndicatorToggled(key));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    await open(tester, MercadoState.ready, at(1440), height: 700);
    final flags = bloc(tester).state.indicators;
    if (flags.rsi) await toggle('rsi');
    if (flags.macd) await toggle('macd');
    expect(height(), 460);
    for (final key in ['rsi', 'macd']) {
      await toggle(key);
      expect(height(), 540, reason: key);
      await toggle(key);
      expect(height(), 460, reason: key);
    }

    // No celular a altura é uma só.
    await open(tester, MercadoState.ready, at(390), height: 700);
    if (!bloc(tester).state.indicators.rsi) await toggle('rsi');
    expect(height(), 380);
  });

  testWidgets('as velas não são recriadas ao rolar nem ao mudar de largura', (
    tester,
  ) async {
    await open(tester, MercadoState.ready, at(390));
    final chart = tester.state(find.byType(CntTradingViewChart));
    final page = find.byType(CustomScrollView);
    await tester.drag(page, const Offset(0, -5000));
    await tester.pump();
    expect(
      tester.getRect(find.byKey(_canvas, skipOffstage: false)).top,
      lessThan(0),
    );
    await tester.drag(page, const Offset(0, 5000));
    await tester.pump();
    expect(tester.state(find.byType(CntTradingViewChart)), same(chart));
    for (final width in [1440.0, 2560.0]) {
      await open(tester, MercadoState.ready, at(width));
      expect(tester.state(find.byType(CntTradingViewChart)), same(chart));
    }
  });

  testWidgets('o índice aparece pelo nome, e a consulta usa o símbolo', (
    tester,
  ) async {
    await open(tester, MercadoState.empty, at(1440));
    expect(bloc(tester).state.symbol, '^BVSP');
    expect(find.text('Ibovespa'), findsOneWidget);
    expect(find.textContaining('^BVSP'), findsNothing);
    bloc(tester).add(const LiveMarketSymbolRequested(symbol: 'USDBRL=X'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(bloc(tester).state.symbol, 'USDBRL=X');
    expect(find.textContaining('USDBRL'), findsNothing);
    expect(find.text('Dólar'), findsNWidgets(2));
  });

  testWidgets('o leitor de tela recebe ativo, período, preço e variação', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await open(tester, MercadoState.empty, at(1440));
    expect(
      find.bySemanticsLabel(
        RegExp(
          r'Gráfico de velas de Ibovespa, de \d\d/\d\d/\d{4} a \d\d/\d\d/\d{4}\. '
          r'Último preço [\d.]+, variação de [+−][\d,]+% no período\.',
        ),
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  test('o resumo das velas não inventa variação sem base', () {
    CandleBarEntity bar(double close) => CandleBarEntity(
      time: 1767225600,
      open: close,
      high: close + 1,
      low: close,
      close: close,
      volume: 1,
    );
    String text(List<CandleBarEntity> bars) => tvChartSummary(
      bars: bars,
      style: CntTvChartStyle.line,
      isIntraday: false,
    );
    expect(text(const []), 'Gráfico de linha, sem dados.');
    expect(text([bar(0), bar(2)]), isNot(contains('variação')));
    expect(text([bar(10), bar(11)]), contains('variação de +10,00%'));
  });

  group('tela cheia', () {
    Future<void> enter(WidgetTester tester) async {
      final button = find.byTooltip('Tela cheia');
      await tester.ensureVisible(button);
      await tester.pump();
      await tester.tap(button);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
    }

    for (final (width, height, scale) in [
      (390.0, 844.0, 1.0),
      (390.0, 844.0, 2.0),
      (844.0, 390.0, 1.0),
      (1440.0, 900.0, 1.0),
    ]) {
      testWidgets('cobre a janela e não encolhe as velas em '
          '${width.toInt()} x ${height.toInt()}, texto $scale', (tester) async {
        await open(
          tester,
          MercadoState.ready,
          at(width, scale),
          height: height,
        );
        final chart = tester.state(find.byType(CntTradingViewChart));
        final before = tester.getSize(find.byKey(_canvas)).height;
        await enter(tester);
        expect(tester.takeException(), isNull);
        expect(tester.state(find.byType(CntTradingViewChart)), same(chart));
        final canvas = tester.getRect(find.byKey(_canvas));
        expect(canvas.height, greaterThanOrEqualTo(before));
        // De margem a margem da janela, por cima da barra lateral.
        expect(canvas.left, CntSpace.x4);
        expect(canvas.right, width - CntSpace.x4);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        expect(find.byTooltip('Tela cheia'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('no celular a cotação continua a ser atualizada', (
      tester,
    ) async {
      await open(tester, MercadoState.ready, at(390), height: 844);
      await enter(tester);
      expect(find.text('Atualiza a cada 15 s'), findsOneWidget);
      final before = bloc(tester).state.series;
      await tester.pump(const Duration(seconds: 16));
      await tester.pump();
      expect(bloc(tester).state.series, isNot(same(before)));
    });

    testWidgets('traz a instrução de desenho e Voltar sai dela', (
      tester,
    ) async {
      await open(tester, MercadoState.ready, at(1440));
      await enter(tester);
      await tester.tap(find.byTooltip('Linha horizontal'));
      await tester.pump();
      expect(
        find.text('Clique no gráfico para traçar uma linha horizontal.'),
        findsOneWidget,
      );
      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pump();
      expect(find.byTooltip('Tela cheia'), findsOneWidget);
    });

    testWidgets('um painel abre por cima, e a página embaixo não é lida', (
      tester,
    ) async {
      await open(tester, MercadoState.ready, at(1440));
      await enter(tester);
      await tester.tap(find.text('Indicadores'));
      await tester.pumpAndSettle();
      final volume = find.text('Quanto foi negociado em cada vela');
      await tester.tap(volume);
      await tester.pump();
      expect(bloc(tester).state.indicators.volume, isFalse);
      expect(
        tester
            .widget<CntTradingViewChart>(find.byType(CntTradingViewChart))
            .disablePointerEvents,
        isTrue,
      );
    });

    testWidgets('trocar de aba do app sai dela', (tester) async {
      Widget page({required bool shown}) => TickerMode(
        enabled: shown,
        child: const MercadoStory(MercadoState.ready),
      );
      await showCume(tester, page(shown: true), at(1440));
      await tester.pump(const Duration(seconds: 1));
      await enter(tester);
      await showCume(tester, page(shown: false), at(1440));
      await tester.pump();
      expect(find.byTooltip('Sair da tela cheia'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
