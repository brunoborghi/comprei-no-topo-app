// O SDK só oferece tipos selados por anotação: o teste imita o banco em memória.
// ignore_for_file: subtype_of_sealed_class
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/street_mode/data/datasources/street_local_datasource.dart';
import 'package:comprei_no_topo_app/features/street_mode/data/datasources/street_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/street_mode/data/repositories/street_repository_impl.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_settings.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../street_fixture.dart';

typedef _Json = Map<String, dynamic>;

class _Auth extends Mock implements FirebaseAuth {}

class _User extends Mock implements User {}

/// Guarda os documentos por caminho e troca os sentinelas pela hora [now].
class _Db extends Fake implements FirebaseFirestore {
  final docs = <String, _Json>{};
  DateTime now = DateTime.utc(2027, 1, 1, 12);
  Object? error;
  GetOptions? lastOptions;
  int? lastLimit;
  var _ids = 0;

  void put(String path, _Json data) => docs[path] = {
    for (final MapEntry(:key, :value) in data.entries)
      if (value != FieldValue.delete())
        key: value == FieldValue.serverTimestamp()
            ? Timestamp.fromDate(now)
            : value,
  };

  @override
  CollectionReference<_Json> collection(String path) => _Collection(this, path);

  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> handler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) async {
    if (error case final error?) throw error;
    final tx = _Tx(this);
    final result = await handler(tx);
    for (final write in tx.writes) {
      write();
    }
    return result;
  }
}

class _Collection extends Fake implements CollectionReference<_Json> {
  _Collection(this.db, this.path);
  final _Db db;
  @override
  final String path;

  @override
  DocumentReference<_Json> doc([String? id]) =>
      _Doc(db, '$path/${id ?? 'nova${++db._ids}'}');

  @override
  Query<_Json> limit(int limit) {
    db.lastLimit = limit;
    return this;
  }

  @override
  Future<QuerySnapshot<_Json>> get([GetOptions? options]) async {
    if (db.error case final error?) throw error;
    db.lastOptions = options;
    return _Query([
      for (final key in db.docs.keys)
        if (key.startsWith('$path/')) _Snapshot(key, db.docs[key]),
    ]);
  }
}

class _Query extends Fake implements QuerySnapshot<_Json> {
  _Query(this.docs);
  @override
  final List<QueryDocumentSnapshot<_Json>> docs;
}

class _Doc extends Fake implements DocumentReference<_Json> {
  _Doc(this.db, this.path);
  final _Db db;
  @override
  final String path;
  @override
  String get id => path.split('/').last;

  @override
  CollectionReference<_Json> collection(String name) =>
      _Collection(db, '$path/$name');

  @override
  Future<DocumentSnapshot<_Json>> get([GetOptions? options]) async {
    if (db.error case final error?) throw error;
    db.lastOptions = options;
    final data = db.docs[path];
    return data == null ? _Missing() : _Snapshot(path, data);
  }
}

class _Snapshot extends Fake implements QueryDocumentSnapshot<_Json> {
  _Snapshot(this.path, this._data);
  final String path;
  final _Json? _data;
  @override
  String get id => path.split('/').last;
  @override
  _Json data() => _data as _Json;
}

class _Missing extends Fake implements DocumentSnapshot<_Json> {
  @override
  _Json? data() => null;
}

class _Tx extends Fake implements Transaction {
  _Tx(this.db);
  final _Db db;
  final writes = <void Function()>[];

  @override
  Future<DocumentSnapshot<T>> get<T extends Object?>(
    DocumentReference<T> ref,
  ) async {
    expect(writes, isEmpty, reason: 'leitura depois de gravação');
    final data = db.docs[ref.path];
    return (data == null ? _Missing() : _Snapshot(ref.path, data))
        as DocumentSnapshot<T>;
  }

  @override
  Transaction set<T>(DocumentReference<T> ref, T data, [SetOptions? options]) {
    writes.add(() => db.put(ref.path, data as _Json));
    return this;
  }

  @override
  Transaction update(
    DocumentReference<Object?> ref,
    Map<Object, Object?> data,
  ) {
    writes.add(() {
      final before = db.docs[ref.path];
      if (before == null) {
        throw FirebaseException(plugin: 'firestore', code: 'not-found');
      }
      db.put(ref.path, {...before, ...data.cast<String, Object?>()});
    });
    return this;
  }

  @override
  Transaction delete(DocumentReference<Object?> ref) {
    writes.add(() => db.docs.remove(ref.path));
    return this;
  }
}

const _street = 'users/A/safety/street';
const _casa = 'users/A/trustedNetworks/casa';

