import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_heat_grid.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/app/risk_cerrado.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/pages/assets_page.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividend_ledger_service.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/bloc/dividends_ledger_bloc.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/pages/dividends_ledger_page.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/tax_report_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/fire_simulator_cubit.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/fire_simulator_page.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/tax_report_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/bloc/risk_cerrado_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_cerrado_notes_repository.dart';
import '../tax_response.dart';

class _MockPortfolioBloc extends Mock implements PortfolioBloc {}

void main() {
  final now = DateTime.utc(2026, 12, 18);

  PortfolioAssetEntity stock() {
    return PortfolioAssetEntity(
      id: 'asset_ITUB4',
      ownerId: 'uid',
      ticker: 'ITUB4',
      name: 'Itaú',
      assetClass: AssetClass.acoesBr,
      sector: 'Bancos',
      currency: CurrencyCode.brl,
      quantity: 10,
      avgPrice: 10,
      currentPrice: 12,
      fxRate: 1,
      balanceBrl: 120,
      investedBrl: 100,
      weightPct: 31.3,
      dy12m: 8.4,
      dailyChangePct: 1.2,
      profitabilityPct: 20,
      createdAt: now,
      updatedAt: now,
    );
  }

  Future<PrivacyCubit> maskedPrivacy() async {
    SharedPreferences.setMockInitialValues({
      'comprei_no_topo_privacy_masked': true,
    });
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    return PrivacyCubit(prefs);
  }

  _MockPortfolioBloc portfolioBloc(PortfolioSnapshot snapshot) {
    final bloc = _MockPortfolioBloc();
    when(() => bloc.state).thenReturn(
      PortfolioState(
        status: PortfolioLoadStatus.ready,
        snapshot: snapshot,
        summary: const PortfolioValuationService().computeSummary(snapshot),
      ),
    );
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => bloc.close()).thenAnswer((_) async {});
    return bloc;
  }

  testWidgets(
    'privacidade mascara dinheiro e quantidade e mantém percentuais',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final privacy = await maskedPrivacy();
      addTearDown(privacy.close);
      final asset = stock();
      final snapshot = PortfolioSnapshot(assets: [asset]);
      final summary = const PortfolioValuationService().computeSummary(
        snapshot,
      );
      final bloc = portfolioBloc(snapshot);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            AppPortfolioScope.value(value: bloc),
            BlocProvider<PrivacyCubit>.value(value: privacy),
          ],
          child: MaterialApp(
            theme: CntTheme.light(),
            home: Scaffold(
              body: ListView(
                children: [
                  ExecutiveKpiStrip(
                    summary: summary,
                    assetCount: 1,
                    totalProfitabilityPct: 20,
                  ),
                  OperationalTriad(
                    summary: summary,
                    activeAlertTickers: const [],
                    isWide: true,
                  ),
                  const SizedBox(height: 800, child: AssetsPage()),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.text(AssetClass.acoesBr.label).last);
      await tester.pumpAndSettle();
      expect(
        find.textContaining(RegExp(r'R\$ ?[0-9]'), findRichText: true),
        findsNothing,
      );
      expect(
        find.textContaining('R\$ •••••', findRichText: true),
        findsWidgets,
      );
      expect(find.textContaining('20,00%'), findsWidgets);
      expect(find.textContaining('31,3%'), findsWidgets);
      expect(find.textContaining('•%', findRichText: true), findsNothing);
      expect(find.textContaining('Resultado %'), findsWidgets);
      expect(find.textContaining(RegExp(r'DY \d')), findsWidgets);
      expect(find.textContaining('da meta'), findsNothing);
    },
  );

  testWidgets('mapa, FIRE, IR e aporte escondem só dinheiro e quantidade', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final privacy = await maskedPrivacy();
    addTearDown(privacy.close);
    final asset = stock();
    final income = PortfolioTransactionEntity(
      id: 'div1',
      ownerId: 'uid',
      date: '2026-05-10',
      group: TransactionGroup.renda,
      type: TransactionType.dividendo,
      ticker: 'ITUB4',
      assetClass: AssetClass.acoesBr,
      totalBrl: 150,
      feesBrl: 0,
      status: 'Confirmado',
      notes: 'Dividendo',
      createdAt: now,
      updatedAt: now,
    );
    final buy = PortfolioTransactionEntity(
      id: 'buy1',
      ownerId: 'uid',
      date: '2026-01-10',
      group: TransactionGroup.negociacao,
      type: TransactionType.compra,
      ticker: 'ITUB4',
      assetClass: AssetClass.acoesBr,
      quantity: 10,
      unitPrice: 10,
      totalBrl: 100,
      feesBrl: 0,
      status: 'Confirmado',
      notes: 'Compra',
      createdAt: now,
      updatedAt: now,
    );
    final snapshot = PortfolioSnapshot(
      assets: [asset],
      transactions: [buy, income],
    );
    final bloc = portfolioBloc(snapshot);

    if (getIt.isRegistered<DividendsLedgerBloc>()) {
      await getIt.unregister<DividendsLedgerBloc>();
    }
    getIt.registerFactory<DividendsLedgerBloc>(
      () => DividendsLedgerBloc.withoutMarket(
        const DividendLedgerService(DividendsAnalyticsService()),
      ),
    );
    if (getIt.isRegistered<FireProjectionService>()) {
      await getIt.unregister<FireProjectionService>();
    }
    if (getIt.isRegistered<FireSimulatorCubit>()) {
      await getIt.unregister<FireSimulatorCubit>();
    }
    getIt.registerLazySingleton<FireProjectionService>(
      () => const FireProjectionService(),
    );
    getIt.registerFactory<FireSimulatorCubit>(
      () => FireSimulatorCubit(getIt<FireProjectionService>()),
    );
    if (getIt.isRegistered<TaxReportBloc>()) {
      await getIt.unregister<TaxReportBloc>();
    }
    getIt.registerFactory<TaxReportBloc>(() => taxResponse());
    if (getIt.isRegistered<RiskCerradoBloc>()) {
      await getIt.unregister<RiskCerradoBloc>();
    }
    getIt.registerFactory<RiskCerradoBloc>(
      () => RiskCerradoBloc(
        const RiskCerradoService(),
        FakeCerradoNotesRepository(),
      ),
    );

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          AppPortfolioScope.value(value: bloc),
          BlocProvider<PrivacyCubit>.value(value: privacy),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const Scaffold(body: DividendsLedgerPage()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining(RegExp(r'\d%')), findsWidgets);
    expect(
      find.textContaining(RegExp(r'150,00(?!%)'), findRichText: true),
      findsNothing,
    );

    await tester.tap(find.text('Mapa anual'));
    await tester.pumpAndSettle();
    expect(tester.widget<CntHeatGrid>(find.byType(CntHeatGrid)).masked, isTrue);
    expect(find.textContaining('150'), findsNothing);
    expect(find.textContaining('•••••'), findsWidgets);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          AppPortfolioScope.value(value: bloc),
          BlocProvider<PrivacyCubit>.value(value: privacy),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const Scaffold(body: FireSimulatorPage()),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(CntAmount), findsWidgets);
    expect(
      find.textContaining(RegExp(r'R\$ [0-9]'), findRichText: true),
      findsNothing,
    );
    expect(find.textContaining(RegExp(r'\d+,\d% alcançado')), findsOneWidget);
    expect(find.text('••• anos'), findsNWidgets(5));
    expect(find.bySemanticsLabel(RegExp('Prazo protegido')), findsWidgets);
    expect(
      tester.widget<CntChartFrame>(find.byType(CntChartFrame)).masked,
      isTrue,
    );

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          AppPortfolioScope.value(value: bloc),
          BlocProvider<PrivacyCubit>.value(value: privacy),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const Scaffold(body: TaxReportPage()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Bens e Direitos'), findsNothing);
    expect(find.textContaining('Dados ocultos'), findsOneWidget);
    expect(find.text('CDB A'), findsNothing);
    expect(find.text('Baixar modelo JSON'), findsNothing);
    expect(find.text('Conferir JSON preenchido'), findsNothing);
    expect(find.textContaining(AppFormatters.brl(100)), findsNothing);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          AppPortfolioScope.value(value: bloc),
          BlocProvider<PrivacyCubit>.value(value: privacy),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const Scaffold(body: AppRiskCerradoPage()),
        ),
      ),
    );
    await tester.pump();
    expect(
      find.byWidgetPredicate((w) => w is CntAmount && w.masked != false),
      findsWidgets,
    );
    final money = RegExp(r'R\$ ?[0-9]');
    expect(find.textContaining(money, findRichText: true), findsNothing);
    expect(find.text(asset.ticker), findsWidgets);
    expect(find.text('100,0%'), findsWidgets);
    for (final (tab, shown) in [
      ('Metas', 'Aporte planejado'),
      ('Notas por ativo', 'Aporte simulado'),
      ('Simulações', 'Perda'),
    ]) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      expect(find.textContaining(shown), findsWidgets, reason: tab);
      expect(
        find.textContaining(money, findRichText: true),
        findsNothing,
        reason: tab,
      );
      // Os valores de dinheiro não ficam num campo que se possa ler.
      for (final field in tester.widgetList<EditableText>(
        find.byType(EditableText),
      )) {
        expect(field.controller.text, isNot(contains('.000')), reason: tab);
      }
      expect(find.textContaining(RegExp(r'\d%')), findsWidgets, reason: tab);
    }
  });
}
