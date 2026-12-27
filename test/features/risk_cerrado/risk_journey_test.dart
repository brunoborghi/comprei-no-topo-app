import 'dart:async';

import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/market_search_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';

import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_risk_metrics.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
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

class _Quotes extends Mock implements MarketQuotesRepository {}

class _FakeNotesRepository implements CerradoNotesRepository {
  int calls = 0;
  bool fail = false;
  @override
  Map<String, int> readLocalNotes({required String ownerId}) => {};

  @override
  Future<Result<Map<String, int>>> saveNotes({
    required String ownerId,
    required bool isAuthenticated,
    required Map<String, int> notes,
  }) async {
    calls++;
    return fail ? const Err(ServerFailure(message: 'erro')) : Success(notes);
  }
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

  test('overview and Cerrado agree on concentration and observed risk', () {
    final assets = [
      asset('A').copyWith(balanceBrl: 75),
      asset('B').copyWith(balanceBrl: 25),
      asset('C').copyWith(balanceBrl: -5),
    ];
    final report = decodeRiskReport({
      'portfolio': {
        'volatility': {'n': 12, 'value': 0},
        'sharpe': {'n': 11, 'value': 2},
        'beta': {'n': 13, 'value': 0.7},
      },
    });
    final metrics = PortfolioRiskMetrics(report);
    final risk = const RiskCerradoService().compute(
      assets: assets,
      report: report,
      cerradoNotes: const {'A': 1, 'B': 10},
    );
    expect(PortfolioRiskMetrics.concentration(assets), 6250);
    expect(risk.hhi, 6250);
    expect(PortfolioRiskMetrics.concentration([]), 0);
    expect(metrics.weightedVolatilityPct, 0);
    expect(risk.weightedVolatilityPct, metrics.weightedVolatilityPct);
    expect(metrics.estimatedSharpe, isNull);
    expect(risk.estimatedSharpe, isNull);
    expect(metrics.weightedBeta, 0.7);
    expect(risk.weightedBeta, metrics.weightedBeta);
    expect(
      PortfolioRiskMetrics.read(const RiskMetric(n: 12, value: double.nan)),
      isNull,
    );
  });

