import 'package:comprei_no_topo_app/features/admin/data/admin_dividend_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_dividend_entities.dart';
import 'package:comprei_no_topo_app/features/admin/domain/repositories/admin_dividend_repository.dart';

final class AdminDividendRepositoryImpl implements AdminDividendRepository {
  AdminDividendRepositoryImpl(this._datasource);

  final AdminDividendRemoteDataSource _datasource;

  @override
  Future<AdminDividendDiagnosis> fetchSources(String ticker) =>
      _datasource.fetchSources(ticker);

  @override
  Future<AdminDividendPreview> preview({
    required String ticker,
    required String chosenSource,
  }) => _datasource.preview(ticker: ticker, chosenSource: chosenSource);

  @override
  Future<void> confirm({
    required String ticker,
    required String chosenSource,
    bool acceptEventCap = false,
  }) => _datasource.confirm(
    ticker: ticker,
    chosenSource: chosenSource,
    acceptEventCap: acceptEventCap,
  );
}
