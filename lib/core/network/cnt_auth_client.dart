import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:comprei_no_topo_app/core/config/env_config.dart';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:injectable/injectable.dart';

/// Auth gate status aligned 1:1 with `openspec/antigravity/reference/cnt_auth_client.dart`.
enum CntAuthGateStatus { checking, unauthenticated, forbidden, authorized }

/// Authenticated investor payload returned by `GET /api/auth/me` (`AuthMeResponse`).
final class CntAuthMe extends Equatable {
  const CntAuthMe({
    required this.uid,
    required this.email,
    required this.name,
    required this.authProvider,
    required this.serverRuntime,
    required this.serverVersion,
    required this.scalarUrl,
    this.picture,
    this.scopes = const [],
    this.roles = const ['investor'],
    this.isAdmin = false,
  });

  final String uid;
  final String email;
  final String name;
  final String? picture;
  final String authProvider;
  final List<String> scopes;
  final List<String> roles;
  final bool isAdmin;
  final String serverRuntime;
  final String serverVersion;
  final String scalarUrl;

  factory CntAuthMe.fromJson(Map<String, dynamic> json) {
    final rawScopes = json['scopes'];
    final rawRoles = json['roles'];
    final parsedRoles = rawRoles is List
        ? rawRoles
              .map((e) => e.toString().toLowerCase())
              .toList(growable: false)
        : const ['investor'];
    final parsedIsAdmin =
        json['isAdmin'] == true || parsedRoles.contains('admin');
    return CntAuthMe(
      uid: (json['uid'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      name: (json['name'] ?? 'Investidor').toString(),
      picture: json['picture']?.toString(),
      authProvider: (json['authProvider'] ?? 'firebase_oidc').toString(),
      scopes: rawScopes is List
          ? rawScopes.map((e) => e.toString()).toList(growable: false)
          : const [],
      roles: parsedRoles,
      isAdmin: parsedIsAdmin,
      serverRuntime: (json['serverRuntime'] ?? 'dotnet-10').toString(),
      serverVersion: (json['serverVersion'] ?? '3.0.0').toString(),
      scalarUrl: (json['scalarUrl'] ?? '/scalar').toString(),
    );
  }

  @override
  List<Object?> get props => [
    uid,
    email,
    name,
    picture,
    authProvider,
    scopes,
    roles,
    isAdmin,
    serverRuntime,
    serverVersion,
    scalarUrl,
  ];
}

final class CntAuthVerificationResult extends Equatable {
  const CntAuthVerificationResult({
    required this.status,
    this.profile,
    this.email,
    this.errorMessage,
    this.code,
  });

  final CntAuthGateStatus status;
  final CntAuthMe? profile;
  final String? email;
  final String? errorMessage;
  final String? code;

  @override
  List<Object?> get props => [status, profile, email, errorMessage, code];
}

/// Authenticated API client & `GET /api/auth/me` allowlist verifier
/// aligned 1:1 with `openspec/antigravity/reference/cnt_auth_client.dart`.
@lazySingleton
class CntApiAuthClient {
  CntApiAuthClient(
    this._firebaseAuth, {
    @ignoreParam Dio? dio,
    @ignoreParam String? baseUrl,
    @ignoreParam this.onForbidden,
  }) : baseUrl = (baseUrl ?? EnvConfig.apiBaseUrl).replaceAll(
         RegExp(r'/+$'),
         '',
       ),
       _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: (baseUrl ?? EnvConfig.apiBaseUrl).replaceAll(
                 RegExp(r'/+$'),
                 '',
               ),
               connectTimeout: const Duration(seconds: 8),
               receiveTimeout: const Duration(seconds: 12),
               headers: const {'Accept': 'application/json'},
               validateStatus: (status) => status != null && status < 500,
             ),
           );

  final FirebaseAuth _firebaseAuth;
  SessionAccess get session => SessionAccess.forAuth(_firebaseAuth);
  static SessionAccess? get activeSession => Firebase.apps.isEmpty
      ? null
      : SessionAccess.forAuth(FirebaseAuth.instance);

  Future<CntAuthVerificationResult>? _pending;
  int? _pendingGeneration;
  final Dio _dio;
  final String baseUrl;
  void Function(String? email, String message)? onForbidden;