  test(
    'segundo dispositivo, confirmação, falha offline e troca de proprietário',
    () async {
      final repository = _DeviceNotes();
      final cubit = RiskCerradoCubit(const RiskCerradoService(), repository);
      addTearDown(cubit.close);
      cubit.syncPortfolio(assets: [], ownerId: 'a', isAuthenticated: true);
      expect(cubit.state.cerradoNotes, {'TEST3': 4});
      cubit.syncPortfolio(assets: [], ownerId: 'b', isAuthenticated: true);
      repository.pending['a']!.complete({'TEST3': 10});
      repository.pending['b']!.complete({'TEST4': 7});
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.cerradoNotes, {'TEST4': 7});
      expect(cubit.state.notesStatus, 'confirmed');
      cubit.syncPortfolio(assets: [], ownerId: 'c', isAuthenticated: true);
      repository.pending['c']!.completeError(StateError('offline'));
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.notesStatus, 'offline');
      expect(cubit.state.cerradoNotes, isEmpty);
      expect(await cubit.saveDraft({'TEST3': 8}), false);
      cubit.syncPortfolio(assets: [], ownerId: 'a', isAuthenticated: true);
      repository.pending['a']!.complete({});
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.notesStatus, 'legacy');
      expect(repository.calls, 0);
      expect(await cubit.saveDraft(cubit.state.cerradoNotes), true);
      expect(repository.calls, 1);
    },
  );
  test('Notas em lote só mudam após confirmação', () async {
    final repo = _FakeNotesRepository()..fail = true;
    final cubit = RiskCerradoCubit(const RiskCerradoService(), repo);
    cubit.syncPortfolio(
      assets: [asset('A'), asset('B')],
      ownerId: 'u',
      isAuthenticated: true,
    );
    const draft = {'A': 9, 'B': 3};
    expect(await cubit.saveDraft(draft), false);
    expect(cubit.state.cerradoNotes, isEmpty);
    repo.fail = false;
    expect(await cubit.saveDraft(draft), true);
    expect(repo.calls, 2);
    expect(cubit.state.cerradoNotes, draft);
    cubit.syncPortfolio(assets: [], ownerId: 'outro', isAuthenticated: true);
    expect(cubit.state.cerradoNotes, isEmpty);
    await cubit.close();
  });
  for (final width in [390.0, 1440.0]) {
    for (final dark in [true, false]) {
      testWidgets(
        'Risco espera, falha, recuperação e edição $width dark=$dark',
        (tester) async {
          tester.view.physicalSize = Size(width, 844);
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
          var current = const PortfolioState(
            status: PortfolioLoadStatus.loading,
            readInProgress: true,
          );
          final changes = StreamController<PortfolioState>.broadcast();
          addTearDown(changes.close);
          when(() => bloc.state).thenAnswer((_) => current);
          when(() => bloc.stream).thenAnswer((_) => changes.stream);
          when(() => bloc.close()).thenAnswer((_) async {});
          SharedPreferences.setMockInitialValues({});
          final prefs = SharedDevicePreferences(
            await SharedPreferences.getInstance(),
          );

          await tester.pumpWidget(
            MultiBlocProvider(
              providers: [
                AppPortfolioScope.value(value: bloc),
                BlocProvider<PrivacyCubit>.value(value: PrivacyCubit(prefs)),
              ],
              child: MaterialApp(
                theme: dark ? CntTheme.dark() : CntTheme.light(),
                home: const Scaffold(body: AppRiskCerradoPage()),
              ),
            ),
          );
          await tester.pump();

          await tester.pump(const Duration(seconds: 6));
          expect(find.byType(CntAreaSkeleton), findsWidgets);
          expect(find.text('Índice de Sharpe'), findsOneWidget);
          current = const PortfolioState(
            status: PortfolioLoadStatus.failure,
            readFailed: true,
          );
          changes.add(current);
          await tester.pumpAndSettle();
          expect(find.text('Tentar novamente'), findsOneWidget);
          final snap = PortfolioSnapshot(
            assets: [asset('A'), asset('B')],
            returnReport: decodeReturnReport(
              {'revision': 'rev-1'},
              risk: {
                'from': '2025-01',
                'through': '2025-12',
                'revision': 'rev-1',
                'rates': [
                  {
                    'key': 'RDB TESTE',
                    'indexer': 'pct_cdi',
                    'maturity': '2030-03-01',
                  },
                ],
                'rows': [
                  {
                    'scope': 'instrument',
                    'key': 'A',
                    'volatility': {'value': 12.5, 'n': 12},
                  },
                ],
                'pairs': [
                  {
                    'scope': 'class',
                    'left': 'FIIs',
                    'right': 'FIIs',
                    'correlation': {'value': 1, 'n': 12},
                  },
                ],
              },
            ),
          );
          current = PortfolioState(
            status: PortfolioLoadStatus.ready,
            snapshot: snap,
            summary: const PortfolioValuationService().computeSummary(snap),
          );
          changes.add(current);
          await tester.pumpAndSettle();
          expect(find.text('Índice HHI'), findsOneWidget);
          expect(find.text('Maiores exposições'), findsOneWidget);
          expect(find.text('Desvios por classe'), findsOneWidget);
          expect(find.text('+75,0 p.p.'), findsOneWidget);
          expect(find.textContaining('Selecione um par'), findsNothing);
          final matrix = find.text('Ver matriz');
          await tester.ensureVisible(matrix);
          await tester.pumpAndSettle();
          await tester.tap(matrix);
          await tester.pumpAndSettle();
          expect(find.textContaining('Selecione um par'), findsOneWidget);
          await tester.tap(find.text('Ocultar matriz'));
          await tester.pumpAndSettle();
          expect(find.textContaining('01/2025 a 12/2025'), findsOneWidget);
          expect(find.textContaining('rev-1'), findsNothing);
          await tester.ensureVisible(find.text('Ver amostras'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Ver amostras'));
          await tester.pumpAndSettle();
          expect(find.textContaining('12,50% · 12 meses'), findsOneWidget);
          await tester.ensureVisible(find.text('Ver metas'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Ver metas'));
          await tester.pumpAndSettle();
          expect(find.text('Metas e rebalanceamento'), findsOneWidget);
          await tester.tap(find.text('Notas por ativo'));
          await tester.pumpAndSettle();
          await tester.enterText(
            find.byType(TextField).hitTestable().first,
            '1.250,50',
          );
          await tester.pump();
          expect(find.text('Use 1.000,00 ou 0.'), findsNothing);
          expect(find.byTooltip('Aportar em B'), findsOneWidget);
          await tester.enterText(find.byType(TextField).last, 'a');
          await tester.pumpAndSettle();
          expect(find.byTooltip('Aportar em A'), findsOneWidget);
          expect(find.byTooltip('Aportar em B'), findsNothing);
          getIt.registerFactory<MarketSearchBloc>(
            () => MarketSearchBloc(_Quotes()),
          );
          addTearDown(() => getIt.unregister<MarketSearchBloc>());
          final contribute = find.byTooltip('Aportar em A');
          await tester.ensureVisible(contribute);
          await tester.tap(contribute);
          await tester.pumpAndSettle();
          final sheet = tester.widget<QuickComposerSheet>(
            find.byType(QuickComposerSheet),
          );
          expect(sheet.initialTicker, 'A');
          expect(sheet.initialAssetClass, AssetClass.acoesBr);
          Navigator.of(tester.element(find.byType(QuickComposerSheet))).pop();
          await tester.pumpAndSettle();
          expect(find.byType(QuickComposerSheet), findsNothing);
          await tester.tap(find.byTooltip('Limpar busca'));
          await tester.pumpAndSettle();
          expect(find.byTooltip('Aportar em B'), findsOneWidget);
          await tester.tap(find.text('Simulações'));
          await tester.pumpAndSettle();
          expect(find.text('Impacto estimado'), findsOneWidget);
          expect(find.text('Patrimônio pós-choque'), findsOneWidget);
          await tester.tap(find.text('Selic +2 pp'));
          await tester.pumpAndSettle();
          expect(find.textContaining('Duração assumida'), findsOneWidget);
          expect(
            find.textContaining('% do CDI · Vencimento em 01/03/2030'),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}

class _DeviceNotes extends _FakeNotesRepository implements RemoteCerradoNotes {
  final pending = <String, Completer<Map<String, int>>>{};
  @override
  Map<String, int> readLocalNotes({required String ownerId}) =>
      ownerId == 'a' ? {'TEST3': 4} : {};
  @override
  Future<Map<String, int>> readConfirmed(String owner) {
    final request = Completer<Map<String, int>>();
    pending[owner] = request;
    return request.future;
  }
}
