import 'dart:async';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/admin/data/admin_dividend_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_dividend_entities.dart';
import 'package:comprei_no_topo_app/features/admin/domain/repositories/admin_dividend_repository.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AdminDividendRepository)
final class AdminDividendRepositoryImpl implements AdminDividendRepository {
  AdminDividendRepositoryImpl(this._datasource);

  final AdminDividendRemoteDataSource _datasource;

  @override
  Future<Result<AdminDividendDiagnosis>> fetchSources(
    String ticker, {
    Future<void>? cancelled,
  }) async {
    final token = CancelToken();
    if (cancelled != null) {
      unawaited(cancelled.then((_) => token.cancel()));
    }
    try {
      final diagnosis = await _datasource.fetchSources(
        ticker,
        cancelToken: token,
      );
      return Success(diagnosis);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionTimeout) {
        return const Err(
          NetworkFailure(
            message: 'As fontes demoraram para responder. Tente novamente.',
          ),
        );
      }
      final status = e.response?.statusCode;
      if (status == 401 || status == 403) {
        return Err(
          AuthFailure(
            message: 'Confira sua sessão e a permissão de administrador.',
            code: '$status',
          ),
        );
      }
      if (status != null) {
        return Err(
          ServerFailure(
            message: 'Consulta indisponível (HTTP $status). Tente novamente.',
            statusCode: status,
          ),
        );
      }
      return const Err(
        NetworkFailure(
          message:
              'Não foi possível consultar as fontes. Confira a conexão e o ticker.',
        ),
      );
    } catch (_) {
      return const Err(
        ServerFailure(
          message:
              'Não foi possível consultar as fontes. Confira a conexão e o ticker.',
        ),
      );
    }
  }

  @override
  Future<Result<AdminDividendPreview>> preview({
    required String ticker,
    required String chosenSource,
  }) async {
    try {
      final result = await _datasource.preview(
        ticker: ticker,
        chosenSource: chosenSource,
      );
      return Success(result);
    } catch (_) {
      return const Err(
        ServerFailure(
          message:
              'Não foi possível gerar a prévia. Consulte as fontes novamente.',
        ),
      );
    }
  }

  @override
  Future<Result<void>> confirm({
    required String ticker,
    required String chosenSource,
    required String version,
    bool acceptEventCap = false,
  }) async {
    try {
      await _datasource.confirm(
        ticker: ticker,
        chosenSource: chosenSource,
        version: version,
        acceptEventCap: acceptEventCap,
      );
      return const Success(null);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final message = switch (status) {
        403 => 'Acesso administrativo não confirmado.',
        409 => 'A prévia mudou ou venceu. Consulte as fontes novamente.',
        503 => 'Confirmação pausada. A consulta continua disponível.',
        _ =>
          'Gravação sem confirmação. Repita a mesma prévia para recuperar o recibo.',
      };
      return Err(ServerFailure(message: message, statusCode: status));
    } catch (_) {
      return const Err(
        ServerFailure(
          message:
              'Gravação sem confirmação. Repita a mesma prévia para recuperar o recibo.',
        ),
      );
    }
  }
}
