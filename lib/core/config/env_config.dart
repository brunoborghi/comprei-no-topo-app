import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

/// Centralized compile-time environment configuration via `--dart-define`.
final class EnvConfig {
  const EnvConfig._();

  static const String firebaseProjectId = 'manifest-camera-vlhpf';

  static const String firestoreDatabaseId = String.fromEnvironment(
    'FIRESTORE_DATABASE_ID',
    defaultValue: 'ai-studio-compreinotopo-d38a7977-39d6-49f9-a2bb-429b57ab36c8',
  );

  static const String _definedApiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
  );

  /// Cloud Run Express backend base URL.
  ///
  /// Defaults to `http://10.0.2.2:3000` on Android emulator and
  /// `http://localhost:3000` on Web, iOS, and Desktop when `--dart-define=API_BASE_URL`
  /// is not provided.
  static String get apiBaseUrl {
    if (_definedApiBaseUrl.isNotEmpty) {
      return _definedApiBaseUrl.endsWith('/')
          ? _definedApiBaseUrl.substring(0, _definedApiBaseUrl.length - 1)
          : _definedApiBaseUrl;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }
}
