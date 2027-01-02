import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/trusted_network.dart';

abstract final class TrustedNetworkModel {
  static TrustedNetwork fromFirestore(
    String ownerId,
    String id,
    Map<String, dynamic> data,
  ) {
    final label = data['label'], nameHash = data['nameHash'];
    final points = data['points'];
    if (data['ownerId'] != ownerId ||
        label is! String ||
        nameHash is! String ||
        points is! List) {
      throw const FormatException('trustedNetworks');
    }
    return TrustedNetwork(
      id: id,
      label: label,
      nameHash: nameHash,
      points: points.whereType<String>().toList(),
      pointLabels: _pointLabels(data[pointLabels]),
    );
  }

  /// O campo só existe quando algum ponto tem nome.
  static const pointLabels = 'pointLabels';

  /// Um nome fora do contrato vale como nenhum: o ponto continua seguro.
  static Map<String, String> _pointLabels(Object? stored) => {
    if (stored is Map)
      for (final MapEntry(:key, :value) in stored.entries)
        if (key is String &&
            value is String &&
            value.isNotEmpty &&
            value.length <= TrustedNetwork.maxLabel)
          key: value,
  };

  static Map<String, Object> created(
    String ownerId,
    NetworkMark mark,
    String label,
  ) => {
    'ownerId': ownerId,
    'label': label,
    'nameHash': mark.nameHash,
    'points': [mark.pointHash],
    'createdAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  };

  static Map<String, Object> changed({
    String? label,
    List<String>? points,
    Map<String, String>? labels,
  }) => {
    'label': ?label,
    'points': ?points,
    if (labels != null)
      pointLabels: labels.isEmpty ? FieldValue.delete() : labels,
    'updatedAt': FieldValue.serverTimestamp(),
  };
}
