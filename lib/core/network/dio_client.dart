import 'package:comprei_no_topo_app/core/copy/cnt_failures.dart';
import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:comprei_no_topo_app/core/config/env_config.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

/// Factory and utilities for the shared Cloud Run API HTTP client (`.NET 10`).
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

    if (kIsWeb) dio.interceptors.add(const _BrowserWaitInterceptor());
    if (firebaseAuth != null || tokenProvider != null) {
      final auth = AuthBearerInterceptor(
        dio: dio,
        firebaseAuth: firebaseAuth,
        tokenProvider: tokenProvider,
        onForbidden: onForbidden,
      );
      auth._session.bind(dio);
      dio.interceptors.add(auth);
    }
    dio.interceptors.add(_ExponentialRetryInterceptor(dio: dio));
    return dio;
  }

  /// Request options tailored to AI endpoints (`/api/ai/*`) per contract.
  static Options aiRequestOptions() =>
      Options(sendTimeout: aiConnectTimeout, receiveTimeout: aiReceiveTimeout);

  static Failure mapDioException(DioException e, {bool isAiRoute = false}) {
    if (e.error case final Failure failure) return failure;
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
        return const AiQuotaOrTimeoutFailure(
          message: CntFailureCopy.aiTimeout,
          code: 'timeout',
        );
      }
      return const NetworkFailure(
        message: CntFailureCopy.timeout,
        code: 'timeout',
      );
    }

    if (e.type == DioExceptionType.connectionError) {
      return const NetworkFailure(code: 'connection_error');
    }

    final statusCode = e.response?.statusCode;
    final data = e.response?.data;
    Object? serverText;
    String? serverCode;
    String? serverEmail;
    if (data is Map<String, dynamic>) {
      serverText = data['error'];
      if (data['code'] is String) {
        serverCode = (data['code'] as String).trim();
      }
      if (data['email'] is String) {
        serverEmail = (data['email'] as String).trim();
      }
    }

    if (statusCode == 401) {
      return AuthFailure(
        message: CntFailureCopy.sessionEnded,
        code: serverCode ?? '401',
      );
    }

    if (statusCode == 403) {
      if (!const {
        'ACCESS_REVOKED',
        'EMAIL_NOT_VERIFIED',
        'EMAIL_NOT_ALLOWLISTED',
      }.contains(serverCode)) {
        return PermissionFailure(
          message: CntFailureCopy.noPermission,
          code: serverCode ?? 'INSUFFICIENT_PERMISSION',
        );
      }
      return AuthFailure(
        message: CntFailureCopy.access(serverCode),
        isForbidden: true,
        email: serverEmail,
        code: serverCode ?? 'EMAIL_NOT_ALLOWLISTED',
      );
    }

    if (isAiRoute && (statusCode == 429 || statusCode == 503)) {
      return AiQuotaOrTimeoutFailure(
        message: statusCode == 429
            ? CntFailureCopy.aiLimit
            : CntFailureCopy.unavailable,
        code: '$statusCode',
      );
    }

    if (statusCode != null) {
      return ServerFailure(
        message: CntFailureCopy.response(statusCode, serverText: serverText),
        statusCode: statusCode,
        code: serverCode ?? '$statusCode',
      );
    }

    return const NetworkFailure();
  }
}

