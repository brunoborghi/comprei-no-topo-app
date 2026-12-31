import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_catalog_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/compare_securities.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/load_explore_profiles.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/query_explore_catalog.dart';
import 'package:comprei_no_topo_app/features/market_news/data/datasources/market_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/market_news/data/repositories/market_intelligence_repository_impl.dart';
import 'package:comprei_no_topo_app/features/market_news/data/repositories/market_quotes_repository_impl.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('CVM distingue demonstrativo ausente de erro de transporte', () async {
    final dio = Dio();
    addTearDown(dio.close);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          if (request.path.endsWith('/PETR4')) {
            handler.reject(
              DioException.badResponse(
                statusCode: 404,
                requestOptions: request,
                response: Response<void>(
                  requestOptions: request,
                  statusCode: 404,
                ),
              ),
            );
          } else {
            handler.reject(
              DioException(
                requestOptions: request,
                type: DioExceptionType.connectionError,
              ),
            );
          }
        },
      ),
    );
    final repository = MarketIntelligenceRepositoryImpl(
      MarketRemoteDataSourceImpl(dio),
    );
    final missing = await repository.getCvmFinancials('PETR4');
    expect(missing.isSuccess, isTrue);
    expect(missing.dataOrNull, isNull);
    final unavailable = await repository.getCvmFinancials('VALE3');
    expect(
      unavailable.failureOrNull,
      const NetworkFailure(code: 'connection_error'),
    );
  });

  test('cancelar a comparação interrompe perfil e CVM no Dio sem atingir o catálogo', () async {
    final dio = Dio();
    addTearDown(dio.close);
    final started = <String, CancelToken>{};
    final release = Completer<void>();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) async {
          started[request.path] = request.cancelToken!;
          await release.future;
          handler.resolve(
            Response(
              requestOptions: request,
              statusCode: 200,
              data: <String, dynamic>{'items': <Object?>[], 'totalCount': 0},
            ),
          );
        },
      ),
    );
    final remote = MarketRemoteDataSourceImpl(dio);
    final market = MarketQuotesRepositoryImpl(remote);
    final query = QueryExploreCatalog(market);
    final compare = CompareSecurities(
      LoadExploreProfiles(market),
      MarketIntelligenceRepositoryImpl(remote),
    );
    final search = MarketRead(), selection = MarketRead();
    final a = query(search, assetClass: null, query: '');
    final b = compare(selection, [
      const ScreenerSecurityEntity(
        ticker: 'PETR4',
        name: 'PETR',
        assetClass: AssetClass.acoesBr,
        sector: 'BR',
        price: 20,
        pl: 0,
        dyPct: 0,
        pvp: 0,
        roePct: 0,
      ),
    ], force: true);
    await pumpEventQueue();
    selection.cancel();
    selection.cancel();
    await pumpEventQueue();
    expect(started['/api/market/catalog']!.isCancelled, isFalse);
    expect(started['/api/market/profile/PETR4']!.isCancelled, isTrue);
    expect(started['/api/market/financials/PETR4']!.isCancelled, isTrue);
    release.complete();
    expect((await a).dataOrNull, isNotNull);
    await b;
    search.cancel();
    expect(started['/api/market/catalog']!.isCancelled, isFalse);
  });
}