void main() {
  late _Db db;
  late _User user;
  late SharedPreferences prefs;
  late StreetRepositoryImpl repository;

  Future<StreetAccount> ok(Future<Result<StreetAccount>> result) async =>
      (await result as Success<StreetAccount>).data;

  void seed({bool enabled = true}) {
    final at = Timestamp.fromDate(db.now);
    db.docs[_street] = {
      'ownerId': 'A',
      'enabled': enabled,
      'salt': salt,
      'updatedAt': at,
    };
    db.docs[_casa] = {
      'ownerId': 'A',
      'label': 'Casa',
      'nameHash': homeMark.nameHash,
      'points': [homeMark.pointHash],
      'createdAt': at,
      'updatedAt': at,
    };
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    db = _Db();
    user = _User();
    final auth = _Auth();
    when(() => user.uid).thenReturn('A');
    when(() => auth.currentUser).thenReturn(user);
    repository = StreetRepositoryImpl(
      StreetRemoteDataSource(db),
      StreetLocalDataSource(prefs),
      auth,
    );
  });

  group('leitura', () {
    test('sem documento, o modo está desligado', () async {
      final result = await repository.load('A');
      expect(result.dataOrNull, StreetAccount());
    });

    test('lê do servidor, com o limite das regras', () async {
      seed();
      expect(await ok(repository.load('A')), account());
      expect(db.lastOptions?.source, Source.server);
      expect(db.lastLimit, 10);
    });

    test('documento fora do contrato é falha, e não "desligado"', () async {
      seed();
      db.docs[_street]!['enabled'] = 'sim';
      expect(
        (await repository.load('A')).failureOrNull,
        isA<FirestoreFailure>(),
      );
      seed();
      db.docs[_street]!['ownerId'] = 'B';
      expect((await repository.load('A')).isErr, isTrue);
    });

    test('recusa das regras chega com o código', () async {
      db.error = FirebaseException(
        plugin: 'firestore',
        code: 'permission-denied',
      );
      final failure = (await repository.load('A')).failureOrNull;
      expect(failure?.code, 'permission-denied');
    });

    test('outro titular na sessão não lê nem grava', () async {
      seed();
      final before = {...db.docs[_street]!};
      expect(
        (await repository.load('B')).failureOrNull,
        isA<PermissionFailure>(),
      );
      when(() => user.uid).thenReturn('B');
      expect(
        (await repository.disable('A', account())).failureOrNull,
        isA<PermissionFailure>(),
      );
      expect(db.docs[_street], before);
    });
  });

  group('cópia local', () {
    test('guarda o modo, o sal e os hashes, sem apelido nem pedido', () async {
      seed();
      db.docs[_street]!.addAll({
        'pendingKind': 'disable',
        'pendingAt': Timestamp.fromDate(db.now),
      });
      await repository.load('A');
      final copy = repository.copy('A')!;
      expect(copy.settings, const StreetSettings(enabled: true, salt: salt));
      expect(copy.networks.single.points, home.points);
      final stored = prefs.getKeys().map(prefs.get).join();
      expect(stored, isNot(contains('Casa')));
      expect(stored, isNot(contains('pending')));
    });

    test('é de cada titular, e a falha de leitura a preserva', () async {
      seed();
      await repository.load('A');
      db.error = StateError('sem rede');
      expect((await repository.load('A')).isErr, isTrue);
      expect(repository.copy('A')!.settings.enabled, isTrue);
      expect(repository.copy('B'), isNull);
    });

    test('ilegível vale como nenhuma', () async {
      for (final broken in [
        '{',
        '[]',
        jsonEncode({'enabled': 1}),
      ]) {
        await prefs.setString('comprei_no_topo_street_A', broken);
        expect(repository.copy('A'), isNull);
      }
    });
  });

  group('ligar e desligar', () {
    test('a primeira ativação grava o modo e a rede juntos', () async {
      final result = await ok(
        repository.enable(
          'A',
          StreetAccount(),
          salt: salt,
          mark: homeMark,
          label: 'Casa',
        ),
      );
      expect(result.settings.enabled, isTrue);
      expect(result.networks.single.points, home.points);
      expect(db.docs[_street], {
        'ownerId': 'A',
        'enabled': true,
        'salt': salt,
        'updatedAt': Timestamp.fromDate(db.now),
      });
      final network =
          db.docs['users/A/trustedNetworks/${result.networks.single.id}']!;
      expect(network.keys, {
        'ownerId',
        'label',
        'nameHash',
        'points',
        'createdAt',
        'updatedAt',
      });
      expect(network['createdAt'], network['updatedAt']);
    });

    test('o sal da conta não é trocado', () async {
      seed(enabled: false);
      final result = await repository.enable(
        'A',
        account(enabled: false),
        salt: 'f' * 32,
      );
      expect(result.failureOrNull, isA<ConflictFailure>());
      expect(db.docs[_street]!['salt'], salt);
    });

    test('desligar mantém o sal e as redes', () async {
      seed();
      final result = await ok(repository.disable('A', account()));
      expect(result, account(enabled: false));
      expect(db.docs[_street]!['enabled'], isFalse);
      expect(db.docs[_street]!['salt'], salt);
      expect(repository.copy('A')!.settings.enabled, isFalse);
    });
  });

  group('pedido pendente', () {
    test('leva a hora do servidor, lida de volta', () async {
      seed();
      final result = await ok(repository.requestDisable('A', account()));
      expect(db.docs[_street]!['pendingAt'], Timestamp.fromDate(db.now));
      expect(result.settings.pending!.at.isAtSameMomentAs(db.now), isTrue);
      expect(result.settings.enabled, isTrue);
    });

    test('pronto depois de 1 hora e vencido depois de 24', () async {
      seed();
      final request = (await ok(repository.requestDisable('A', account())))
          .settings
          .pending!;
      for (final (after, phase) in [
        (const Duration(minutes: 10), StreetRequestPhase.waiting),
        (const Duration(minutes: 51), StreetRequestPhase.ready),
        (const Duration(hours: 24), StreetRequestPhase.expired),
      ]) {
        db.now = db.now.add(after);
        final now = (await repository.serverTime('A')).dataOrNull!;
        expect(request.phaseAt(now), phase);
      }
      expect(
        db.docs[_street]!['pendingAt'],
        Timestamp.fromDate(request.at),
        reason: 'ler a hora não mexe no pedido',
      );
    });

    test('um pedido novo substitui o anterior', () async {
      seed();
      await repository.requestNetwork(
        'A',
        account(),
        mark: awayMark,
        label: 'Trabalho',
        networkId: 'casa',
      );
      expect(db.docs[_street]!['pendingNetworkId'], 'casa');
      db.now = db.now.add(const Duration(minutes: 30));
      final result = await ok(repository.requestDisable('A', account()));
      expect(result.settings.pending!.kind, StreetRequestKind.disable);
      expect(result.settings.pending!.at.isAtSameMomentAs(db.now), isTrue);
      expect(db.docs[_street]!.keys.where((key) => key.startsWith('pending')), {
        'pendingKind',
        'pendingAt',
      });
    });

    test('confirmar aplica cada tipo de pedido e o apaga', () async {
      seed();
      var current = await ok(
        repository.requestNetwork(
          'A',
          account(),
          mark: awayMark,
          label: 'Trabalho',
        ),
      );
      current = await ok(repository.confirm('A', current));
      expect(current.networks.map((n) => n.label), ['Casa', 'Trabalho']);
      expect(await ok(repository.load('A')), current);

      current = await ok(
        repository.requestNetwork(
          'A',
          current,
          mark: awayMark,
          label: 'Casa',
          networkId: 'casa',
        ),
      );
      current = await ok(repository.confirm('A', current));
      expect(current.network('casa')!.points, hasLength(2));
      expect(await ok(repository.load('A')), current);

      current = await ok(repository.requestDisable('A', current));
      current = await ok(repository.confirm('A', current));
      expect(current.settings.enabled, isFalse);
      expect(current.settings.pending, isNull);
      expect(await ok(repository.load('A')), current);
    });

    test('confirmar recusa um pedido que mudou na conta', () async {
      seed();
      final old = await ok(repository.requestDisable('A', account()));
      db.now = db.now.add(const Duration(minutes: 5));
      await repository.requestDisable('A', account());
      expect(
        (await repository.confirm('A', old)).failureOrNull,
        isA<ConflictFailure>(),
      );
      expect(db.docs[_street]!['enabled'], isTrue);
    });

    test('confirmar recusa o ponto de uma rede já removida', () async {
      seed();
      final pending = await ok(
        repository.requestNetwork(
          'A',
          account(),
          mark: awayMark,
          label: 'Casa',
          networkId: 'casa',
        ),
      );
      db.docs.remove(_casa);
      expect(
        (await repository.confirm('A', pending)).failureOrNull,
        isA<ConflictFailure>(),
      );
      expect(db.docs.keys, [_street]);
    });

    test('cancelar apaga só o pedido', () async {
      seed();
      final pending = await ok(repository.requestDisable('A', account()));
      expect(await ok(repository.cancelRequest('A', pending)), account());
      expect(await ok(repository.load('A')), account());
    });
  });

  group('redes', () {
    test('renomear e remover', () async {
      seed();
      var current = await ok(
        repository.rename('A', account(), 'casa', 'Apartamento'),
      );
      expect(current.networks.single.label, 'Apartamento');
      expect(db.docs[_casa]!['label'], 'Apartamento');
      current = await ok(repository.removeNetwork('A', current, 'casa'));
      expect(current.networks, isEmpty);
      expect(db.docs.containsKey(_casa), isFalse);
      expect(repository.copy('A')!.networks, isEmpty);
    });

    test('sem o último ponto, a rede sai junto', () async {
      seed();
      db.docs[_casa]!['points'] = [homeMark.pointHash, awayMark.pointHash];
      var current = await ok(repository.load('A'));
      current = await ok(
        repository.removePoint('A', current, 'casa', homeMark.pointHash),
      );
      expect(current.networks.single.points, [awayMark.pointHash]);
      expect(db.docs[_casa]!['points'], [awayMark.pointHash]);
      current = await ok(
        repository.removePoint('A', current, 'casa', awayMark.pointHash),
      );
      expect(current.networks, isEmpty);
      expect(db.docs.containsKey(_casa), isFalse);
    });

    test('dar nome a um ponto, trocar e tirar', () async {
      seed();
      final point = homeMark.pointHash;
      var current = await ok(
        repository.renamePoint('A', account(), 'casa', point, ' Sala '),
      );
      expect(current.networks.single.pointLabels, {point: 'Sala'});
      expect(db.docs[_casa]!['pointLabels'], {point: 'Sala'});
      expect(db.docs[_casa]!['points'], [point]);
      expect(await ok(repository.load('A')), current);
      // A cópia deste aparelho acompanha os pontos, sem os nomes.
      expect(repository.copy('A')!.networks.single.points, [point]);
      expect(prefs.getKeys().map(prefs.get).join(), isNot(contains('Sala')));

      current = await ok(
        repository.renamePoint('A', current, 'casa', point, 'Quarto'),
      );
      expect(db.docs[_casa]!['pointLabels'], {point: 'Quarto'});
      current = await ok(
        repository.renamePoint('A', current, 'casa', point, '  '),
      );
      expect(current.networks.single.pointLabels, isEmpty);
      expect(db.docs[_casa]!.containsKey('pointLabels'), isFalse);
    });

    test('o nome do ponto tem até 40 letras', () async {
      seed();
      final point = homeMark.pointHash;
      final long = await repository.renamePoint(
        'A',
        account(),
        'casa',
        point,
        'a' * 41,
      );
      expect(long.failureOrNull, isA<ValidationFailure>());
      expect(db.docs[_casa]!.containsKey('pointLabels'), isFalse);
      await ok(repository.renamePoint('A', account(), 'casa', point, 'a' * 40));
      expect(db.docs[_casa]!['pointLabels'], {point: 'a' * 40});
    });

    test('não dá nome a um ponto já removido', () async {
      seed();
      final result = await repository.renamePoint(
        'A',
        account(),
        'casa',
        awayMark.pointHash,
        'Sala',
      );
      expect(result.failureOrNull, isA<ConflictFailure>());
      expect(db.docs[_casa]!.containsKey('pointLabels'), isFalse);
    });

    test('remover um ponto apaga o nome dele na mesma gravação', () async {
      seed();
      final (kept, gone) = (awayMark.pointHash, homeMark.pointHash);
      db.docs[_casa]!.addAll({
        'points': [gone, kept],
        'pointLabels': {gone: 'Sala', kept: 'Quarto'},
      });
      var current = await ok(repository.load('A'));
      current = await ok(repository.removePoint('A', current, 'casa', gone));
      expect(current.networks.single.pointLabels, {kept: 'Quarto'});
      expect(db.docs[_casa]!['points'], [kept]);
      expect(db.docs[_casa]!['pointLabels'], {kept: 'Quarto'});
      expect(await ok(repository.load('A')), current);
    });

    test('sem nomes na rede, remover um ponto não grava o campo', () async {
      seed();
      db.docs[_casa]!['points'] = [homeMark.pointHash, awayMark.pointHash];
      final current = await ok(repository.load('A'));
      await ok(
        repository.removePoint('A', current, 'casa', homeMark.pointHash),
      );
      expect(db.docs[_casa]!.containsKey('pointLabels'), isFalse);
    });

    test('confirmar um ponto mantém os nomes da rede', () async {
      seed();
      final labels = {homeMark.pointHash: 'Sala'};
      db.docs[_casa]!['pointLabels'] = labels;
      final pending = await ok(
        repository.requestNetwork(
          'A',
          await ok(repository.load('A')),
          mark: awayMark,
          label: 'Casa',
          networkId: 'casa',
        ),
      );
      final current = await ok(repository.confirm('A', pending));
      expect(current.network('casa')!.pointLabels, labels);
      expect(await ok(repository.load('A')), current);
    });

    test('a falha não muda nada', () async {
      seed();
      db.error = FirebaseException(plugin: 'firestore', code: 'unavailable');
      final result = await repository.removeNetwork('A', account(), 'casa');
      expect(result.failureOrNull?.code, 'unavailable');
      expect(db.docs.containsKey(_casa), isTrue);
    });
  });
}
