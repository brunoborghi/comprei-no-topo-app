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
  });

  final String status;
  final String service;
  final String version;
  final bool aiConfigured;
  final DateTime timestamp;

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
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status,
        'service': service,
        'version': version,
        'aiConfigured': aiConfigured,
        'timestamp': timestamp.toIso8601String(),
      };

  @override
  List<Object?> get props => [
        status,
        service,
        version,
        aiConfigured,
        timestamp,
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
