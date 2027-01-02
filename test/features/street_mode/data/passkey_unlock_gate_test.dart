import 'dart:convert';
import 'dart:typed_data';

import 'package:comprei_no_topo_app/features/street_mode/data/datasources/passkey_browser.dart';
import 'package:comprei_no_topo_app/features/street_mode/data/datasources/passkey_unlock_gate.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/unlock_gate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Como o aparelho: guarda o titular da última passkey criada.
class _Browser implements PasskeyBrowser {
  @override
  bool isSupported = true;
  bool verified = true;
  Object? error;
  Uint8List? handle;
  var creations = 0, prompts = 0;

  @override
  Future<Uint8List> create(Uint8List userId) async {
    creations++;
    if (error case final error?) throw error;
    handle = userId;
    return Uint8List.fromList([creations]);
  }

  @override
  Future<PasskeyAssertion> ask() async {
    prompts++;
    if (error case final error?) throw error;
    return (verified: verified, userHandle: handle);
  }
}

void main() {
  late SharedPreferences store;
  late _Browser browser;
  late PasskeyUnlockGate gate;
  String? owner;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'tema': 'dark'});
    store = await SharedPreferences.getInstance();
    browser = _Browser();
    owner = 'A';
    gate = PasskeyUnlockGate(
      owner: () => owner,
      store: store,
      browser: browser,
    );
  });

  Future<UnlockAvailability?> available() async =>
      (await gate.availability()).dataOrNull;
  Future<UnlockOutcome?> create() async => (await gate.create()).dataOrNull;
  Future<UnlockOutcome?> unlock() async => (await gate.unlock('')).dataOrNull;

  test('criar guarda o identificador, e a passkey desbloqueia', () async {
    expect(await available(), UnlockAvailability.noneEnrolled);
    expect(await create(), UnlockOutcome.ok);
    expect(store.getString('comprei_no_topo_passkey_A'), 'AQ==');
    expect(await available(), UnlockAvailability.ready);
    expect(await unlock(), UnlockOutcome.ok);
  });

  test('o titular vai para a passkey sem revelar a conta', () async {
    owner = 'titular' * 20;
    await create();
    // O limite do WebAuthn é de 64 bytes.
    expect(browser.handle, hasLength(32));
    expect(
      latin1.decode(browser.handle!, allowInvalid: true),
      isNot(contains('titular')),
    );
  });

  test('sem passkey neste navegador, a janela nem abre', () async {
    expect(await unlock(), UnlockOutcome.failed);
    expect(browser.prompts, 0);
  });

  test('sem a verificação do usuário, não desbloqueia', () async {
    await create();
    browser.verified = false;
    expect(await unlock(), UnlockOutcome.failed);
  });

  test('a passkey de outro titular, ou sem titular, não desbloqueia', () async {
    await create();
    final own = browser.handle!;
    for (final handle in [
      null,
      Uint8List(0),
      Uint8List(32),
      own.sublist(0, 31),
    ]) {
      browser.handle = handle;
      expect(await unlock(), UnlockOutcome.failed);
    }
  });

  test('a passkey é de cada titular', () async {
    await create();
    owner = 'B';
    expect(await available(), UnlockAvailability.noneEnrolled);
    expect(await create(), UnlockOutcome.ok);
    owner = 'A';
    // O aparelho respondeu com a passkey de B.
    expect(await unlock(), UnlockOutcome.failed);
  });

  test('qualquer erro ao criar ou pedir conta como cancelado', () async {
    for (final error in [Exception('NotAllowedError'), StateError(''), '']) {
      browser.error = error;
      expect(await create(), UnlockOutcome.canceled);
      expect(await available(), UnlockAvailability.noneEnrolled);
      browser.error = null;
      await create();
      browser.error = error;
      expect(await unlock(), UnlockOutcome.canceled);
      await gate.remove();
    }
  });

  test('uma nova criação que falha mantém a passkey anterior', () async {
    await create();
    browser.error = '';
    await create();
    expect(await available(), UnlockAvailability.ready);
  });

  test('remover apaga só o identificador do titular', () async {
    await create();
    owner = 'B';
    await create();
    expect((await gate.remove()).isSuccess, isTrue);
    expect(await available(), UnlockAvailability.noneEnrolled);
    expect(await unlock(), UnlockOutcome.failed);
    expect(store.getKeys(), {'tema', 'comprei_no_topo_passkey_A'});
  });

  test('sem WebAuthn ou sem titular, nada é pedido', () async {
    await create();
    browser.isSupported = false;
    expect(await available(), UnlockAvailability.noHardware);
    expect(await create(), UnlockOutcome.failed);
    expect(await unlock(), UnlockOutcome.failed);

    browser.isSupported = true;
    owner = null;
    expect(await available(), UnlockAvailability.noneEnrolled);
    expect(await create(), UnlockOutcome.failed);
    expect(await unlock(), UnlockOutcome.failed);
    expect((await gate.remove()).isSuccess, isTrue);
    expect((browser.creations, browser.prompts), (1, 0));
  });

  test('fora da Web não há passkey', () async {
    final native = PasskeyUnlockGate(owner: () => 'A', store: store);
    expect(
      (await native.availability()).dataOrNull,
      UnlockAvailability.noHardware,
    );
    expect((await native.create()).dataOrNull, UnlockOutcome.failed);
    expect((await native.unlock('')).dataOrNull, UnlockOutcome.failed);
  }, testOn: 'vm');
}
