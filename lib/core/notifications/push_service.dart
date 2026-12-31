import 'dart:async';

import 'package:comprei_no_topo_app/core/notifications/push_tap_stub.dart'
    if (dart.library.js_interop) 'package:comprei_no_topo_app/core/notifications/push_tap_web.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

enum PushPermission { undecided, granted, denied }

/// O push deste aparelho, só em Web e Android. No iOS e no computador responde
/// que não há suporte e não chama o SDK: nenhum pedido e nenhum token.
abstract interface class PushService {
  /// O registro é de navegador, e não de Android.
  bool get isWeb;

  Future<bool> isSupported();

  /// Só lê. Nunca pergunta.
  Future<PushPermission> permission();

  /// Pergunta ao titular. Chame só a partir de um toque.
  Future<PushPermission> request();

  /// Cria ou devolve o token deste aparelho. É segredo: não vai para log.
  Future<String?> token();

  Future<void> deleteToken();

  /// Um token novo no lugar do anterior.
  Stream<String> get tokenChanges;

  /// Um toque em notificação, inclusive a que abriu o app.
  Stream<void> get taps;
}

class FirebasePushService implements PushService {
  FirebasePushService({
    FirebaseMessaging Function()? messaging,
    this.isWeb = kIsWeb,
  }) : _messaging = messaging ?? (() => FirebaseMessaging.instance);

  /// A chave pública de Web Push. A privada fica no Firebase.
  static const webPushKey =
      'BOqRLz_8GnElTCOXvVbZp9g6gSjmvF6EWNpGUd0PNPPgGHaBN3tyQWiBnIUc654MKNDzW1hqusoVgLyle71CLT4';

  final FirebaseMessaging Function() _messaging;

  @override
  final bool isWeb;

  bool get _inScope => isWeb || defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<bool> isSupported() async =>
      _inScope && await _messaging().isSupported();

  @override
  Future<PushPermission> permission() async => _inScope
      ? _read(await _messaging().getNotificationSettings())
      : PushPermission.denied;

  @override
  Future<PushPermission> request() async => _inScope
      ? _read(await _messaging().requestPermission())
      : PushPermission.denied;

  static PushPermission _read(NotificationSettings settings) =>
      switch (settings.authorizationStatus) {
        AuthorizationStatus.authorized ||
        AuthorizationStatus.provisional => PushPermission.granted,
        AuthorizationStatus.notDetermined => PushPermission.undecided,
        AuthorizationStatus.denied ||
        AuthorizationStatus.deniedPermanently => PushPermission.denied,
      };

  // O substituto de getToken devolve o identificador da instalação, e não o
  // token que o contrato de `devices` guarda e o servidor usa para enviar.
  @override
  Future<String?> token() async => _inScope
      // ignore: deprecated_member_use
      ? _messaging().getToken(vapidKey: isWeb ? webPushKey : null)
      : null;

  @override
  Future<void> deleteToken() async {
    // ignore: deprecated_member_use
    if (_inScope) await _messaging().deleteToken();
  }

  @override
  Stream<String> get tokenChanges => _inScope
      // ignore: deprecated_member_use
      ? _messaging().onTokenRefresh
      : const Stream.empty();

  @override
  Stream<void> get taps async* {
    if (isWeb) {
      yield* pushTaps();
      return;
    }
    if (!_inScope) return;
    if (await _messaging().getInitialMessage() != null) yield null;
    yield* FirebaseMessaging.onMessageOpenedApp;
  }
}
