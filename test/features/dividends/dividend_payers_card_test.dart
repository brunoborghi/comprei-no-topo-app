import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_month_strip.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/widgets/dividend_payers_card.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Finder _amount(double value) => find.byWidgetPredicate(
  (widget) => widget is CntAmount && widget.value == value,
);

void main() {
  final now = DateTime.utc(2026, 5, 15);
  PortfolioTransactionEntity income(
    String ticker,
    String date,
    double amount,
  ) => PortfolioTransactionEntity(
    id: '$ticker-$date',
    ownerId: 'test',
    date: date,
    group: TransactionGroup.renda,
    type: TransactionType.dividendo,
    ticker: ticker,
    assetClass: ticker == 'FUND11' ? AssetClass.fiis : AssetClass.acoesBr,
    totalBrl: amount,
    feesBrl: 0,
    status: 'Confirmado',
    notes: '',
    createdAt: now,
    updatedAt: now,
  );
  final assets = [
    for (final ticker in ['FUND11', 'ACAO3'])
      PortfolioAssetEntity(
        id: ticker,
        ownerId: 'test',
        ticker: ticker,
        name: ticker,
        assetClass: ticker == 'FUND11' ? AssetClass.fiis : AssetClass.acoesBr,
        sector: 'Teste',
        currency: CurrencyCode.brl,
        quantity: 10,
        avgPrice: 10,
        currentPrice: 10,
        fxRate: 1,
        balanceBrl: 100,
        investedBrl: 100,
        createdAt: now,
        updatedAt: now,
        dy12m: ticker == 'FUND11' ? 0 : 8.3,
        yoc12m: ticker == 'FUND11' ? 4.2 : 3.7,
      ),
  ];
  final summary = const DividendsAnalyticsService().computeSummary(
    assets: assets,
    now: now,
    transactions: [
      income('FUND11', '2026-02-01', 20),
      income('FUND11', '2026-02-10', 10),
      income('FUND11', '2026-04-01', 30),
      income('ACAO3', '2026-03-04', 25),
      income('EXEMP4', '2026-03-04', 15),
      income('ACAO3', '2026-06-04', 38),
      income('ACAO3', '2026-08-04', 12),
      income('FUND11', '2025-12-01', 200),
    ],
  );
  late PrivacyCubit privacy;
  DividendPayerRank? opened;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    privacy = PrivacyCubit(
      SharedDevicePreferences(await SharedPreferences.getInstance()),
    );
    opened = null;
  });
  tearDown(() async {
    await privacy.close();
  });

  Future<void> render(
    WidgetTester tester, {
    double width = 1260,
    double scale = 1,
    bool withIndicators = true,
  }) async {
    await tester.binding.setSurfaceSize(Size(width, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    AssetClass? assetClass;
    bool announced = false, ascending = false;
    var sort = PayerSort.valor;
    await tester.pumpWidget(
      BlocProvider.value(
        value: privacy,
        child: MaterialApp(
          theme: CntTheme.light(),
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(
                size: Size(width, 1000),
                textScaler: TextScaler.linear(scale),
              ),
              child: SingleChildScrollView(
                child: StatefulBuilder(
                  builder: (context, update) => DividendPayersCard(
                    year: 2026,
                    summary: summary,
                    assets: withIndicators ? assets : const [],
                    assetClass: assetClass,
                    sort: sort,
                    announced: announced,
                    ascending: ascending,
                    onClassChanged: (v) => update(() => assetClass = v),
                    onStatusChanged: (v) => update(() => announced = v),
                    onSort: (v) => update(() {
                      ascending = v == sort && !ascending;
                      sort = v;
                    }),
                    onOpen: (p, events) => opened = p,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'ordena por indicador sem misturar ausência com zero e abre o pagador',
    (tester) async {
      await render(tester);
      double top(String ticker) => tester.getTopLeft(find.text(ticker)).dy;
      expect(find.text('2 meses'), findsOneWidget);
      expect(find.text('3 registros'), findsOneWidget);
      expect(find.text('01/04/2026'), findsOneWidget);
      expect(find.textContaining('3 pagadores'), findsOneWidget);
      expect(find.text('60,0%'), findsOneWidget);
      expect(top('FUND11'), lessThan(top('ACAO3')));
      await tap(tester, 'Rend. 12m');
      expect(top('ACAO3'), lessThan(top('FUND11')));
      expect(top('FUND11'), lessThan(top('EXEMP4')));
      await tap(tester, 'Rend. 12m');
      expect(top('FUND11'), lessThan(top('ACAO3')));
      expect(top('ACAO3'), lessThan(top('EXEMP4')));
      await tap(tester, 'EXEMP4');
      expect(opened?.totalBrl, 15);
      await privacy.setMasked(true);
      await tester.pumpAndSettle();
      for (final value in [
        '60,0%',
        '8,30%',
        '4,20%',
        '2 meses',
        '01/04/2026',
        '3 registros',
      ]) {
        expect(find.textContaining(value), findsWidgets);
      }
      expect(find.byType(CntMonthStrip), findsWidgets);
      for (final value in ['60,00', '100,00']) {
        expect(find.textContaining(value, findRichText: true), findsNothing);
      }
    },
  );

  testWidgets(
    'recalcula o total por classe, separa anúncios e permite limpar o filtro',
    (tester) async {
      await render(tester);
      await tap(tester, 'Todas as classes');
      await tap(tester, 'FIIs');
      expect(find.text('ACAO3'), findsNothing);
      expect(find.text('100,0%'), findsOneWidget);
      expect(
        find.textContaining('${AppFormatters.brl(60)} recebidos'),
        findsOneWidget,
      );
      await tap(tester, 'Anunciado');
      await tap(tester, 'Ver todas as classes');
      expect(find.text('2 meses'), findsOneWidget);
      expect(find.text('04/06/2026'), findsOneWidget);
      expect(_amount(50), findsOneWidget);
      await tap(tester, 'ACAO3');
      expect(opened?.totalBrl, 50);
      expect(opened?.sharePct, 100);
    },
  );

  testWidgets(
    'sem indicadores, mostra o histórico e ordena por meses com renda',
    (tester) async {
      await render(tester, withIndicators: false);
      expect(find.text('Rend. 12m'), findsNothing);
      expect(find.text('Sobre o custo'), findsNothing);
      expect(find.text('3 registros'), findsOneWidget);
      await tap(tester, 'Meses com renda');
      await tap(tester, 'Meses com renda');
      expect(
        tester.getTopLeft(find.text('ACAO3')).dy,
        lessThan(tester.getTopLeft(find.text('FUND11')).dy),
      );
    },
  );

  testWidgets('ordenação compacta funciona e suporta fonte ampliada', (
    tester,
  ) async {
    await render(tester, width: 390);
    await tap(tester, 'Valor');
    await tap(tester, 'Sobre o custo');
    expect(find.textContaining('Sobre o custo  4,20%'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await render(tester, width: 320, scale: 1.6);
    expect(find.text('FUND11'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
