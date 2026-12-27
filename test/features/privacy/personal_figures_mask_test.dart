import '../tax_response.dart';

import 'package:comprei_no_topo_app/features/dividends/domain/services/dividend_ledger_service.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/pages/assets_page.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/bloc/dividends_ledger_bloc.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/pages/dividends_ledger_page.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/fire_simulator_cubit.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/tax_report_bloc.dart';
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
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/repositories/cerrado_notes_repository.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/cubit/risk_cerrado_cubit.dart';
import 'package:comprei_no_topo_app/app/risk_cerrado.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPortfolioBloc extends Mock implements PortfolioBloc {}

class _FakeNotesRepository implements CerradoNotesRepository {
  @override
  Map<String, int> readLocalNotes({required String ownerId}) => {};

  @override
  Future<Result<Map<String, int>>> saveNotes({
    required String ownerId,
    required bool isAuthenticated,
    required Map<String, int> notes,
  }) async => Success(notes);
}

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
      PortfolioState(status: PortfolioLoadStatus.ready, snapshot: snapshot),
    );
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => bloc.close()).thenAnswer((_) async {});
    return bloc;
  }

  testWidgets(
    'privacidade mascara figuras pessoais e mantém métricas públicas',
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
                    activeAlertsCount: 0,
                    columns: 2,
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

      await tester.tap(find.text(AssetClass.acoesBr.label));
      await tester.pumpAndSettle();
      expect(find.textContaining('Rent. •••'), findsWidgets);
      expect(find.textContaining('Rent. +20,00%'), findsNothing);
      expect(find.textContaining('31.3%'), findsNothing);
      expect(find.textContaining('•••%'), findsWidgets);
      expect(find.textContaining('Var.'), findsWidgets);
      expect(find.textContaining('DY'), findsWidgets);
      expect(find.text('•••%'), findsWidgets);
      expect(find.textContaining('da meta'), findsNothing);
    },
  );

  testWidgets('heatmap, YoY, FIRE, IR e aporte ficam mascarados', (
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
    if (getIt.isRegistered<RiskCerradoCubit>()) {
      await getIt.unregister<RiskCerradoCubit>();
    }
    getIt.registerFactory<RiskCerradoCubit>(
      () =>
          RiskCerradoCubit(const RiskCerradoService(), _FakeNotesRepository()),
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
    expect(find.text('••• YoY'), findsOneWidget);
    expect(find.textContaining('% YoY'), findsNothing);
    expect(find.textContaining('FIRE'), findsWidgets);
    expect(find.text('•••% · Progresso FIRE'), findsOneWidget);

    await tester.tap(find.text('Mapa anual'));
    await tester.pumpAndSettle();
    expect(find.text('150'), findsNothing);
    expect(find.text('•••'), findsWidgets);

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
    expect(find.text('R\$ •••'), findsWidgets);
    expect(find.textContaining('Progresso FIRE •••%'), findsOneWidget);
    expect(find.text('••• anos'), findsNWidgets(5));
    expect(find.bySemanticsLabel('Prazo protegido'), findsWidgets);
    expect(find.textContaining('Projeção protegida'), findsOneWidget);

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
    await tester.tap(find.text('Bens e Direitos'));
    await tester.pumpAndSettle();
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
    expect(find.text('R\$ •••'), findsWidgets);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('•••%'), findsAtLeastNWidgets(2));
    expect(find.text(asset.ticker), findsNothing);
    expect(find.bySemanticsLabel(RegExp(asset.ticker)), findsNothing);
    expect(find.textContaining('Composição, metas, notas'), findsOneWidget);
    for (final tab in ['Metas', 'Notas por ativo', 'Simulações']) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      expect(find.text(asset.ticker), findsNothing);
      expect(find.bySemanticsLabel(RegExp(asset.ticker)), findsNothing);
      expect(find.byType(TextField), findsNothing);
    }
  });
}
