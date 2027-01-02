import 'dart:convert';

import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_settings.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/trusted_network.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A cópia do modo rua neste aparelho, por titular: se está ligado, o sal e os
/// hashes. Sem apelido, sem nome de ponto, sem pedido e sem desbloqueio.
@lazySingleton
final class StreetLocalDataSource {
  const StreetLocalDataSource(this._store);

  final SharedPreferences _store;

  static String _key(String ownerId) => 'comprei_no_topo_street_$ownerId';

  StreetAccount? read(String ownerId) {
    final stored = _store.get(_key(ownerId));
    if (stored is! String) return null;
    try {
      if (jsonDecode(stored) case {
        'enabled': final bool enabled,
        'salt': final String salt,
        'networks': final List<Object?> networks,
      }) {
        return StreetAccount(
          settings: StreetSettings(enabled: enabled, salt: salt),
          networks: [
            for (final network in networks)
              if (network case {
                'id': final String id,
                'nameHash': final String nameHash,
                'points': final List<Object?> points,
              })
                TrustedNetwork(
                  id: id,
                  label: '',
                  nameHash: nameHash,
                  points: points.whereType<String>().toList(),
                ),
          ],
        );
      }
    } on FormatException {
      // Uma cópia ilegível vale como nenhuma.
    }
    return null;
  }

  Future<void> save(String ownerId, StreetAccount account) => _store.setString(
    _key(ownerId),
    jsonEncode({
      'enabled': account.settings.enabled,
      'salt': account.settings.salt,
      'networks': [
        for (final network in account.networks)
          {
            'id': network.id,
            'nameHash': network.nameHash,
            'points': network.points,
          },
      ],
    }),
  );
}
