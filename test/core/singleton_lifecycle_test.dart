import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/features/market_news/data/repositories/live_market_repository_impl.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_local_datasource.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Database extends Mock implements FirebaseFirestore {}

void main() {
  test('reset da composição encerra as duas assinaturas locais', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final di = GetIt.asNewInstance();
    final dio = Dio();
    addTearDown(() => dio.close(force: true));
    di.registerLazySingleton(() => PortfolioLocalDataSourceImpl(prefs));
    di.registerLazySingleton(
      () => LiveMarketRepositoryImpl(dio, _Database(), prefs),
    );
    final snapshots = di<PortfolioLocalDataSourceImpl>()
        .watchLocalSnapshot()
        .toList();
    final alerts = di<LiveMarketRepositoryImpl>()
        .watchPriceAlerts(ownerId: 'guest', isAuthenticated: false)
        .toList();
    await Future<void>.delayed(Duration.zero);
    await di.reset();
    expect(await snapshots, hasLength(1));
    expect(await alerts, hasLength(1));
  });
}
