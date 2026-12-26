import 'package:comprei_no_topo_app/features/dividends/data/models/ledger_models.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/entities/ledger_entities.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

abstract interface class LedgerRemoteDataSource {
  Future<LedgerPageEntity> fetchLedger({
    required Map<String, dynamic> queryParameters,
    CancelToken? cancelToken,
  });
}

@LazySingleton(as: LedgerRemoteDataSource)
final class LedgerRemoteDataSourceImpl implements LedgerRemoteDataSource {
  const LedgerRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<LedgerPageEntity> fetchLedger({
    required Map<String, dynamic> queryParameters,
    CancelToken? cancelToken,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/portfolio/ledger',
      cancelToken: cancelToken,
      queryParameters: queryParameters,
    );
    final data = response.data;
    if (data == null) {
      throw const FormatException('Resposta vazia ao consultar o extrato.');
    }
    return LedgerPageModel.fromJson(data);
  }
}
