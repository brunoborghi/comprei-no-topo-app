import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/data/datasources/tax_report_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/entities/tax_report_entities.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/repositories/tax_report_repository.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: TaxReportRepository)
final class TaxReportRepositoryImpl implements TaxReportRepository {
  const TaxReportRepositoryImpl(this._remoteDataSource);

  final TaxReportRemoteDataSource _remoteDataSource;

  @override
  Future<Result<TaxReportEntity>> fetchReport({int? year}) async {
    try {
      final report = await _remoteDataSource.fetchReport(year: year);
      return Success(report);
    } on DioException catch (e) {
      return Err(_mapLoadFailure(e, isReconcile: false));
    } catch (_) {
      return const Err(
        ServerFailure(
          message:
              'Não foi possível conferir os dados. Verifique sua conexão e reabra o relatório.',
        ),
      );
    }
  }

  @override
  Future<Result<TaxReportEntity>> reconcileReport({
    required List<int> fileBytes,
  }) async {
    try {
      final report = await _remoteDataSource.reconcileReport(
        fileBytes: fileBytes,
      );
      return Success(report);
    } on DioException catch (e) {
      return Err(_mapLoadFailure(e, isReconcile: true));
    } catch (_) {
      return const Err(
        ServerFailure(
          message:
              'Não foi possível conferir os dados. Verifique sua conexão e reabra o relatório.',
        ),
      );
    }
  }

  @override
  Future<Result<TaxScenarioResultEntity>> simulateScenario(
    TaxScenarioRequestEntity request,
  ) async {
    try {
      final result = await _remoteDataSource.simulateScenario(request);
      return Success(result);
    } on DioException catch (e) {
      return Err(
        ServerFailure(
          message: 'Não foi possível simular. Confira os valores e a conexão.',
          statusCode: e.response?.statusCode,
        ),
      );
    } catch (_) {
      return const Err(
        ServerFailure(
          message: 'Não foi possível simular. Confira os valores e a conexão.',
        ),
      );
    }
  }

  @override
  Future<Result<TaxReportEntity>> updateInputs({
    required int year,
    required int? revision,
    required TaxInputsEntity inputs,
  }) async {
    try {
      final updated = await _remoteDataSource.updateInputs(
        year: year,
        revision: revision,
        inputs: inputs,
      );
      return Success(updated);
    } on DioException catch (e) {
      return Err(_mapUpdateInputsFailure(e));
    } catch (_) {
      return const Err(
        ServerFailure(
          message: 'Não foi possível salvar. Confira os dados e a conexão.',
        ),
      );
    }
  }

  Failure _mapLoadFailure(DioException e, {required bool isReconcile}) {
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return const NetworkFailure(
        message:
            'Não foi possível conferir os dados. Verifique sua conexão e reabra o relatório.',
      );
    }
    final statusCode = e.response?.statusCode;
    return switch (statusCode) {
      409 => const ServerFailure(
        statusCode: 409,
        code: 'conflict',
        message: 'A carteira mudou. Atualize o relatório e baixe um novo modelo.',
      ),
      413 => const ServerFailure(
        statusCode: 413,
        code: 'payload_too_large',
        message: 'O arquivo excede 4 MB. Confira o tamanho e tente novamente.',
      ),
      400 when isReconcile => const ValidationFailure(
        code: 'invalid_reconciliation',
        message:
            'Informe inválido. Revise os identificadores, os vínculos das notas e as datas do exercício.',
      ),
      _ => ServerFailure(
        statusCode: statusCode,
        message:
            'Não foi possível conferir os dados. Verifique sua conexão e reabra o relatório.',
      ),
    };
  }

  Failure _mapUpdateInputsFailure(DioException e) {
    final statusCode = e.response?.statusCode;
    final data = e.response?.data;
    if (statusCode == 409) {
      return const ServerFailure(
        statusCode: 409,
        code: 'conflict',
        message:
            'A carteira ou os ajustes mudaram em outra sessão. Recarregue o ano antes de salvar.',
      );
    }
    if (data is Map &&
        data['code'] == 'invalid_tax_inputs' &&
        data['message'] is String) {
      return ValidationFailure(
        code: 'invalid_tax_inputs',
        message: data['message'] as String,
      );
    }
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return const NetworkFailure(
        message: 'Não foi possível salvar. Confira os dados e a conexão.',
      );
    }
    return ServerFailure(
      statusCode: statusCode,
      message: 'Não foi possível salvar. Confira os dados e a conexão.',
    );
  }
}
