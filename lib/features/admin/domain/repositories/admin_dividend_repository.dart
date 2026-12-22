import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_dividend_entities.dart';

abstract interface class AdminDividendRepository {
  Future<AdminDividendDiagnosis> fetchSources(String ticker);

  Future<AdminDividendPreview> preview({
    required String ticker,
    required String chosenSource,
  });

  Future<void> confirm({
    required String ticker,
    required String chosenSource,
    bool acceptEventCap = false,
  });
}
