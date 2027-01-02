import 'dart:js_interop';
import 'dart:math';
import 'dart:typed_data';

import 'package:comprei_no_topo_app/features/street_mode/data/datasources/passkey_browser.dart';
import 'package:web/web.dart' as web;

const PasskeyBrowser passkeyBrowser = _WebPasskeyBrowser();

@JS('PublicKeyCredential')
external JSAny? get _publicKeyCredential;

@JS('navigator.credentials')
external web.CredentialsContainer? get _credentials;

/// WebAuthn direto no navegador, sem servidor: ninguém confere a assinatura
/// (T-07). O desafio só existe porque a API o exige.
final class _WebPasskeyBrowser implements PasskeyBrowser {
  const _WebPasskeyBrowser();

  /// O primeiro uso do Windows Hello levou um minuto e meio.
  static const _createLimit = Duration(minutes: 5);

  @override
  bool get isSupported => _publicKeyCredential != null && _credentials != null;

  @override
  Future<Uint8List> create(Uint8List userId) async {
    final credential = await _credentials!
        .create(
          web.CredentialCreationOptions(
            publicKey: web.PublicKeyCredentialCreationOptions(
              challenge: _challenge(),
              rp: web.PublicKeyCredentialRpEntity(name: 'Comprei no Topo'),
              // Aparece na lista de passkeys do aparelho: sem nome nem e-mail.
              user: web.PublicKeyCredentialUserEntity(
                id: userId.toJS,
                name: 'Modo rua',
                displayName: 'Modo rua',
              ),
              pubKeyCredParams: [
                for (final algorithm in const [-7, -257])
                  web.PublicKeyCredentialParameters(
                    type: 'public-key',
                    alg: algorithm,
                  ),
              ].toJS,
              authenticatorSelection: web.AuthenticatorSelectionCriteria(
                authenticatorAttachment: 'platform',
                residentKey: 'required',
                userVerification: 'required',
              ),
              timeout: _createLimit.inMilliseconds,
            ),
          ),
        )
        .toDart;
    return (credential! as web.PublicKeyCredential).rawId.toDart.asUint8List();
  }

  /// Sem lista de credenciais: só assim o navegador é obrigado a devolver o
  /// `userHandle`, que diz de quem é a passkey.
  @override
  Future<PasskeyAssertion> ask() async {
    final credential = await _credentials!
        .get(
          web.CredentialRequestOptions(
            publicKey: web.PublicKeyCredentialRequestOptions(
              challenge: _challenge(),
              userVerification: 'required',
            ),
          ),
        )
        .toDart;
    final response =
        (credential! as web.PublicKeyCredential).response
            as web.AuthenticatorAssertionResponse;
    final data = response.authenticatorData.toDart.asUint8List();
    return (
      // Byte 32: os sinais. 0x04 é a verificação do usuário.
      verified: data.length > 32 && data[32] & 0x04 != 0,
      userHandle: response.userHandle?.toDart.asUint8List(),
    );
  }

  static JSUint8Array _challenge() {
    final random = Random.secure();
    return Uint8List.fromList(List.generate(32, (_) => random.nextInt(256)))
        .toJS;
  }
}
