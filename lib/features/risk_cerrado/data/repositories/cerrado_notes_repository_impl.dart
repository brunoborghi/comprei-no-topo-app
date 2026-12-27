import 'dart:convert';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/data/datasources/cerrado_notes_store.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/entities/cerrado_draft.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/repositories/cerrado_notes_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@LazySingleton(as: CerradoNotesRepository)
class CerradoNotesRepositoryImpl implements CerradoNotesRepository {
  CerradoNotesRepositoryImpl(this._prefs, this._store, this._auth);

  static const String _storageKey = 'comprei_no_topo_cerrado_notes_v1';

  final SharedPreferences _prefs;
  final CerradoNotesStore _store;

  final FirebaseAuth _auth;
  int _latest = 0;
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

  SessionAccess get _access => SessionAccess.forAuth(_auth);
  bool _active(String owner, int generation) =>
      owner.isNotEmpty &&
      owner != 'guest' &&
      _auth.currentUser?.uid == owner &&
      _access.allows(owner, generation);

  static const _denied = PermissionFailure(
    message: 'A sessão não permite acessar estas notas.',
  );
  Failure _failure(Object error) {
    if (error is Failure) return error;
    if (error is FormatException) {
      return const ValidationFailure(
        message: 'Os dados das notas são inválidos.',
      );
    }
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
        case 'unauthenticated':
          return _denied;
        case 'unavailable':
        case 'deadline-exceeded':
          return NetworkFailure(code: error.code);
        case 'aborted':
          return const ConflictFailure(
            message: 'Não foi possível confirmar a versão das notas. Recarregue e revise.',
          );
      }
      return FirestoreFailure(
        message: 'Não foi possível confirmar as notas da conta.',
        code: error.code,
      );
    }
    return const FirestoreFailure(
      message: 'Não foi possível confirmar as notas da conta.',
    );
  }

  // Cache writes never turn a successful transaction into a failed command.
  Future<void> _cache(String owner, Map<String, int> notes, int request) async {
    if (request != _latest) return;
    final key = 'cnt_notes_confirmed_$owner';
    try {
      // An empty account may still have a legacy import awaiting consent.
      if (notes.isNotEmpty || _prefs.containsKey(key)) {
        await _prefs.setString(key, jsonEncode(notes));
      }
    } on Exception {
      // This copy is optional. Only the server can confirm a note.
    }
  }

  @override
  Future<Result<Map<String, int>>> readConfirmed(String owner) async {
    final generation = _access.generation;
    if (!_active(owner, generation)) return const Err(_denied);
    final request = ++_latest;
    try {
      final doc = await _store.read(owner);
      if (!_active(owner, generation)) return const Err(_denied);
      final notes = decodeRemote(doc, owner);
      await _cache(owner, notes, request);
      if (!_active(owner, generation)) return const Err(_denied);
      return Success(Map.unmodifiable(notes));
    } catch (error) {
      return Err(_failure(error));
    }
  }

  @override
  LocalCerradoNotes readLocalNotes({required String ownerId}) {
    const empty = (notes: <String, int>{}, legacy: false);
    if (ownerId != 'guest' && !_active(ownerId, _access.generation)) {
      return empty;
    }
    try {
      final confirmed = _prefs.getString('cnt_notes_confirmed_$ownerId');
      final raw = confirmed ?? _prefs.getString('${_storageKey}_$ownerId');
      if (raw == null || raw.isEmpty) return empty;
      final notes = decodeRemote({
        'ownerId': ownerId,
        'cerradoNotes': jsonDecode(raw),
      }, ownerId);
      return (
        notes: Map<String, int>.unmodifiable(notes),
        legacy: confirmed == null && notes.isNotEmpty,
      );
    } catch (_) {
      return empty;
    }
  }

  @override
  Future<Result<Map<String, int>>> saveNotes({
    required String ownerId,
    required bool isAuthenticated,
    required Map<String, int> baseline,
    required Map<String, int> changes,
  }) async {
    final generation = _access.generation;
    final base = Map<String, int>.unmodifiable(baseline);
    final patch = Map<String, int>.unmodifiable(changes);
    try {
      if (!isAuthenticated) {
        if (ownerId != 'guest') return const Err(_denied);
        final result = mergeCerradoNotes(
          baseline: base,
          current: base,
          changes: patch,
        );
        if (result.isErr) return result;
        if (!await _prefs.setString(
          '${_storageKey}_$ownerId',
          jsonEncode(result.dataOrNull),
        )) {
          return const Err(
            FirestoreFailure(message: 'Falha ao salvar notas locais.'),
          );
        }
        return result;
      }
      if (!_active(ownerId, generation)) return const Err(_denied);
      final request = ++_latest;
      if (patch.isEmpty) {
        return const Err(
          ValidationFailure(message: 'Nenhuma nota a confirmar.'),
        );
      }
      final result = await _store.transact(
        ownerId,
        verifySession: () {
          if (!_active(ownerId, generation)) throw _denied;
        },
        decide: (data) => mergeCerradoNotes(
          baseline: base,
          current: decodeRemote(data, ownerId),
          changes: patch,
        ),
      );
      if (!_active(ownerId, generation)) return const Err(_denied);
      if (result case Success(:final data)) {
        await _cache(ownerId, data, request);
      }
      if (!_active(ownerId, generation)) return const Err(_denied);
      return result;
    } catch (error) {
      return Err(_failure(error));
    }
  }
}
