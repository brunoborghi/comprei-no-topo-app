import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/network/dio_client.dart';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

/// Health response mapped 1:1 from `GET /api/health` in `openspec/contracts/openapi.yaml`.
final class ApiHealthStatus extends Equatable {
  const ApiHealthStatus({
    required this.status,
    required this.service,
    required this.version,
    required this.aiConfigured,
    required this.timestamp,
    this.authMode = 'oauth2-pkce+firebase-oidc-allowlist',
    this.scalarUrl = '/scalar',
    this.brapiTokenConfigured = false,
  });

  final String status;
  final String service;
  final String version;
  final bool aiConfigured;
  final DateTime timestamp;
  final String authMode;
  final String scalarUrl;
  final bool brapiTokenConfigured;

  bool get isOperational => status.toLowerCase() == 'ok';

  factory ApiHealthStatus.fromJson(Map<String, dynamic> json) {
    final rawTimestamp = json['timestamp'];
    DateTime parsedTimestamp;
    if (rawTimestamp is String) {
      parsedTimestamp = DateTime.tryParse(rawTimestamp) ?? DateTime.now().toUtc();
    } else {
      parsedTimestamp = DateTime.now().toUtc();
    }

    return ApiHealthStatus(
      status: (json['status'] as String?) ?? 'unknown',
      service: (json['service'] as String?) ?? 'comprei-no-topo-api',
      version: (json['version'] as String?) ?? '0.0.0',
      aiConfigured: (json['aiConfigured'] as bool?) ?? false,
      timestamp: parsedTimestamp,
      authMode: (json['authMode'] as String?) ??
          'oauth2-pkce+firebase-oidc-allowlist',
      scalarUrl: (json['scalarUrl'] as String?) ?? '/scalar',
      brapiTokenConfigured: (json['brapiTokenConfigured'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status,
        'service': service,
        'version': version,
        'aiConfigured': aiConfigured,
        'timestamp': timestamp.toIso8601String(),
        'authMode': authMode,
        'scalarUrl': scalarUrl,
        'brapiTokenConfigured': brapiTokenConfigured,
      };

  @override
  List<Object?> get props => [
        status,
        service,
        version,
        aiConfigured,
        timestamp,
        authMode,
        scalarUrl,
        brapiTokenConfigured,
      ];
}

@lazySingleton
class ApiHealthService {
  ApiHealthService(this._dio);

  final Dio _dio;

  Future<Result<ApiHealthStatus>> checkHealth({
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/health',
        cancelToken: cancelToken,
      );
      final data = response.data;
      if (data == null) {
        return const Err(
          ServerFailure(
            message: 'Resposta vazia ao verificar saúde da API.',
            code: 'empty_response',
          ),
        );
      }
      return Success(ApiHealthStatus.fromJson(data));
    } on DioException catch (e) {
      return Err(DioClientFactory.mapDioException(e));
    } on FormatException {
      return const Err(
        ServerFailure(
          message: 'Formato inválido na resposta de saúde da API.',
          code: 'invalid_format',
        ),
      );
    }
  }
}
