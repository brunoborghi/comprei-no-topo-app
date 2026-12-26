import 'dart:async';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/dividends/data/datasources/ledger_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/entities/ledger_entities.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/repositories/ledger_repository.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: LedgerRepository)
final class LedgerRepositoryImpl implements LedgerRepository {
  const LedgerRepositoryImpl(this._remoteDataSource);

  final LedgerRemoteDataSource _remoteDataSource;

  @override
  Future<Result<LedgerPageEntity>> fetchLedger({
    required LedgerQueryEntity query,
    Future<void>? cancelled,
  }) async {
    final token = cancelled == null ? null : CancelToken();
    if (cancelled != null) {
      unawaited(
        cancelled.then((_) {
          if (token != null && !token.isCancelled) {
            token.cancel('Ledger request cancelled');
          }
        }),
      );
    }

    final params = <String, dynamic>{
      'view': query.view,
      for (final entry in query.filters.entries)
        entry.key: (entry.key == 'from' || entry.key == 'to') &&
                entry.value.contains('/')
            ? entry.value.split('/').reversed.join('-')
            : entry.value,
      if (query.searchQuery.trim().isNotEmpty) 'q': query.searchQuery.trim(),
      if (query.cursor != null) 'cursor': query.cursor,
      if (query.exportQueryId != null) 'exportQuery': query.exportQueryId,
    };

    try {
      final page = await _remoteDataSource.fetchLedger(
        queryParameters: params,
        cancelToken: token,
      );
      return Success(page);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        return const Err(
          NetworkFailure(message: 'Consulta cancelada.', code: 'cancelled'),
        );
      }
      if (e.response?.statusCode == 400) {
        return const Err(
          ValidationFailure(
            message: 'Revise as datas e os filtros.',
            code: '400',
          ),
        );
      }
      return Err(
        ServerFailure(
          message:
              'Consulta interrompida ou carteira atualizada. Reinicie a consulta.',
          statusCode: e.response?.statusCode,
        ),
      );
    } catch (_) {
      return const Err(
        ServerFailure(
          message:
              'Consulta interrompida ou carteira atualizada. Reinicie a consulta.',
        ),
      );
    }
  }
}
