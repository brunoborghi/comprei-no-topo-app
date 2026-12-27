import 'dart:async';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/data/datasources/cerrado_notes_store.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/data/repositories/cerrado_notes_repository_impl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef _Data = Map<String, dynamic>;

class _Store implements CerradoNotesStore {
  final reads = <Completer<_Data>>[];
  final writes = <Map<String, int>>[];
  _Data? remote;
  void Function()? beforeCommit;
  @override
  Future<_Data?> read(String owner) {
    expect(owner, 'a');
    final request = Completer<_Data>();
    reads.add(request);
    return request.future;
  }

  @override
  Future<Result<Map<String, int>>> transact(
    String owner, {
    required void Function() verifySession,
    required DecideNotes decide,
  }) async {
    expect(owner, 'a');
    verifySession();
    beforeCommit?.call();
    verifySession();
    final result = decide(remote);
    if (result case Success(:final data)) writes.add(data);
    return result;
  }
}

class _Auth extends Mock implements FirebaseAuth {}

class _User extends Mock implements User {}

void main() {
  late _Store db;
  late _Auth auth;
  late SharedPreferences prefs;
  late CerradoNotesRepositoryImpl repo;
  late List<Completer<_Data>> reads;
  _Data snapshot(Map<String, int> notes) => {
    'ownerId': 'a',
    'cerradoNotes': notes,
  };

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    db = _Store();
    auth = _Auth();
    final user = _User();
    when(() => auth.currentUser).thenReturn(user);
    when(() => user.uid).thenReturn('a');
    final access = SessionAccess.forAuth(auth);
    access.approve('a', access.begin('a'));
    reads = db.reads;
    repo = CerradoNotesRepositoryImpl(prefs, db, auth);
  });
  test('E07 · a última consulta controla a cópia do dispositivo', () async {
    final first = repo.readConfirmed('a');
    final second = repo.readConfirmed('a');
    reads.last.complete(snapshot({'A': 9}));
    await second;
    reads.first.complete(snapshot({'A': 2}));
    await first;
    expect(repo.readLocalNotes(ownerId: 'a').notes, {'A': 9});
  });
  test('E07 · remoção no servidor não reaparece como nota local', () async {
    final first = repo.readConfirmed('a');
    reads.single.complete(snapshot({'A': 9}));
    await first;
    final second = repo.readConfirmed('a');
    reads.last.complete(snapshot({}));
    await second;
    expect(repo.readLocalNotes(ownerId: 'a').notes, isEmpty);
  });
  test(
    'E07 · troca de sessão do mesmo titular invalida resposta e cache',
    () async {
      final first = repo.readConfirmed('a');
      final access = SessionAccess.forAuth(auth);
      access.invalidate();
      access.approve('a', access.begin('a'));
      reads.single.complete(snapshot({'A': 3}));
      expect((await first).failureOrNull, isA<PermissionFailure>());
      expect(repo.readLocalNotes(ownerId: 'a').notes, isEmpty);
    },
  );
  test('E07 · leitura rejeita outro titular antes do SDK', () async {
    expect(
      (await repo.readConfirmed('b')).failureOrNull,
      isA<PermissionFailure>(),
    );
    expect(reads, isEmpty);
  });
  test(
    'E07 · leitura diferencia indisponibilidade e documento inválido',
    () async {
      final first = repo.readConfirmed('a');
      reads.single.completeError(
        FirebaseException(plugin: 'firestore', code: 'unavailable'),
      );
      expect((await first).failureOrNull, isA<NetworkFailure>());
      final second = repo.readConfirmed('a');
      reads.last.complete(snapshot({'A': 11}));
      expect((await second).failureOrNull, isA<ValidationFailure>());
    },
  );
  test('E07 · o legado só fica disponível para a conta original', () async {
    await prefs.setString('comprei_no_topo_cerrado_notes_v1_a', '{"A":6}');
    final first = repo.readConfirmed('a');
    reads.single.complete(snapshot({}));
    expect((await first).dataOrNull, isEmpty);
    final local = repo.readLocalNotes(ownerId: 'a');
    expect(local.legacy, isTrue);
    expect(local.notes, {'A': 6});
    expect(repo.readLocalNotes(ownerId: 'b').notes, isEmpty);
  });
  test(
    'E07 · transação usa a base da edição mesmo após outra leitura',
    () async {
      final latest = repo.readConfirmed('a');
      reads.single.complete(snapshot({'A': 9}));
      await latest;
      db.remote = snapshot({'A': 9});
      final result = await repo.saveNotes(
        ownerId: 'a',
        isAuthenticated: true,
        baseline: {'A': 4},
        changes: {'A': 7},
      );
      expect(result.failureOrNull, isA<ConflictFailure>());
      expect(db.writes, isEmpty);
      expect(repo.readLocalNotes(ownerId: 'a').notes, {'A': 9});
    },
  );
  test(
    'E07 · transação preserva alterações simultâneas de outro ativo',
    () async {
      db.remote = snapshot({'A': 4, 'B': 9});
      final result = await repo.saveNotes(
        ownerId: 'a',
        isAuthenticated: true,
        baseline: {'A': 4, 'B': 5},
        changes: {'A': 7},
      );
      expect(result.dataOrNull, {'A': 7, 'B': 9});
      expect(db.writes.single, result.dataOrNull);
      expect(repo.readLocalNotes(ownerId: 'a').notes, result.dataOrNull);
    },
  );
  test(
    'E07 · sessão encerrada durante a transação não autoriza atualização',
    () async {
      db.remote = snapshot({'A': 4});
      db.beforeCommit = SessionAccess.forAuth(auth).invalidate;
      final result = await repo.saveNotes(
        ownerId: 'a',
        isAuthenticated: true,
        baseline: {'A': 4},
        changes: {'A': 9},
      );
      expect(result.failureOrNull, isA<PermissionFailure>());
      expect(db.writes, isEmpty);
    },
  );
}
