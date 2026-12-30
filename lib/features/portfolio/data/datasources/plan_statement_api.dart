import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/network/cancellable_request.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_operations.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/plan_statement.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// As três rotas do extrato. O PDF vai cru no corpo e não passa por cache nem
/// por preferência.
@lazySingleton
class PlanStatementApi {
  PlanStatementApi(this._dio, this.operations);

  final Dio _dio;
  final PortfolioOperations operations;

  /// A API lê o PDF e, na gravação, recalcula a carteira.
  static const _wait = Duration(seconds: 60);

  static Map<String, String> _query(PlanStatementMode mode) => {
    'source': planStatementSource,
    if (mode == PlanStatementMode.migrate) 'mode': 'migrate',
  };

  Future<Map<String, dynamic>> preview(
    String owner,
    PlanStatementFile file,
    PlanStatementMode mode, {
    CancellationSignal? cancellation,
  }) async {
    final request = CancellableRequest(cancellation);
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/v1/portfolio/statements/preview',
        queryParameters: _query(mode),
        data: file.bytes,
        cancelToken: request.token,
        options: Options(
          contentType: 'application/pdf',
          sendTimeout: _wait,
          receiveTimeout: _wait,
          extra: {'expectedOwnerId': owner, 'skipAutomaticRetry': true},
        ),
      );
      return response.data!;
    } finally {
      request.dispose();
    }
  }

  /// [onSend] avisa que o pedido saiu: daí em diante, um erro não prova nada.
  Future<Map<String, dynamic>> import(
    PlanImportAttempt attempt, {
    required void Function() onSend,
  }) => operations.write(
    attempt.ownerId,
    'plan_statement',
    (options) {
      onSend();
      return _dio.post<Map<String, dynamic>>(
        '/api/v1/portfolio/statements/import',
        queryParameters: _query(attempt.mode),
        data: attempt.file.bytes,
        options: options.copyWith(
          contentType: 'application/pdf',
          sendTimeout: _wait,
          receiveTimeout: _wait,
        ),
      );
    },
    expectedRevision: attempt.revision,
    plan: PlanOperation(
      attempt.operationId,
      migratedTicker: attempt.migratedTicker,
    ),
  );

  Future<Map<String, dynamic>> revert(
    PlanRevertAttempt attempt, {
    required void Function() onSend,
  }) => operations.write(
    attempt.ownerId,
    'plan_revert',
    (options) {
      onSend();
      return _dio.post<Map<String, dynamic>>(
        '/api/v1/portfolio/statements/migrations/${attempt.migration.id}/revert',
        options: options.copyWith(receiveTimeout: _wait),
      );
    },
    subject: attempt.migration.id,
    expectedRevision: attempt.revision,
    plan: PlanOperation(attempt.operationId),
  );
}
