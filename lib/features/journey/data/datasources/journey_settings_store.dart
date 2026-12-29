import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

/// O conteúdo do fechamento, sem a data, e os meses que saem.
typedef ClosingWrite = ({Map<String, Object?> record, List<String> pruned});

/// Só este adaptador conhece o documento do titular e a transação. A instância
/// é a do banco nomeado, registrada na DI.
@lazySingleton
class JourneySettingsStore {
  const JourneySettingsStore(this._firestore);
  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _user(String owner) =>
      _firestore.collection('users').doc(owner);

  /// Do servidor: o que está no aparelho pode ser antigo.
  Future<Map<String, dynamic>?> read(String owner) async =>
      (await _user(owner).get(const GetOptions(source: Source.server))).data();

  /// Altera só `journey.incomeSteps`. As outras chaves de `journey` e do
  /// documento continuam. O Firestore pode chamar [decide] mais de uma vez.
  Future<void> writeSteps(
    String owner, {
    required void Function() verifySession,
    required List<Map<String, Object>> Function(Map<String, dynamic>? document)
    decide,
  }) {
    final ref = _user(owner);
    return _firestore.runTransaction<void>((tx) async {
      verifySession();
      final document = await tx.get(ref);
      verifySession();
      tx.update(ref, {
        'journey.incomeSteps': decide(document.data()),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Acrescenta `journey.closings.<mês>` com a hora do servidor e apaga os meses
  /// da poda. O resto do documento continua.
  Future<void> writeClosing(
    String owner,
    String month, {
    required void Function() verifySession,
    required ClosingWrite Function(Map<String, dynamic>? document) decide,
  }) {
    final ref = _user(owner);
    return _firestore.runTransaction<void>((tx) async {
      verifySession();
      final document = await tx.get(ref);
      verifySession();
      final (:record, :pruned) = decide(document.data());
      tx.update(ref, {
        'journey.closings.$month': {
          ...record,
          'closedAt': FieldValue.serverTimestamp(),
        },
        for (final old in pruned) 'journey.closings.$old': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
