import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/income_by_position.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/position_insights.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/pages/assets_page.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/position_reference.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/tap_tab.dart';

class _MockPortfolioBloc extends Mock implements PortfolioBloc {}

void main() {
  final now = DateTime.utc(2026, 12, 18);
  PortfolioAssetEntity asset({required String ticker, bool gap = false}) {
    return PortfolioAssetEntity(
      id: 'asset_$ticker',
      ownerId: 'guest',
      ticker: ticker,
      name: ticker,
      assetClass: AssetClass.acoesBr,
      sector: 'Teste',
      currency: CurrencyCode.brl,
      quantity: 10,
      avgPrice: 10,
      currentPrice: 12,
      fxRate: 1,
      balanceBrl: 120,
      investedBrl: 100,
      pricing: gap
          ? const {'reason': 'missing_price', 'valueBrl': null, 'costBrl': 100}
          : null,
      createdAt: now,
      updatedAt: now,
    );
  }

  test(
    'Pregão distingue estabilidade de ausência e ordena só valores observados',
    () {
      final up = asset(ticker: 'ALTA3').copyWith(dailyChangePct: 2);
      final down = asset(ticker: 'BAIXA3').copyWith(dailyChangePct: -1);
      final even = asset(ticker: 'EST4').copyWith(dailyChangePct: 0);
      final fixed = asset(ticker: 'CDB')
          .copyWith(assetClass: AssetClass.rendaFixa, dailyChangePct: 5);
      final absent = asset(ticker: 'ZERO4').copyWith(priceChangePct: 5);
      final list = [fixed, down, absent, even, up];
      final data = PositionInsights(PortfolioSnapshot(assets: list), list);
      expect(data.observed, 3);
      expect(data.unchanged, 1);
      expect(data.leader, up);
      expect(data.laggard, down);
      expect(data.ordered(list, PositionOrder.session, true), [
        up,
        even,
        down,
        fixed,
        absent,
      ]);
      expect(data.ordered(list, PositionOrder.session, false), [
        down,
        even,
        up,
        fixed,
        absent,
      ]);
    },
  );

  test('Custo de referência não substitui a cotação de uma operação', () {
    final missing = asset(ticker: 'PETR4', gap: true);
    expect(missing.referenceBrl, 100);
    expect(missing.canSuggestQuote, isFalse);
    final quoted = asset(ticker: 'ITUB4');
    expect(quoted.referenceBrl, 120);
    expect(quoted.canSuggestQuote, isTrue);
  });

  test(
    'Renda por ticker, custo comparável e pesos da carteira sem refiltrar',
    () {
      final a = asset(ticker: 'ITUB4').copyWith(targetPct: 30);
      final b = asset(ticker: 'TAEE11');
      PortfolioTransactionEntity tx(
        String id,
        String date,
        String status, [
        String? ticker,
      ]) => PortfolioTransactionEntity(
        id: id,
        ownerId: a.ownerId,
        date: date,
        group: TransactionGroup.renda,
        type: TransactionType.dividendo,
        assetClass: a.assetClass,
        ticker: ticker ?? a.ticker,
        totalBrl: 120,
        feesBrl: 0,
        status: status,
        notes: '',
        createdAt: now,
        updatedAt: now,
      );
      final snapshot = PortfolioSnapshot(
        assets: [a, b],
        transactions: [
          tx('1', '2026-01-10', 'Pago'),
          tx('2', '2026-01-20', 'Pago'),
          tx('3', '2026-12-31', 'Pago'),
          tx('4', '2026-05-10', 'A receber'),
          tx('5', '2026-02-10', 'Cancelado'),
          tx('6', '2025-12-30', 'Pago'),
          tx('7', '2026-03-01', 'Pago', b.ticker),
        ],
      );
      final summary = const DividendsAnalyticsService().computeSummary(
        assets: snapshot.assets,
        transactions: snapshot.transactions
            .where((t) => t.status != 'Cancelado')
            .toList(),
        now: now,
      );
      final map = IncomeByPosition(
        summary: summary,
        assets: [a],
        year: now.year,
        query: '',
        onlyHeld: true,
        frequencyFirst: false,
        now: now,
      );
      expect(map.total, 240);
      expect(map.frequency(map.rows.single), 1);
      expect(map.average(map.total), 20);
      expect(map.outside, 120);
      expect(map.yearTotal, 360);
      final filtered = IncomeByPosition(
        summary: summary,
        assets: [
          a,
          asset(ticker: 'XYZ3').copyWith(name: 'Empresa sem registro'),
        ],
        year: now.year,
        query: 'empresa',
        onlyHeld: false,
        frequencyFirst: true,
        now: now,
      );
      expect(filtered.rows.single.ticker, 'XYZ3');
      expect(filtered.frequency(filtered.rows.single), 0);
      expect(filtered.payers, 0);
      expect(filtered.yearTotal, 360);
      expect(filtered.heldTotal, 240);
      final data = PositionInsights(snapshot, [a]);
      expect(data.individual[a.id]!.gap, 20);
      expect(data.classes[a.assetClass]!.actual, 100);
      expect(data.result, 20);
      final gap = asset(ticker: 'ABCD3', gap: true);
      final partial = PositionInsights(PortfolioSnapshot(assets: [a, gap]), [
        a,
        gap,
      ]);
      expect(partial.cost, 100);
      expect(partial.partial, isTrue);
      expect(partial.incompleteWeights, isTrue);
    },
  );

  for (final width in [360.0, 1200.0]) {
    testWidgets('Filtra e limpa posições sem avaliação · $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final privacy = PrivacyCubit(
        SharedDevicePreferences(await SharedPreferences.getInstance()),
      );
      addTearDown(privacy.close);
      final bloc = _MockPortfolioBloc();
      when(() => bloc.state).thenReturn(
        PortfolioState(
          status: PortfolioLoadStatus.ready,
          isAuthenticated: true,
          snapshot: PortfolioSnapshot(
            assets: [
              asset(ticker: 'ITUB4'),
              asset(ticker: 'TAEE11', gap: true),
            ],
          ),
        ),
      );
      when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            AppPortfolioScope.value(value: bloc),
            BlocProvider<PrivacyCubit>.value(value: privacy),
          ],
          child: MaterialApp(
            theme: CntTheme.dark(),
            home: const Scaffold(body: AssetsPage()),
          ),
        ),
      );
      await tapTab(tester, find.text('Lista'));
      await tester.pumpAndSettle();

      int? listed() => tester
          .widget<CntUnderlineTabs<dynamic>>(
            find.byWidgetPredicate(
              (w) =>
                  w is CntUnderlineTabs &&
                  w.items.any((item) => item.label == 'Lista'),
            ),
          )
          .items
          .last
          .count;
      Future<void> tap(String label) async {
        final button = find.text(label).first;
        await Scrollable.ensureVisible(tester.element(button), alignment: 0.5);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
      }

      await tap('Filtros');
      await tap('Dados de avaliação ausentes');
      await tap('Aplicar filtros');
      expect(listed(), 1);
      expect(find.text('ITUB4'), findsNothing);
      expect(find.textContaining('Preço indisponível'), findsOneWidget);
      expect(find.textContaining('Custo R'), findsOneWidget);
      expect(find.textContaining('Sobre o custo 0,00%'), findsNothing);
      expect(find.text('Estratégia'), findsNothing);
      expect(listed(), 1);
      if (width >= 1000) {
        await tap('Cotação · Pregão');
        await tester.tap(find.byTooltip('Detalhes · TAEE11'));
        await tester.pumpAndSettle();
      } else {
        await tester.tap(find.byTooltip('Ordenar posições'));
        await tester.pumpAndSettle();
        expect(find.text('Ativo'), findsOneWidget);
        await tester.tap(find.text('Pregão').last);
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Detalhes · TAEE11'));
        await tester.pumpAndSettle();
      }
      expect(find.text('Preço usado no saldo'), findsNothing);
      expect(find.text('Proventos acumulados'), findsOneWidget);
      await privacy.setMasked(true);
      await tester.pumpAndSettle();
      expect(find.textContaining('Custo R'), findsNothing);
      await privacy.setMasked(false);
      await tester.pumpAndSettle();
      expect(find.textContaining('Custo R'), findsOneWidget);
      await tap('Dados de avaliação ausentes');
      expect(listed(), 2);
      expect(tester.takeException(), isNull);
    });
  }
}
