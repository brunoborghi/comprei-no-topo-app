import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:dio/dio.dart';

import '../../domain/entities/tax_report.dart';
import '../../domain/repositories/tax_report_repository.dart';
import '../../domain/usecases/query_tax_report.dart';
import '../models/tax_report_model.dart';

enum _Operation { read, reconcile, save, simulate }

final class DioTaxReportRepository implements TaxReportRepository {
  DioTaxReportRepository(
    this._dio, {
    required this.ownerId,
    required this.generation,
    required this.active,
  });

  static const _invalidResponse = ValidationFailure(
    code: 'invalid_tax_response',
    message: 'Relatório fiscal incompatível. Atualize os dados.',
  );
  final Dio _dio;
  final String? ownerId;
  final int generation;
  final bool Function() active;
  final _requests = <CancelToken>{};
  CancelToken? _read;
  bool _closed = false;

  @override
  bool get isCurrent => !_closed && ownerId?.isNotEmpty == true && active();

  @override
  void cancelRead() {
    _read?.cancel();
    _read = null;
  }

  @override
  void dispose() {
    _closed = true;
    for (final token in _requests.toList()) {
      token.cancel();
    }
    _requests.clear();
    _read = null;
  }

  @override
  Future<Result<TaxReport>> read(int? year) => _execute(
    _Operation.read,
    decodeTaxReport,
    (options, token) => _dio.get<TaxFields>(
      '/api/v1/portfolio/tax-report',
      options: options,
      cancelToken: token,
      queryParameters: {'year': ?year},
    ),
  );

  @override
  Future<Result<TaxReport>> reconcile(List<int> bytes) => _execute(
    _Operation.reconcile,
    decodeTaxReport,
    (options, token) => _dio.post<TaxFields>(
      '/api/v1/portfolio/tax-report/reconcile',
      data: bytes is Uint8List ? bytes : Uint8List.fromList(bytes),
      options: options.copyWith(contentType: 'application/json'),
      cancelToken: token,
    ),
  );

  @override
  Future<Result<TaxReport>> save(TaxReport basis, TaxFields inputs) => _execute(
    _Operation.save,
    decodeTaxReport,
    (options, token) => _dio.put<TaxFields>(
      '/api/v1/portfolio/tax-report/inputs',
      data: {'year': basis.year, 'revision': basis.revision, 'inputs': inputs},
      options: options,
      cancelToken: token,
    ),
  );

  @override
  Future<Result<TaxIllustration>> simulate(TaxScenario scenario) => _execute(
    _Operation.simulate,
    decodeTaxIllustration,
    (options, token) => _dio.post<TaxFields>(
      '/api/v1/portfolio/tax-report/scenario',
      data: {
        'year': scenario.year,
        'month': scenario.month,
        'category': scenario.category,
        'sales': scenario.sales,
        'cost': scenario.cost,
        'sellingFees': scenario.sellingFees,
        'priorLoss': scenario.priorLoss,
      },
      options: options,
      cancelToken: token,
    ),
  );

  Future<Result<T>> _execute<T>(
    _Operation operation,
    T Function(TaxFields) decode,
    Future<Response<TaxFields>> Function(Options, CancelToken) send,
  ) async {
    if (!isCurrent) return const Err(QueryTaxReport.ended);
    final token = CancelToken();
    _requests.add(token);
    if (operation == _Operation.read || operation == _Operation.reconcile) {
      _read = token;
    }
    try {
      final response = await send(
        Options(
          extra: {'expectedOwnerId': ownerId, 'sessionGeneration': generation},
        ),
        token,
      );
      if (!isCurrent || token.isCancelled) {
        return const Err(QueryTaxReport.ended);
      }
      final data = response.data;
      if (data == null) throw const FormatException();
      return Success(decode(data));
    } on DioException catch (error) {
      if (!isCurrent || token.isCancelled) {
        return const Err(QueryTaxReport.ended);
      }
      final response = error.response;
      final body = response?.data;
      if (response?.statusCode == 409) {
        return Err(
          ServerFailure(
            statusCode: 409,
            code: 'tax_conflict',
            message: operation == _Operation.save
                ? 'A carteira ou os ajustes mudaram em outra sessão. Recarregue o ano antes de salvar.'
                : 'A carteira mudou. Atualize o relatório e baixe um novo modelo.',
          ),
        );
      }
      if (response?.statusCode == 413) {
        return const Err(QueryTaxReport.tooLarge);
      }
      if (response?.statusCode == 400 && operation == _Operation.reconcile) {
        return const Err(QueryTaxReport.invalidFile);
      }
      if (response?.statusCode == 400 &&
          operation == _Operation.save &&
          body is TaxFields &&
          body['code'] == 'invalid_tax_inputs' &&
          body['message'] is String) {
        return Err(
          ValidationFailure(
            code: 'invalid_tax_inputs',
            message: body['message'] as String,
          ),
        );
      }
      return Err(
        NetworkFailure(
          message: switch (operation) {
            _Operation.save =>
              'Não foi possível salvar. Confira os dados e a conexão.',
            _Operation.simulate =>
              'Não foi possível simular. Confira os valores e a conexão.',
            _ => 'Não foi possível conferir os dados. Verifique sua conexão e reabra o relatório.',
          },
        ),
      );
    } on FormatException {
      return const Err(_invalidResponse);
    } on TypeError {
      return const Err(_invalidResponse);
    } finally {
      _requests.remove(token);
      if (identical(_read, token)) _read = null;
    }
  }
}
