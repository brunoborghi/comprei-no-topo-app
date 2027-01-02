import 'package:clock/clock.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/network_reading.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_settings.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_state.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/unlock_gate.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/services/street_policy.dart';
import 'package:flutter_test/flutter_test.dart';

import '../street_fixture.dart';

const _policy = StreetPolicy();
final _now = DateTime(2027, 1, 1, 12);

StreetState _decide({
  StreetPlatform platform = StreetPlatform.android,
  StreetAccount? of,
  bool unread = false,
  NetworkReading? network,
  UnlockAvailability unlock = UnlockAvailability.ready,
  StreetPass? pass,
  bool lockedOut = false,
  bool biometricsChanged = false,
}) => withClock(
  Clock.fixed(_now),
  () => _policy.decide(
    platform: platform,
    account: unread ? null : of ?? account(),
    reading: network,
    availability: unlock,
    pass: pass,
    lockedOut: lockedOut,
    biometricsChanged: biometricsChanged,
  ),
);

StreetPass _left(Duration ago) => StreetPass(leftAt: _now.subtract(ago));

void main() {
  const street = StreetState.locked(StreetReason.street);

  group('estados', () {
    test('unknown: configuração ainda não lida', () {
      expect(_decide(unread: true, network: reading()), StreetState.unknown);
    });

    test('off: modo desligado, em qualquer rede', () {
      final off = account(enabled: false);
      expect(_decide(of: off), StreetState.off);
      expect(_decide(of: off, network: reading()), StreetState.off);
      expect(_decide(of: off, platform: StreetPlatform.web), StreetState.off);
    });

    test('home: ponto cadastrado, mesmo sem biometria', () {
      for (final unlock in UnlockAvailability.values) {
        expect(_decide(network: reading(), unlock: unlock), StreetState.home);
      }
      expect(
        _decide(network: reading(), lockedOut: true, biometricsChanged: true),
        StreetState.home,
      );
    });

    test('locked: rede não cadastrada', () {
      expect(_decide(network: awayReading), street);
    });

    test('unlocked: fora de rede segura, com desbloqueio válido', () {
      expect(
        _decide(network: awayReading, pass: const StreetPass()),
        StreetState.unlocked,
      );
    });

    test('o iPhone e as outras plataformas abrem como hoje', () {
      expect(_decide(platform: StreetPlatform.other), StreetState.off);
    });
  });

  group('motivos', () {
    test('street: dados móveis, sem Wi-Fi', () {
      expect(_decide(network: reading(name: null, point: null)), street);
    });

    test('newPoint: nome cadastrado, ponto novo', () {
      expect(
        _decide(network: reading(point: otherPoint)),
        const StreetState.locked(StreetReason.newPoint),
      );
    });

    test('noPermission e locationOff saem do estado do sistema', () {
      const fake = '02:00:00:00:00:00';
      expect(
        _decide(network: reading(name: null, point: fake, allowed: false)),
        const StreetState.locked(StreetReason.noPermission),
      );
      expect(
        _decide(network: reading(name: null, point: fake, locationOn: false)),
        const StreetState.locked(StreetReason.locationOff),
      );
    });

    test('noBiometrics: sem cadastro ou sem sensor', () {
      for (final unlock in [
        UnlockAvailability.noneEnrolled,
        UnlockAvailability.noHardware,
      ]) {
        expect(
          _decide(network: awayReading, unlock: unlock),
          const StreetState.locked(StreetReason.noBiometrics),
        );
      }
    });

    test('biometricsLocked: o sistema devolveu o bloqueio', () {
      expect(
        _decide(network: awayReading, lockedOut: true),
        const StreetState.locked(StreetReason.biometricsLocked),
      );
    });

    test('biometricsChanged vem antes dos outros', () {
      expect(
        _decide(
          network: awayReading,
          biometricsChanged: true,
          lockedOut: true,
          unlock: UnlockAvailability.noneEnrolled,
        ),
        const StreetState.locked(StreetReason.biometricsChanged),
      );
    });

    test('biometricsChanged fecha até o que já estava desbloqueado', () {
      expect(
        _decide(
          network: awayReading,
          biometricsChanged: true,
          pass: const StreetPass(),
        ),
        const StreetState.locked(StreetReason.biometricsChanged),
      );
    });

    test('web: sempre rua, mesmo com uma leitura', () {
      for (final unlock in [
        UnlockAvailability.ready,
        // Sem passkey criada: a tela oferece criar.
        UnlockAvailability.noneEnrolled,
      ]) {
        expect(
          _decide(
            platform: StreetPlatform.web,
            network: reading(),
            unlock: unlock,
          ),
          const StreetState.locked(StreetReason.web),
        );
      }
    });

    test('web sem WebAuthn: noBiometrics', () {
      expect(
        _decide(
          platform: StreetPlatform.web,
          unlock: UnlockAvailability.noHardware,
        ),
        const StreetState.locked(StreetReason.noBiometrics),
      );
    });

    test('só os motivos com desbloqueio o oferecem', () {
      expect(StreetReason.values.where((r) => r.canUnlock), [
        StreetReason.street,
        StreetReason.newPoint,
        StreetReason.noPermission,
        StreetReason.locationOff,
        StreetReason.web,
      ]);
    });
  });

  group('na dúvida, é rua', () {
    test('leitura que não veio, vazia ou com o identificador falso', () {
      for (final network in [
        null,
        reading(name: '', point: ''),
        reading(name: null),
        reading(point: null),
        reading(point: '02:00:00:00:00:00'),
      ]) {
        expect(_decide(network: network), street);
      }
    });

    test('a leitura espera no máximo 3 segundos', () {
      expect(StreetPolicy.readLimit, const Duration(seconds: 3));
    });
  });

  group('validade do desbloqueio', () {
    test('vale até 1 minuto fora do app, e não mais', () {
      for (final (ago, state) in [
        (const Duration(seconds: 40), StreetState.unlocked),
        (const Duration(minutes: 1), StreetState.unlocked),
        (const Duration(seconds: 61), street),
      ]) {
        expect(_decide(network: awayReading, pass: _left(ago)), state);
      }
    });

    test('relógio atrasado de propósito não estende a validade', () {
      expect(
        _decide(network: awayReading, pass: _left(const Duration(hours: -1))),
        street,
      );
    });
  });

  test('a rede muda com o app aberto', () {
    expect(_decide(network: reading()), StreetState.home);
    expect(_decide(network: awayReading), street);
    expect(
      _decide(network: reading(), pass: const StreetPass()),
      StreetState.home,
    );
  });
}
