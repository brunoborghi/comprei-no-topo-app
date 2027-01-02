import 'package:clock/clock.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/network_reading.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_settings.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_state.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/unlock_gate.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/services/network_fingerprint.dart';

/// Decide se o app abre. Na dúvida, é rua.
final class StreetPolicy {
  const StreetPolicy();

  /// Uma leitura do Wi-Fi mais lenta que isto conta como vazia.
  static const readLimit = Duration(seconds: 3);

  /// Quanto o desbloqueio vale com o app fora da tela.
  static const validity = Duration(minutes: 1);

  StreetState decide({
    required StreetPlatform platform,
    required StreetAccount? account,
    required NetworkReading? reading,
    required UnlockAvailability availability,
    StreetPass? pass,
    bool lockedOut = false,
    bool biometricsChanged = false,
  }) {
    if (account == null) return StreetState.unknown;
    if (!account.settings.enabled || platform == StreetPlatform.other) {
      return StreetState.off;
    }
    final web = platform == StreetPlatform.web;
    final match = web
        ? (trusted: null, sameName: null)
        : NetworkFingerprint.match(
            account.networks,
            NetworkFingerprint.mark(account.settings.salt, reading),
          );
    if (match.trusted != null) return StreetState.home;
    // Antes do desbloqueio: uma digital cadastrada com o app aberto na rua já
    // o fecha.
    if (biometricsChanged) {
      return const StreetState.locked(StreetReason.biometricsChanged);
    }
    if (isValid(pass)) return StreetState.unlocked;

    // Na Web, sem passkey criada, a própria tela oferece criar.
    final canVerify =
        availability == UnlockAvailability.ready ||
        web && availability == UnlockAvailability.noneEnrolled;
    if (!canVerify) return const StreetState.locked(StreetReason.noBiometrics);
    if (lockedOut) {
      return const StreetState.locked(StreetReason.biometricsLocked);
    }
    return StreetState.locked(switch (reading) {
      _ when web => StreetReason.web,
      NetworkReading(allowed: false) => StreetReason.noPermission,
      NetworkReading(locationOn: false) => StreetReason.locationOff,
      _ when match.sameName != null => StreetReason.newPoint,
      _ => StreetReason.street,
    });
  }

  bool isValid(StreetPass? pass) {
    if (pass == null) return false;
    final leftAt = pass.leftAt;
    if (leftAt == null) return true;
    final away = clock.now().difference(leftAt);
    // Negativo: o relógio do aparelho voltou.
    return !away.isNegative && away <= validity;
  }
}
