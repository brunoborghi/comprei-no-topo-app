// ignore_for_file: subtype_of_sealed_class

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/core/network/dio_client.dart';
import 'package:comprei_no_topo_app/core/network/settings_api.dart';
import 'package:comprei_no_topo_app/features/market_news/data/repositories/live_market_repository_impl.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef _Data = Map<String, dynamic>;

class _Store extends Mock implements FirebaseFirestore {}

class _Collection extends Mock implements CollectionReference<_Data> {}

class _Document extends Mock implements DocumentReference<_Data> {}

class _Query extends Mock implements Query<_Data> {}

void main() {
  test('o limite de alertas é o da configuração; sem ela, 100', () async {
    SharedPreferences.setMockInitialValues({});
    final store = _Store(), users = _Collection(), alerts = _Collection();
    final owner = _Document(), query = _Query();
    when(() => store.collection('users')).thenReturn(users);
    when(() => users.doc('A')).thenReturn(owner);
    when(() => owner.collection('priceAlerts')).thenReturn(alerts);
    when(() => alerts.where('ownerId', isEqualTo: 'A')).thenReturn(query);
    when(() => query.limit(any())).thenReturn(query);
    when(query.snapshots).thenAnswer((_) => const Stream.empty());

    final dio = DioClientFactory.create(baseUrl: 'http://127.0.0.1');
    addTearDown(dio.close);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) => handler.resolve(
          Response<Object?>(
            requestOptions: request,
            statusCode: 200,
            data: <String, dynamic>{
              'revision': 1,
              'values': {'limits.priceAlerts': 40},
            },
          ),
        ),
      ),
    );
    final market = LiveMarketRepositoryImpl(
      dio,
      store,
      await SharedPreferences.getInstance(),
    );
    Future<void> watch() =>
        market.watchPriceAlerts(ownerId: 'A', isAuthenticated: true).drain();

    await watch();
    await SettingsApi(dio).read();
    await watch();
    expect(verify(() => query.limit(captureAny())).captured, [100, 40]);
  });
}
