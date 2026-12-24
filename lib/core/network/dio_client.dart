import 'package:comprei_no_topo_app/core/config/env_config.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Factory and utilities for the shared Cloud Run API HTTP client (`.NET 10` / `Node.js`).
final class DioClientFactory {
  const DioClientFactory._();

  static const Duration marketConnectTimeout = Duration(seconds: 8);
  static const Duration marketReceiveTimeout = Duration(seconds: 12);

  static const Duration aiConnectTimeout = Duration(seconds: 10);
  static const Duration aiReceiveTimeout = Duration(seconds: 25);

  static Dio create({
    String? baseUrl,
    FirebaseAuth? firebaseAuth,
    Future<String?> Function({bool forceRefresh})? tokenProvider,
    void Function(String? email, String message)? onForbidden,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: (baseUrl ?? EnvConfig.apiBaseUrl).replaceAll(
          RegExp(r'/+$'),
          '',
        ),
        connectTimeout: marketConnectTimeout,
        receiveTimeout: marketReceiveTimeout,
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    if (firebaseAuth != null || tokenProvider != null) {
      dio.interceptors.add(
        AuthBearerInterceptor(
          dio: dio,
          firebaseAuth: firebaseAuth,
          tokenProvider: tokenProvider,
          onForbidden: onForbidden,
        ),
      );
    }
    dio.interceptors.add(_ExponentialRetryInterceptor(dio: dio));
    return dio;
  }

  /// Request options tailored to AI endpoints (`/api/ai/*`) per contract.
  static Options aiRequestOptions() =>
      Options(sendTimeout: aiConnectTimeout, receiveTimeout: aiReceiveTimeout);

  static Failure mapDioException(DioException e, {bool isAiRoute = false}) {
    if (e.type == DioExceptionType.cancel) {
      return const NetworkFailure(
        message: 'Requisição cancelada.',
        code: 'cancelled',
      );
    }

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      if (isAiRoute) {
        return const AiQuotaOrTimeoutFailure(code: 'timeout');
      }
      return const NetworkFailure(
        message: 'Tempo limite excedido ao comunicar com o servidor.',
        code: 'timeout',
      );
    }

    if (e.type == DioExceptionType.connectionError) {
      return const NetworkFailure(code: 'connection_error');
    }

    final statusCode = e.response?.statusCode;
    final data = e.response?.data;
    String? serverMessage;
    String? serverCode;
    String? serverEmail;
    if (data is Map<String, dynamic>) {
      final raw = data['error'] ?? data['message'];
      if (raw is String && raw.trim().isNotEmpty) {
        serverMessage = raw.trim();
      }
      if (data['code'] is String) {
        serverCode = (data['code'] as String).trim();
      }
      if (data['email'] is String) {
        serverEmail = (data['email'] as String).trim();
      }
    }

    if (statusCode == 401) {
      return AuthFailure(
        message:
            serverMessage ??
            'Sessão não autenticada ou expirada. Faça login novamente.',
        code: serverCode ?? '401',
      );
    }

    if (statusCode == 403) {
      return AuthFailure(
        message:
            serverMessage ?? 'Conta não autorizada na allowlist do servidor.',
        isForbidden: true,
        email: serverEmail,
        code: serverCode ?? 'EMAIL_NOT_ALLOWLISTED',
      );
    }

    if (isAiRoute && (statusCode == 429 || statusCode == 503)) {
      return AiQuotaOrTimeoutFailure(
        message: serverMessage ?? 'O serviço de IA está temporariamente indisponível ou atingiu o limite de cota.',
        code: '$statusCode',
      );
    }

    if (statusCode != null) {
      return ServerFailure(
        message: serverMessage ?? 'Erro no servidor (HTTP $statusCode).',
        statusCode: statusCode,
        code: serverCode ?? '$statusCode',
      );
    }

    return const NetworkFailure();
  }
}

/// Attaches `Authorization: Bearer <Firebase ID Token>` to all protected `/api/*`
/// requests, retries once on `401` with a force-refreshed token, and notifies
/// [onForbidden] on allowlist `403` responses.
class AuthBearerInterceptor extends Interceptor {
  AuthBearerInterceptor({
    required this.dio,
    this.firebaseAuth,
    this.tokenProvider,
    this.onForbidden,
  });

  final Dio dio;
  final FirebaseAuth? firebaseAuth;
  final Future<String?> Function({bool forceRefresh})? tokenProvider;
  final void Function(String? email, String message)? onForbidden;

  static const Set<String> _publicPaths = {
    '/api/health',
    '/.well-known/oauth-authorization-server',
    '/api/oauth/authorize',
    '/api/oauth/authorize/issue',
    '/api/oauth/token',
  };

