import 'package:dio/dio.dart' show CancelToken;
import 'package:comprei_no_topo_app/features/admin/data/admin_dividend_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_dividend_entities.dart';
import 'package:comprei_no_topo_app/features/admin/domain/repositories/admin_dividend_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AdminDividendRepository)
final class AdminDividendRepositoryImpl implements AdminDividendRepository {
  AdminDividendRepositoryImpl(this._datasource);

  final AdminDividendRemoteDataSource _datasource;

  @override
  Future<AdminDividendDiagnosis> fetchSources(
    String ticker, {
    Future<void>? cancelled,
  }) {
    final token = CancelToken();
    cancelled?.then((_) => token.cancel());
    return _datasource.fetchSources(ticker, cancelToken: token);
  }

  @override
  Future<AdminDividendPreview> preview({
    required String ticker,
    required String chosenSource,
  }) => _datasource.preview(ticker: ticker, chosenSource: chosenSource);

  @override
  Future<void> confirm({
    required String ticker,
    required String chosenSource,
    required String version,
    bool acceptEventCap = false,
  }) => _datasource.confirm(
    ticker: ticker,
    chosenSource: chosenSource,
    version: version,
    acceptEventCap: acceptEventCap,
  );
}
