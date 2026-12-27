import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/di/injection.config.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/assets/domain/usecases/load_security_profile.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/bloc/dividends_ledger_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_catalog_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_comparison_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_series_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Repo extends Mock implements MarketIntelligenceRepository {}

void main() {
  test('Abrir o mercado faz apenas três consultas de leitura', () async {
    final requests = <String>[];
    final dio = Dio();
    addTearDown(dio.close);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add('${options.method} ${options.path}');
          handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: options,
              statusCode: 200,
              data: const {'range': '30d', 'source': 'reference'},
            ),
          );
        },
      ),
    );
    SharedPreferences.setMockInitialValues({});
    final services = GetIt.asNewInstance();
    addTearDown(services.reset);
    await services.init();
    expect(services.isRegistered<PortfolioApiDataSource>(), isTrue);
    expect(services.isRegistered<PortfolioRepository>(), isTrue);
    expect(services.isRegistered<MarketQuotesRepository>(), isTrue);
    expect(services.isRegistered<MarketIntelligenceRepository>(), isTrue);
    // Resolve the real graph with a local transport. No Firebase credentials are needed.
    services.pushNewScope(init: (scope) => scope.registerSingleton<Dio>(dio));
    expect(services<LoadSecurityProfile>(), isA<LoadSecurityProfile>());
    expect(services.isRegistered<ExploreCatalogBloc>(), isTrue);
    final comparison = services<ExploreComparisonBloc>();
    addTearDown(comparison.close);
    expect(comparison.state.compareTickers, isEmpty);
    final income = services<DividendsLedgerBloc>();
    final other = services<DividendsLedgerBloc>();
    addTearDown(income.close);
    addTearDown(other.close);
    expect(identical(income, other), isFalse);
    expect(requests, isEmpty);
    final bloc = services<MarketSeriesBloc>();
    addTearDown(bloc.close);
    bloc.add(const MarketSeriesRequested.all());
    await pumpEventQueue();
    expect(
      requests,
      unorderedEquals([
        'GET /api/market/macro',
        'GET /api/market/treasury',
        'GET /api/market/investor-flow',
      ]),
    );
    expect(bloc.state.loading, isFalse);
  });

  test('Tesouro não espera macro e a resposta antiga do fluxo não sobrescreve o novo período', () async {
    final repo = _Repo();
    final macro = Completer<Result<MacroSnapshotEntity>>();
    final old = Completer<Result<InvestorFlowEntity>>();
    const treasury = TreasurySnapshotEntity(
      source: 'reference',
      updatedAt: '',
      bonds: [],
    );
    InvestorFlowEntity flow(String range) => InvestorFlowEntity(
      source: 'reference',
      range: range,
      updatedAt: '',
      totalsMn: const InvestorFlowTotalsEntity(
        foreignMn: 0,
        institutionalMn: 0,
        individualMn: 0,
        othersMn: 0,
      ),
      series: const [],
    );
    final latest = flow('12m'), stale = flow('30d');
    when(() => repo.getMacroSnapshot(read: any(named: 'read')))
        .thenAnswer((_) => macro.future);
    when(() => repo.getTreasurySnapshot(read: any(named: 'read')))
        .thenAnswer((_) async => const Success(treasury));
    when(() => repo.getInvestorFlow('30d', read: any(named: 'read')))
        .thenAnswer((_) => old.future);
    when(() => repo.getInvestorFlow('12m', read: any(named: 'read')))
        .thenAnswer((_) async => Success(latest));
    final bloc = MarketSeriesBloc(repo);
    bloc.add(const MarketSeriesRequested.all());
    await bloc.stream.firstWhere((s) => s.treasury != null);
    expect(bloc.state.waitingFor(MarketSection.treasury), isFalse);
    expect(bloc.state.waitingFor(MarketSection.macro), isTrue);
    bloc.add(const MarketSeriesRequested.flow('12m'));
    await pumpEventQueue();
    expect(bloc.state.waitingFor(MarketSection.flow), isFalse);
    expect(bloc.state.waitingFor(MarketSection.macro), isTrue);
    macro.complete(const Err(NetworkFailure()));
    old.complete(Success(stale));
    await pumpEventQueue();
    expect(bloc.state.failures[MarketSection.macro], isA<NetworkFailure>());
    expect(bloc.state.failures[MarketSection.treasury], isNull);
    expect(bloc.state.investorFlow, same(latest));
    expect(bloc.state.treasury, same(treasury));
    expect(bloc.state.loading, isFalse);
    await bloc.close();
  });

  test('E07 · fluxo de outro período não pode ser publicado', () async {
    final repo = _Repo();
    InvestorFlowEntity flow(String range) => InvestorFlowEntity(
      source: 'reference',
      range: range,
      updatedAt: '',
      totalsMn: const InvestorFlowTotalsEntity(
        foreignMn: 0,
        institutionalMn: 0,
        individualMn: 0,
        othersMn: 0,
      ),
      series: const [],
    );

    when(() => repo.getInvestorFlow('12m', read: any(named: 'read')))
        .thenAnswer((_) async => Success(flow('30d')));
    final bloc = MarketSeriesBloc(repo);
    addTearDown(bloc.close);
    bloc.add(const MarketSeriesRequested.flow('12m'));
    await pumpEventQueue();
    expect(bloc.state.flowFailed, isTrue);
    expect(bloc.state.investorFlow, isNull);
  });

  test(
    'E07 · repetir o Tesouro preserva as outras falhas e não duplica a chamada',
    () async {
      final repo = _Repo();
      const failure = NetworkFailure();
      when(() => repo.getMacroSnapshot(read: any(named: 'read')))
          .thenAnswer((_) async => const Err(failure));
      when(() => repo.getTreasurySnapshot(read: any(named: 'read')))
          .thenAnswer((_) async => const Err(failure));
      final bloc = MarketSeriesBloc(repo);
      addTearDown(bloc.close);
      bloc
        ..add(const MarketSeriesRequested(MarketSection.macro))
        ..add(const MarketSeriesRequested(MarketSection.treasury));
      await pumpEventQueue();
      expect(bloc.state.failures.length, 2);
      final retry = Completer<Result<TreasurySnapshotEntity>>();
      when(() => repo.getTreasurySnapshot(read: any(named: 'read')))
          .thenAnswer((_) => retry.future);
      bloc
        ..add(const MarketSeriesRequested(MarketSection.treasury))
        ..add(const MarketSeriesRequested(MarketSection.treasury));
      await pumpEventQueue();
      expect(bloc.state.pending, {MarketSection.treasury});
      retry.complete(
        const Success(
          TreasurySnapshotEntity(source: 'test', updatedAt: '', bonds: []),
        ),
      );
      await pumpEventQueue();
      expect(bloc.state.failures, {MarketSection.macro: failure});
      expect(bloc.state.treasury, isNotNull);
      verify(() => repo.getMacroSnapshot(read: any(named: 'read'))).called(1);
      verify(() => repo.getTreasurySnapshot(read: any(named: 'read')))
          .called(2);
      verifyNever(() => repo.getInvestorFlow(any(), read: any(named: 'read')));
    },
  );
}
