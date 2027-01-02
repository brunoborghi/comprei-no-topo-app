/// Centralized compile-time environment configuration via `--dart-define`.
final class EnvConfig {
  const EnvConfig._();

  static const String firebaseProjectId = 'manifest-camera-vlhpf';

  /// Web OAuth 2.0 Client ID (`client_type: 3` in `google-services.json`),
  /// required by `google_sign_in` v7 on Android Credential Manager to mint
  /// an `idToken` accepted by Firebase Auth.
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue: '652103854523-v0nd5b6sj3t00liup2pe0o469idnebj8.apps.googleusercontent.com',
  );

  static const String firestoreDatabaseId = String.fromEnvironment(
    'FIRESTORE_DATABASE_ID',
    defaultValue:
        'ai-studio-compreinotopo-d38a7977-39d6-49f9-a2bb-429b57ab36c8',
  );

  /// Medição de produto. Só os builds de produção passam
  /// `--dart-define=ANALYTICS=on`. Ver `docs/guias/medicao.md`.
  static const bool analyticsOn = String.fromEnvironment('ANALYTICS') == 'on';

  static const String defaultApiBaseUrl =
      'https://comprei-no-topo-api-dotnet10-213953763714.us-west2.run.app';

  static const String _definedApiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: defaultApiBaseUrl,
  );

  /// Cloud Run backend base URL (`.NET 10`).
  ///
  /// Defaults to [defaultApiBaseUrl] when `--dart-define=API_BASE_URL`
  /// is not provided.
  static String get apiBaseUrl {
    final raw = _definedApiBaseUrl.trim();
    if (raw.isEmpty) {
      return defaultApiBaseUrl;
    }
    return raw.replaceAll(RegExp(r'/+$'), '');
  }
}
