import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:dio/dio.dart';

import '../../domain/entities/ledger.dart';
import '../../domain/repositories/ledger_repository.dart';
import '../../domain/usecases/query_ledger.dart';
import '../models/ledger_page_model.dart';

final class DioLedgerRepository implements LedgerRepository {
  DioLedgerRepository(
    this._dio, {
    required this.ownerId,
    required this.generation,
    required this.active,
  });
  final Dio _dio;
  final String? ownerId;
  final int generation;
  final bool Function() active;
  CancelToken? _request;

  @override
  bool get isCurrent => ownerId != null && ownerId!.isNotEmpty && active();

  @override
  void cancel() {
    _request?.cancel();
    _request = null;
  }

  @override
  Future<Result<LedgerPage>> read(
    LedgerFilters filters, {
    String? cursor,
    String? exportQuery,
  }) async {
    if (!isCurrent) return const Err(QueryLedger.ended);
    final request = CancelToken();
    _request = request;
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/v1/portfolio/ledger',
        options: Options(
          extra: {'expectedOwnerId': ownerId, 'sessionGeneration': generation},
        ),
        cancelToken: request,
        queryParameters: {
          'view': filters.view.name,
          'from': ?filters.from?.toIso8601String().split('T').first,
          'to': ?filters.to?.toIso8601String().split('T').first,
          'status': ?filters.status,
          'assetClass': ?filters.assetClass,
          'source': ?filters.source,
          'instrument': ?filters.instrument,
          'q': ?filters.search,
          'cursor': ?cursor,
          'exportQuery': ?exportQuery,
        },
      );
      if (!isCurrent || request.isCancelled) {
        return const Err(QueryLedger.ended);
      }
      return Success(decodeLedgerPage(response.data!));
    } on DioException catch (e) {
      return switch (e.response?.statusCode) {
        400 => const Err(
          ValidationFailure(message: 'Revise as datas e os filtros.'),
        ),
        409 => const Err(QueryLedger.restart),
        401 || 403 => const Err(
          AuthFailure(message: 'Acesso ao histórico indisponível.'),
        ),
        _ => const Err(
          NetworkFailure(
            message: 'Consulta interrompida ou carteira atualizada. Reinicie a consulta.',
          ),
        ),
      };
    } on FormatException {
      return const Err(QueryLedger.restart);
    } on TypeError {
      return const Err(QueryLedger.restart);
    } finally {
      if (identical(_request, request)) _request = null;
    }
  }
}
