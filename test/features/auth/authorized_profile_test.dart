import 'dart:async';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/network/cnt_auth_client.dart';
import 'package:comprei_no_topo_app/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:comprei_no_topo_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/auth/data/models/user_profile_model.dart';
import 'package:comprei_no_topo_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth, User;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Remote extends Mock implements AuthRemoteDataSource {}

class _Local extends Mock implements AuthLocalDataSource {}

class _Auth extends Mock implements FirebaseAuth {}

class _User extends Mock implements User {}

void main() {
  late _Remote remote;
  late _User user;
  late AuthRepositoryImpl repo;
  late StreamController<User?> events;
  late List<String> calls;
  late List<String> profiles;
  late int status;
  late Future<CloudProfileResolution> Function(String uid) load;
  final guest = UserProfileEntity.guest();

  CloudProfileResolution profile(String uid) => CloudProfileResolution(
    profile: UserProfileModel.fromEntity(
      guest.copyWith(ownerId: uid, isGuest: false),
    ),
    existedBefore: true,
  );

  void select(String uid) {
    final selected = user = _User();
    when(() => selected.uid).thenReturn(uid);
    when(() => selected.getIdToken(true)).thenAnswer((_) async => 'synthetic');
    when(
      () =>
          remote.fetchOrCreateUserProfile(user: selected, localFallback: guest),
    ).thenAnswer((_) async {
      profiles.add(uid);
      return load(uid);
    });
  }

  setUp(() {
    final auth = _Auth();
    remote = _Remote();
    final local = _Local();
    events = StreamController<User?>.broadcast(sync: true);
    addTearDown(events.close);
    when(() => remote.authStateChanges()).thenAnswer((_) => events.stream);
    when(() => remote.currentUser).thenAnswer((_) => user);
    when(() => remote.signInWithGoogle()).thenAnswer((_) async => user);
    when(() => remote.signOut()).thenAnswer((_) async {});
    when(() => local.readGuestProfile()).thenReturn(guest);
    when(() => auth.currentUser).thenAnswer((_) => user);
    calls = [];
    profiles = [];
    status = 200;
    load = (uid) async => profile(uid);
    select('A');
    final dio = Dio();
    addTearDown(dio.close);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          calls.add(request.path);
          handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: request,
              statusCode: status,
              data: {
                'authenticated': true,
                'authorized': status == 200,
                'uid': user.uid,
              },
            ),
          );
        },
      ),
    );
    repo = AuthRepositoryImpl(
      remote,
      local,
      CntApiAuthClient(auth, dio: dio, baseUrl: 'https://test.invalid'),
    );
  });
  test('Login e evento simultâneos geram uma autorização HTTP e uma carga de perfil', () async {
    when(() => remote.signInWithGoogle()).thenAnswer((_) async {
      events.add(user);
      return user;
    });
    final observed = repo.watchAuthSession().first.timeout(
      const Duration(seconds: 5),
    );
    await Future<void>.delayed(Duration.zero);
    final login = await repo.signInWithGoogle();
    expect(login.dataOrNull?.profile.ownerId, 'A');
    expect((await observed).profile.ownerId, 'A');
    expect(calls, ['/api/auth/me']);
    expect(profiles, ['A']);
  });
  test('Evento durante a carga do perfil compartilha todo o login', () async {
    final started = Completer<void>();
    final release = Completer<CloudProfileResolution>();
    load = (uid) {
      if (!started.isCompleted) started.complete();
      return release.future;
    };
    final observed = repo.watchAuthSession().first.timeout(
      const Duration(seconds: 5),
    );
    final login = repo.signInWithGoogle();
    await started.future;
    events.add(user);
    await Future<void>.delayed(Duration.zero);
    release.complete(profile('A'));
    expect((await observed).profile.ownerId, 'A');
    expect((await login).dataOrNull?.profile.ownerId, 'A');
    expect(calls, ['/api/auth/me']);
    expect(profiles, ['A']);
  });
  test('Recusa compartilhada impede perfil e permite nova tentativa', () async {
    status = 403;
    final attempts = await Future.wait([
      repo.getCurrentSession(),
      repo.getCurrentSession(),
    ]);
    for (final result in attempts) {
      expect(
        result.failureOrNull,
        isA<AuthFailure>().having((f) => f.isForbidden, 'forbidden', isTrue),
      );
    }
    expect(profiles, isEmpty);
    expect(calls, hasLength(1));
    status = 200;
    expect((await repo.getCurrentSession()).dataOrNull?.profile.ownerId, 'A');
    expect(calls, hasLength(2));
    expect(profiles, ['A']);
  });
  test(
    'Falha de perfil libera outra tentativa e sucesso não fica em cache',
    () async {
      load = (_) async => throw StateError('offline');
      final attempts = await Future.wait([
        repo.getCurrentSession(),
        repo.getCurrentSession(),
      ]);
      expect(attempts.every((r) => r.isErr), isTrue);
      expect(profiles, ['A']);
      load = (uid) async => profile(uid);
      for (var attempt = 0; attempt < 2; attempt++) {
        expect(
          (await repo.getCurrentSession()).dataOrNull?.profile.ownerId,
          'A',
        );
      }
      expect(profiles, hasLength(3));
      expect(calls, hasLength(3));
    },
  );
  for (final next in ['A', 'B']) {
    test(
      'Resposta antiga de A não libera nem substitui a sessão seguinte de $next',
      () async {
        final oldStarted = Completer<void>();
        final newStarted = Completer<void>();
        final oldRelease = Completer<CloudProfileResolution>();
        final newRelease = Completer<CloudProfileResolution>();
        load = (uid) {
          if (!oldStarted.isCompleted) {
            oldStarted.complete();
            return oldRelease.future;
          }
          if (!newStarted.isCompleted) newStarted.complete();
          return newRelease.future;
        };
        final stale = repo.getCurrentSession();
        await oldStarted.future;
        if (next == 'A') expect((await repo.signOut()).isSuccess, isTrue);
        select(next);
        final current = repo.getCurrentSession();
        await newStarted.future.timeout(const Duration(seconds: 5));
        oldRelease.complete(profile('A'));
        expect((await stale).failureOrNull?.code, 'SESSION_CHANGED');
        final joined = repo.getCurrentSession();
        newRelease.complete(profile(next));
        expect((await current).dataOrNull?.profile.ownerId, next);
        expect((await joined).dataOrNull?.profile.ownerId, next);
        expect(profiles, ['A', next]);
        expect(calls, hasLength(2));
      },
    );
  }
  test(
    'Falha de leitura após logout é descartada para os dois consumidores',
    () async {
      final started = Completer<void>();
      final pending = Completer<CloudProfileResolution>();
      load = (_) {
        if (!started.isCompleted) started.complete();
        return pending.future;
      };
      final first = repo.getCurrentSession();
      final second = repo.getCurrentSession();
      await started.future;
      await repo.signOut();
      pending.completeError(StateError('Sessão alterada'));
      for (final request in [first, second]) {
        expect((await request).failureOrNull?.code, 'SESSION_CHANGED');
      }
      expect(profiles, ['A']);
    },
  );
  test('Perfil de outro titular nunca é publicado', () async {
    load = (_) async => profile('B');
    expect(
      (await repo.getCurrentSession()).failureOrNull?.code,
      'SESSION_CHANGED',
    );
  });
}
