// O SDK só oferece tipos selados por anotação: o teste imita as referências.
// ignore_for_file: subtype_of_sealed_class
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/features/notices/data/repositories/notices_repository_impl.dart';
import 'package:comprei_no_topo_app/features/notices/data/repositories/push_device_repository_impl.dart';
import 'package:comprei_no_topo_app/features/notices/domain/entities/notice_entity.dart';
import 'package:comprei_no_topo_app/features/notices/domain/repositories/push_device_repository.dart';
import 'package:comprei_no_topo_app/features/notices/domain/usecases/notices_usecases.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef _Data = Map<String, dynamic>;

class _Firestore extends Mock implements FirebaseFirestore {}

class _Collection extends Mock implements CollectionReference<_Data> {}

class _Query extends Mock implements Query<_Data> {}

class _Doc extends Mock implements DocumentReference<_Data> {}

class _Snapshot extends Mock implements QuerySnapshot<_Data> {}

class _Row extends Mock implements QueryDocumentSnapshot<_Data> {}

class _Batch extends Mock implements WriteBatch {}

void main() {
  late _Firestore firestore;
  late _Collection rows;
  late _Doc row;
  final day = DateTime.utc(2026, 12, 30);

  /// `users/dono/<name>/<qualquer>`.
  void collection(String name) {
    final users = _Collection(), owner = _Doc();
    rows = _Collection();
    row = _Doc();
    when(() => firestore.collection('users')).thenReturn(users);
    when(() => users.doc('dono')).thenReturn(owner);
    when(() => owner.collection(name)).thenReturn(rows);
    when(() => rows.doc(any())).thenReturn(row);
    when(() => row.delete()).thenAnswer((_) async {});
  }

  setUpAll(() => registerFallbackValue(_Doc()));
  setUp(() => firestore = _Firestore());

  group('avisos', () {
    late StreamController<QuerySnapshot<_Data>> snapshots;
    late _Query filtered, limited;
    late NoticesRepositoryImpl repository;

    setUp(() {
      collection('notices');
      repository = NoticesRepositoryImpl(firestore);
      snapshots = StreamController.broadcast();
      filtered = _Query();
      limited = _Query();
      when(() => rows.where('ownerId', isEqualTo: 'dono')).thenReturn(filtered);
      when(() => filtered.limit(200)).thenReturn(limited);
      when(() => limited.snapshots()).thenAnswer((_) => snapshots.stream);
    });
    tearDown(() => snapshots.close());

    _Row document(String id, _Data data) {
      final doc = _Row();
      when(() => doc.id).thenReturn(id);
      when(doc.data).thenReturn(data);
      return doc;
    }

    _Data notice(DateTime at, [_Data more = const {}]) => {
      'ownerId': 'dono',
      'kind': 'tipo_novo',
      'title': 'Aviso fictício',
      'body': 'Texto fictício',
      'createdAt': Timestamp.fromDate(at),
      ...more,
    };

    test('do mais novo ao mais antigo, sem o documento ruim', () async {
      final snapshot = _Snapshot();
      final docs = [
        document('velho', notice(day, {'readAt': Timestamp.fromDate(day)})),
        document('ruim', {'title': 'Sem dono'}),
        document(
          'novo',
          notice(day.add(const Duration(hours: 1)), {
            'ticker': 'cnta3',
            'price': 10.5,
            'tradedAt': Timestamp.fromDate(day),
            'alertId': 'a',
            'readAt': null,
          }),
        ),
      ];
      when(() => snapshot.docs).thenReturn(docs);
      final first = WatchNotices(repository)('dono').first;
      snapshots.add(snapshot);
      final list = (await first).dataOrNull!;
      expect(list.map((n) => n.id), ['novo', 'velho']);
      expect(list.map((n) => n.isRead), [false, true]);
      expect(
        (list.first.ticker, list.first.price, list.first.tradedAt),
        ('CNTA3', 10.5, day),
      );
    });

    test('a recusa das regras chega como falha, sem derrubar a tela', () async {
      final first = repository.watch('dono').first;
      snapshots.addError(
        FirebaseException(plugin: 'firestore', code: 'permission-denied'),
      );
      expect((await first).failureOrNull!.code, 'permission-denied');
    });

    test('marcar como lido grava só readAt, e só nos não lidos', () async {
      final batch = _Batch();
      when(() => firestore.batch()).thenReturn(batch);
      when(batch.commit).thenAnswer((_) async {});
      NoticeEntity entity(String id, DateTime? read) => NoticeEntity(
        id: id,
        ownerId: 'dono',
        kind: '',
        title: '',
        body: '',
        createdAt: day,
        readAt: read,
      );
      final mark = MarkNoticesRead(repository);
      expect((await mark('dono', [entity('lido', day)])).isSuccess, isTrue);
      verifyNever(() => firestore.batch());

      await mark('dono', [entity('a', null), entity('lido', day)]);
      verify(() => rows.doc('a')).called(1);
      verifyNever(() => rows.doc('lido'));
      final sent =
          verify(() => batch.update<_Data>(any(), captureAny())).captured.single
              as Map;
      expect(sent, {'readAt': FieldValue.serverTimestamp()});
    });

    test('sem titular não há acesso ao banco', () async {
      expect((await WatchNotices(repository)('').first).isErr, isTrue);
      expect((await DeleteNotice(repository)(' ', 'a')).isErr, isTrue);
      verifyNever(() => firestore.collection(any()));
    });
  });

  group('aparelho', () {
    late PushDeviceRepositoryImpl repository;
    late RegisterPushDevice register;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      collection('devices');
      when(() => row.set(any())).thenAnswer((_) async {});
      repository = PushDeviceRepositoryImpl(
        firestore,
        await SharedPreferences.getInstance(),
      );
      register = RegisterPushDevice(repository);
    });

    test('grava os quatro campos e reaproveita o documento', () async {
      for (final token in ['t1', 't2']) {
        final result = await register(
          'dono',
          token: token,
          platform: DevicePlatform.web,
        );
        expect(result.isSuccess, isTrue);
      }
      final ids = verify(() => rows.doc(captureAny())).captured;
      expect(ids.toSet(), hasLength(1));
      expect(ids.first, matches(RegExp(r'^[a-f0-9]{32}$')));
      expect(verify(() => row.set(captureAny())).captured.last, {
        'ownerId': 'dono',
        'token': 't2',
        'platform': 'web',
        'updatedAt': FieldValue.serverTimestamp(),
      });
      await UnregisterPushDevice(repository)('dono');
      verify(() => row.delete()).called(1);
    });

    test('sem registro anterior não há o que apagar', () async {
      expect((await repository.unregister('dono')).isSuccess, isTrue);
      verifyNever(() => row.delete());
    });

    test('token vazio ou longo demais não sai do aparelho', () async {
      for (final token in ['', 'x' * 4097]) {
        final result = await register(
          'dono',
          token: token,
          platform: DevicePlatform.ios,
        );
        expect(result.failureOrNull!.code, 'push_token');
      }
      verifyNever(() => row.set(any()));
    });
  });
}
