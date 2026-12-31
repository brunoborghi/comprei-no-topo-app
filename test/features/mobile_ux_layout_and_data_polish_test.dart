import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/market_news/data/repositories/live_market_repository_impl.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/market_indices_and_news_row.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockDio extends Mock implements Dio {}

class _MockFirestore extends Mock implements FirebaseFirestore {}

class _MockPrefs extends Mock implements SharedPreferences {}

void main() {
  group('mobile-ux-layout-and-data-polish', () {
    test(
      'LiveMarketRepositoryImpl propaga NetworkFailure em timeout sem fallback sintético',
      () async {
        final dio = _MockDio();
        final firestore = _MockFirestore();
        final prefs = _MockPrefs();

        when(
          () => dio.get<Map<String, dynamic>>(
            any(),
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenThrow(
          DioException(
            requestOptions: RequestOptions(path: '/api/market/candles'),
            type: DioExceptionType.connectionTimeout,
          ),
        );

        final repo = LiveMarketRepositoryImpl(dio, firestore, prefs);

        final ifixRes = await repo.fetchCandles(symbol: 'IFIX');
        expect(ifixRes.isSuccess, isFalse);
        expect(ifixRes.failureOrNull, isA<NetworkFailure>());
      },
    );

    testWidgets(
      'MarketIndicesAndNewsRow alinha todos os títulos de notícias na mesma margem esquerda em 390x844',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            theme: CntTheme.dark(),
            home: Scaffold(
              body: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: MarketIndicesAndNewsRow(
                  liveQuotes: {},
                  isWide: false,
                  news: [
                    NewsItemEntity(
                      id: '1',
                      title: 'Copom mantém postura cautelosa e curva DI',
                      publisher: 'Focus BCB',
                      link: 'https://example.com/1',
                      publishedAt: DateTime.utc(2026, 12, 22, 12),
                      category: 'Macro',
                      relatedTickers: [],
                      source: 'rss',
                    ),
                    NewsItemEntity(
                      id: '2',
                      title: 'Fundos imobiliários de logística reportam vacância',
                      publisher: 'CVM / B3',
                      link: 'https://example.com/2',
                      publishedAt: DateTime.utc(2026, 12, 21, 17),
                      category: 'FIIs',
                      relatedTickers: [],
                      source: 'rss',
                    ),
                  ],
                  focusIndicators: [],
                ),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);

        final firstTitle = find.textContaining('Copom mantém postura');
        final fourthTitle = find.textContaining('Fundos imobiliários');
        expect(firstTitle, findsOneWidget);
        expect(fourthTitle, findsOneWidget);

        final dx1 = tester.getRect(firstTitle).left;
        final dx4 = tester.getRect(fourthTitle).left;
        expect((dx1 - dx4).abs(), lessThan(1.0));
      },
    );
  });
}
