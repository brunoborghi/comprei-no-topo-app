import 'dart:async';

import 'package:comprei_no_topo_app/core/data/device_layout_store.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/preferences/layout_store.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Remote extends Mock implements LayoutRemote {}

const _key = 'visao-geral--business';
final _mine = ScreenLayout(order: const ['b', 'a'], hidden: const {'a'});
final _other = ScreenLayout(order: const ['a', 'b']);

LayoutDocument _doc(Map<String, ScreenLayout> large) =>
    LayoutDocument(forms: {CntLayoutForm.large: large});

void main() {
  late SharedPreferences device;
  late _Remote remote;

  DeviceLayoutStore store() =>
      DeviceLayoutStore(SharedDevicePreferences(device), remote);

  setUpAll(() => registerFallbackValue(CntLayoutForm.large));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    device = await SharedPreferences.getInstance();
    remote = _Remote();
    when(() => remote.write(any(), any(), any())).thenAnswer((_) async {});
    when(() => remote.reset(any())).thenAnswer((_) async {});
  });

  test('grava só a superfície e a forma organizadas', () async {
    final layouts = store()..open('A');
    final changes = {_key: _mine};
    await layouts.write(CntLayoutForm.large, changes);
    verify(() => remote.write('A', CntLayoutForm.large, changes)).called(1);
    expect(layouts.read(_key, CntLayoutForm.large), _mine);
    expect(layouts.read(_key, CntLayoutForm.phone), isNull);
  });

  test('reabre com a cópia do aparelho, sem esperar a conta', () async {
    await (store()..open('A')).write(CntLayoutForm.large, {_key: _mine});
    final again = store()..open('A');
    expect(again.read(_key, CntLayoutForm.large), _mine);
  });

  test('sem rede, o arranjo fica na tela e na cópia', () async {
    when(() => remote.write(any(), any(), any()))
        .thenAnswer((_) => Completer<void>().future);
    final layouts = store()..open('A');
    unawaited(layouts.write(CntLayoutForm.large, {_key: _mine}));
    await Future<void>.delayed(Duration.zero);
    expect(layouts.read(_key, CntLayoutForm.large), _mine);
    expect((store()..open('A')).read(_key, CntLayoutForm.large), _mine);
  });

  test('a cópia é de cada titular', () async {
    final layouts = store()..open('A');
    await layouts.write(CntLayoutForm.large, {_key: _mine});
    layouts
      ..close()
      ..open('B');
    expect(layouts.read(_key, CntLayoutForm.large), isNull);
    layouts
      ..close()
      ..open('A');
    expect(layouts.read(_key, CntLayoutForm.large), _mine);
  });

  test(
    'o perfil sobrepõe a cópia, e os dois convivem por superfície',
    () async {
      final layouts = store()..open('A');
      await layouts.write(CntLayoutForm.large, {_key: _mine});
      await layouts.adopt('A', _doc({'proventos.abas': _other}));
      expect(layouts.read(_key, CntLayoutForm.large), isNull);
      expect(layouts.read('proventos.abas', CntLayoutForm.large), _other);
      final again = store()..open('A');
      expect(again.document, layouts.document);
    },
  );

  test('uma falha na conta avisa e não desfaz a tela', () async {
    when(() => remote.write(any(), any(), any()))
        .thenAnswer((_) => Future.error(StateError('recusado')));
    final cubit = LayoutCubit(store()..open('A'));
    addTearDown(cubit.close);
    await cubit.save(CntLayoutForm.large, {_key: _mine});
    expect(cubit.state.read(_key, CntLayoutForm.large), _mine);
    expect(cubit.state.failures, 1);
    expect(cubit.state.failure, contains('organização'));
  });

  test('versão desconhecida vale como padrão e não é tocada', () async {
    final layouts = store();
    await layouts.adopt('A', LayoutDocument.fromJson(const {'v': 2}));
    expect(layouts.read(_key, CntLayoutForm.large), isNull);
    final result = await layouts.write(CntLayoutForm.large, {_key: _mine});
    expect(result.isSuccess, isTrue);
    await layouts.resetAll();
    verifyNever(() => remote.write(any(), any(), any()));
    expect(layouts.document.foreign, isTrue);
    verifyNever(() => remote.reset(any()));
  });

  test('restaurar tudo apaga o campo e a cópia', () async {
    final layouts = store()..open('A');
    await layouts.write(CntLayoutForm.phone, {_key: _mine});
    await layouts.resetAll();
    verify(() => remote.reset('A')).called(1);
    expect(layouts.document.isEmpty, isTrue);
    expect((store()..open('A')).document.isEmpty, isTrue);
  });

  test('não passa de 64 superfícies por forma', () async {
    final layouts = store();
    await layouts.adopt(
      'A',
      _doc({for (var i = 0; i < 64; i++) 'tela$i': _other}),
    );
    final result = await layouts.write(CntLayoutForm.large, {_key: _mine});
    expect(result.isErr, isTrue);
    verifyNever(() => remote.write(any(), any(), any()));
  });

  test('o cubit acompanha entrada e saída da conta', () async {
    final cubit = LayoutCubit(store());
    addTearDown(cubit.close);
    await cubit.adopt('A', _doc({_key: _mine}));
    expect(cubit.state.read(_key, CntLayoutForm.large), _mine);
    cubit.signedOut();
    expect(cubit.state.read(_key, CntLayoutForm.large), isNull);
  });
}
