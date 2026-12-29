// O SDK só oferece tipos selados por anotação: o teste imita a transação.
// ignore_for_file: subtype_of_sealed_class
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:comprei_no_topo_app/features/journey/data/datasources/journey_settings_store.dart';
import 'package:comprei_no_topo_app/features/journey/data/models/journey_settings_model.dart';
import 'package:comprei_no_topo_app/features/journey/data/repositories/journey_settings_repository_impl.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/income_step.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_settings.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../support/journey_income_fixture.dart';

typedef _Data = Map<String, dynamic>;

class _Store implements JourneySettingsStore {
  final reads = <Completer<_Data?>>[];
  final writes = <List<Map<String, Object>>>[];
  _Data? remote;
  Object? error;
  FutureOr<void> Function()? beforeCommit, afterCommit;

  @override
  Future<_Data?> read(String owner) {
    final request = Completer<_Data?>();
    reads.add(request);
    return request.future;
  }

  @override
  Future<void> writeSteps(
    String owner, {
    required void Function() verifySession,
    required List<Map<String, Object>> Function(_Data? document) decide,
  }) async {
    verifySession();
    await beforeCommit?.call();
    verifySession();
    if (error case final error?) throw error;
    writes.add(decide(remote));
    await afterCommit?.call();
  }
}

class _Auth extends Mock implements FirebaseAuth {}

class _User extends Mock implements User {}

class _Firestore extends Mock implements FirebaseFirestore {}

class _Users extends Mock implements CollectionReference<_Data> {}

class _Doc extends Mock implements DocumentReference<_Data> {}

class _Snapshot extends Mock implements DocumentSnapshot<_Data> {}

class _Transaction extends Mock implements Transaction {}

