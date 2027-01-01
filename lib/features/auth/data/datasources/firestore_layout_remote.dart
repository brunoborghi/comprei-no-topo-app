import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:comprei_no_topo_app/core/preferences/layout_store.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';

/// Grava `layout` em `/users/{uid}` por caminho de campo: o celular e o
/// computador não se sobrescrevem. As regras exigem `layout.v` em toda gravação.
@LazySingleton(as: LayoutRemote)
final class FirestoreLayoutRemote implements LayoutRemote {
  const FirestoreLayoutRemote(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  Future<void> write(
    String ownerId,
    CntLayoutForm form,
    Map<String, ScreenLayout?> changes,
  ) => _update(ownerId, {
    FieldPath(const ['layout', 'v']): LayoutDocument.version,
    for (final MapEntry(:key, :value) in changes.entries)
      FieldPath(['layout', form.name, key]):
          value?.toJson() ?? FieldValue.delete(),
  });

  /// `bar` tem sempre quatro telas: voltar ao padrão apaga o campo.
  @override
  Future<void> writeNav(String ownerId, NavLayout nav) => _update(ownerId, {
    FieldPath(const ['layout', 'v']): LayoutDocument.version,
    FieldPath(const ['layout', 'nav']): nav.isEmpty
        ? FieldValue.delete()
        : nav.toJson(),
  });

  @override
  Future<void> reset(String ownerId) => _update(ownerId, {
    FieldPath(const ['layout']): FieldValue.delete(),
  });

  Future<void> _update(String ownerId, Map<Object, Object?> data) {
    final access = SessionAccess.forAuth(_auth);
    if (!access.allows(ownerId, access.generation) ||
        _auth.currentUser?.uid != ownerId) {
      return Future.error(StateError('Sessão alterada'));
    }
    return _firestore.collection('users').doc(ownerId).update({
      ...data,
      FieldPath(const ['updatedAt']): FieldValue.serverTimestamp(),
    });
  }
}
