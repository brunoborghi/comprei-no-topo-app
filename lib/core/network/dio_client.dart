import 'package:comprei_no_topo_app/core/config/env_config.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:dio/dio.dart';

/// Factory and utilities for the shared Cloud Run Express API HTTP client.
final class DioClientFactory {
  const DioClientFactory._();

  static const Duration marketConnectTimeout = Duration(seconds: 8);
  static const Duration marketReceiveTimeout = Duration(seconds: 12);

  static const Duration aiConnectTimeout = Duration(seconds: 10);
  static const Duration aiReceiveTimeout = Duration(seconds: 25);

  static Dio create({String? baseUrl}) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl ?? EnvConfig.apiBaseUrl,
        connectTimeout: marketConnectTimeout,
        receiveTimeout: marketReceiveTimeout,
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    dio.interceptors.add(_ExponentialRetryInterceptor(dio: dio));
    return dio;
  }

  /// Request options tailored to AI endpoints (`/api/ai/*`) per contract.
  static Options aiRequestOptions() => Options(
        sendTimeout: aiConnectTimeout,
        receiveTimeout: aiReceiveTimeout,
      );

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
    if (data is Map<String, dynamic>) {
      final raw = data['error'] ?? data['message'];
      if (raw is String && raw.trim().isNotEmpty) {
        serverMessage = raw.trim();
      }
    }

    if (isAiRoute && (statusCode == 429 || statusCode == 503)) {
      return AiQuotaOrTimeoutFailure(
        message: serverMessage ??
            'O serviço de IA está temporariamente indisponível ou atingiu o limite de cota.',
        code: '$statusCode',
      );
    }

    if (statusCode != null) {
      return ServerFailure(
        message: serverMessage ?? 'Erro no servidor (HTTP $statusCode).',
        statusCode: statusCode,
        code: '$statusCode',
      );
    }

    return const NetworkFailure();
  }
}

/// Retries idempotent GET requests with exponential backoff on transient failures.
class _ExponentialRetryInterceptor extends Interceptor {
  _ExponentialRetryInterceptor({
    required this.dio,
  });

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
    final isRetryableError = err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError ||
        (statusCode != null && statusCode >= 500 && statusCode < 600);

    if (!isIdempotentGet || !isRetryableError || attempt >= _maxRetries) {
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