void main() {
  late _Store store;
  late _Auth auth;
  late JourneySettingsRepositoryImpl repo;

  void signIn(String uid) {
    final user = _User();
    when(() => user.uid).thenReturn(uid);
    when(() => auth.currentUser).thenReturn(user);
    final access = SessionAccess.forAuth(auth);
    access.approve(uid, access.begin(uid));
  }

  _Data document(Object? steps, {String owner = 'a'}) => {
    'ownerId': owner,
    'journey': {'incomeSteps': steps, 'closings': 1},
  };
  Map<String, Object> raw(String id, String label, num value) => {
    'id': id,
    'label': label,
    'monthlyBrl': value,
  };
  final light = incomeStep('s1', 'Conta de luz', 250);
  JourneySettings settings(List<IncomeStep> steps, [String owner = 'a']) =>
      JourneySettings(ownerId: owner, incomeSteps: steps);

  setUp(() {
    store = _Store();
    auth = _Auth();
    signIn('a');
    repo = JourneySettingsRepositoryImpl(store, auth);
  });

  group('leitura', () {
    test('descarta o degrau inválido e mantém os válidos', () {
      final read = JourneySettingsModel.decode(
        document([
          raw('s1', 'Conta de luz', 250),
          raw('s1', 'Repetido', 10),
          raw('s2', '', 10),
          raw('s3', 'x' * 41, 10),
          raw('s4', 'Zero', 0),
          raw('s5', 'Infinito', double.infinity),
          raw('x' * 25, 'Id longo', 10),
          raw('goal-10', 'Da meta', 10),
          {'id': 's6', 'label': 'Texto', 'monthlyBrl': '10'},
          'x',
          null,
          raw('s7', 'Internet', 100.5),
        ]),
        'a',
      );
      expect(read.incomeSteps, [light, incomeStep('s7', 'Internet', 100.5)]);
    });

    test('sem o campo, ou com outro tipo, não há degraus próprios', () {
      for (final data in [
        {'ownerId': 'a'},
        {'ownerId': 'a', 'journey': 3},
        document('x'),
      ]) {
        expect(JourneySettingsModel.decode(data, 'a').incomeSteps, isEmpty);
      }
    });

    test(
      'uma vez por sessão, mesmo com duas telas, e de novo a pedido',
      () async {
        final both = [repo.read(), repo.read()];
        store.reads.single.complete(document([raw('s1', 'Conta de luz', 250)]));
        for (final result in await Future.wait(both)) {
          expect(result.dataOrNull, settings([light]));
        }
        expect((await repo.read()).dataOrNull, settings([light]));
        expect(store.reads, hasLength(1));
        final again = repo.read(refresh: true);
        store.reads.last.complete(document(const []));
        expect((await again).dataOrNull, settings(const []));
      },
    );

    test('uma releitura que falha não apaga a que deu certo', () async {
      final first = repo.read();
      store.reads.last.complete(document([raw('s1', 'Conta de luz', 250)]));
      expect((await first).dataOrNull, settings([light]));
      final again = repo.read(refresh: true);
      store.reads.last.completeError(
        FirebaseException(plugin: 'firestore', code: 'unavailable'),
      );
      expect((await again).failureOrNull, isA<NetworkFailure>());
      expect((await repo.read()).dataOrNull, settings([light]));
      expect(store.reads, hasLength(2));
    });

    test('indisponível, documento de outra conta e sessão trocada', () async {
      final first = repo.read();
      store.reads.last.completeError(
        FirebaseException(plugin: 'firestore', code: 'unavailable'),
      );
      expect((await first).failureOrNull, isA<NetworkFailure>());
      final second = repo.read();
      store.reads.last.complete(document(const [], owner: 'b'));
      expect((await second).failureOrNull, isA<ValidationFailure>());
      final third = repo.read();
      signIn('b');
      store.reads.last.complete(document(const []));
      expect((await third).failureOrNull, isA<PermissionFailure>());
    });

    test('sem sessão, o servidor não é chamado', () async {
      SessionAccess.forAuth(auth).invalidate();
      expect((await repo.read()).failureOrNull, isA<PermissionFailure>());
      expect(store.reads, isEmpty);
    });

    test('a leitura que começou antes da gravação não a desfaz', () async {
      final slow = repo.read();
      store.remote = document(const []);
      await repo.saveSteps([light], base: settings(const []));
      store.reads.single.complete(document(const []));
      expect((await slow).dataOrNull, settings([light]));
      expect((await repo.read()).dataOrNull, settings([light]));
    });
  });

  group('gravação', () {
    test('confirma, avisa as outras telas e mantém o outro aparelho', () async {
      store.remote = document([raw('s9', 'Aluguel', 2000)]);
      final heard = repo.changes.first;
      final result = await repo.saveSteps([light], base: settings(const []));
      final expected = settings([incomeStep('s9', 'Aluguel', 2000), light]);
      expect(result.dataOrNull, expected);
      expect(await heard, expected);
      expect(store.writes.single, [
        raw('s9', 'Aluguel', 2000.0),
        raw('s1', 'Conta de luz', 250.0),
      ]);
    });

    test('recusa a lista inválida antes do servidor', () async {
      for (final steps in [
        [light, incomeStep('s2', 'conta de luz', 10)],
        [incomeStep('s2', 'Internet', -1)],
        [for (var i = 0; i < 13; i++) incomeStep('n$i', 'Degrau $i', 1)],
      ]) {
        final result = await repo.saveSteps(steps, base: settings(const []));
        expect(result.failureOrNull, isA<ValidationFailure>());
      }
      expect(store.writes, isEmpty);
    });

    test('juntos passam do limite: conflito, sem gravar', () async {
      store.remote = document([
        for (var i = 0; i < 12; i++) raw('n$i', 'Degrau $i', 1),
      ]);
      final result = await repo.saveSteps([light], base: settings(const []));
      expect(result.failureOrNull, isA<ConflictFailure>());
      expect(store.writes, isEmpty);
    });

    test('regra que não permite o campo vira falha', () async {
      store
        ..remote = document(const [])
        ..error = FirebaseException(
          plugin: 'firestore',
          code: 'permission-denied',
        );
      final result = await repo.saveSteps([light], base: settings(const []));
      expect(result.failureOrNull, isA<PermissionFailure>());
    });

    test('troca de conta antes de gravar não grava', () async {
      store
        ..remote = document(const [])
        ..beforeCommit = () => signIn('b');
      final result = await repo.saveSteps([light], base: settings(const []));
      expect(result.failureOrNull, isA<PermissionFailure>());
      expect(store.writes, isEmpty);
    });

    test('troca de conta durante a gravação não chega à conta B', () async {
      final heard = <JourneySettings>[];
      final listening = repo.changes.listen(heard.add);
      store
        ..remote = document(const [])
        ..afterCommit = () => signIn('b');
      final result = await repo.saveSteps([light], base: settings(const []));
      expect(result.failureOrNull, isA<PermissionFailure>());
      final other = repo.read();
      store.reads.single.complete(document(const [], owner: 'b'));
      expect((await other).dataOrNull, settings(const [], 'b'));
      await pumpEventQueue();
      expect(heard, [settings(const [], 'b')]);
      await listening.cancel();
    });

    test('a edição da conta A não é gravada na conta B', () async {
      signIn('b');
      store.remote = document(const [], owner: 'b');
      final result = await repo.saveSteps([light], base: settings(const []));
      expect(result.failureOrNull, isA<PermissionFailure>());
      expect(store.writes, isEmpty);
    });
  });

  test('a transação altera só journey.incomeSteps e a data', () async {
    final db = _Firestore(), users = _Users(), doc = _Doc();
    final snapshot = _Snapshot(), tx = _Transaction();
    registerFallbackValue(doc);
    when(() => db.collection('users')).thenReturn(users);
    when(() => users.doc('a')).thenReturn(doc);
    when(() => tx.get<_Data>(doc)).thenAnswer((_) async => snapshot);
    when(snapshot.data).thenReturn(document(const []));
    when(() => tx.update(doc, any())).thenReturn(tx);
    when(() => db.runTransaction<void>(any())).thenAnswer(
      (call) =>
          (call.positionalArguments.single as TransactionHandler<void>)(tx),
    );
    var checks = 0;
    await JourneySettingsStore(db).writeSteps(
      'a',
      verifySession: () => checks++,
      decide: (data) {
        expect(data, document(const []));
        return JourneySettingsModel.encode([light]);
      },
    );
    final update =
        verify(() => tx.update(doc, captureAny())).captured.single as Map;
    // O caminho com ponto mantém as outras chaves de `journey`.
    expect(update.keys, ['journey.incomeSteps', 'updatedAt']);
    expect(update['journey.incomeSteps'], [raw('s1', 'Conta de luz', 250.0)]);
    expect(checks, 2);
    verifyNever(() => tx.set<_Data>(any(), any(), any()));
  });
}
