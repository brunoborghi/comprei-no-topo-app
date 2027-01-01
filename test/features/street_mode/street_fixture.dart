import 'package:comprei_no_topo_app/features/street_mode/domain/entities/network_reading.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_settings.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/trusted_network.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/services/network_fingerprint.dart';

/// Redes inventadas. Nenhuma existe.
const salt = '00112233445566778899aabbccddeeff';
const homeName = 'rede-exemplo';
const homePoint = '0a:00:00:00:00:01';
const otherPoint = '0a:00:00:00:00:02';

NetworkReading reading({
  String? name = homeName,
  String? point = homePoint,
  bool allowed = true,
  bool locationOn = true,
}) => NetworkReading(
  name: name,
  point: point,
  allowed: allowed,
  locationOn: locationOn,
);

final homeMark = NetworkFingerprint.mark(salt, reading())!;
final awayReading = reading(name: 'outra-rede', point: '0a:00:00:00:00:09');
final awayMark = NetworkFingerprint.mark(salt, awayReading)!;

final home = TrustedNetwork(
  id: 'casa',
  label: 'Casa',
  nameHash: homeMark.nameHash,
  points: [homeMark.pointHash],
);

StreetAccount account({
  bool enabled = true,
  StreetRequest? pending,
  List<TrustedNetwork>? networks,
}) => StreetAccount(
  settings: StreetSettings(enabled: enabled, salt: salt, pending: pending),
  networks: networks ?? [home],
);
