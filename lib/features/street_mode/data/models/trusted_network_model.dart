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
    );
  }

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

  static Map<String, Object> changed({String? label, List<String>? points}) => {
    'label': ?label,
    'points': ?points,
    'updatedAt': FieldValue.serverTimestamp(),
  };
}
