import 'dart:async';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/news_reading.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/market_indices_and_news_row.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _Market extends Mock implements LiveMarketRepository {}

NewsItemEntity _headline(String title) => NewsItemEntity(
  id: title,
  title: title,
  publisher: 'Jornal',
  link: '',
  publishedAt: DateTime.utc(2026),
  category: '',
  relatedTickers: const [],
  source: 'local',
);

FeedItems<NewsItemEntity> _feed(List<NewsItemEntity> items) =>
    FeedItems(items, partial: false);

void main() {
  setUpAll(() => registerFallbackValue(const NewsFeedQuery()));
  testWidgets(
    'Focus starts first, news waits for holdings and stays scoped to the owner',
    (tester) async {
      final repo = _Market();
      final pending = Completer<Result<FeedItems<NewsItemEntity>>>();
      final calls = <List<String>>[];
      when(() => repo.fetchFocusIndicators(read: any(named: 'read')))
          .thenAnswer(
            (_) async => const Success(
              FocusBulletinEntity(
                indicators: [],
                source: 'test',
                updatedAt: '2026-12-26',
              ),
            ),
          );
      when(() => repo.fetchNewsFeed(any(), read: any(named: 'read')))
          .thenAnswer((call) async {
            final tickers =
                (call.positionalArguments.first as NewsFeedQuery).tickers;
            calls.add(tickers);
            return tickers.contains('A3')
                ? pending.future
                : Success(_feed([_headline('Titular B')]));
          });

      Future<void> render(String owner, bool loading) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: CntTheme.dark(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: MarketIndicesAndNewsRow(
                  key: ValueKey(('news', owner)),
                  repository: repo,
                  pendingPortfolio: loading,
                  portfolioTickers: loading ? [] : ['${owner}3'],
                  liveQuotes: const {},
                  isWide: false,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
      }

      await render('A', true);
      verify(() => repo.fetchFocusIndicators(read: any(named: 'read')))
          .called(1);
      expect(calls, isEmpty);
      await render('A', false);
      await render('A', true);
      await render('A', false);
      expect(calls, [
        ['A3'],
      ]);
      await render('B', false);
      await tester.pump();
      expect(calls, [
        ['A3'],
        ['B3'],
      ]);
      verify(() => repo.fetchFocusIndicators(read: any(named: 'read')))
          .called(1);
      pending.complete(Success(_feed([_headline('Titular A')])));
      await tester.pumpAndSettle();
      expect(find.text('Titular A'), findsNothing);
      expect(find.text('Titular B'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('falha não vira lista vazia e a leitura pode ser refeita', (
    tester,
  ) async {
    final repo = _Market();
    var news = 0, focus = 0;
    when(() => repo.fetchFocusIndicators(read: any(named: 'read')))
        .thenAnswer((_) async {
          focus++;
          return const Err(NetworkFailure());
        });
    when(() => repo.fetchNewsFeed(any(), read: any(named: 'read'))).thenAnswer(
      (_) async => ++news == 1
          ? const Err(NetworkFailure())
          : Success(_feed([_headline('Voltou')])),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: MarketIndicesAndNewsRow(
              repository: repo,
              liveQuotes: const {},
              isWide: false,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma notícia disponível no momento.'), findsNothing);
    expect(find.textContaining('as notícias'), findsWidgets);
    expect(find.textContaining('o Boletim Focus'), findsWidgets);

    final retry = find.text('Tentar de novo').last;
    await tester.ensureVisible(retry);
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(find.text('Voltou'), findsOneWidget);
    expect((news, focus), (2, 1), reason: 'só a parte que falhou é refeita');
    expect(tester.takeException(), isNull);
  });
}
