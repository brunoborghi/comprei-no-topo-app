import 'package:comprei_no_topo_app/features/admin/data/models/admin_dividend_models.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_dividend_entities.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

abstract interface class AdminDividendRemoteDataSource {
  Future<AdminDividendDiagnosis> fetchSources(
    String ticker, {
    CancelToken? cancelToken,
  });

  Future<AdminDividendPreview> preview({
    required String ticker,
    required String chosenSource,
  });

  Future<void> confirm({
    required String ticker,
    required String chosenSource,
    required String version,
    bool acceptEventCap = false,
  });
}

@LazySingleton(as: AdminDividendRemoteDataSource)
final class AdminDividendRemoteDataSourceImpl
    implements AdminDividendRemoteDataSource {
  AdminDividendRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<AdminDividendDiagnosis> fetchSources(
    String ticker, {
    CancelToken? cancelToken,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/admin/market/dividends/${Uri.encodeComponent(ticker)}/sources',
      // Keep transport headroom above the 15-second server budget.
      cancelToken: cancelToken,
      options: Options(
        receiveTimeout: const Duration(seconds: 45),
        extra: const {'skipAutomaticRetry': true},
      ),
    );
    return AdminDividendModels.diagnosisFromJson(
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
      options: Options(
        receiveTimeout: const Duration(seconds: 45),
        extra: const {'skipAutomaticRetry': true},
      ),
      data: {'chosenSource': chosenSource},
    );
    return AdminDividendModels.previewFromJson(
      response.data ?? const <String, dynamic>{},
    );
  }

  @override
  Future<void> confirm({
    required String ticker,
    required String chosenSource,
    required String version,
    bool acceptEventCap = false,
  }) async {
    await _dio.post<Map<String, dynamic>>(
      '/api/v1/admin/market/dividends/${Uri.encodeComponent(ticker)}/confirm',
      options: Options(
        headers: {'If-Match': '"$version"', 'Idempotency-Key': version},
        extra: const {'skipAutomaticRetry': true},
      ),
      data: {'chosenSource': chosenSource, 'acceptEventCap': false},
    );
  }
}
