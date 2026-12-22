import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/tax_calculator_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/fire_simulator_cubit.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/tax_report_cubit.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/fire_simulator_page.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/tax_report_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/repositories/cerrado_notes_repository.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/cubit/risk_cerrado_cubit.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/pages/risk_cerrado_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPortfolioBloc extends Mock implements PortfolioBloc {}

class _FakeNotesRepository implements CerradoNotesRepository {
  @override
  Map<String, int> readLocalNotes() => {};

  @override
  Future<Result<Map<String, int>>> saveNotes({
    required String ownerId,
    required bool isAuthenticated,
    required Map<String, int> notes,
  }) async =>
      Success(notes);
}

void main() {
  final now = DateTime.utc(2026, 12, 18);

  Future<void> registerPlanning() async {
    if (getIt.isRegistered<RiskCerradoCubit>()) {
      await getIt.unregister<RiskCerradoCubit>();
    }
    getIt.registerFactory<RiskCerradoCubit>(
      () => RiskCerradoCubit(
        const RiskCerradoService(),
        _FakeNotesRepository(),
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
    if (getIt.isRegistered<TaxReportCubit>()) {
      await getIt.unregister<TaxReportCubit>();
    }
    getIt.registerFactory<TaxReportCubit>(
      () => TaxReportCubit(
        const ComputeTaxReportUseCase(TaxCalculatorService()),
      ),
    );
  }

  testWidgets(
    'Risco, FIRE e IR voltam para Visão Geral e IR usa cntText',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await registerPlanning();

      final asset = PortfolioAssetEntity(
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
        createdAt: now,
        updatedAt: now,
      );
      final portfolio = _MockPortfolioBloc();
      when(() => portfolio.state).thenReturn(
        PortfolioState(
          status: PortfolioLoadStatus.ready,
          snapshot: PortfolioSnapshot(assets: [asset]),
        ),
      );
      when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
      when(() => portfolio.close()).thenAnswer((_) async {});

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final privacy = PrivacyCubit(prefs);
      addTearDown(privacy.close);

      Future<void> pumpFrom(String path, Widget page) async {
        final router = GoRouter(
          initialLocation: path,
          routes: [
            GoRoute(
              path: AppDestination.risco.path,
              builder: (_, _) => const Scaffold(body: RiskCerradoPage()),
            ),
            GoRoute(
              path: AppDestination.fire.path,
              builder: (_, _) => const Scaffold(body: FireSimulatorPage()),
            ),
            GoRoute(
              path: AppDestination.ir.path,
              builder: (_, _) => const Scaffold(body: TaxReportPage()),
            ),
            GoRoute(
              path: AppDestination.visaoGeral.path,
              builder: (_, _) => const Scaffold(body: Text('destino-visao')),
            ),
            GoRoute(
              path: AppDestination.ativos.path,
              builder: (_, _) => const Scaffold(body: Text('destino-ativos')),
            ),
            GoRoute(
              path: AppDestination.proventos.path,
              builder: (_, _) => const Scaffold(body: Text('destino-proventos')),
            ),
          ],
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<PortfolioBloc>.value(value: portfolio),
              BlocProvider<PrivacyCubit>.value(value: privacy),
            ],
            child: MaterialApp.router(
              theme: CntTheme.light(),
              routerConfig: router,
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 40));
        expect(page, isNotNull);
      }

      await pumpFrom(AppDestination.risco.path, const RiskCerradoPage());
      expect(find.text('Voltar para'), findsOneWidget);
      await tester.tap(find.text('Visão Geral'));
      await tester.pumpAndSettle();
      expect(find.text('destino-visao'), findsOneWidget);

      await pumpFrom(AppDestination.fire.path, const FireSimulatorPage());
      await tester.tap(find.text('Ativos'));
      await tester.pumpAndSettle();
      expect(find.text('destino-ativos'), findsOneWidget);

      await pumpFrom(AppDestination.ir.path, const TaxReportPage());
      final irContext = tester.element(find.byType(TaxReportPage));
      final premise = tester.widget<Text>(
        find.textContaining('Ações BR: isenção de R\$ 20.000'),
      );
      expect(premise.style?.fontFamily, irContext.cntText.micro.fontFamily);
      expect(premise.style?.fontFamily, isNotNull);
      await tester.tap(find.text('Proventos'));
      await tester.pumpAndSettle();
      expect(find.text('destino-proventos'), findsOneWidget);
    },
  );
}
