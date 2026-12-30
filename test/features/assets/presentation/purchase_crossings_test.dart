import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/purchase_reading.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/position_summit.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/purchase_crossings.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/purchase_reading_scope.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/cnt_app.dart';
import '../../../support/journey_tops_fixture.dart';

Widget _opener(ValueChanged<CntPathTarget>? onOpen, Widget child) {
  final page = SingleChildScrollView(child: child);
  return onOpen == null ? page : CntPathOpener(onOpen: onOpen, child: page);
}

void main() {
  Future<void> show(
    WidgetTester tester,
    Map<String, double> closes, {
    List<PortfolioTransactionEntity>? buys,
    bool holding = true,
    double scale = 1,
    ValueChanged<CntPathTarget>? onOpen,
  }) {
    final series = topsSeries('WEGE3', closes);
    return tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: Scaffold(
            body: _opener(
              onOpen,
              PurchaseCrossings(
                holding: holding,
                state: (
                  loading: false,
                  reading: readPurchases(
                    buys ?? [topsBuy('2025-07-10')],
                    series.bars,
                    currency: 'BRL',
                  ),
                  series: series,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('superada em 14 meses', (tester) async {
    await show(tester, overcomeCloses);
    expect(find.text('10/07/2025'), findsOneWidget);
    expect(find.text('Superada em 14 meses'), findsOneWidget);
    // O nome é só para o leitor de tela: o indicador acima já o mostra.
    expect(find.text('Compras perto da máxima'), findsNothing);
    expect(find.bySemanticsLabel('Compras perto da máxima'), findsOneWidget);
  });

  testWidgets('em travessia, com o tempo decorrido', (tester) async {
    await show(tester, crossingCloses, scale: 2);
    expect(find.text('Em travessia há 17 meses'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a linha em travessia leva aos Topos, sem abrir o registro', (
    tester,
  ) async {
    final opened = <CntPathTarget>[];
    await show(tester, crossingCloses, scale: 2, onOpen: opened.add);
    expect(tester.takeException(), isNull);
    final row = find.byType(CntPressable);
    expect(tester.getSize(row).height, greaterThanOrEqualTo(CntSize.touch));
    // A data é parte do alvo.
    await tester.tap(find.text('10/07/2025'));
    await tester.pumpAndSettle();
    expect(opened, [CntPathTarget.tops]);
    expect(find.byType(QuickComposerSheet), findsNothing);
  });

  testWidgets('a superada, e a em travessia sem destino, são só texto', (
    tester,
  ) async {
    await show(tester, overcomeCloses, onOpen: (_) {});
    expect(find.text('Superada em 14 meses'), findsOneWidget);
    expect(find.byType(CntPressable), findsNothing);
    await show(tester, crossingCloses);
    expect(find.text('Em travessia há 17 meses'), findsOneWidget);
    expect(find.byType(CntPressable), findsNothing);
  });

  testWidgets('a que nunca ficou abaixo, ou foi encerrada, vem sem situação', (
    tester,
  ) async {
    await show(tester, {...crossingCloses, '2026-12-28': 120});
    expect(find.text('10/07/2025'), findsOneWidget);
    expect(find.textContaining('uperada'), findsNothing);
    expect(find.textContaining('ravessia'), findsNothing);
    await show(tester, crossingCloses, holding: false);
    expect(find.text('10/07/2025'), findsOneWidget);
    expect(find.textContaining('ravessia'), findsNothing);
  });

  testWidgets('sem compra perto da máxima, altura zero', (tester) async {
    await show(tester, overcomeCloses, buys: [topsBuy('2020-01-02')]);
    expect(tester.getSize(find.byType(PurchaseCrossings)).height, 0);
  });

  testWidgets('mostra cinco e abre as outras', (tester) async {
    await show(
      tester,
      overcomeCloses,
      buys: [for (var i = 0; i < 7; i++) topsBuy('2025-07-10', id: '$i')],
    );
    expect(find.text('10/07/2025'), findsNWidgets(5));
    await tester.tap(find.text('Ver mais 2'));
    await tester.pump();
    expect(find.text('10/07/2025'), findsNWidgets(7));
  });

  testWidgets('no Raio-X, fica abaixo da tira das compras, sem vão se vazia', (
    tester,
  ) async {
    Future<void> open(String bought) async {
      final series = topsSeries('WEGE3', overcomeCloses);
      final market = HeldMarket();
      final privacy = await testPrivacy();
      addTearDown(privacy.close);
      await tester.pumpWidget(
        cntApp(
          PurchaseReadingHost(
            key: UniqueKey(),
            load: () => LoadMarketCandles(market),
            ticker: 'WEGE3',
            transactions: [topsBuy(bought)],
            child: PositionSummit.purchases(
              asset: topsAsset('WEGE3'),
              transactions: [topsBuy(bought)],
              masked: false,
            ),
          ),
          privacy: privacy,
        ),
      );
      expect(market.symbols, ['WEGE3']);
      market.requests.single.answer.complete(Success(series));
      await tester.pumpAndSettle();
    }

    final strip = find.byType(PurchaseReadingStrip);
    final list = find.byType(PurchaseCrossings);
    await open('2025-07-10');
    expect(find.text('Superada em 14 meses'), findsOneWidget);
    expect(tester.getTopLeft(list).dy, tester.getBottomLeft(strip).dy);
    await open('2020-01-02');
    expect(tester.getSize(list).height, 0);
    expect(tester.takeException(), isNull);
  });
}
