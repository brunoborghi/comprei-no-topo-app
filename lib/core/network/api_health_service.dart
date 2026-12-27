import 'package:comprei_no_topo_app/core/copy/cnt_failures.dart';
import 'package:comprei_no_topo_app/core/contracts/api_health.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/network/dio_client.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: ApiHealthProbe)
class ApiHealthService implements ApiHealthProbe {
  ApiHealthService(this._dio);

  final Dio _dio;

  static ApiHealthStatus parse(Map<String, dynamic> json) {
    final rawTimestamp = json['timestamp'];
    DateTime parsedTimestamp;
    if (rawTimestamp is String) {
      parsedTimestamp =
          DateTime.tryParse(rawTimestamp) ?? DateTime.now().toUtc();
    } else {
      parsedTimestamp = DateTime.now().toUtc();
    }

    return ApiHealthStatus(
      status: (json['status'] as String?) ?? 'unknown',
      service: (json['service'] as String?) ?? 'comprei-no-topo-api',
      version: (json['version'] as String?) ?? '0.0.0',
      aiConfigured: (json['aiConfigured'] as bool?) ?? false,
      timestamp: parsedTimestamp,
      authMode:
          (json['authMode'] as String?) ??
          'oauth2-pkce+firebase-oidc-allowlist',
      scalarUrl: (json['scalarUrl'] as String?) ?? '/scalar',
      brapiTokenConfigured: (json['brapiTokenConfigured'] as bool?) ?? false,
    );
  }

  @override
  HealthCheck start() {
    final token = CancelToken();
    return HealthCheck(_checkHealth(token), () => token.cancel());
  }

  Future<Result<ApiHealthStatus>> _checkHealth(CancelToken cancelToken) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/health',
        cancelToken: cancelToken,
      );
      final data = response.data;
      if (data == null) {
        return const Err(
          ServerFailure(
            message: CntFailureCopy.unavailable,
            code: 'empty_response',
          ),
        );
      }
      return Success(parse(data));
    } on DioException catch (e) {
      return Err(DioClientFactory.mapDioException(e));
    } on TypeError {
      return _invalidFormat;
    } on FormatException {
      return _invalidFormat;
    }
  }

  static const _invalidFormat = Err<ApiHealthStatus>(
    ServerFailure(message: CntFailureCopy.unavailable, code: 'invalid_format'),
  );
}
