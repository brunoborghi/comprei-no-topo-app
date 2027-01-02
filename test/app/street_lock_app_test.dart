import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/app/app.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/network/cnt_auth_client.dart';
import 'package:comprei_no_topo_app/core/notifications/push_service.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/settings_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/auth/data/models/user_profile_model.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_page.dart';
import 'package:comprei_no_topo_app/features/market_news/data/repositories/live_market_repository_impl.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/notices/domain/repositories/notices_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_state.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/street_device.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/unlock_gate.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_cubit.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/pages/street_lock_page.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/street_texts.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/notices/notices_support.dart';
import '../features/street_mode/street_fakes.dart';
import '../features/street_mode/street_fixture.dart';

const _uid = 'dono';
const _email = 'pessoa@example.com';

class _User extends Fake implements User {
  @override
  String get uid => _uid;
  @override
  String get email => _email;
  @override
  String get displayName => 'Pessoa Exemplo';
  @override
  String? get photoURL => null;
  @override
  Future<String?> getIdToken([bool forceRefresh = false]) async => 'token';
}

class _Auth extends Fake implements FirebaseAuth {
  final _changes = StreamController<User?>.broadcast();
  User? _user = _User();
  @override
  User? get currentUser => _user;
  @override
  Stream<User?> authStateChanges() async* {
    yield _user;
    yield* _changes.stream;
  }

  @override
  Future<void> signOut() async => _changes.add(_user = null);
}

/// Nenhuma leitura direta do banco é esperada com o app bloqueado.
class _Firestore extends Fake implements FirebaseFirestore {}

