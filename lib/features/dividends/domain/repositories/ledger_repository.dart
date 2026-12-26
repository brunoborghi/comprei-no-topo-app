import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/entities/ledger_entities.dart';

/// Repository contract for querying the server-side portfolio ledger.
abstract interface class LedgerRepository {
  Future<Result<LedgerPageEntity>> fetchLedger({
    required LedgerQueryEntity query,
    Future<void>? cancelled,
  });
}

/// Platform file-export abstraction keeping `file_picker` out of `presentation/`.
abstract interface class LedgerFileSaver {
  Future<Result<void>> saveCsv({
    required String fileName,
    required String csvContent,
  });
}
