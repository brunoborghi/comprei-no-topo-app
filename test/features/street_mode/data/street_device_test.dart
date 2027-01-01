import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/street_mode/data/datasources/biometric_unlock_gate.dart';
import 'package:comprei_no_topo_app/features/street_mode/data/datasources/no_network_reader.dart';
import 'package:comprei_no_topo_app/features/street_mode/data/datasources/passkey_unlock_gate.dart';
import 'package:comprei_no_topo_app/features/street_mode/data/datasources/street_channel.dart';
import 'package:comprei_no_topo_app/features/street_mode/data/datasources/wifi_network_reader.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/network_reading.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/unlock_gate.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../street_fixture.dart';

class _Info extends Mock implements NetworkInfo {}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = binding.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(streetChannel, null));

  void answer(Object? Function(MethodCall call) reply) => messenger
      .setMockMethodCallHandler(streetChannel, (call) async => reply(call));

  group('biometria', () {
    const gate = BiometricUnlockGate();

    test('cada resposta do canal', () async {
      for (final value in UnlockAvailability.values) {
        answer((_) => value.name);
        expect((await gate.availability()).dataOrNull, value);
      }
      for (final value in UnlockOutcome.values) {
        answer((call) {
          expect(call.method, 'unlock');
          expect(call.arguments, {'reason': 'Abrir'});
          return value.name;
        });
        expect((await gate.unlock('Abrir')).dataOrNull, value);
      }
    });

    test('os nomes são os do canal do Android', () {
      expect(UnlockAvailability.values.map((v) => v.name), [
        'ready',
        'noneEnrolled',
        'noHardware',
      ]);
      expect(UnlockOutcome.values.map((v) => v.name), [
        'ok',
        'canceled',
        'lockedTemporarily',
        'lockedPermanently',
        'failed',
      ]);
    });

    test('resposta estranha ou canal ausente nunca libera', () async {
      answer((_) => 'yes');
      expect(
        (await gate.availability()).dataOrNull,
        UnlockAvailability.noHardware,
      );
      expect((await gate.unlock('')).dataOrNull, UnlockOutcome.failed);
      messenger.setMockMethodCallHandler(streetChannel, null);
      expect((await gate.unlock('')).dataOrNull, UnlockOutcome.failed);
    });

    test('erro da plataforma vira falha', () async {
      answer((_) => throw PlatformException(code: 'x'));
      expect((await gate.unlock('')).failureOrNull, isA<PermissionFailure>());
    });
  });

  group('Wi-Fi', () {
    const permissions = MethodChannel(
      'flutter.baseflow.com/permissions/methods',
    );
    late _Info info;
    late WifiNetworkReader reader;
    var permission = 1, service = 1;

    setUp(() {
      permission = service = 1;
      info = _Info();
      when(info.getWifiName).thenAnswer((_) async => '"$homeName"');
      when(info.getWifiBSSID).thenAnswer((_) async => homePoint);
      messenger.setMockMethodCallHandler(
        permissions,
        (call) async => switch (call.method) {
          'checkPermissionStatus' => permission,
          'checkServiceStatus' => service,
          'requestPermissions' => {
            for (final id in call.arguments as List<Object?>) id: permission,
          },
          _ => null,
        },
      );
      reader = WifiNetworkReader(info);
    });
    tearDown(() => messenger.setMockMethodCallHandler(permissions, null));

    Future<NetworkReading> read() async => (await reader.read()).dataOrNull!;
    Future<void> system(String method) => messenger.handlePlatformMessage(
      streetChannel.name,
      const StandardMethodCodec().encodeMethodCall(MethodCall(method)),
      (_) {},
    );

    test('junta a rede, a permissão e a localização', () async {
      expect(await read(), reading(name: '"$homeName"'));
      permission = 0;
      expect((await read()).allowed, isFalse);
      permission = 1;
      service = 0;
      expect((await read()).locationOn, isFalse);
    });

    test('a falha não leva o nome da rede', () async {
      when(info.getWifiName).thenThrow(StateError(homeName));
      final failure = (await reader.read()).failureOrNull!;
      expect(failure.props.join(), isNot(contains(homeName)));
      expect('${reading()}', isNot(contains(homeName)));
      expect('${reading()}', isNot(contains(homePoint)));
    });

    test('pede a permissão só quando mandam', () async {
      expect((await reader.requestPermission()).dataOrNull, isTrue);
      permission = 4;
      expect((await reader.requestPermission()).dataOrNull, isFalse);
    });

    test(
      'o sistema avisa a mudança, e a queda vale antes da leitura',
      () async {
        var changes = 0;
        final subscription = reader.changes.listen((_) => changes++);
        await system('networkLost');
        await pumpEventQueue();
        expect(changes, 1);
        expect((await read()).name, isNull);
        expect((await read()).point, isNull);
        await system('networkChanged');
        await pumpEventQueue();
        expect(changes, 2);
        expect((await read()).point, homePoint);
        await system('outro');
        await pumpEventQueue();
        expect(changes, 2);
        await subscription.cancel();
      },
    );
  });

  test('a Web não lê a rede', () async {
    const web = NoNetworkReader();
    expect((await web.read()).dataOrNull, const NetworkReading.none());
    expect(await web.changes.isEmpty, isTrue);
  });

  test('a passkey ainda não está disponível', () async {
    SharedPreferences.setMockInitialValues({});
    final gate = PasskeyUnlockGate(
      owner: () => 'A',
      store: await SharedPreferences.getInstance(),
    );
    expect(
      (await gate.availability()).dataOrNull,
      UnlockAvailability.noHardware,
    );
    expect((await gate.unlock('')).dataOrNull, UnlockOutcome.failed);
  });
}
