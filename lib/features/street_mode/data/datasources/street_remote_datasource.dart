import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/features/street_mode/data/models/street_settings_model.dart';
import 'package:comprei_no_topo_app/features/street_mode/data/models/trusted_network_model.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_settings.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/trusted_network.dart';
import 'package:injectable/injectable.dart';

typedef _Json = Map<String, dynamic>;

/// O modo rua mudou na conta desde a última leitura.
final class StreetConflict implements Exception {
  const StreetConflict(this.message);
  final String message;
}

/// `safety/street` e `trustedNetworks` no banco nomeado, registrado na DI. Toda
/// gravação é uma transação: sem rede ela falha, em vez de ficar na fila.
@lazySingleton
class StreetRemoteDataSource {
  const StreetRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  static const limit = Duration(seconds: 10);
  static const _server = GetOptions(source: Source.server);
  static const _changed = StreetConflict(
    'O modo rua mudou em outro aparelho. Atualize e tente de novo.',
  );

  DocumentReference<_Json> _user(String ownerId) =>
      _firestore.collection('users').doc(ownerId);
  DocumentReference<_Json> _street(String ownerId) =>
      _user(ownerId).collection('safety').doc('street');
  CollectionReference<_Json> _networks(String ownerId) =>
      _user(ownerId).collection('trustedNetworks');

  Future<StreetAccount> read(String ownerId) async {
    final settings = readSettings(ownerId);
    final networks = _networks(ownerId)
        .limit(StreetAccount.maxNetworks)
        .get(_server)
        .timeout(limit);
    await Future.wait([settings, networks]);
    return StreetAccount(
      settings: await settings,
      networks: [
        for (final doc in (await networks).docs)
          TrustedNetworkModel.fromFirestore(ownerId, doc.id, doc.data()),
      ],
    );
  }

  Future<StreetSettings> readSettings(String ownerId) async {
    final doc = await _street(ownerId).get(_server).timeout(limit);
    return StreetSettingsModel.fromFirestore(ownerId, doc.data());
  }

  /// Grava a hora do servidor em `updatedAt` e a lê de volta.
  Future<DateTime> serverTime(String ownerId) async {
    await _write(
      (tx) async => tx.update(_street(ownerId), {
        'updatedAt': FieldValue.serverTimestamp(),
      }),
    );
    final doc = await _street(ownerId).get(_server).timeout(limit);
    final now = doc.data()?['updatedAt'];
    if (now is! Timestamp) throw const FormatException('updatedAt');
    return now.toDate();
  }

  String newNetworkId(String ownerId) => _networks(ownerId).doc().id;

  Future<void> enable(
    String ownerId,
    String salt, {
    NetworkMark? mark,
    String? label,
    String? networkId,
  }) => _write((tx) async {
    final stored = await _stored(tx, ownerId);
    // As impressões desta conta já usam outro sal.
    if (stored.salt.isNotEmpty && stored.salt != salt) throw _changed;
    _save(tx, ownerId, enabled: true, salt: salt);
    if (mark != null) {
      tx.set(
        _networks(ownerId).doc(networkId),
        TrustedNetworkModel.created(ownerId, mark, label!),
      );
    }
  });

  Future<void> disable(String ownerId) => _write((tx) async {
    final stored = await _stored(tx, ownerId);
    _save(tx, ownerId, enabled: false, salt: stored.salt);
  });

  Future<void> request(String ownerId, Map<String, Object> pending) =>
      _write((tx) async {
        final stored = await _stored(tx, ownerId);
        if (!stored.enabled) throw _changed;
        _save(tx, ownerId, enabled: true, salt: stored.salt, pending: pending);
      });

  Future<void> cancelRequest(String ownerId) => _write((tx) async {
    final stored = await _stored(tx, ownerId);
    _save(tx, ownerId, enabled: stored.enabled, salt: stored.salt);
  });

  Future<void> confirm(
    String ownerId,
    StreetRequest request,
    String newNetworkId,
  ) => _write((tx) async {
    final stored = await _stored(tx, ownerId);
    if (stored.pending != request) throw _changed;
    final networkId = request.networkId;
    // Toda leitura vem antes da primeira gravação.
    final points = networkId == null
        ? null
        : {
            ...(await _network(tx, ownerId, networkId)).network.points,
            request.mark!.pointHash,
          };
    if (points != null && points.length > TrustedNetwork.maxPoints) {
      throw _changed;
    }
    _save(
      tx,
      ownerId,
      enabled: stored.enabled && request.kind != StreetRequestKind.disable,
      salt: stored.salt,
    );
    if (points != null) {
      tx.update(
        _networks(ownerId).doc(networkId),
        TrustedNetworkModel.changed(points: points.toList()),
      );
    } else if (request.kind == StreetRequestKind.network) {
      tx.set(
        _networks(ownerId).doc(newNetworkId),
        TrustedNetworkModel.created(ownerId, request.mark!, request.label!),
      );
    }
  });

  Future<void> rename(String ownerId, String networkId, String label) => _write(
    (tx) async => tx.update(
      _networks(ownerId).doc(networkId),
      TrustedNetworkModel.changed(label: label),
    ),
  );

  Future<void> removeNetwork(String ownerId, String networkId) =>
      _write((tx) async => tx.delete(_networks(ownerId).doc(networkId)));

  Future<void> renamePoint(
    String ownerId,
    String networkId,
    String pointHash,
    String label,
  ) => _write((tx) async {
    final (:network, named: _) = await _network(tx, ownerId, networkId);
    if (!network.points.contains(pointHash)) {
      throw const StreetConflict('Este ponto foi removido em outro aparelho.');
    }
    tx.update(
      _networks(ownerId).doc(networkId),
      TrustedNetworkModel.changed(
        labels: network.withPointLabel(pointHash, label).pointLabels,
      ),
    );
  });

  Future<void> removePoint(
    String ownerId,
    String networkId,
    String pointHash,
  ) => _write((tx) async {
    final (:network, :named) = await _network(tx, ownerId, networkId);
    final left = network.copyWith(
      points: [...network.points]..remove(pointHash),
    );
    final doc = _networks(ownerId).doc(networkId);
    if (left.points.isEmpty) {
      tx.delete(doc);
    } else {
      tx.update(
        doc,
        TrustedNetworkModel.changed(
          points: left.points,
          // As regras recusam um nome sem ponto.
          labels: named ? left.pointLabels : null,
        ),
      );
    }
  });

  Future<StreetSettings> _stored(Transaction tx, String ownerId) async =>
      StreetSettingsModel.fromFirestore(
        ownerId,
        (await tx.get(_street(ownerId))).data(),
      );

  /// A rede e se o documento traz o campo dos nomes.
  Future<({TrustedNetwork network, bool named})> _network(
    Transaction tx,
    String ownerId,
    String networkId,
  ) async {
    final data = (await tx.get(_networks(ownerId).doc(networkId))).data();
    if (data == null) {
      throw const StreetConflict('Esta rede foi removida em outro aparelho.');
    }
    return (
      network: TrustedNetworkModel.fromFirestore(ownerId, networkId, data),
      named: data.containsKey(TrustedNetworkModel.pointLabels),
    );
  }

  void _save(
    Transaction tx,
    String ownerId, {
    required bool enabled,
    required String salt,
    Map<String, Object> pending = const {},
  }) => tx.set(_street(ownerId), {
    ...StreetSettingsModel.toFirestore(ownerId, enabled: enabled, salt: salt),
    ...pending,
  });

  Future<void> _write(Future<void> Function(Transaction tx) body) =>
      _firestore.runTransaction(body, timeout: limit).timeout(limit);
}
