import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/pages/assets_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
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
  }) async =>
      Success(notes);
}

void main() {
  final now = DateTime.utc(2026, 12, 18);

  PortfolioAssetEntity asset(String ticker) {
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
      createdAt: now,
      updatedAt: now,
    );
  }

  testWidgets('Meus Ativos mostra 39 posições sem pager nem faixas duplicadas',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final assets = [
      for (var i = 1; i <= 39; i++) asset('T${i.toString().padLeft(2, '0')}3'),
    ];
    final bloc = _MockPortfolioBloc();
    when(() => bloc.state).thenReturn(
      PortfolioState(
        status: PortfolioLoadStatus.ready,
        snapshot: PortfolioSnapshot(assets: assets),
      ),
    );
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => bloc.close()).thenAnswer((_) async {});
    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(await SharedPreferences.getInstance());

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          AppPortfolioScope.value(value: bloc),
          BlocProvider<PrivacyCubit>.value(value: PrivacyCubit(prefs)),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const Scaffold(body: AssetsPage()),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Lista (39)'));
    await tester.pump();

    expect(find.byType(CntPager), findsNothing);
    expect(find.text('Outros Ativos'), findsNothing);
    expect(find.text('Importar / Exportar'), findsNothing);
    expect(find.text('T013'), findsWidgets);
    expect(find.text('T393'), findsWidgets);

    final tickers = tester.widgetList<Text>(find.text('T013'));
    expect(
      tickers.any((text) => (text.style?.fontSize ?? 0) >= 13),
      isTrue,
    );
  });

  testWidgets('Risco e Metas em viewport médio mantém dois KPIs lado a lado',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    if (getIt.isRegistered<RiskCerradoCubit>()) {
      await getIt.unregister<RiskCerradoCubit>();
    }
    getIt.registerFactory<RiskCerradoCubit>(
      () => RiskCerradoCubit(
        const RiskCerradoService(),
        _FakeNotesRepository(),
      ),
    );

    final bloc = _MockPortfolioBloc();
    when(() => bloc.state).thenReturn(
      PortfolioState(
        status: PortfolioLoadStatus.ready,
        snapshot: PortfolioSnapshot(
          assets: [asset('PETR4'), asset('VALE3'), asset('ITUB4')],
        ),
      ),
    );
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => bloc.close()).thenAnswer((_) async {});
    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(await SharedPreferences.getInstance());

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          AppPortfolioScope.value(value: bloc),
          BlocProvider<PrivacyCubit>.value(value: PrivacyCubit(prefs)),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const Scaffold(body: AppRiskCerradoPage()),
        ),
      ),
    );
    await tester.pump();

    final sharpe = tester.getTopLeft(find.text('Índice de Sharpe'));
    final vol = tester.getTopLeft(find.text('Volatilidade Anual'));
    expect((sharpe.dy - vol.dy).abs(), lessThan(8));
    expect(vol.dx, greaterThan(sharpe.dx + 40));
  });
}
