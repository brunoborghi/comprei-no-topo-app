import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_summit_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_range_bar.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/purchase_reading.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/purchase_reading_cubit.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/position_summit.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Market extends Mock implements LiveMarketRepository {}

final _start = DateTime.utc(2025, 1, 2);

/// Um preço por dia, de 10 a 20, por pouco mais de um ano.
CandleSeriesEntity _series() => CandleSeriesEntity(
  symbol: 'VALE3',
  resolvedSymbol: 'VALE3',
  name: 'Vale',
  exchange: 'B3',
  range: '5y',
  interval: '1d',
  currency: 'BRL',
  isIntraday: false,
  fetchedAt: _start,
  bars: [
    for (var i = 0; i < 500; i++)
      CandleBarEntity(
        time: _start.add(Duration(days: i)).millisecondsSinceEpoch ~/ 1000,
        open: 10 + i / 50,
        high: 10.1 + i / 50,
        low: 9.9 + i / 50,
        close: 10 + i / 50,
        volume: 1,
      ),
  ],
);

PortfolioTransactionEntity _buy(String id, DateTime at, double price) =>
    PortfolioTransactionEntity(
      id: id,
      ownerId: 'uid',
      ticker: 'VALE3',
      type: TransactionType.compra,
      group: TransactionType.compra.defaultGroup,
      assetClass: AssetClass.acoesBr,
      feesBrl: 0,
      status: '',
      notes: '',
      updatedAt: at,
      date: at.toIso8601String().substring(0, 10),
      quantity: 10,
      unitPrice: price,
      totalBrl: price * 10,
      currency: CurrencyCode.brl,
      createdAt: at,
    );

final _asset = PortfolioAssetEntity(
  id: 'VALE3',
  ownerId: 'uid',
  ticker: 'VALE3',
  name: 'Vale',
  assetClass: AssetClass.acoesBr,
  sector: 'Teste',
  currency: CurrencyCode.brl,
  quantity: 20,
  avgPrice: 14,
  currentPrice: 20,
  fxRate: 1,
  balanceBrl: 400,
  investedBrl: 280,
  weightPct: 10,
  createdAt: _start,
  updatedAt: _start,
);

