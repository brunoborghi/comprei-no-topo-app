import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/repositories/cerrado_notes_repository.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@LazySingleton(as: CerradoNotesRepository)
class CerradoNotesRepositoryImpl implements CerradoNotesRepository {
  CerradoNotesRepositoryImpl(this._prefs, this._firestore);

  static const String _storageKey = 'comprei_no_topo_cerrado_notes_v1';

  final SharedPreferences _prefs;
  final FirebaseFirestore _firestore;

  @override
  Map<String, int> readLocalNotes() {
    final raw = _prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final entry in decoded.entries)
          if (entry.value is num)
            entry.key.toUpperCase(): (entry.value as num).toInt().clamp(1, 10),
      };
    } catch (_) {
      return const {};
    }
  }

  @override
  Future<Result<Map<String, int>>> saveNotes({
    required String ownerId,
    required bool isAuthenticated,
    required Map<String, int> notes,
  }) async {
    final sanitized = <String, int>{
      for (final entry in notes.entries)
        entry.key.toUpperCase(): entry.value.clamp(1, 10),
    };
    try {
      await _prefs.setString(_storageKey, jsonEncode(sanitized));
      if (isAuthenticated && ownerId != 'guest') {
        await _firestore.collection('users').doc(ownerId).set(
          <String, dynamic>{
            'ownerId': ownerId,
            'cerradoNotes': sanitized,
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      }
      return Success(sanitized);
    } on FirebaseException catch (e) {
      return Err(
        FirestoreFailure(
          message: e.message ?? 'Erro ao salvar notas do Cerrado no Firestore.',
          code: e.code,
        ),
      );
    } catch (_) {
      return const Err(
        FirestoreFailure(message: 'Não foi possível salvar as notas do Cerrado.'),
      );
    }
  }
}
