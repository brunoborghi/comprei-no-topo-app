import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:injectable/injectable.dart';

typedef DecideNotes = Result<Map<String, int>> Function(
  Map<String, dynamic>? document,
);

/// Only this adapter knows the user document and the Firestore transaction.
/// Firestore may call the decision again after a concurrent update.
@lazySingleton
class CerradoNotesStore {
  const CerradoNotesStore(this._firestore);
  final FirebaseFirestore _firestore;
  Future<Map<String, dynamic>?> read(String owner) async {
    final doc = await _firestore
        .collection('users')
        .doc(owner)
        .get(const GetOptions(source: Source.server));
    return doc.data();
  }

  Future<Result<Map<String, int>>> transact(
    String owner, {
    required void Function() verifySession,
    required DecideNotes decide,
  }) {
    final ref = _firestore.collection('users').doc(owner);
    return _firestore.runTransaction<Result<Map<String, int>>>((tx) async {
      verifySession();
      final doc = await tx.get(ref);
      verifySession();
      final result = decide(doc.data());
      if (result case Success(:final data)) {
        tx.update(ref, {
          'cerradoNotes': data,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      return result;
    });
  }
}
