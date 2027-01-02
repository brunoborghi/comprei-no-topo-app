// Na raiz de test pelo mesmo motivo de tradingview_web_lifecycle_test.dart.
@TestOn('chrome')
library;

import 'dart:js_interop';

import 'package:comprei_no_topo_app/features/street_mode/data/datasources/passkey_unlock_gate.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/unlock_gate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

@JS('eval')
external JSAny? _eval(String source);

/// Só `navigator.credentials` é trocado. Os pedidos ficam em `passkey.calls`,
/// com os bytes como listas.
const _device = '''
window.passkey = {flags: 5, calls: [], handle: null, reject: false};
window.realCredential = window.realCredential || window.PublicKeyCredential;
window.PublicKeyCredential = window.realCredential;
passkey.answer = (kind, options, response) => {
  passkey.calls.push(JSON.parse(JSON.stringify(options.publicKey, (_, value) =>
    ArrayBuffer.isView(value) ? Array.from(value) : value)));
  // Como o Windows ao cancelar: um erro sem nome e sem mensagem.
  if (passkey.reject) return Promise.reject(passkey.error);
  const id = new Uint8Array([1, 2, 3]).buffer;
  return Promise.resolve(passkey.empty ? null
    : {type: 'public-key', rawId: id, response});
};
Object.defineProperty(navigator, 'credentials', {configurable: true, value: {
  create(options) {
    passkey.handle = new Uint8Array(options.publicKey.user.id).buffer;
    return passkey.answer('create', options, {});
  },
  get(options) {
    const data = new Uint8Array(37);
    data[32] = passkey.flags;
    return passkey.answer('get', options,
      {authenticatorData: data.buffer, userHandle: passkey.handle});
  },
}});
''';

void main() {
  late PasskeyUnlockGate gate;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    _eval(_device);
    gate = PasskeyUnlockGate(
      owner: () => 'A',
      store: await SharedPreferences.getInstance(),
    );
  });
  tearDown(
    () => _eval(
      'delete navigator.credentials;'
      'window.PublicKeyCredential = window.realCredential;',
    ),
  );

  Map<Object?, Object?> call(int index) =>
      _eval('passkey.calls[$index]').dartify()! as Map<Object?, Object?>;
  Future<UnlockAvailability?> available() async =>
      (await gate.availability()).dataOrNull;
  Future<UnlockOutcome?> create() async => (await gate.create()).dataOrNull;
  Future<UnlockOutcome?> unlock() async => (await gate.unlock('')).dataOrNull;

  test('cria no aparelho, com verificação e 5 minutos de prazo', () async {
    expect(await available(), UnlockAvailability.noneEnrolled);
    expect(await create(), UnlockOutcome.ok);
    expect(await available(), UnlockAvailability.ready);
    final options = call(0);
    expect(options['authenticatorSelection'], {
      'authenticatorAttachment': 'platform',
      'residentKey': 'required',
      'userVerification': 'required',
    });
    expect(options['timeout'], 300000);
    expect(options['challenge'], hasLength(32));
    expect((options['user']! as Map)['id'], hasLength(32));
  });

  test('pede com verificação e confere o titular', () async {
    await create();
    expect(await unlock(), UnlockOutcome.ok);
    final options = call(1);
    expect(options['userVerification'], 'required');
    expect(options.containsKey('allowCredentials'), isFalse);
    expect(options['challenge'], isNot(call(0)['challenge']));

    // Só a presença, sem a verificação.
    _eval('passkey.flags = 1');
    expect(await unlock(), UnlockOutcome.failed);
    _eval('passkey.flags = 5; passkey.handle = null');
    expect(await unlock(), UnlockOutcome.failed);
    _eval('passkey.handle = new Uint8Array(32).buffer');
    expect(await unlock(), UnlockOutcome.failed);
  });

  test('erro sem nome, ou sem erro algum, não desbloqueia', () async {
    await create();
    for (final error in [
      'undefined',
      'null',
      '{}',
      "new DOMException('x', 'NotAllowedError')",
    ]) {
      _eval('passkey.reject = true; passkey.error = $error');
      expect(await create(), UnlockOutcome.canceled, reason: error);
      expect(await unlock(), UnlockOutcome.canceled, reason: error);
    }
    _eval('passkey.reject = false; passkey.empty = true');
    expect(await create(), UnlockOutcome.canceled);
    expect(await unlock(), UnlockOutcome.canceled);
  });

  test('navegador sem WebAuthn não tem como verificar', () async {
    await create();
    for (final absent in [
      'window.PublicKeyCredential = undefined',
      'window.PublicKeyCredential = window.realCredential;'
          "Object.defineProperty(navigator, 'credentials',"
          '{configurable: true, value: undefined})',
    ]) {
      _eval(absent);
      expect(await available(), UnlockAvailability.noHardware);
      expect(await create(), UnlockOutcome.failed);
      expect(await unlock(), UnlockOutcome.failed);
    }
  });
}
