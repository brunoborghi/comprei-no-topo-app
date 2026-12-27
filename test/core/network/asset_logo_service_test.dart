import 'dart:async';
import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/config/env_config.dart';
import 'package:comprei_no_topo_app/core/contracts/asset_logos.dart';
import 'package:comprei_no_topo_app/core/di/injection.config.dart';
import 'package:comprei_no_topo_app/core/network/asset_logo_service.dart';
import 'package:comprei_no_topo_app/core/network/cnt_auth_client.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Auth extends Mock implements FirebaseAuth {}

class _User extends Mock implements User {}

class _Transport implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  Future<ResponseBody> Function() reply = () async =>
      ResponseBody.fromString('<svg/>', 200);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return reply();
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Auth auth;
  late _User user;
  late CntApiAuthClient client;
  late _Transport transport;
  late AssetLogos logos;

  void signIn(String uid) {
    user = _User();
    when(() => auth.currentUser).thenReturn(user);
    when(() => user.uid).thenReturn(uid);
    when(() => user.getIdToken(false)).thenAnswer((_) async => uid);
    when(() => user.getIdToken(true)).thenAnswer((_) async => '$uid-new');
    client.session.approve(uid, client.session.begin(uid));
  }

  setUp(() {
    auth = _Auth();
    client = CntApiAuthClient(auth);
    signIn('A');
    transport = _Transport();
    logos = AssetLogoService(client, adapter: transport);
  });

  test('production binding uses a single cache per container', () async {
    SharedPreferences.setMockInitialValues({});
    final services = await GetIt.asNewInstance().init();
    addTearDown(services.reset);
    await services.unregister<FirebaseAuth>();
    services.registerSingleton<FirebaseAuth>(auth);
    expect(services<AssetLogos>(), isA<AssetLogoService>());
    expect(services<AssetLogos>(), same(services<AssetLogos>()));
  });

  test(
    'no network before approval or without a token, retries after approval',
    () async {
      client.session.invalidate();
      final generation = client.session.begin('A');
      expect(await logos.load('ITUB4'), isNull);
      verifyNever(() => user.getIdToken(false));
      client.session.approve('A', generation);
      when(() => user.getIdToken(false)).thenAnswer((_) async => null);
      expect(await logos.load('ITUB4'), isNull);
      expect(transport.requests, isEmpty);
      when(() => user.getIdToken(false)).thenAnswer((_) async => 'A');
      expect(await logos.load('ITUB4'), isNotNull);
      expect(transport.requests, hasLength(1));
    },
  );

  test(
    'coalesces, fixes origin, disables redirects and caches SVG until rejected',
    () async {
      final first = logos.load('B3SA3');
      expect(logos.load('B3SA3'), same(first));
      final image = (await first)!;
      expect(image.isSvg, isTrue);
      expect(await logos.load('B3SA3'), same(image));
      final request = transport.requests.single;
      expect(
        request.uri.toString(),
        '${EnvConfig.apiBaseUrl}/api/market/logo/B3SA3',
      );
      expect(request.followRedirects, isFalse);
      expect(request.headers['Authorization'], 'Bearer A');
      logos.reject('B3SA3', image);
      expect(logos.cached('B3SA3'), isNull);
      expect(await logos.load('B3SA3'), isNull);
      expect(transport.requests, hasLength(1));
      logos.clear();
      transport.reply = () async =>
          ResponseBody.fromBytes([137, 80, 78, 71], 200);
      final png = (await logos.load('B3SA3'))!;
      expect(png.isSvg, isFalse);
      logos.reject('B3SA3', image);
      expect(logos.cached('B3SA3'), same(png));
    },
  );

  test('only one refresh on 401 and no negative cache on 401 or 403', () async {
    transport.reply = () async => ResponseBody.fromString('', 401);
    expect(await logos.load('PETR4'), isNull);
    expect(transport.requests.map((r) => r.headers['Authorization']), [
      'Bearer A',
      'Bearer A-new',
    ]);
    verify(() => user.getIdToken(true)).called(1);
    transport.reply = () async => ResponseBody.fromString('', 403);
    expect(await logos.load('PETR4'), isNull);
    transport.reply = () async => ResponseBody.fromString('image', 200);
    expect(await logos.load('PETR4'), isNotNull);
    expect(transport.requests, hasLength(4));
  });

  test('switching owner discards hits, misses and pending requests', () async {
    final old = (await logos.load('HIT'))!;
    transport.reply = () async => ResponseBody.fromString('', 404);
    expect(await logos.load('MISS'), isNull);
    expect(await logos.load('MISS'), isNull);
    expect(transport.requests, hasLength(2));
    final started = Completer<void>();
    final slow = Completer<ResponseBody>();
    transport.reply = () {
      started.complete();
      return slow.future;
    };
    final pending = logos.load('WAIT');
    await started.future;
    final cancel = transport.requests.last.cancelToken!;
    signIn('B');
    expect(cancel.isCancelled, isTrue);
    expect(logos.cached('HIT'), isNull);
    final next = Completer<ResponseBody>();
    transport.reply = () => next.future;
    final current = logos.load('WAIT');
    slow.complete(ResponseBody.fromString('stale', 200));
    expect(await pending, isNull);
    expect(logos.load('WAIT'), same(current));
    next.complete(ResponseBody.fromString('<svg/>', 200));
    expect((await current)!.isSvg, isTrue);
    expect(transport.requests.last.headers['Authorization'], 'Bearer B');
    transport.reply = () async => ResponseBody.fromString('<svg/>', 200);
    expect(await logos.load('HIT'), isNot(same(old)));
    expect(await logos.load('MISS'), isNotNull);
    client.session.invalidate();
    signIn('B');
    expect(logos.cached('HIT'), isNull);
  });

  test('sign out during token lookup cannot start a request', () async {
    final token = Completer<String?>();
    when(() => user.getIdToken(false)).thenAnswer((_) => token.future);
    final pending = logos.load('VALE3');
    client.session.invalidate();
    token.complete('late');
    expect(await pending, isNull);
    expect(transport.requests, isEmpty);
  });
}
