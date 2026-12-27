import 'package:comprei_no_topo_app/features/dividends/domain/services/dividend_ledger_service.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/bloc/dividends_ledger_bloc.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/pages/dividends_ledger_page.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/fire_simulator_cubit.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/fire_simulator_page.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/app/portfolio_overview.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPortfolioBloc extends Mock implements PortfolioBloc {}

class _MockPriceAlertsBloc extends Mock implements PriceAlertsBloc {}

void main() {
  final now = DateTime.utc(2026, 12, 18);

  setUpAll(() {
    registerFallbackValue(const PortfolioLiveQuotesRequested());
  });

  testWidgets('Visão Geral, Proventos e Simulador mostram o mesmo 35,5%', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    final privacy = PrivacyCubit(prefs);
    addTearDown(privacy.close);

    final asset = PortfolioAssetEntity(
      id: 'asset_ITUB4',
      ownerId: 'uid',
      ticker: 'ITUB4',
      name: 'Itaú',
      assetClass: AssetClass.acoesBr,
      sector: 'Bancos',
      currency: CurrencyCode.brl,
      quantity: 71000,
      avgPrice: 12,
      currentPrice: 12,
      fxRate: 1,
      balanceBrl: 852000,
      investedBrl: 852000,
      createdAt: now,
      updatedAt: now,
    );
    final snapshot = PortfolioSnapshot(assets: [asset]);
    final summary = const PortfolioValuationService().computeSummary(snapshot);
    expect(summary.totalBalanceBrl, 852000);
    expect(FireTargetDefaults.progressPct(852000), closeTo(35.5, 0.01));

    final portfolio = _MockPortfolioBloc();
    when(() => portfolio.state).thenReturn(
      PortfolioState(
        status: PortfolioLoadStatus.ready,
        snapshot: snapshot,
        summary: summary,
      ),
    );
    when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
    when(() => portfolio.close()).thenAnswer((_) async {});
    when(() => portfolio.add(any())).thenReturn(null);

    final alerts = _MockPriceAlertsBloc();
    when(() => alerts.state).thenReturn(const PriceAlertsState());
    when(() => alerts.stream).thenAnswer((_) => const Stream.empty());
    when(() => alerts.close()).thenAnswer((_) async {});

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

    Future<void> pump(Widget page) async {
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            AppPortfolioScope.value(value: portfolio),
            BlocProvider<PrivacyCubit>.value(value: privacy),
            BlocProvider<PriceAlertsBloc>.value(value: alerts),
          ],
          child: MaterialApp(
            theme: CntTheme.light(),
            home: Scaffold(body: page),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
    }

    await pump(const AppPortfolioOverview());
    expect(find.text('Progresso FIRE'), findsOneWidget);
    expect(find.text('35,5%'), findsOneWidget);

    await pump(const DividendsLedgerPage());
    expect(find.textContaining('Progresso FIRE'), findsWidgets);
    expect(find.textContaining('35,5%'), findsWidgets);

    await pump(const FireSimulatorPage());
    expect(find.textContaining('Progresso FIRE'), findsWidgets);
    expect(find.textContaining('35,5%'), findsWidgets);
  });
}
