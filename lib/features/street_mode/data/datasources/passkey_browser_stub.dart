import 'dart:typed_data';

import 'package:comprei_no_topo_app/features/street_mode/data/datasources/passkey_browser.dart';

const PasskeyBrowser passkeyBrowser = _NoPasskeyBrowser();

/// Fora da Web não há passkey.
final class _NoPasskeyBrowser implements PasskeyBrowser {
  const _NoPasskeyBrowser();

  @override
  bool get isSupported => false;

  @override
  Future<Uint8List> create(Uint8List userId) async =>
      throw UnsupportedError('passkey');

  @override
  Future<PasskeyAssertion> ask() async => throw UnsupportedError('passkey');
}