/// The browser never reports that a connection opened. Without a request body,
/// Dio's Web adapter keeps the connect timer running until the first byte of
/// the response, so it would abort a slow reply before [RequestOptions.receiveTimeout].
class _BrowserWaitInterceptor extends Interceptor {
  const _BrowserWaitInterceptor();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final connect = options.connectTimeout;
    final receive = options.receiveTimeout;
    if (options.data == null &&
        connect != null &&
        receive != null &&
        connect > Duration.zero &&
        receive > connect) {
      options.connectTimeout = receive;
    }
    handler.next(options);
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
    '/api/v1/health',
    '/api/v1/oauth/authorize',
    '/api/v1/oauth/token',
    '/api/oauth/token',
  };

  bool _isPublicPath(String path) {
    final normalized = path.split('?').first;
    return _publicPaths.contains(normalized);
  }

  late final SessionAccess _session = firebaseAuth == null
      ? SessionAccess()
      : SessionAccess.forAuth(firebaseAuth!);

  Future<String?> _getToken({required bool forceRefresh, int? after}) async {
    Future<String?> load() async {
      try {
        if (tokenProvider != null) {
          return await tokenProvider!(forceRefresh: forceRefresh);
        }
        return await firebaseAuth?.currentUser?.getIdToken(forceRefresh);
      } catch (_) {
        return null;
      }
    }

    return forceRefresh ? _session.refreshAfter(after!, load) : load();
  }

  bool _matchesIdentity(RequestOptions options) {
    final generation = options.extra['sessionGeneration'];
    if (generation != _session.generation) return false;
    if (firebaseAuth == null) return true;
    final uid = firebaseAuth!.currentUser?.uid;
    return options.extra['expectedOwnerId'] == uid &&
        _session.allows(uid, _session.generation);
  }

  DioException _stale(RequestOptions request) => DioException(
    requestOptions: request,
    type: DioExceptionType.cancel,
    message: 'Sessão alterada.',
  );

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.uri.origin != Uri.parse(dio.options.baseUrl).origin) {
      return handler.reject(_stale(options));
    }
    if (_isPublicPath(options.uri.path)) return handler.next(options);
    options.followRedirects = false;
    options.extra.putIfAbsent('sessionGeneration', () => _session.generation);
    if (firebaseAuth != null) {
      options.extra.putIfAbsent(
        'expectedOwnerId',
        () => firebaseAuth!.currentUser?.uid,
      );
    }
    if (!_matchesIdentity(options)) return handler.reject(_stale(options));
    if (options.extra['auth_retried'] != true) {
      options.extra['tokenVersion'] = _session.tokenVersion;
      final token = await _getToken(forceRefresh: false);
      if (!_matchesIdentity(options)) return handler.reject(_stale(options));
      if (token == null || token.isEmpty) {
        return handler.reject(
          DioException(
            requestOptions: options,
            error: const AuthFailure(
              message: CntFailureCopy.sessionEnded,
              code: 'UNAUTHENTICATED',
            ),
          ),
        );
      }
      options.headers['Authorization'] = 'Bearer $token';
    }
    _session.track(options);
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final options = response.requestOptions;
    _session.complete(options);
    if (!_isPublicPath(options.uri.path) && !_matchesIdentity(options)) {
      return handler.reject(_stale(options));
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

    _session.complete(requestOptions);
    if (_isPublicPath(requestOptions.uri.path)) return handler.next(err);
    if (!_matchesIdentity(requestOptions)) {
      return handler.next(_stale(requestOptions));
    }

    if (statusCode == 401 &&
        !_isPublicPath(requestOptions.path) &&
        requestOptions.extra['auth_retried'] != true) {
      final previousHeader = requestOptions.headers['Authorization']
          ?.toString();
      final refreshed = await _getToken(
        forceRefresh: true,
        after: requestOptions.extra['tokenVersion'] as int,
      );
      if (!_matchesIdentity(requestOptions)) {
        return handler.next(_stale(requestOptions));
      }
      if (refreshed != null &&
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

    if (statusCode == 401) {
      _session.revoke();
      onForbidden?.call(
        firebaseAuth?.currentUser?.email,
        CntFailureCopy.sessionEnded,
      );
    }
    if (statusCode == 403) {
      final data = err.response?.data;
      if (data is Map<String, dynamic>) {
        final code = data['code']?.toString();
        if (code == 'EMAIL_NOT_ALLOWLISTED' ||
            code == 'EMAIL_NOT_VERIFIED' ||
            code == 'ACCESS_REVOKED') {
          _session.revoke();
          onForbidden?.call(
            data['email']?.toString() ?? firebaseAuth?.currentUser?.email,
            CntFailureCopy.access(code),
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
