import 'dart:convert';
import 'dart:math';

import 'package:comprei_no_topo_app/features/street_mode/domain/entities/network_reading.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/trusted_network.dart';
import 'package:crypto/crypto.dart';

/// No máximo um dos dois vem preenchido.
typedef NetworkMatch = ({TrustedNetwork? trusted, TrustedNetwork? sameName});

/// A impressão da rede, com o sal da conta.
abstract final class NetworkFingerprint {
  /// O que o Android devolve no lugar do identificador sem permissão.
  static const _hidden = '02:00:00:00:00:00';

  /// Nula quando a leitura não tem nome e ponto de verdade.
  static NetworkMark? mark(String salt, NetworkReading? reading) {
    if (salt.isEmpty || reading == null) return null;
    final name = _name(reading.name), point = _point(reading.point);
    if (name == null || point == null) return null;
    return NetworkMark(
      nameHash: _hash('$salt\n$name'),
      pointHash: _hash('$salt\n$name\n$point'),
    );
  }

  static NetworkMatch match(List<TrustedNetwork> networks, NetworkMark? mark) {
    if (mark == null) return (trusted: null, sameName: null);
    final trusted = networks
        .where((network) => network.points.contains(mark.pointHash))
        .firstOrNull;
    return (
      trusted: trusted,
      sameName: trusted != null
          ? null
          : networks
                .where((network) => network.nameHash == mark.nameHash)
                .firstOrNull,
    );
  }

  static String newSalt() {
    final random = Random.secure();
    return [
      for (var i = 0; i < 16; i++)
        random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
  }

  /// O Android costuma devolver o nome entre aspas.
  static String? _name(String? raw) {
    var name = raw ?? '';
    if (name.length >= 2 && name.startsWith('"') && name.endsWith('"')) {
      name = name.substring(1, name.length - 1);
    }
    return name.isEmpty ? null : name;
  }

  static String? _point(String? raw) {
    final point = (raw ?? '').toLowerCase();
    return point.isEmpty || point == _hidden ? null : point;
  }

  static String _hash(String value) =>
      sha256.convert(utf8.encode(value)).toString();
}
