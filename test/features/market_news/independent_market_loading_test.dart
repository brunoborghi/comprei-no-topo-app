import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/di/injection.config.dart';
import 'package:comprei_no_topo_app/features/assets/domain/usecases/load_security_profile.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/bloc/dividends_ledger_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_catalog_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_comparison_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_intelligence_cubit.dart';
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
    final cubit = services<MarketIntelligenceCubit>();
    addTearDown(cubit.close);
    await cubit.loadAll();
    expect(
      requests,
      unorderedEquals([
        'GET /api/market/macro',
        'GET /api/market/treasury',
        'GET /api/market/investor-flow',
      ]),
    );
    expect(cubit.state.loading, isFalse);
  });

  test('Tesouro não espera macro e a resposta antiga do fluxo não sobrescreve o novo período', () async {
    final repo = _Repo();
    final macro = Completer<MacroSnapshotEntity>();
    final old = Completer<InvestorFlowEntity>();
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
    when(() => repo.getMacroSnapshot()).thenAnswer((_) => macro.future);
    when(() => repo.getTreasurySnapshot()).thenAnswer((_) async => treasury);
    when(() => repo.getInvestorFlow('30d')).thenAnswer((_) => old.future);
    when(() => repo.getInvestorFlow('12m')).thenAnswer((_) async => latest);
    final cubit = MarketIntelligenceCubit(repo);
    final load = cubit.loadAll();
    await cubit.stream.firstWhere((s) => s.treasury != null);
    expect(cubit.state.waitingFor(MarketSection.treasury), isFalse);
    expect(cubit.state.waitingFor(MarketSection.macro), isTrue);
    await cubit.changeFlowRange('12m');
    expect(cubit.state.waitingFor(MarketSection.flow), isFalse);
    expect(cubit.state.waitingFor(MarketSection.macro), isTrue);
    macro.completeError(Exception());
    old.complete(stale);
    await load;
    expect(cubit.state.macroFailed, isTrue);
    expect(cubit.state.investorFlow, same(latest));
    expect(cubit.state.treasury, same(treasury));
    expect(cubit.state.loading, isFalse);
    await cubit.close();
  });
}
