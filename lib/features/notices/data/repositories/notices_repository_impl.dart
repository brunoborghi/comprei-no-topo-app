import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/notices/data/models/notice_model.dart';
import 'package:comprei_no_topo_app/features/notices/domain/entities/notice_entity.dart';
import 'package:comprei_no_topo_app/features/notices/domain/repositories/notices_repository.dart';
import 'package:injectable/injectable.dart';

/// A instância é a do banco nomeado, registrada na DI.
@LazySingleton(as: NoticesRepository)
class NoticesRepositoryImpl implements NoticesRepository {
  const NoticesRepositoryImpl(this._firestore);
  final FirebaseFirestore _firestore;

  /// O máximo que as regras aceitam numa lista.
  static const limit = 200;

  CollectionReference<Map<String, dynamic>> _notices(String ownerId) =>
      _firestore.collection('users').doc(ownerId).collection('notices');

  @override
  Stream<Result<List<NoticeEntity>>> watch(String ownerId) =>
      _notices(ownerId)
          .where('ownerId', isEqualTo: ownerId)
          .limit(limit)
          .snapshots()
          .transform(
            StreamTransformer<
              QuerySnapshot<Map<String, dynamic>>,
              Result<List<NoticeEntity>>
            >.fromHandlers(
              handleData: (snapshot, sink) => sink.add(
                Success(
                  [
                    for (final doc in snapshot.docs)
                      ?noticeFromFirestore(doc.id, doc.data()),
                  ]..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
                ),
              ),
              handleError: (error, _, sink) => sink.add(
                Err(_failure(error, 'Não foi possível carregar os avisos.')),
              ),
            ),
          );

  @override
  Future<Result<void>> markRead(String ownerId, Iterable<String> noticeIds) =>
      _write('Não foi possível marcar como lido.', () {
        final batch = _firestore.batch();
        for (final id in noticeIds) {
          batch.update(_notices(ownerId).doc(id), {
            'readAt': FieldValue.serverTimestamp(),
          });
        }
        return batch.commit();
      });

  @override
  Future<Result<void>> delete(String ownerId, String noticeId) => _write(
    'Não foi possível apagar o aviso.',
    () => _notices(ownerId).doc(noticeId).delete(),
  );

  static Future<Result<void>> _write(
    String message,
    Future<void> Function() write,
  ) async {
    try {
      await write();
      return const Success(null);
    } catch (error) {
      return Err(_failure(error, message));
    }
  }

  static Failure _failure(Object error, String message) => FirestoreFailure(
    message: message,
    code: error is FirebaseException ? error.code : null,
  );
}
