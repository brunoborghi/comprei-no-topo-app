import 'package:comprei_no_topo_app/core/widgets/cnt_correlation_matrix.dart';

import 'dart:async';

import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/app/risk_cerrado.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/market_search_bloc.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_risk_metrics.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/repositories/cerrado_notes_repository.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/bloc/risk_cerrado_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_cerrado_notes_repository.dart';
import '../../support/tap_tab.dart';

class _MockPortfolioBloc extends Mock implements PortfolioBloc {}

class _Quotes extends Mock implements MarketQuotesRepository {}

class _FakeNotesRepository extends FakeCerradoNotesRepository {
  int calls = 0;
  bool fail = false;
  Completer<Result<Map<String, int>>>? confirmation;
  Map<String, int>? submitted;
  @override
  Future<Result<Map<String, int>>> saveNotes({
    required String ownerId,
    required bool isAuthenticated,
    required Map<String, int> baseline,
    required Map<String, int> changes,
  }) async {
    calls++;
    submitted = changes;
    if (confirmation case final request?) return request.future;
    return fail
        ? const Err(NetworkFailure())
        : Success({...baseline, ...changes});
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
      final bloc = RiskCerradoBloc(const RiskCerradoService(), repository);
      addTearDown(bloc.close);
      bloc.add(
        RiskPortfolioChanged(
          assets: [],
          ownerId: 'a',
          isAuthenticated: true,
          ready: true,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.draft.base, {'TEST3': 4});
      bloc.add(
        RiskPortfolioChanged(
          assets: [],
          ownerId: 'b',
          isAuthenticated: true,
          ready: true,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      repository.pending['a']!.complete({'TEST3': 10});
      repository.pending['b']!.complete({'TEST4': 7});
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.draft.base, {'TEST4': 7});
      expect(bloc.state.notesStatus, CerradoNotesStatus.confirmed);
      bloc.add(
        RiskPortfolioChanged(
          assets: [],
          ownerId: 'c',
          isAuthenticated: true,
          ready: true,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      repository.pending['c']!.completeError(StateError('offline'));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.notesStatus, CerradoNotesStatus.unavailable);
      expect(bloc.state.draft.base, isEmpty);
      expect(bloc.state.failure, isA<NetworkFailure>());
      bloc.add(const CerradoSaveRequested());
      bloc.add(
        RiskPortfolioChanged(
          assets: [],
          ownerId: 'a',
          isAuthenticated: true,
          ready: true,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      repository.pending['a']!.complete({});
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.notesStatus, CerradoNotesStatus.legacy);
      expect(repository.calls, 0);
      bloc.add(const CerradoSaveRequested());
      await Future<void>.delayed(Duration.zero);
      expect(repository.calls, 0);
      bloc.add(const CerradoSaveRequested.importLocal());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.notesStatus, CerradoNotesStatus.confirmed);
      expect(repository.calls, 1);
    },
  );
  test('Notas em lote só mudam após confirmação', () async {
    final repo = _FakeNotesRepository()..fail = true;
    final bloc = RiskCerradoBloc(const RiskCerradoService(), repo);
    bloc.add(
      RiskPortfolioChanged(
        assets: [asset('A'), asset('B')],
        ownerId: 'u',
        isAuthenticated: true,
        ready: true,
      ),
    );
    await Future<void>.delayed(Duration.zero);
    bloc.add(const CerradoNoteEdited('A', 9));
    bloc.add(const CerradoNoteEdited('B', 3));
    bloc.add(const CerradoSaveRequested());
    await Future<void>.delayed(Duration.zero);
    const draft = {'A': 9, 'B': 3};
    expect(bloc.state.draft.base, isEmpty);
    expect(bloc.state.draft.edits, draft);
    expect(bloc.state.failure, isA<NetworkFailure>());
    repo.fail = false;
    bloc.add(const CerradoReloadRequested());
    await Future<void>.delayed(Duration.zero);
    bloc.add(const CerradoSaveRequested());
    await Future<void>.delayed(Duration.zero);
    expect(repo.calls, 2);
    expect(bloc.state.draft.base, draft);
    bloc.add(
      RiskPortfolioChanged(
        assets: [],
        ownerId: 'outro',
        isAuthenticated: true,
        ready: true,
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.draft.base, isEmpty);
    await bloc.close();
  });
  testWidgets('E07 · edição local sobrevive à leitura em andamento', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = _DeviceNotes();
    if (getIt.isRegistered<RiskCerradoBloc>()) {
      await getIt.unregister<RiskCerradoBloc>();
    }
    getIt.registerFactory<RiskCerradoBloc>(
      () => RiskCerradoBloc(const RiskCerradoService(), repo),
    );
    addTearDown(() => getIt.unregister<RiskCerradoBloc>());
    final portfolio = _MockPortfolioBloc();
    final snapshot = PortfolioSnapshot(assets: [asset('A')]);
    var current = PortfolioState(
      ownerId: 'a',
      isAuthenticated: true,
      status: PortfolioLoadStatus.ready,
      snapshot: snapshot,
      summary: const PortfolioValuationService().computeSummary(snapshot),
    );
    final updates = StreamController<PortfolioState>.broadcast();
    addTearDown(updates.close);
    when(() => portfolio.state).thenAnswer((_) => current);
    when(() => portfolio.stream).thenAnswer((_) => updates.stream);
    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          AppPortfolioScope.value(value: portfolio),
          BlocProvider<PrivacyCubit>(create: (_) => PrivacyCubit(prefs)),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const Scaffold(body: AppRiskCerradoPage()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tapTab(tester, find.text('Notas por ativo'));
    await tester.pumpAndSettle();
    final slider = tester.widget<CntSlider>(find.byType(CntSlider));
    slider.onChanged!(9);
    slider.onChangeEnd?.call(9);
    await tester.pumpAndSettle();
    expect(find.text('9/10'), findsOneWidget);
    repo.pending['a']!.complete({'A': 6});
    await tester.pumpAndSettle();
    expect(find.text('9/10'), findsOneWidget);
    expect(repo.calls, 0);
    await tester.ensureVisible(find.text('Cancelar edição'));
    await tester.tap(find.text('Cancelar edição'));
    await tester.pumpAndSettle();
    expect(find.text('6/10'), findsOneWidget);

    Future<void> move(double score) async {
      final slider = tester.widget<CntSlider>(find.byType(CntSlider));
      slider.onChanged!(score);
      await tester.pump();
      slider.onChangeEnd!(score);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    Future<void> save() async {
      final action = find.text('Salvar notas');
      await tester.ensureVisible(action);
      await tester.pumpAndSettle();
      await tester.tap(action);
      // O botão em espera não para de girar.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    await move(8);
    final first = repo.confirmation = Completer<Result<Map<String, int>>>();
    await save();
    expect(repo.submitted, {'A': 8});
    expect(find.text('Salvando…'), findsOneWidget);
    await move(7);
    first.complete(const Success({'A': 8}));
    await tester.pumpAndSettle();
    expect(find.text('Salvo'), findsNothing);
    expect(find.text('7/10'), findsOneWidget);
    final second = repo.confirmation = Completer<Result<Map<String, int>>>();
    await save();
    expect(repo.submitted, {'A': 7});
    current = PortfolioState(
      ownerId: 'b',
      isAuthenticated: true,
      status: PortfolioLoadStatus.ready,
      snapshot: snapshot,
      summary: const PortfolioValuationService().computeSummary(snapshot),
    );
    updates.add(current);
    await tester.pumpAndSettle();
    second.complete(const Success({'A': 7}));
    repo.pending['b']!.complete({'A': 3});
    await tester.pumpAndSettle();
    await tapTab(tester, find.text('Notas por ativo'));
    await tester.pumpAndSettle();
    expect(find.text('3/10'), findsOneWidget);
    expect(find.text('7/10'), findsNothing);
    expect(find.text('Salvo'), findsNothing);
    expect(find.text('Salvar notas'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  for (final width in [390.0, 1440.0]) {
    for (final dark in [true, false]) {
      testWidgets(
        'Risco espera, falha, recuperação e edição $width dark=$dark',
        (tester) async {
          tester.view.physicalSize = Size(width, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          if (getIt.isRegistered<RiskCerradoBloc>()) {
            await getIt.unregister<RiskCerradoBloc>();
          }
          getIt.registerFactory<RiskCerradoBloc>(
            () => RiskCerradoBloc(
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
          expect(find.text('Tentar de novo'), findsOneWidget);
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
          expect(find.text('Diversificação'), findsOneWidget);
          expect(find.text('Maiores exposições'), findsOneWidget);
          expect(find.text('Desvio da meta'), findsOneWidget);
          expect(find.text('+75,0 p.p.'), findsOneWidget);
          // Uma classe só: não há par, e a grade não aparece vazia.
          expect(find.byType(CntCorrelationMatrix), findsNothing);
          expect(find.text('Sem pares para comparar'), findsOneWidget);
          expect(find.textContaining('jan/2025 a dez/2025'), findsOneWidget);
          expect(find.textContaining('rev-1'), findsNothing);
          await tester.ensureVisible(find.text('Amostras por classe e ativo'));
          await tester.pumpAndSettle();
          // Ao lado da correlação, as amostras já vêm abertas.
          if (find.textContaining('12,50%').evaluate().isEmpty) {
            await tester.tap(find.text('Amostras por classe e ativo'));
            await tester.pumpAndSettle();
          }
          expect(find.textContaining('12,50%'), findsOneWidget);
          await tester.ensureVisible(find.text('Ver metas'));
          await tester.pumpAndSettle();
          await tapTab(tester, find.text('Ver metas'));
          await tester.pumpAndSettle();
          expect(find.text('Metas e rebalanceamento'), findsOneWidget);
          await tapTab(tester, find.text('Notas por ativo'));
          await tester.pumpAndSettle();
          await tester.enterText(
            find.byType(TextField).hitTestable().first,
            '1.250,50',
          );
          await tester.pump();
          expect(find.text('Use 1.000,00 ou 0.'), findsNothing);
          expect(find.byTooltip('Registrar compra de B'), findsOneWidget);
          await tester.enterText(find.byType(TextField).last, 'a');
          await tester.pumpAndSettle();
          expect(find.byTooltip('Registrar compra de A'), findsOneWidget);
          expect(find.byTooltip('Registrar compra de B'), findsNothing);
          getIt.registerFactory<MarketSearchBloc>(
            () => MarketSearchBloc(_Quotes()),
          );
          addTearDown(() => getIt.unregister<MarketSearchBloc>());
          final contribute = find.byTooltip('Registrar compra de A');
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
          expect(find.byTooltip('Registrar compra de B'), findsOneWidget);
          await tapTab(tester, find.text('Simulações'));
          await tester.pumpAndSettle();
          expect(find.text('Impacto estimado'), findsOneWidget);
          expect(find.text('Patrimônio pós-choque'), findsOneWidget);
          await tester.tap(find.text('Selic +2 p.p.'));
          await tester.pumpAndSettle();
          // Sem juros na carteira, só o motivo: nenhum indicador zerado.
          expect(
            find.textContaining('Sem posições nas classes'),
            findsOneWidget,
          );
          expect(find.text('Impacto estimado'), findsNothing);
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

class _DeviceNotes extends _FakeNotesRepository {
  final pending = <String, Completer<Map<String, int>>>{};
  @override
  LocalCerradoNotes readLocalNotes({required String ownerId}) => ownerId == 'a'
      ? (notes: {'TEST3': 4}, legacy: true)
      : (notes: const {}, legacy: false);
  @override
  Future<Result<Map<String, int>>> readConfirmed(String owner) async {
    final request = Completer<Map<String, int>>();
    pending[owner] = request;
    try {
      return Success(await request.future);
    } catch (_) {
      return const Err(NetworkFailure());
    }
  }
}
