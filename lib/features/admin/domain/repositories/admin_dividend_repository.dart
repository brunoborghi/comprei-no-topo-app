import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_dividend_entities.dart';

abstract interface class AdminDividendRepository {
  Future<Result<AdminDividendDiagnosis>> fetchSources(
    String ticker, {
    Future<void>? cancelled,
  });

  Future<Result<AdminDividendPreview>> preview({
    required String ticker,
    required String chosenSource,
  });

  Future<Result<void>> confirm({
    required String ticker,
    required String chosenSource,
    required String version,
    bool acceptEventCap = false,
  });
}
