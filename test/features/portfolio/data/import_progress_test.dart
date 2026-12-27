import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_local_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/repositories/portfolio_repository_impl.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _Local extends Fake implements PortfolioLocalDataSource {}

void main() {
  late PortfolioRepository portfolio;
  late int status;
  late Map<String, Object> manifest;
  late List<RequestOptions> requests;

  setUp(() {
    final dio = Dio();
    addTearDown(() => dio.close(force: true));
    requests = [];
    status = 200;
    manifest = {
      'id': 'sample',
      'version': 1,
      'total': 500,
      'confirmed': 399,
      'ignored': 1,
      'processed': 400,
      'revision': 6,
      'batches': <Object>[],
    };
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          final response = Response<Map<String, Object>>(
            requestOptions: options,
            statusCode: status,
            data: manifest,
          );
          if (status == 200) {
            handler.resolve(response);
          } else {
            handler.reject(
              DioException.badResponse(
                statusCode: status,
                requestOptions: options,
                response: response,
              ),
            );
          }
        },
      ),
    );
    portfolio = PortfolioRepositoryImpl(
      _Local(),
      PortfolioApiDataSourceImpl(dio),
    );
  });

  test('retorna o progresso e preserva o titular da leitura', () async {
    final result = await portfolio.importProgress('A', 'sample');
    final progress = result.dataOrNull!;
    expect(progress.total, 500);
    expect(progress.confirmed, 399);
    expect(progress.ignored, 1);
    expect(progress.revision, 6);
    expect(requests.single.extra['expectedOwnerId'], 'A');
  });

  test('apenas o 404 import_not_found indica ausência de progresso', () async {
    status = 404;
    manifest = {'code': 'import_not_found'};
    final missing = await portfolio.importProgress('A', 'sample');
    expect(missing, isA<Success<ImportCheckpoint?>>());
    expect(missing.dataOrNull, isNull);

    manifest = {'code': 'unrelated'};
    final error = await portfolio.importProgress('A', 'sample');
    expect(error.failureOrNull, isA<ServerFailure>());
    expect(error.failureOrNull?.code, 'unrelated');
  });

  test('manifesto incompatível é falha, não progresso vazio', () async {
    manifest['id'] = 'other';
    final result = await portfolio.importProgress('A', 'sample');
    expect(result.failureOrNull, isA<ServerFailure>());
  });

  test('conta não confirmada falha antes do transporte', () async {
    final result = await portfolio.importProgress('guest', 'sample');
    expect(result.failureOrNull, isA<AuthFailure>());
    expect(requests, isEmpty);
  });
}