  bool _isPublicPath(String path) {
    final normalized = path.split('?').first;
    return _publicPaths.contains(normalized);
  }

  Future<String?> _getToken({required bool forceRefresh}) async {
    if (tokenProvider != null) {
      return tokenProvider!(forceRefresh: forceRefresh);
    }
    final user = firebaseAuth?.currentUser;
    if (user == null) return null;
    try {
      return await user.getIdToken(forceRefresh);
    } catch (_) {
      return null;
    }
  }

  // A private request queued under one identity must never acquire or refresh
  // credentials belonging to a different identity. The metadata is local to Dio.
  bool _matchesIdentity(RequestOptions options) {
    final expected = options.extra['expectedOwnerId'];
    return expected == null ||
        firebaseAuth == null ||
        firebaseAuth!.currentUser?.uid == expected;
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_isPublicPath(options.path)) {
      return handler.next(options);
    }

    if (firebaseAuth != null) {
      options.extra.putIfAbsent(
        'expectedOwnerId',
        () => firebaseAuth!.currentUser?.uid,
      );
    }
    if (!_matchesIdentity(options)) {
      return handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.cancel,
          message: 'Contexto de autenticação alterado.',
        ),
      );
    }
    final existingAuth = options.headers['Authorization']?.toString();
    if (existingAuth == null || existingAuth.isEmpty) {
      final token = await _getToken(forceRefresh: false);
      if (!_matchesIdentity(options)) {
        return handler.reject(
          DioException(
            requestOptions: options,
            type: DioExceptionType.cancel,
            message: 'Contexto de autenticação alterado.',
          ),
        );
      }
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    return handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    final options = response.requestOptions;
    if (options.path.contains('/ai/') && !_matchesIdentity(options)) {
      return handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.cancel,
          message: 'Sessão alterada durante a análise.',
        ),
      );
    }
    handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final requestOptions = err.requestOptions;
    final statusCode = err.response?.statusCode;

    if (!_matchesIdentity(requestOptions)) return handler.next(err);

    if (statusCode == 401 &&
        !_isPublicPath(requestOptions.path) &&
        requestOptions.extra['auth_retried'] != true) {
      final previousHeader = requestOptions.headers['Authorization']
          ?.toString();
      final refreshed = await _getToken(forceRefresh: true);
      if (_matchesIdentity(requestOptions) &&
          refreshed != null &&
          refreshed.isNotEmpty &&
          'Bearer $refreshed' != previousHeader) {
        requestOptions.extra['auth_retried'] = true;
        requestOptions.headers['Authorization'] = 'Bearer $refreshed';
        try {
          final response = await dio.fetch<dynamic>(requestOptions);
          return handler.resolve(response);
        } on DioException catch (retryErr) {
          return handler.next(retryErr);
        }
      }
    }

    if (statusCode == 403) {
      final data = err.response?.data;
      if (data is Map<String, dynamic>) {
        final code = data['code']?.toString();
        if (code == 'EMAIL_NOT_ALLOWLISTED' || code == 'EMAIL_NOT_VERIFIED') {
          onForbidden?.call(
            data['email']?.toString() ?? firebaseAuth?.currentUser?.email,
            (data['error'] ?? 'Conta sem permissão de acesso.').toString(),
          );
        }
      }
    }

    return handler.next(err);
  }
}

/// Retries idempotent GET requests with exponential backoff on transient failures.
class _ExponentialRetryInterceptor extends Interceptor {
  _ExponentialRetryInterceptor({required this.dio});

  static const int _maxRetries = 2;

  final Dio dio;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final requestOptions = err.requestOptions;
    final attempt = (requestOptions.extra['retry_attempt'] as int?) ?? 0;

    final isIdempotentGet = requestOptions.method.toUpperCase() == 'GET';
    final statusCode = err.response?.statusCode;
    final isRetryableError =
        err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError ||
        (statusCode != null && statusCode >= 500 && statusCode < 600);

    if (requestOptions.extra['skipAutomaticRetry'] == true ||
        !isIdempotentGet ||
        !isRetryableError ||
        attempt >= _maxRetries) {
      return handler.next(err);
    }

    final delayMs = 300 * (1 << attempt); // 300ms, 600ms
    await Future<void>.delayed(Duration(milliseconds: delayMs));

    if (requestOptions.cancelToken?.isCancelled == true) {
      return handler.next(err);
    }

    requestOptions.extra['retry_attempt'] = attempt + 1;
    try {
      final response = await dio.fetch<dynamic>(requestOptions);
      return handler.resolve(response);
    } on DioException catch (retryErr) {
      return handler.next(retryErr);
    }
  }
}
