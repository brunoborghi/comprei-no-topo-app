import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/features/market_news/data/repositories/live_market_repository_impl.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockFirestore extends Mock implements FirebaseFirestore {}

class _MockPrefs extends Mock implements SharedPreferences {}

void main() {
  test(
    '36 tickers, duplicate across pages and no editorial time or link',
    () async {
      final dio = Dio();
      final repo = LiveMarketRepositoryImpl(
        dio,
        _MockFirestore(),
        _MockPrefs(),
      );
      var requests = 0;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) {
            requests++;
            expect(o.queryParameters['feedVersion'], 2);
            expect(
              (o.queryParameters['tickers'] as String).split(','),
              hasLength(36),
            );
            h.resolve(
              Response(
                requestOptions: o,
                data: <String, dynamic>{
                  'coverage': {'status': 'partial'},
                  'total': 3,
                  'items': [
                    for (final id in requests == 1 ? ['a', 'b'] : ['a'])
                      <String, dynamic>{
                        'id': id,
                        'title': 'Manchete',
                        'collectedAt': '2026-12-01T12:00:00Z',
                      },
                  ],
                },
              ),
            );
          },
        ),
      );
      final result = await repo.fetchNews(
        portfolioTickers: List.generate(36, (i) => 'TEST$i'),
      );
      final rows = result.dataOrNull!;
      expect(requests, 2);
      expect(rows, hasLength(2));
      expect((rows as FeedItems).partial, isTrue);
      expect(rows.first.link, isEmpty);
      expect(rows.first.publishedAt, isNull);
      expect(rows.first.collectedAt, isNotNull);
    },
  );
  test(
    'failed sources produce retryable failure and undated event survives retry',
    () async {
      final dio = Dio();
      final repo = LiveMarketRepositoryImpl(
        dio,
        _MockFirestore(),
        _MockPrefs(),
      );
      var offline = true;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) {
            h.resolve(
              Response(
                requestOptions: o,
                data: <String, dynamic>{
                  'coverage': {'status': offline ? 'unavailable' : 'partial'},
                  'items': [
                    if (!offline)
                      <String, dynamic>{
                        'id': 'event',
                        'source': 'b3',
                        'date': null,
                      },
                  ],
                },
              ),
            );
          },
        ),
      );
      expect((await repo.fetchNews()).failureOrNull, isNotNull);
      expect((await repo.fetchMarketCalendar()).failureOrNull, isNotNull);
      offline = false;
      final row = (await repo.fetchMarketCalendar()).dataOrNull!.single;
      expect(row.source, 'b3');
      expect(row.date, isEmpty);
      expect(row.recordDate, isNull);
    },
  );
}
