import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/notifications/push_service.dart';
import 'package:comprei_no_topo_app/features/notices/domain/repositories/push_device_repository.dart';
import 'package:comprei_no_topo_app/features/notices/presentation/bloc/push_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import 'notices_support.dart';

void main() {
  test('entrar não pede permissão nem cria token', () async {
    for (final permission in PushPermission.values) {
      final push = FakePush(now: permission), devices = FakeDevices();
      final cubit = pushCubit(push, devices);
      await cubit.sessionStarted('dono');
      await cubit.refresh();
      expect(push.calls, isEmpty, reason: '$permission');
      expect(devices.saved, isEmpty);
      expect(
        cubit.state.status,
        permission == PushPermission.denied
            ? PushStatus.denied
            : PushStatus.off,
      );
      await cubit.close();
    }
  });

  test('ativar pede, registra e acompanha a troca do token', () async {
    final push = FakePush(), devices = FakeDevices();
    final cubit = pushCubit(push, devices);
    addTearDown(cubit.close);
    await cubit.sessionStarted('dono');
    await cubit.enable();
    expect(cubit.state, const PushState(PushStatus.on));
    push.changes.add('t2');
    await pumpEventQueue();
    expect(devices.saved, [
      ('dono', 't1', DevicePlatform.web),
      ('dono', 't2', DevicePlatform.web),
    ]);
  });

  test('no Android o registro é de Android', () async {
    final push = FakePush()..isWeb = false, devices = FakeDevices();
    final cubit = pushCubit(push, devices);
    addTearDown(cubit.close);
    await cubit.sessionStarted('dono');
    await cubit.enable();
    expect(devices.saved.single.$3, DevicePlatform.android);
  });

  test('recusada, fica bloqueada até mudar nas configurações', () async {
    final push = FakePush()..reply = PushPermission.denied;
    final cubit = pushCubit(push, FakeDevices());
    addTearDown(cubit.close);
    await cubit.sessionStarted('dono');
    await cubit.enable();
    expect(cubit.state, const PushState(PushStatus.denied));
    expect(push.calls, ['request']);
    push.now = PushPermission.granted;
    await cubit.refresh();
    expect(cubit.state.status, PushStatus.off);
  });

  test('sem token ou sem registro, avisa e deixa tentar de novo', () async {
    final push = FakePush()..nextToken = null, devices = FakeDevices();
    final cubit = pushCubit(push, devices);
    addTearDown(cubit.close);
    await cubit.sessionStarted('dono');
    await cubit.enable();
    expect(cubit.state.status, PushStatus.off);
    expect(cubit.state.error, isNotNull);
    push.nextToken = 't1';
    devices.answer = const Err(FakeNotices.failure);
    await cubit.enable();
    expect(cubit.state.status, PushStatus.off);
    expect(cubit.state.error, isNotNull);
    devices.answer = const Success(null);
    await cubit.enable();
    expect(cubit.state, const PushState(PushStatus.on));
  });

  test('desativar apaga o registro e o token', () async {
    final push = FakePush(now: PushPermission.granted);
    final devices = FakeDevices('dono');
    final cubit = pushCubit(push, devices);
    addTearDown(cubit.close);
    await cubit.sessionStarted('dono');
    // Já registrado: renova o token ao abrir.
    expect(cubit.state.status, PushStatus.on);
    expect(push.calls, ['token']);
    devices.answer = const Err(FakeNotices.failure);
    await cubit.disable();
    expect(cubit.state.status, PushStatus.on);
    expect(cubit.state.error, isNotNull);
    devices.answer = const Success(null);
    await cubit.disable();
    expect(cubit.state, const PushState(PushStatus.off));
    expect(devices.removed, ['dono', 'dono']);
    expect(push.calls, ['token', 'deleteToken']);
  });

  test('a conta anterior sem saída deixa de receber aqui', () async {
    final push = FakePush(now: PushPermission.granted);
    final devices = FakeDevices('outra');
    final cubit = pushCubit(push, devices);
    addTearDown(cubit.close);
    await cubit.sessionStarted('dono');
    expect(push.calls, ['deleteToken']);
    expect(devices.saved, isEmpty);
    expect(cubit.state.status, PushStatus.off);
  });

  test('sem suporte não toca em nada', () async {
    final push = FakePush(supported: false), devices = FakeDevices('dono');
    final cubit = pushCubit(push, devices);
    addTearDown(cubit.close);
    await cubit.sessionStarted('dono');
    expect(cubit.state.status, PushStatus.unsupported);
    expect(push.calls, isEmpty);
    cubit.sessionEnded();
    expect(cubit.state.status, PushStatus.unknown);
  });
}
