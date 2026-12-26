import 'package:comprei_no_topo_app/core/error/result.dart';

import '../entities/ledger.dart';

/// One instance per history panel, bound to the session that opened it.
abstract interface class LedgerRepository {
  bool get isCurrent;
  Future<Result<LedgerPage>> read(
    LedgerFilters filters, {
    String? cursor,
    String? exportQuery,
  });
  void cancel();
}

abstract interface class LedgerFile {
  Future<Result<void>> save(String filename, String csv);
}
