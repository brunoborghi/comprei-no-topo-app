import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:comprei_no_topo_app/features/auth/data/datasources/auth_remote_datasource.dart';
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

// ignore: subtype_of_sealed_class
class _Snapshot extends Mock
    implements DocumentSnapshot<Map<String, dynamic>> {}

void main() {
  // As regras antigas do banco recusam a gravação que traz um campo de medição.
  test('cada campo de medição só vai na gravação em que mudou', () async {
    registerFallbackValue(SetOptions(merge: true));
    final auth = _Auth(), user = _User();
    final db = _Db(), users = _Users(), doc = _Doc(), snapshot = _Snapshot();
    final sent = <Map<String, dynamic>>[];
    when(() => user.uid).thenReturn('A');
    when(() => auth.currentUser).thenReturn(user);
    when(() => db.collection('users')).thenReturn(users);
    when(() => users.doc('A')).thenReturn(doc);
    when(() => doc.set(any(), any())).thenAnswer((call) async {
      sent.add(call.positionalArguments.first as Map<String, dynamic>);
    });
    when(() => doc.get()).thenAnswer((_) async => snapshot);
    when(() => snapshot.data()).thenReturn({'email': 'a@example.com'});
    final access = SessionAccess.forAuth(auth);
    access.approve('A', access.begin('A'));
    final remote = AuthRemoteDataSourceImpl(auth, db);

    await remote.updateUserPreferences(uid: 'A', highContrast: true);
    await remote.updateUserPreferences(uid: 'A', analyticsEnabled: false);
    await remote.updateUserPreferences(uid: 'A', analyticsNoticeSeen: true);
    expect(
      [
        for (final map in sent)
          {...map}
            ..remove('ownerId')
            ..remove('updatedAt'),
      ],
      [
        {'highContrast': true},
        {'analyticsEnabled': false},
        {'analyticsNoticeSeen': true},
      ],
    );
  });
}
