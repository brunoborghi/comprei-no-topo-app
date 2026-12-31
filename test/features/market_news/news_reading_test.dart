import 'dart:async';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/news_reading.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/news_focus_bloc.dart';
import 'package:comprei_no_topo_app/shared/portfolio/news_topics.dart';
import 'package:comprei_no_topo_app/shared/news/news_views.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/panorama_noticias.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/cume_widths.dart';

class _Market extends Mock implements LiveMarketRepository {}

const _links = MethodChannel('plugins.flutter.io/url_launcher');

NewsItemEntity _item(String id, {List<String> tickers = const []}) =>
    NewsItemEntity(
      id: id,
      title: 'Manchete $id',
      publisher: 'Jornal Fictício',
      link: '',
      publishedAt: DateTime.utc(2026, 12, 30),
      category: 'Macro',
      relatedTickers: tickers,
      source: 'rss',
    );

FeedItems<NewsItemEntity> _feed(List<NewsItemEntity> items) =>
    FeedItems(items, partial: false);

const _phone = 375.0, _wide = 1440.0;

void main() {
  setUpAll(() {
    registerFallbackValue(const NewsFeedQuery());
    return initializeDateFormatting('pt_BR');
  });

  test('todo tipo da API tem nome na tela', () {
    expect(newsTopics.keys, [
      for (final type in NewsEventType.values) type.wire,
    ]);
  });

  group('NewsFocusBloc', () {
    late _Market market;
    late List<NewsFeedQuery> asked;
    late FutureOr<Result<FeedItems<NewsItemEntity>>> Function(NewsFeedQuery)
    answer;

    setUp(() {
      market = _Market();
      asked = [];
      answer = (_) => Success(_feed([_item('a'), _item('b')]));
      when(() => market.fetchFocusIndicators(read: any(named: 'read')))
          .thenAnswer((_) async => const Err(NetworkFailure()));
      when(
        () => market.fetchMarketCalendar(
          read: any(named: 'read'),
          tickers: any(named: 'tickers'),
        ),
      ).thenAnswer((_) async => const Success([]));
      when(() => market.fetchNewsFeed(any(), read: any(named: 'read')))
          .thenAnswer((call) async {
            final query = call.positionalArguments.single as NewsFeedQuery;
            asked.add(query);
            return answer(query);
          });
    });

    Future<NewsFocusBloc> loaded({String? ticker}) async {
      final bloc = NewsFocusBloc(market);
      addTearDown(bloc.close);
      if (ticker != null) bloc.add(NewsTickerRequested(ticker));
      bloc.add(const NewsFocusLoaded(portfolioTickers: ['CNTA3']));
      await pumpEventQueue();
      return bloc;
    }

    test(
      'Relevantes e tipo vão à API, e o feed inteiro continua à mão',
      () async {
        final bloc = await loaded();
        expect(asked, [
          const NewsFeedQuery(tickers: ['CNTA3']),
        ]);
        answer = (_) => Success(_feed([_item('b')]));
        bloc.add(const NewsFeedFiltered(relevantOnly: true));
        await pumpEventQueue();
        expect(
          asked.last,
          const NewsFeedQuery(tickers: ['CNTA3'], minImportance: 4),
        );
        expect(bloc.state.visibleNews.map((n) => n.id), ['b']);
        expect(bloc.state.allNews.map((n) => n.id), ['a', 'b']);

        bloc.add(const NewsFeedFiltered(eventTypes: {NewsEventType.earnings}));
        await pumpEventQueue();
        expect(
          asked.last,
          const NewsFeedQuery(
            tickers: ['CNTA3'],
            eventTypes: {NewsEventType.earnings},
          ),
        );
        expect(asked, hasLength(3));

        answer = (_) => Success(_feed([_item('a'), _item('b')]));
        bloc.add(const NewsFeedFiltered());
        await pumpEventQueue();
        expect(asked.last, const NewsFeedQuery(tickers: ['CNTA3']));
        expect(bloc.state.visibleNews, hasLength(2));
      },
    );

    test(
      'o filtro novo não mostra a lista do anterior nem a atrasada',
      () async {
        final bloc = await loaded();
        final slow = Completer<Result<FeedItems<NewsItemEntity>>>();
        answer = (_) => slow.future;
        bloc.add(const NewsFeedFiltered(relevantOnly: true));
        await pumpEventQueue();
        expect(bloc.state.status, NewsFocusStatus.loading);
        expect(bloc.state.visibleNews, isEmpty);
        answer = (_) => Success(_feed([_item('b')]));
        bloc.add(const NewsFeedFiltered(eventTypes: {NewsEventType.macro}));
        await pumpEventQueue();
        slow.complete(Success(_feed([_item('atrasada')])));
        await pumpEventQueue();
        expect(bloc.state.visibleNews.map((n) => n.id), ['b']);
      },
    );

    test('a falha com filtro não mostra a lista sem ele', () async {
      final bloc = await loaded();
      answer = (_) => const Err(NetworkFailure());
      bloc.add(const NewsFeedFiltered(relevantOnly: true));
      await pumpEventQueue();
      expect(bloc.state.status, NewsFocusStatus.failure);
      expect(bloc.state.visibleNews, isEmpty);
    });

    test('carteira nova com filtro ligado lê também o feed inteiro', () async {
      final bloc = await loaded();
      bloc.add(const NewsFeedFiltered(relevantOnly: true));
      await pumpEventQueue();
      asked.clear();
      bloc.add(const NewsFocusLoaded(portfolioTickers: ['CNTB3']));
      await pumpEventQueue();
      expect(
        asked,
        unorderedEquals(const [
          NewsFeedQuery(tickers: ['CNTB3']),
          NewsFeedQuery(tickers: ['CNTB3'], minImportance: 4),
        ]),
      );
      expect(bloc.state.allNews, hasLength(2));
    });

    test(
      'o ativo do endereço entra no pedido, mesmo fora da carteira',
      () async {
        final bloc = await loaded(ticker: 'cntx3');
        expect(asked.single.tickers, ['CNTX3', 'CNTA3']);
        expect(bloc.state.portfolioTickers, ['CNTA3']);
        bloc.add(const NewsTickerRequested('CNTY3'));
        await pumpEventQueue();
        expect(asked.last.tickers, ['CNTY3', 'CNTA3']);
        asked.clear();
        // Já está no pedido.
        bloc.add(const NewsTickerRequested('CNTY3'));
        await pumpEventQueue();
        expect(asked, isEmpty);
      },
    );
  });

  group('na tela', () {
    late List<String> opened;
    setUp(() {
      opened = [];
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(_links, (call) async {
        opened.add((call.arguments as Map)['url'] as String);
        return true;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(_links, null));
    });

    Future<void> open(
      WidgetTester tester,
      NewsStoryKind kind, {
      double width = _wide,
      bool dark = true,
    }) async {
      await showCume(tester, NewsStory(kind, key: ValueKey(kind)), (
        width: width,
        scale: 1,
        dark: dark,
        masked: false,
      ), height: 3000);
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    }

    Future<void> tap(WidgetTester tester, Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    for (final width in [_phone, 1024.0, _wide]) {
      for (final dark in [true, false]) {
        testWidgets('cabe em $width, escuro=$dark', (tester) async {
          for (final kind in NewsStoryKind.values) {
            await open(tester, kind, width: width, dark: dark);
            expect(
              cumeProblems(tester, (
                width: width,
                scale: 1,
                dark: dark,
                masked: false,
              )).where((p) => p.startsWith('prosa')),
              isEmpty,
              reason: kind.name,
            );
          }
        });
      }
    }

    testWidgets('item completo: tipo, destaque, resumo e marca de IA', (
      tester,
    ) async {
      await open(tester, NewsStoryKind.ready);
      expect(find.text('Resultados'), findsOneWidget);
      // Só os de relevância 4 e 5.
      expect(find.text('Destaque'), findsNWidgets(2));
      final summary = tester.widget<Text>(
        find.textContaining('A companhia fictícia divulgou'),
      );
      expect(summary.maxLines, 2);
      expect(find.textContaining('Gerado por IA'), findsWidgets);
      // O sentimento não aparece na lista, nem com cor.
      expect(find.textContaining('Positivo'), findsNothing);
      for (final badge in tester.widgetList<CntBadge>(find.byType(CntBadge))) {
        expect(badge.tone, isNot(CntTone.positive));
        expect(badge.tone, isNot(CntTone.negative));
      }
    });

    testWidgets('item de reserva: título, veículo e hora, sem selo vazio', (
      tester,
    ) async {
      await open(tester, NewsStoryKind.ready);
      final entry = find.ancestor(
        of: find.text(newsStoryPlain.title),
        matching: find.byType(CntPressable),
      );
      expect(
        find.descendant(of: entry.first, matching: find.byType(CntBadge)),
        findsNothing,
      );
      expect(
        find.descendant(
          of: entry.first,
          matching: find.textContaining('Portal de Exemplo · '),
        ),
        findsOneWidget,
      );
      await tap(tester, find.text(newsStoryPlain.title));
      expect(find.text('Ler na fonte'), findsOneWidget);
      expect(find.text('Pontos principais'), findsNothing);
      expect(find.text('Fontes'), findsNothing);
      expect(
        find.descendant(
          of: find.byType(NewsDetails),
          matching: find.textContaining('IA'),
        ),
        findsNothing,
      );
    });

    testWidgets('painel: aviso de IA, pontos e cada fonte com o seu link', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await open(tester, NewsStoryKind.ready);
      await tap(tester, find.text(newsStoryFull.title));
      expect(
        find.text('Resumo gerado por IA a partir das fontes.'),
        findsOneWidget,
      );
      expect(find.text('Pontos principais'), findsOneWidget);
      expect(find.text('Positivo'), findsOneWidget);
      await tap(tester, find.text('Veículo Dois'));
      expect(opened, ['https://example.com/fonte-2']);
      // Sem endereço, a fonte aparece e não finge ser link.
      await tester.tap(find.text('Veículo Três'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(opened, hasLength(1));
      expect(
        find.bySemanticsLabel(
          RegExp('Veículo Três.*Link indisponível', dotAll: true),
        ),
        findsWidgets,
      );
      handle.dispose();
    });

    testWidgets('no celular o painel é uma folha', (tester) async {
      await open(tester, NewsStoryKind.ready, width: _phone);
      await tap(tester, find.text(newsStoryFull.title));
      expect(find.text('Fontes'), findsOneWidget);
    });

    testWidgets('Relevantes e tipo filtram pela API e podem ser retirados', (
      tester,
    ) async {
      await open(tester, NewsStoryKind.ready);
      expect(find.text(newsStoryPlain.title), findsOneWidget);
      await tap(tester, find.text('Filtros'));
      await tap(tester, find.text('Relevantes'));
      await tap(tester, find.text('Aplicar filtros'));
      expect(find.text(newsStoryPlain.title), findsNothing);
      expect(find.text('Resultados: 2'), findsOneWidget);
      await tap(tester, find.byTooltip('Remover Relevantes'));
      expect(find.text(newsStoryPlain.title), findsOneWidget);

      await tap(tester, find.text('Filtros'));
      await tap(tester, find.text('Recompra'));
      await tap(tester, find.text('Aplicar filtros'));
      expect(find.text('Nada nestes filtros'), findsOneWidget);
      await tap(tester, find.text('Limpar filtros').last);
      expect(find.text(newsStoryPlain.title), findsOneWidget);
    });

    testWidgets('sem a BRAPI: aviso, e o filtro vazio diz por quê', (
      tester,
    ) async {
      await open(tester, NewsStoryKind.ready);
      expect(find.textContaining('não respondeu por completo'), findsNothing);
      await open(tester, NewsStoryKind.sourceDown);
      expect(
        find.textContaining('A fonte dos resumos não respondeu por completo'),
        findsOneWidget,
      );
      expect(find.textContaining('brapi'), findsNothing);
      await tap(tester, find.text('Filtros'));
      await tap(tester, find.text('Relevantes'));
      await tap(tester, find.text('Aplicar filtros'));
      expect(
        find.textContaining('Só ela informa tipo e relevância'),
        findsOneWidget,
      );
    });
  });
}