class _Profile extends Fake implements AuthRemoteDataSource {
  _Profile(this._auth);
  final _Auth _auth;
  @override
  Stream<User?> authStateChanges() => _auth.authStateChanges();
  @override
  User? get currentUser => _auth.currentUser;
  @override
  Future<void> signOut() => _auth.signOut();
  @override
  Future<CloudProfileResolution> fetchOrCreateUserProfile({
    required User user,
    required UserProfileEntity localFallback,
  }) async => CloudProfileResolution(
    existedBefore: true,
    profile: UserProfileModel(
      ownerId: _uid,
      displayName: user.displayName!,
      email: _email,
      initials: 'PE',
      theme: 'dark',
      density: 'confortavel',
      startMasked: false,
      textScale: 100,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
  );
}

class _Market extends LiveMarketRepositoryImpl {
  _Market(super.dio, super.firestore, super.prefs);
  final alertOwners = <String>[];
  @override
  Stream<List<PriceAlertEntity>> watchPriceAlerts({
    required String ownerId,
    required bool isAuthenticated,
  }) {
    alertOwners.add(ownerId);
    return Stream.value(const []);
  }
}

/// Uma carteira lida e vazia.
final _portfolio = jsonEncode({
  'ownerId': _uid,
  'assets': <Object?>[],
  'transactions': <Object?>[],
  'coverage': {
    'revision': 7,
    'complete': true,
    'rejected': 0,
    'status': 'empty',
    'assetCount': 0,
    'transactionCount': 0,
  },
  'consolidatedSummary': <String, Object?>{},
});

/// Aprova a conta, devolve a carteira vazia, deixa o resto em aberto e guarda o que foi pedido.
class _Api implements HttpClientAdapter {
  final paths = <String>[];
  var cancelled = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    paths.add(options.uri.path);
    final body = switch (options.uri.path) {
      '/api/auth/me' =>
        '{"authenticated":true,"authorized":true,"uid":"$_uid"}',
      '/api/v1/portfolio' => _portfolio,
      _ => null,
    };
    if (body != null) {
      return ResponseBody.fromString(
        body,
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    await cancelFuture;
    cancelled++;
    return ResponseBody.fromString('', 499);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _Api api;
  _Market? market;
  late FakeNotices notices;
  late StreetWorld world;

  setUpAll(() => initializeDateFormatting('pt_BR'));

  Future<void> start(
    WidgetTester tester, {
    StreetPlatform platform = StreetPlatform.android,
  }) async {
    tester.view
      ..physicalSize = const Size(1200, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    addTearDown(() => getIt.reset(dispose: false));
    await configureDependencies();
    final auth = _Auth();
    api = _Api();
    market = null;
    notices = FakeNotices();
    void swap<T extends Object>(T Function() value) {
      getIt.unregister<T>();
      getIt.registerLazySingleton<T>(value);
    }

    swap<FirebaseAuth>(() => auth);
    swap<FirebaseFirestore>(_Firestore.new);
    swap<AuthRemoteDataSource>(() => _Profile(auth));
    swap<LiveMarketRepository>(
      () => market = _Market(getIt(), getIt(), getIt()),
    );
    swap<NoticesRepository>(() => notices);
    swap<PushService>(() => FakePush(supported: false));
    swap<CntApiAuthClient>(
      () => CntApiAuthClient(
        auth,
        dio: Dio(BaseOptions(baseUrl: 'https://api.test'))
          ..httpClientAdapter = api,
      ),
    );
    swap<StreetDevice>(() => world);
    swap<StreetCubit>(() => world.cubit(platform));
    getIt<Dio>().httpClientAdapter = api;
    await tester.pumpWidget(const CompreiNoTopoApp());
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  /// O que sobra sem a carteira: a conta, a saúde e a configuração do app.
  Iterable<String> private() => api.paths.where(
    (path) =>
        !const {'/api/auth/me', '/api/health', '/api/v1/config'}.contains(path),
  );

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    // A releitura periódica da configuração é do app, e não da tela.
    await getIt<SettingsCubit>().close();
    await tester.pump(const Duration(seconds: 30));
  }

  testWidgets(
    'bloqueado: nenhuma chamada da carteira, nenhum alerta, aviso ou rota',
    (tester) async {
      world = StreetWorld();
      await start(tester);
      expect(api.paths, contains('/api/auth/me'));
      expect(find.byType(StreetLockPage), findsOneWidget);
      expect(find.byType(Navigator), findsNothing);
      expect(private(), isEmpty);
      expect(market?.alertOwners ?? const <String>[], isEmpty);
      expect(notices.streams, isEmpty);
      expect(find.textContaining(_email), findsNothing);
      expect(find.textContaining('Pessoa'), findsNothing);
      await close(tester);
    },
  );

  testWidgets('desbloquear carrega; bloquear de novo cancela, limpa e fecha', (
    tester,
  ) async {
    world = StreetWorld();
    await start(tester);
    await tester.tap(find.text(StreetTexts.unlock));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(AppShell), findsOneWidget);
    expect(private().where((path) => path.contains('portfolio')), isNotEmpty);
    expect(getIt<PortfolioBloc>().state.ownerId, _uid);
    expect(getIt<PortfolioBloc>().state.status, PortfolioLoadStatus.ready);
    expect(market!.alertOwners, [_uid]);
    expect(notices.streams.keys, [_uid]);
    expect(getIt<CntApiAuthClient>().hasApprovedSession, isTrue);

    // Em casa e de volta à rua: o desbloqueio não sobrevive.
    world.moveTo(reading());
    await tester.pump();
    final asked = private().length;
    world.moveTo(awayReading);
    await tester.pump();
    await tester.pump();
    expect(find.byType(StreetLockPage), findsOneWidget);
    expect(find.byType(AppShell, skipOffstage: false), findsNothing);
    expect(getIt<PortfolioBloc>().state.ownerId, 'guest');
    expect(getIt<PortfolioBloc>().state.summary, isNull);
    expect(notices.streams[_uid]!.hasListener, isFalse);
    await tester.pump(const Duration(seconds: 5));
    expect(api.cancelled, greaterThan(0));
    expect(private(), hasLength(asked));

    // A conta segue aprovada: desbloquear lê tudo outra vez.
    await tester.tap(find.text(StreetTexts.unlock));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(private().skip(asked), contains('/api/v1/portfolio'));
    expect(getIt<PortfolioBloc>().state.ownerId, _uid);

    await close(tester);
  });

  testWidgets('a tela recusa captura só enquanto desbloqueada na rua', (
    tester,
  ) async {
    world = StreetWorld();
    await start(tester);
    expect(world.secured, isEmpty);
    await tester.tap(find.text(StreetTexts.unlock));
    await tester.pump();
    expect(world.secured, [true]);
    // A carteira termina de carregar antes do próximo bloqueio.
    await tester.pump(const Duration(milliseconds: 50));

    // Em casa: sai, depois do quadro seguinte.
    world.moveTo(reading());
    await tester.pump();
    await tester.pump();
    expect(world.secured, [true, false]);

    // De casa para a rua: bloqueado, sem nada a proteger.
    world.moveTo(awayReading);
    await tester.pump();
    await tester.pump();
    expect(world.secured, [true, false]);

    // Bloquear só tira a proteção com a tela de bloqueio já desenhada.
    await tester.tap(find.text(StreetTexts.unlock));
    await tester.pump();
    expect(world.secured, [true, false, true]);
    await tester.pump(const Duration(milliseconds: 50));
    world
      ..fingerChanged = true
      ..moveTo(awayReading);
    await tester.idle();
    expect(getIt<StreetCubit>().state.status, StreetStatus.locked);
    expect(world.secured, [true, false, true]);
    await tester.pump();
    await tester.pump();
    expect(find.byType(StreetLockPage), findsOneWidget);
    expect(world.secured, [true, false, true, false]);
    await close(tester);
  });

  testWidgets('na Web sem passkey, cria, usa e só então carrega', (
    tester,
  ) async {
    world = StreetWorld()..available = UnlockAvailability.noneEnrolled;
    await start(tester, platform: StreetPlatform.web);
    await tester.tap(find.text(StreetTexts.createPasskey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(StreetLockPage), findsOneWidget);
    expect(private(), isEmpty);
    await tester.tap(find.text(StreetTexts.usePasskey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(AppShell), findsOneWidget);
    expect(private(), contains('/api/v1/portfolio'));
    await close(tester);
  });

  testWidgets('sair da conta pela tela de bloqueio leva à entrada', (
    tester,
  ) async {
    world = StreetWorld();
    await start(tester);
    await tester.tap(find.text(StreetTexts.signOut));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byType(StreetLockPage), findsNothing);
    expect(find.byType(LandingPage), findsOneWidget);
    expect(private(), isEmpty);
    await close(tester);
  });
}
