import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_leads.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_combobox.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_path_list.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/live_market_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/news_focus_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/live_market_macro_strip.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/panorama_lead.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_chart.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/mercado.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/panorama.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cume_widths.dart';
import '../../support/lead_finder.dart';

class _News extends MockBloc<NewsFocusEvent, NewsFocusState>
    implements NewsFocusBloc {}

const _canvas = Key('live-market-candlestick');

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  CumeCase at(double width, {bool masked = false}) =>
      (width: width, scale: 1, dark: true, masked: masked);

  Future<void> open(WidgetTester tester, Widget page, CumeCase at) async {
    await showCume(tester, page, at);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  }

  String? lead(WidgetTester tester) => tester
      .widgetList<CntLeadLine>(find.byType(CntLeadLine))
      .singleOrNull
      ?.readout
      .text;

  group('Mercado', () {
    double top(WidgetTester tester, Finder finder) =>
        tester.getRect(finder).top;
    final search = find.byType(CntCombobox<String>);
    final strip = find.byType(LiveMarketMacroStrip);
    LiveMarketBloc bloc(WidgetTester tester) =>
        tester.element(find.byKey(_canvas)).read<LiveMarketBloc>();

    testWidgets('a frase abre a tela, e a busca vem depois', (tester) async {
      await open(tester, const MercadoStory(MercadoState.ready), at(1440));
      expect(lead(tester), 'VALE3 é 30,0% da sua carteira.');
      final line = find.byType(CntLeadLine);
      expect(top(tester, line), lessThan(top(tester, strip)));
      expect(top(tester, strip), lessThan(top(tester, search)));
      expect(top(tester, search), lessThan(top(tester, find.byKey(_canvas))));

      await open(tester, const MercadoStory(MercadoState.ready), at(390));
      expect(top(tester, line), lessThan(top(tester, find.byKey(_canvas))));
      expect(top(tester, find.byKey(_canvas)), lessThan(top(tester, search)));
    });

    testWidgets('valores ocultos não mudam a frase', (tester) async {
      await open(
        tester,
        const MercadoStory(MercadoState.ready),
        at(1440, masked: true),
      );
      expect(lead(tester), 'VALE3 é 30,0% da sua carteira.');
    });

    testWidgets('fora da carteira, vazia ou em falha: nem frase nem caminho', (
      tester,
    ) async {
      for (final story in const [
        MercadoStory(MercadoState.ready, symbol: 'PETR4', key: ValueKey(1)),
        MercadoStory(MercadoState.empty, key: ValueKey(2)),
        MercadoStory(MercadoState.failed, key: ValueKey(3)),
        MercadoStory(MercadoState.loading, key: ValueKey(4)),
      ]) {
        await open(
          tester,
          CntPathOpener(onOpen: (_) {}, child: story),
          at(1440),
        );
        expect(lead(tester), isNull, reason: story.state.name);
        expect(find.byType(CntPathList), findsNothing);
        expect(find.textContaining('está na sua carteira'), findsNothing);
      }
    });

    testWidgets('trocar de ativo troca a frase no mesmo quadro', (
      tester,
    ) async {
      await open(tester, const MercadoStory(MercadoState.ready), at(1440));
      bloc(tester).add(const LiveMarketSymbolRequested(symbol: 'ITUB4.SA'));
      await tester.pump();
      await tester.pump();
      expect(lead(tester), 'ITUB4 é 20,0% da sua carteira.');
      expect(find.textContaining('VALE3 é'), findsNothing);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('uma cotação nova não refaz a frase nem o gráfico', (
      tester,
    ) async {
      await open(tester, const MercadoStory(MercadoState.ready), at(1440));
      final line = tester.widget(find.byType(CntLeadLine));
      final chart = tester.widget(find.byType(CntTradingViewChart));
      final portfolio =
          tester.element(find.byKey(_canvas)).read<PortfolioRefresh>()
              as Cubit<PortfolioView>;
      Future<void> show(double weight) async {
        final assets = [
          for (final asset in portfolio.state.snapshot.assets)
            asset.copyWith(
              currentPrice: asset.currentPrice + 1,
              weightPct: asset.ticker == 'VALE3' ? weight : null,
            ),
        ];
        // O story não tem outro jeito de cotar.
        // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
        portfolio.emit(
          PortfolioState(
            status: PortfolioLoadStatus.ready,
            snapshot: PortfolioSnapshot(assets: assets),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      }

      await show(30.01);
      expect(tester.widget(find.byType(CntLeadLine)), same(line));
      expect(tester.widget(find.byType(CntTradingViewChart)), same(chart));
      await show(31);
      expect(lead(tester), 'VALE3 é 31,0% da sua carteira.');
      expect(tester.widget(find.byType(CntTradingViewChart)), same(chart));
    });

    final path = find.text('VALE3 está na sua carteira');

    for (final width in [1200.0, 1440.0]) {
      testWidgets('em $width, o caminho fica ao lado da busca e não tira '
          'altura do gráfico', (tester) async {
        final opened = <CntPathTarget>[];
        await open(
          tester,
          CntPathOpener(
            onOpen: opened.add,
            child: const MercadoStory(MercadoState.ready),
          ),
          at(width),
        );
        expect(find.byType(CntPathList), findsNothing);
        final link = tester.getRect(path);
        final field = tester.getRect(search);
        expect(link.left, greaterThan(field.right));
        expect(link.center.dy, moreOrLessEquals(field.center.dy, epsilon: 2));
        // Não ocupa altura: cabe na da busca, que segue os índices sem nada no meio.
        expect(link.top, greaterThanOrEqualTo(field.top));
        expect(link.bottom, lessThanOrEqualTo(field.bottom));
        final context = tester.element(search);
        expect(
          field.top - tester.getRect(strip).bottom,
          lessThanOrEqualTo(context.cntDensity.sectionGap + CntSpace.x1),
        );
        await tester.tap(path);
        expect(opened, [const CntPathTarget.asset('VALE3')]);
      });
    }

    for (final (width, scale) in [(390.0, 1.0), (1199.0, 1.0), (1440.0, 1.5)]) {
      testWidgets(
        'em $width a $scale, o caminho é um bloco depois dos índices',
        (tester) async {
          final opened = <CntPathTarget>[];
          await open(
            tester,
            CntPathOpener(
              onOpen: opened.add,
              child: const MercadoStory(MercadoState.ready),
            ),
            (width: width, scale: scale, dark: true, masked: false),
          );
          final block = tester.getRect(find.byType(CntPathList));
          expect(block.top, greaterThan(tester.getRect(strip).bottom));
          expect(block.width, lessThanOrEqualTo(CntSize.readingMax));
          if (width >= CntBreakpoint.tablet.min) {
            expect(block.bottom, lessThan(top(tester, search)));
          }
          await tester.ensureVisible(path);
          await tester.pump();
          await tester.tap(path);
          expect(opened, [const CntPathTarget.asset('VALE3')]);
        },
      );
    }

    testWidgets('a busca abre por teclado e guarda o gráfico sob a lista', (
      tester,
    ) async {
      await open(tester, const MercadoStory(MercadoState.ready), at(1440));
      final field = find.descendant(
        of: search,
        matching: find.byType(EditableText),
      );
      await tester.tap(field);
      await tester.enterText(field, 'PETR');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.textContaining('Petrobras'), findsOneWidget);
      expect(
        tester
            .widget<CntTradingViewChart>(find.byType(CntTradingViewChart))
            .disablePointerEvents,
        isTrue,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(bloc(tester).state.displayTicker, 'PETR4');
      expect(lead(tester), isNull);
    });
  });

  group('Panorama', () {
    const headline = 'Bolsa abre em alta com minério e à espera do Copom.';
    const count = '4 notícias, 3 sobre ativos da sua carteira.';

    testWidgets('com resumo, a manchete abre com a marca de IA', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await open(
        tester,
        const PanoramaPreview(PanoramaSection.noticias),
        at(1440),
      );
      expect(lead(tester), headline);
      expect(find.text(aiLeadLabel), findsOneWidget);
      expect(
        tester.getSemantics(findLead(headline)),
        isSemantics(isHeader: true, label: '$aiLeadLabel\n$headline'),
      );
      // O painel não repete a manchete.
      expect(find.textContaining('Bolsa abre em alta'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('sem resumo, a contagem, e a busca não a muda', (tester) async {
      await open(
        tester,
        const PanoramaPreview(PanoramaSection.noticias, summary: false),
        at(390),
      );
      expect(lead(tester), count);
      expect(find.text(aiLeadLabel), findsNothing);
      final field = find.byType(EditableText).first;
      await tester.enterText(field, 'WEG');
      await tester.pump(const Duration(seconds: 1));
      expect(lead(tester), count);
      expect(
        tester.getRect(find.byType(CntLeadLine)).bottom,
        lessThan(tester.getRect(field).top),
      );
    });

    testWidgets('sem resumo nem notícias, não há frase', (tester) async {
      for (final data in [
        PanoramaData.loading,
        PanoramaData.empty,
        PanoramaData.failure,
      ]) {
        await open(
          tester,
          PanoramaPreview(
            PanoramaSection.noticias,
            key: ValueKey(data),
            data: data,
            summary: false,
          ),
          at(1440),
        );
        expect(lead(tester), isNull, reason: data.name);
      }
    });

    testWidgets('o Boletim Focus abre com Selic e IPCA do ano', (tester) async {
      await open(
        tester,
        const PanoramaPreview(PanoramaSection.focus),
        at(1440),
      );
      expect(
        lead(tester),
        'O Focus projeta Selic de 11,96% e IPCA de 4,16% para 2026.',
      );
    });

    testWidgets('as demais abas ficam sem frase', (tester) async {
      for (final section in PanoramaSection.values) {
        if (section == PanoramaSection.noticias ||
            section == PanoramaSection.focus) {
          continue;
        }
        await open(
          tester,
          PanoramaPreview(section, key: ValueKey(section)),
          at(1440),
        );
        expect(lead(tester), isNull, reason: section.label);
      }
    });

    testWidgets('mudar de aba não perde o resumo gerado', (tester) async {
      await open(
        tester,
        const PanoramaPreview(PanoramaSection.noticias),
        at(1440),
      );
      final card = find.text('Resumo do dia', skipOffstage: false);
      final before = tester.element(card);
      for (final (tab, text) in [
        ('Economia', 'O Focus projeta'),
        ('Calendário', null),
        ('Notícias', headline),
      ]) {
        await tester.tap(find.text(tab).first);
        await tester.pump(const Duration(seconds: 1));
        expect(
          lead(tester),
          text == null ? isNull : startsWith(text),
          reason: tab,
        );
        expect(tester.element(card), same(before));
      }
    });

    testWidgets(
      'sem uma das projeções, ou com a série ilustrativa, sem frase',
      (tester) async {
        FocusIndicatorEntity indicator(String name, {double? next}) =>
            FocusIndicatorEntity(
              name: name,
              unit: '%',
              value2026: next == null ? 4 : null,
              value2027: next,
              trend4Weeks: const [],
            );
        final empty = ValueNotifier<String?>(null);
        addTearDown(empty.dispose);
        for (final (indicators, source, expected) in [
          ([indicator('IPCA'), indicator('Selic')], 'bcb_public', isNotNull),
          ([indicator('IPCA'), indicator('Selic')], 'reference', isNull),
          ([indicator('IPCA')], 'bcb_public', isNull),
          (
            [indicator('IPCA'), indicator('Selic', next: 11)],
            'bcb_public',
            isNull,
          ),
        ]) {
          final news = _News();
          whenListen(
            news,
            const Stream<NewsFocusState>.empty(),
            initialState: NewsFocusState(
              focusIndicators: indicators,
              focusSource: source,
              focusUpdatedAt: '2026-12-28T12:00:00Z',
            ),
          );
          await tester.pumpWidget(
            MaterialApp(
              key: UniqueKey(),
              theme: CntTheme.dark(),
              home: BlocProvider<NewsFocusBloc>.value(
                value: news,
                child: PanoramaLead(
                  PanoramaSection.focus,
                  briefingHeadline: empty,
                ),
              ),
            ),
          );
          expect(lead(tester), expected);
        }
      },
    );
  });
}
