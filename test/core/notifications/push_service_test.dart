// O app usa o token de registro: ver FirebasePushService.token.
// ignore_for_file: deprecated_member_use
import 'dart:convert';
import 'dart:io';

import 'package:comprei_no_topo_app/core/notifications/push_service.dart';
import 'package:comprei_no_topo_app/firebase_options.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Messaging extends Mock implements FirebaseMessaging {}

void main() {
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('iOS e computador nunca chamam o SDK', () async {
    for (final platform in [
      TargetPlatform.iOS,
      TargetPlatform.macOS,
      TargetPlatform.windows,
    ]) {
      debugDefaultTargetPlatformOverride = platform;
      final push = FirebasePushService(
        messaging: () => fail('O SDK foi chamado em $platform'),
        isWeb: false,
      );
      expect(await push.isSupported(), isFalse);
      expect(await push.permission(), PushPermission.denied);
      expect(await push.request(), PushPermission.denied);
      expect(await push.token(), isNull);
      await push.deleteToken();
      expect(await push.tokenChanges.isEmpty, isTrue);
      expect(await push.taps.isEmpty, isTrue);
    }
  });

  test('a chave de Web Push vai só na Web', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final sdk = _Messaging();
    when(() => sdk.getToken(vapidKey: any(named: 'vapidKey')))
        .thenAnswer((_) async => 't');
    for (final web in [true, false]) {
      await FirebasePushService(messaging: () => sdk, isWeb: web).token();
      verify(
            () =>
            sdk.getToken(vapidKey: web ? FirebasePushService.webPushKey : null),
      ).called(1);
    }
  });

  group('plataformas', () {
    String read(String path) => File(path).readAsStringSync();

    test('o service worker usa o SDK e a configuração do app', () {
      final worker = read('web/firebase-messaging-sw.js');
      final packages =
          (jsonDecode(read('.dart_tool/package_config.json'))
                  as Map<String, dynamic>)['packages']
              as List<dynamic>;
      final core = packages.cast<Map<String, dynamic>>().firstWhere(
        (package) => package['name'] == 'firebase_core_web',
      );
      final root = core['rootUri'] as String;
      final version = RegExp(r"supportedFirebaseJsSdkVersion = '([\d.]+)'")
          .firstMatch(
            File.fromUri(Uri.parse('$root/lib/src/firebase_sdk_version.dart'))
                .readAsStringSync(),
          )!
          .group(1);
      expect(
        RegExp(r'firebasejs/([\d.]+)/')
            .allMatches(worker)
            .map((match) => match.group(1))
            .toSet(),
        {version},
      );
      const web = DefaultFirebaseOptions.web;
      for (final value in [
        web.apiKey,
        web.appId,
        web.messagingSenderId,
        web.projectId,
      ]) {
        expect(worker, contains("'$value'"));
      }
      // Depois do SDK, o ouvinte dele encerra o toque antes do nosso.
      expect(
        worker.indexOf("addEventListener('notificationclick'"),
        lessThan(worker.indexOf('importScripts(')),
      );
    });

    test('nenhum token nasce sozinho no Android e no iOS', () {
      expect(
        read('android/app/src/main/AndroidManifest.xml'),
        matches(
          RegExp(
            r'firebase_messaging_auto_init_enabled"\s+android:value="false"',
          ),
        ),
      );
      final plist = read('ios/Runner/Info.plist');
      expect(
        plist,
        matches(RegExp(r'FirebaseMessagingAutoInitEnabled</key>\s*<false/>')),
      );
      expect(plist, isNot(contains('remote-notification')));
    });
  });
}
