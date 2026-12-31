import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/notices/domain/repositories/push_device_repository.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A instância é a do banco nomeado, registrada na DI. O código do aparelho é
/// sorteado aqui e não identifica o hardware.
@LazySingleton(as: PushDeviceRepository)
class PushDeviceRepositoryImpl implements PushDeviceRepository {
  const PushDeviceRepositoryImpl(this._firestore, this._prefs);
  final FirebaseFirestore _firestore;
  final SharedPreferences _prefs;

  static const _idKey = 'comprei_no_topo_push_device_v1';
  static const _ownerKey = 'comprei_no_topo_push_owner_v1';

  /// Sem rede, a gravação do Firestore fica na fila e a espera não termina.
  static const registerLimit = Duration(seconds: 10);
  static const unregisterLimit = Duration(seconds: 4);

  @override
  String? get registeredOwner => _prefs.getString(_ownerKey);

  DocumentReference<Map<String, dynamic>> _device(String ownerId, String id) =>
      _firestore.collection('users').doc(ownerId).collection('devices').doc(id);

  @override
  Future<Result<void>> register(
    String ownerId, {
    required String token,
    required DevicePlatform platform,
  }) async {
    try {
      var id = _prefs.getString(_idKey);
      if (id == null) {
        final random = Random.secure();
        id = [
          for (var i = 0; i < 16; i++)
            random.nextInt(256).toRadixString(16).padLeft(2, '0'),
        ].join();
        await _prefs.setString(_idKey, id);
      }
      // Antes de gravar: o que ficar na fila também precisa sair no fim da
      // sessão.
      await _prefs.setString(_ownerKey, ownerId);
      // As regras aceitam exatamente estes quatro campos.
      await _device(ownerId, id)
          .set({
            'ownerId': ownerId,
            'token': token,
            'platform': platform.name,
            'updatedAt': FieldValue.serverTimestamp(),
          })
          .timeout(registerLimit);
      return const Success(null);
    } catch (error) {
      if (error is! TimeoutException) await _prefs.remove(_ownerKey);
      return Err(_failure(error));
    }
  }

  @override
  Future<Result<void>> unregister(String ownerId) async {
    final id = _prefs.getString(_idKey);
    if (id == null) return const Success(null);
    try {
      await _device(ownerId, id).delete().timeout(unregisterLimit);
      await _prefs.remove(_ownerKey);
      return const Success(null);
    } catch (error) {
      return Err(_failure(error));
    }
  }

  static Failure _failure(Object error) => FirestoreFailure(
    message: 'Não foi possível atualizar os avisos deste aparelho.',
    code: error is FirebaseException ? error.code : null,
  );
}
