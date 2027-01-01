import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/features/auth/data/datasources/firestore_layout_remote.dart';
import 'package:comprei_no_topo_app/features/auth/data/models/user_profile_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Auth extends Mock implements FirebaseAuth {}

class _User extends Mock implements User {}

class _Db extends Mock implements FirebaseFirestore {}

// ignore: subtype_of_sealed_class
class _Users extends Mock
    implements CollectionReference<Map<String, dynamic>> {}

// ignore: subtype_of_sealed_class
class _Doc extends Mock implements DocumentReference<Map<String, dynamic>> {}

void main() {
  late FirestoreLayoutRemote remote;
  late Map<Object, Object?> sent;
  final layout = ScreenLayout(
    order: const ['b', 'a'],
    hidden: const {'a'},
    spans: const {'b': CntSpan.twoThirds},
    side: const {'b'},
  );

  setUp(() {
    final auth = _Auth(), user = _User();
    final db = _Db(), users = _Users(), doc = _Doc();
    when(() => user.uid).thenReturn('A');
    when(() => auth.currentUser).thenReturn(user);
    when(() => db.collection('users')).thenReturn(users);
    when(() => users.doc('A')).thenReturn(doc);
    when(() => doc.update(any())).thenAnswer((call) async {
      sent = call.positionalArguments.first as Map<Object, Object?>;
    });
    final access = SessionAccess.forAuth(auth);
    access.approve('A', access.begin('A'));
    remote = FirestoreLayoutRemote(auth, db);
  });

  FieldPath path(List<String> parts) => FieldPath(parts);

  test('grava por caminho, com a versão e a hora', () async {
    await remote.write('A', CntLayoutForm.large, {
      'risco.risk': layout,
      'visao-geral--price': null,
    });
    expect(sent.keys, {
      path(['layout', 'v']),
      path(['layout', 'large', 'risco.risk']),
      path(['layout', 'large', 'visao-geral--price']),
      path(['updatedAt']),
    });
    expect(sent[path(['layout', 'v'])], 1);
    expect(sent[path(['layout', 'large', 'risco.risk'])], {
      'o': ['b', 'a'],
      'h': ['a'],
      's': {'b': 'two-thirds'},
      'a': ['b'],
    });
    expect(
      sent[path(['layout', 'large', 'visao-geral--price'])],
      FieldValue.delete(),
    );
    expect(sent[path(['updatedAt'])], FieldValue.serverTimestamp());
  });

  test('a barra padrão apaga nav.bar em vez de gravar lista menor', () async {
    await remote.writeNav('A', const NavLayout(order: ['proventos']));
    expect(sent[path(['layout', 'v'])], 1);
    expect(sent[path(['layout', 'nav'])], {
      'order': ['proventos'],
    });
    await remote.writeNav('A', const NavLayout());
    expect(sent[path(['layout', 'nav'])], FieldValue.delete());
  });

  test('restaurar tudo apaga o campo inteiro', () async {
    await remote.reset('A');
    expect(sent.keys, {
      path(['layout']),
      path(['updatedAt']),
    });
    expect(sent[path(['layout'])], FieldValue.delete());
  });

  test('recusa depois de a sessão mudar', () {
    expect(remote.reset('B'), throwsStateError);
  });

  test('o perfil lê layout e nunca o leva na criação', () {
    final profile = UserProfileModel.fromFirestore({
      'email': 'a@example.test',
      'layout': {
        'v': 1,
        'phone': {
          'visao-geral--business': {
            'o': ['b', 'a', 3],
            's': {'b': 'gigante'},
          },
        },
      },
    }, documentId: 'A');
    expect(
      profile.toEntity().layout.read(
        'visao-geral--business',
        CntLayoutForm.phone,
      ),
      ScreenLayout(order: const ['b', 'a']),
    );
    expect(profile.toFirestore(isCreate: true), isNot(contains('layout')));
    expect(profile.toFirestore(isCreate: false), isNot(contains('layout')));
  });
}
