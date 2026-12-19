import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/market_news/data/repositories/live_market_repository_impl.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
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
      'LiveMarketRepositoryImpl fallback offline respeita escala realista para IFIX, IBOV e BTC',
      () async {
        final dio = _MockDio();
        final firestore = _MockFirestore();
        final prefs = _MockPrefs();

        when(
          () => dio.get<Map<String, dynamic>>(
            any(),
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
          ),
        ).thenThrow(
          DioException(
            requestOptions: RequestOptions(path: '/api/market/candles'),
            type: DioExceptionType.connectionTimeout,
          ),
        );

        final repo = LiveMarketRepositoryImpl(dio, firestore, prefs);

        final ifixRes = await repo.fetchCandles(symbol: 'IFIX');
        expect(ifixRes.isSuccess, isTrue);
        final ifix = ifixRes.dataOrNull!;
        expect(ifix.regularMarketPrice, greaterThan(2000));
        expect(ifix.regularMarketPrice, lessThan(5000));

        final ibovRes = await repo.fetchCandles(symbol: 'IBOV');
        expect(ibovRes.isSuccess, isTrue);
        expect(ibovRes.dataOrNull!.regularMarketPrice, greaterThan(80000));

        final btcRes = await repo.fetchCandles(symbol: 'BTC');
        expect(btcRes.isSuccess, isTrue);
        expect(btcRes.dataOrNull!.regularMarketPrice, greaterThan(50000));
        expect(btcRes.dataOrNull!.currency, 'USD');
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
            home: const Scaffold(
              body: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: MarketIndicesAndNewsRow(
                  liveQuotes: {},
                  isWide: false,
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
