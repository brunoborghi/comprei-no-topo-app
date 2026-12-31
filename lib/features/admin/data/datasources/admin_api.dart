import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// As sete rotas da administração. Devolve o corpo; quem lê é o repositório.
@lazySingleton
class AdminApi {
  const AdminApi(this._dio);
  final Dio _dio;

  Future<Map<String, Object?>> settings() => _get('/api/v1/admin/config');

  Future<Map<String, Object?>> saveSettings(Map<String, Object?> body) =>
      _put('/api/v1/admin/config', body);

  Future<Map<String, Object?>> history(int limit) =>
      _get('/api/v1/admin/config/history', {'limit': limit});

  Future<Map<String, Object?>> brapiUsage(int days) =>
      _get('/api/v1/admin/usage/brapi', {'days': days});

  Future<Map<String, Object?>> aiUsage(int days) =>
      _get('/api/v1/admin/usage/ai', {'days': days});

  Future<Map<String, Object?>> access() => _get('/api/v1/admin/access');

  Future<Map<String, Object?>> saveAccess(Map<String, Object?> body) =>
      _put('/api/v1/admin/access', body);

  // A troca de conta no meio do pedido descarta a resposta.
  Options get _options =>
      Options(extra: {'sessionGeneration': ?SessionAccess.generationOf(_dio)});

  Future<Map<String, Object?>> _get(
    String path, [
    Map<String, Object?>? query,
  ]) async {
    final response = await _dio.get<Map<String, dynamic>>(
      path,
      queryParameters: query,
      options: _options,
    );
    return response.data ?? const {};
  }

  Future<Map<String, Object?>> _put(
    String path,
    Map<String, Object?> body,
  ) async {
    final response = await _dio.put<Map<String, dynamic>>(
      path,
      data: body,
      options: _options,
    );
    return response.data ?? const {};
  }
}