  /// Safe helper for static callers (e.g., [CntAssetLogo]) that may run in tests
  /// without an initialized Firebase app.
  static Future<String?> tryGetCurrentBearerToken({
    bool forceRefresh = false,
  }) async {
    if (Firebase.apps.isEmpty) return null;
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return null;
      final session = activeSession!;
      final generation = session.generation;
      if (!session.allows(user.uid, generation)) return null;
      final value = forceRefresh
          ? await session.refresh(() => user.getIdToken(true))
          : await user.getIdToken();
      return session.allows(user.uid, generation) &&
              FirebaseAuth.instance.currentUser?.uid == user.uid
          ? value
          : null;
    } catch (_) {
      return null;
    }
  }

  Future<String?> getBearerToken({bool forceRefresh = false}) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) return null;
    try {
      final generation = session.generation;
      final value = forceRefresh
          ? await session.refresh(() => user.getIdToken(true))
          : await user.getIdToken();
      return session.matches(user.uid, generation) &&
              _firebaseAuth.currentUser?.uid == user.uid
          ? value
          : null;
    } catch (_) {
      return null;
    }
  }

  /// Ready-to-use `Authorization: Bearer` headers for protected logo fetches.
  Future<Map<String, String>> buildImageAuthHeaders({
    bool forceRefresh = false,
  }) async {
    final token = await getBearerToken(forceRefresh: forceRefresh);
    if (token == null || token.isEmpty) return const {};
    return {'Authorization': 'Bearer $token'};
  }

  Uri buildUri(String path, [Map<String, String>? queryParameters]) {
    final normalized = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$baseUrl$normalized')
        .replace(queryParameters: queryParameters);
  }

  /// Validates the current Firebase session against the backend allowlist
  /// via `GET /api/auth/me` using a freshly-minted Firebase ID Token.
  Future<CntAuthVerificationResult> verifyBackendAccess() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      return const CntAuthVerificationResult(
        status: CntAuthGateStatus.unauthenticated,
      );
    }

    final generation = session.begin(user.uid);
    if (_pendingGeneration == generation && _pending != null) return _pending!;
    _pendingGeneration = generation;
    return _pending = _verify(user, generation).whenComplete(() {
      if (_pendingGeneration == generation) _pending = null;
    });
  }

  Future<CntAuthVerificationResult> _verify(User user, int generation) async {
    final token = await getBearerToken(forceRefresh: true);
    if (token == null || token.isEmpty) {
      return const CntAuthVerificationResult(
        status: CntAuthGateStatus.unauthenticated,
        errorMessage: 'Não foi possível obter o token da conta Google.',
      );
    }

    try {
      final res = await _dio.get<dynamic>(
        '/api/auth/me',
        cancelToken: session.cancel,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      final Map<String, dynamic> body = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : <String, dynamic>{};

      if (!session.matches(user.uid, generation) ||
          _firebaseAuth.currentUser?.uid != user.uid) {
        return const CntAuthVerificationResult(
          status: CntAuthGateStatus.unauthenticated,
          code: 'SESSION_CHANGED',
        );
      }
      if (res.statusCode == 200 &&
          body['authenticated'] == true &&
          body['authorized'] == true &&
          body['uid'] == user.uid &&
          user.uid.isNotEmpty &&
          session.approve(user.uid, generation)) {
        return CntAuthVerificationResult(
          status: CntAuthGateStatus.authorized,
          profile: CntAuthMe.fromJson(body),
          email: user.email,
        );
      }

      session.invalidate();
      if (res.statusCode == 403) {
        final msg =
            (body['error'] ?? 'Conta não autorizada na allowlist do servidor.')
                .toString();
        final email = (body['email'] ?? user.email)?.toString();
        final code = (body['code'] ?? 'EMAIL_NOT_ALLOWLISTED').toString();
        onForbidden?.call(email, msg);
        return CntAuthVerificationResult(
          status: CntAuthGateStatus.forbidden,
          email: email,
          errorMessage: msg,
          code: code,
        );
      }

      return CntAuthVerificationResult(
        status: CntAuthGateStatus.unauthenticated,
        errorMessage: (body['error'] ?? 'Sessão expirada ou inválida.')
            .toString(),
        code: body['code']?.toString(),
      );
    } catch (_) {
      return const CntAuthVerificationResult(
        status: CntAuthGateStatus.unauthenticated,
        errorMessage: 'Falha de conexão com o backend de autenticação.',
        code: 'network_error',
      );
    }
  }
}
