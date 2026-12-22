import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_dividend_entities.dart';
import 'package:dio/dio.dart';

abstract interface class AdminDividendRemoteDataSource {
  Future<AdminDividendDiagnosis> fetchSources(String ticker);

  Future<AdminDividendPreview> preview({
    required String ticker,
    required String chosenSource,
  });

  Future<void> confirm({
    required String ticker,
    required String chosenSource,
    bool acceptEventCap = false,
  });
}

final class AdminDividendRemoteDataSourceImpl
    implements AdminDividendRemoteDataSource {
  AdminDividendRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<AdminDividendDiagnosis> fetchSources(String ticker) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/admin/market/dividends/${Uri.encodeComponent(ticker)}/sources',
    );
    return AdminDividendDiagnosis.fromJson(
      response.data ?? const <String, dynamic>{},
    );
  }

  @override
  Future<AdminDividendPreview> preview({
    required String ticker,
    required String chosenSource,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/admin/market/dividends/${Uri.encodeComponent(ticker)}/preview',
      data: {'chosenSource': chosenSource},
    );
    return AdminDividendPreview.fromJson(
      response.data ?? const <String, dynamic>{},
    );
  }

  @override
  Future<void> confirm({
    required String ticker,
    required String chosenSource,
    bool acceptEventCap = false,
  }) async {
    await _dio.post<Map<String, dynamic>>(
      '/api/v1/admin/market/dividends/${Uri.encodeComponent(ticker)}/confirm',
      data: {
        'chosenSource': chosenSource,
        'acceptEventCap': acceptEventCap,
      },
    );
  }
}
