import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';

import '../entities/ledger.dart';
import '../repositories/ledger_repository.dart';

class QueryLedger {
  const QueryLedger(this._repository);
  final LedgerRepository _repository;

  static const restart = ServerFailure(
    message:
        'Consulta interrompida ou carteira atualizada. Reinicie a consulta.',
    code: 'ledger_restart_required',
  );
  static const ended = AuthFailure(
    message: 'Sessão encerrada.',
    isCancelled: true,
  );

  bool get active => _repository.isCurrent;
  void cancel() => _repository.cancel();

  Future<Result<LedgerPage>> call(
    LedgerFilters filters, {
    String? cursor,
    LedgerPage? previous,
    bool export = false,
  }) async {
    if (!active) return const Err(ended);
    if (export && (previous?.canExport != true || cursor != null)) {
      return const Err(restart);
    }
    final result = await _repository.read(
      filters,
      cursor: cursor,
      exportQuery: export ? previous!.queryId : null,
    );
    if (!active) return const Err(ended);
    if (result case Success<LedgerPage>(:final data)) {
      if ((previous != null && !data.matches(previous)) ||
          (export && !data.isFullExport) ||
          (cursor != null && data.nextCursor == cursor)) {
        return const Err(restart);
      }
    }
    return result;
  }
}
