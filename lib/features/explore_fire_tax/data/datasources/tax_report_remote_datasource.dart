import 'package:comprei_no_topo_app/features/explore_fire_tax/data/models/tax_report_models.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/entities/tax_report_entities.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

abstract interface class TaxReportRemoteDataSource {
  Future<TaxReportEntity> fetchReport({int? year});

  Future<TaxReportEntity> reconcileReport({required List<int> fileBytes});

  Future<TaxScenarioResultEntity> simulateScenario(
    TaxScenarioRequestEntity request,
  );

  Future<TaxReportEntity> updateInputs({
    required int year,
    required int? revision,
    required TaxInputsEntity inputs,
  });
}

@LazySingleton(as: TaxReportRemoteDataSource)
final class TaxReportRemoteDataSourceImpl implements TaxReportRemoteDataSource {
  const TaxReportRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<TaxReportEntity> fetchReport({int? year}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/portfolio/tax-report',
      queryParameters: {'year': ?year},
    );
    final data = response.data;
    if (data == null) {
      throw const FormatException('Resposta vazia ao consultar o IR.');
    }
    return TaxReportModel.fromJson(data);
  }

  @override
  Future<TaxReportEntity> reconcileReport({
    required List<int> fileBytes,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/portfolio/tax-report/reconcile',
      data: fileBytes,
      options: Options(contentType: 'application/json'),
    );
    final data = response.data;
    if (data == null) {
      throw const FormatException('Resposta vazia ao conciliar informes.');
    }
    return TaxReportModel.fromJson(data);
  }

  @override
  Future<TaxScenarioResultEntity> simulateScenario(
    TaxScenarioRequestEntity request,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/portfolio/tax-report/scenario',
      data: TaxReportModel.scenarioRequestToJson(request),
    );
    final data = response.data;
    if (data == null) {
      throw const FormatException('Resposta vazia ao simular cenário.');
    }
    return TaxReportModel.scenarioResultFromJson(data);
  }

  @override
  Future<TaxReportEntity> updateInputs({
    required int year,
    required int? revision,
    required TaxInputsEntity inputs,
  }) async {
    final response = await _dio.put<Map<String, dynamic>>(
      '/api/v1/portfolio/tax-report/inputs',
      data: <String, dynamic>{
        'year': year,
        'revision': revision,
        'inputs': TaxReportModel.inputsToJson(inputs),
      },
    );
    final data = response.data;
    if (data == null) {
      throw const FormatException('Resposta vazia ao salvar ajustes fiscais.');
    }
    return TaxReportModel.fromJson(data);
  }
}
