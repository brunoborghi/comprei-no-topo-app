import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/repositories/cerrado_notes_repository.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@LazySingleton(as: CerradoNotesRepository)
class CerradoNotesRepositoryImpl
    implements CerradoNotesRepository, RemoteCerradoNotes {
  CerradoNotesRepositoryImpl(this._prefs, this._firestore);

  static const String _storageKey = 'comprei_no_topo_cerrado_notes_v1';

  final SharedPreferences _prefs;
  final FirebaseFirestore _firestore;

  final _confirmed = <String, Map<String, int>>{};
  static Map<String, int> decodeRemote(
    Map<String, dynamic>? data,
    String owner,
  ) {
    if (data == null || data['ownerId'] != owner) throw const FormatException();
    final raw = data['cerradoNotes'] ?? const <String, Object?>{};
    if (raw is! Map) throw const FormatException();
    final notes = <String, int>{};
    for (final e in raw.entries) {
      final value = e.value;
      final key = e.key.toString().trim().toUpperCase();
      if (key.isEmpty ||
          notes.containsKey(key) ||
          value is! num ||
          !value.isFinite ||
          value < 1 ||
          value > 10 ||
          value != value.toInt()) {
        throw const FormatException();
      }
      notes[key] = value.toInt();
    }
    return notes;
  }

  @override
  Future<Map<String, int>> readConfirmed(String owner) async {
    final doc = await _firestore
        .collection('users')
        .doc(owner)
        .get(const GetOptions(source: Source.server));
    final notes = decodeRemote(doc.data(), owner);
    _confirmed[owner] = notes;
    if (notes.isNotEmpty) {
      await _prefs.setString('cnt_notes_confirmed_$owner', jsonEncode(notes));
    }
    return notes;
  }

  @override
  Map<String, int> readLocalNotes({required String ownerId}) {
    final raw =
        _prefs.getString('cnt_notes_confirmed_$ownerId') ??
        _prefs.getString('${_storageKey}_$ownerId');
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
      if (isAuthenticated && ownerId != 'guest') {
        final baseline = _confirmed[ownerId];
        if (baseline == null) throw StateError('Notas sem leitura confirmada');
        final ref = _firestore.collection('users').doc(ownerId);
        final saved = await _firestore.runTransaction((tx) async {
          final current = decodeRemote((await tx.get(ref)).data(), ownerId);
          final changes = <String, int>{};
          for (final e in sanitized.entries) {
            if (e.value == baseline[e.key]) continue;
            if (current[e.key] != baseline[e.key]) {
              throw StateError('Atualize as notas');
            }
            changes[e.key] = e.value;
          }
          if (changes.isNotEmpty) {
            tx.update(ref, {
              'cerradoNotes': {...current, ...changes},
              'updatedAt': FieldValue.serverTimestamp(),
            });
          }
          return {...current, ...changes};
        });
        _confirmed[ownerId] = saved;
        await _prefs.setString(
          'cnt_notes_confirmed_$ownerId',
          jsonEncode(saved),
        );
        return Success(saved);
      }
      final cached = await _prefs.setString(
        '${_storageKey}_$ownerId',
        jsonEncode(sanitized),
      );
      if (!cached && !isAuthenticated) {
        return const Err(
          FirestoreFailure(message: 'Falha ao salvar notas locais.'),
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
        FirestoreFailure(
          message: 'Não foi possível salvar as notas do Cerrado.',
        ),
      );
    }
  }
}
