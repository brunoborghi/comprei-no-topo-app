import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_settings.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/trusted_network.dart';

/// `safety/street`. Um documento fora do contrato é erro, e não "desligado": na
/// dúvida, é rua.
abstract final class StreetSettingsModel {
  static StreetSettings fromFirestore(
    String ownerId,
    Map<String, dynamic>? data,
  ) {
    if (data == null) return const StreetSettings();
    final enabled = data['enabled'], salt = data['salt'];
    if (data['ownerId'] != ownerId || enabled is! bool || salt is! String) {
      throw const FormatException('safety/street');
    }
    return StreetSettings(
      enabled: enabled,
      salt: salt,
      pending: _request(data),
    );
  }

  /// Um pedido incompleto não vale como pedido.
  static StreetRequest? _request(Map<String, dynamic> data) {
    final at = data['pendingAt'];
    if (at is! Timestamp) return null;
    if (data['pendingKind'] == StreetRequestKind.disable.name) {
      return StreetRequest.disable(at: at.toDate());
    }
    final name = data['pendingNameHash'], point = data['pendingPointHash'];
    final label = data['pendingLabel'], network = data['pendingNetworkId'];
    if (data['pendingKind'] != StreetRequestKind.network.name ||
        name is! String ||
        point is! String ||
        label is! String) {
      return null;
    }
    return StreetRequest.network(
      at: at.toDate(),
      mark: NetworkMark(nameHash: name, pointHash: point),
      label: label,
      networkId: network is String ? network : null,
    );
  }

  /// O documento inteiro: campo ausente fica ausente, como o contrato pede.
  static Map<String, Object> toFirestore(
    String ownerId, {
    required bool enabled,
    required String salt,
  }) => {
    'ownerId': ownerId,
    'enabled': enabled,
    'salt': salt,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  static Map<String, Object> pendingDisable() => {
    'pendingKind': StreetRequestKind.disable.name,
    'pendingAt': FieldValue.serverTimestamp(),
  };

  static Map<String, Object> pendingNetwork(
    NetworkMark mark,
    String label,
    String? networkId,
  ) => {
    'pendingKind': StreetRequestKind.network.name,
    'pendingNameHash': mark.nameHash,
    'pendingPointHash': mark.pointHash,
    'pendingLabel': label,
    'pendingNetworkId': ?networkId,
    'pendingAt': FieldValue.serverTimestamp(),
  };
}