void main() {
  late SharedPreferences prefs;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  _Market market({Result<CandleSeriesEntity>? answer}) {
    final repository = _Market();
    when(
      () => repository.fetchCandles(
        read: any(named: 'read'),
        symbol: any(named: 'symbol'),
        range: any(named: 'range'),
        interval: any(named: 'interval'),
      ),
    ).thenAnswer((_) async => answer ?? Success(_series()));
    return repository;
  }

  group('leitura', () {
    final buys = [
      _buy('a', _start.add(const Duration(days: 100)), 12),
      _buy('b', _start.add(const Duration(days: 200)), 14),
    ];

    test('pede as velas uma vez e avalia quando chegam', () async {
      final repository = market();
      final cubit = PurchaseReadingCubit(LoadMarketCandles(repository));
      cubit.show('VALE3', buys.take(1).toList());
      expect(cubit.state.loading, isTrue);
      expect(cubit.state.reading.total, 1);
      expect(cubit.state.reading.assessed, 0);
      cubit.show('VALE3', buys);
      await pumpEventQueue();
      expect(cubit.state.loading, isFalse);
      expect(cubit.state.reading.assessed, 2);
      expect(cubit.state.reading.nearTop, 2);
      cubit.show('VALE3', buys.take(1).toList());
      await pumpEventQueue();
      expect(cubit.state.reading.assessed, 1);
      verify(
        () => repository.fetchCandles(
          read: any(named: 'read'),
          symbol: 'VALE3',
          range: '5y',
          interval: '1d',
        ),
      ).called(1);
      await cubit.close();
    });

    test('sem compra, sem mercado ou com falha, não avalia', () async {
      final repository = market(answer: const Err(NetworkFailure()));
      final cubit = PurchaseReadingCubit(LoadMarketCandles(repository));
      cubit.show('VALE3', const []);
      cubit.show('CDB', buys, listed: false);
      await pumpEventQueue();
      verifyNever(
        () => repository.fetchCandles(
          read: any(named: 'read'),
          symbol: any(named: 'symbol'),
          range: any(named: 'range'),
          interval: any(named: 'interval'),
        ),
      );
      cubit.show('VALE3', buys);
      await pumpEventQueue();
      expect(cubit.state.loading, isFalse);
      expect(cubit.state.reading.total, 2);
      expect(cubit.state.reading.assessed, 0);
      await cubit.close();
    });
  });

  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    BlocProvider(
      create: (_) => PrivacyCubit(SharedDevicePreferences(prefs)),
      child: MaterialApp(
        theme: CntTheme.dark(),
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    ),
  );

  testWidgets('a tira conta as compras e diz quantas avaliou', (tester) async {
    final reading = readPurchases([
      _buy('0', DateTime.utc(2024, 5, 2), 9),
      _buy('a', _start.add(const Duration(days: 100)), 12),
      _buy('b', _start.add(const Duration(days: 200)), 14),
    ], _series().bars);
    await pump(
      tester,
      CntVoice(
        playful: true,
        child: PurchaseReadingStrip(reading: reading, averagePrice: 12),
      ),
    );
    expect(find.text('2 de 2'), findsOneWidget);
    expect(find.textContaining('2 de 3 avaliadas'), findsOneWidget);
    expect(
      find.textContaining('Acontece nas melhores carteiras.'),
      findsOneWidget,
    );
    expect(find.text('Melhor compra'), findsOneWidget);
    expect(find.text('Pior compra'), findsOneWidget);
    expect(find.byType(CntRangeBar), findsOneWidget);
    await pump(
      tester,
      CntVoice(playful: false, child: PurchaseReadingStrip(reading: reading)),
    );
    expect(find.text('Compras'), findsOneWidget);
    // O rótulo já diz "perto da máxima": a legenda só dá o período.
    expect(find.text('52 semanas · 2 de 3 avaliadas'), findsOneWidget);
    expect(find.textContaining('Perto da máxima'), findsNothing);
    expect(find.textContaining('melhores carteiras'), findsNothing);
    expect(find.byType(CntRangeBar), findsNothing);
  });

  testWidgets('sem velas, diz que não há com o que comparar', (tester) async {
    await pump(
      tester,
      PurchaseReadingStrip(
        reading: readPurchases([_buy('a', _start, 12)], const []),
      ),
    );
    expect(find.text('Sem preços da época para comparar'), findsOneWidget);
    expect(find.text('Melhor compra'), findsNothing);
  });

  testWidgets('compras do mesmo mês dividem um alfinete no gráfico', (
    tester,
  ) async {
    await pump(
      tester,
      PositionSummit(
        asset: _asset,
        masked: false,
        points: [
          for (final (i, value) in const [100.0, 200.0, 150.0, 160.0].indexed)
            WealthPoint(
              label: '0${i + 1}/2025',
              wealth: value,
              date: DateTime(2025, i + 2, 0),
            ),
        ],
        transactions: [
          _buy('a', DateTime.utc(2025, 2, 3), 10),
          _buy('b', DateTime.utc(2025, 2, 20), 12),
          _buy('c', DateTime.utc(2025, 4, 1), 13),
          // Antes da série: não tem onde marcar.
          _buy('d', DateTime.utc(2024, 4, 1), 8),
        ],
      ),
    );
    final pins = tester
        .widget<CntSummitChart>(find.byType(CntSummitChart))
        .pins;
    expect([for (final pin in pins) pin.index], [1, 3]);
    expect(pins.first.spoken, startsWith('2 compras em '));
    expect(pins.first.spoken, contains('20 a R\$\u00a011,00 em média'));
  });
}
