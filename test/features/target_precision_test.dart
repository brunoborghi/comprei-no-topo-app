import 'package:dio/dio.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/target_precision.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/data/repositories/cerrado_notes_repository_impl.dart';

void main() {
  test('PUT envia revisão e só aceita o mapa da próxima versão', () async {
    final dio = Dio();
    var version = 8;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          expect(request.method, 'PUT');
          expect(request.headers['If-Match'], '"7"');
          expect(request.extra['expectedOwnerId'], 'u');
          expect(request.extra['skipAutomaticRetry'], isTrue);
          handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: request,
              statusCode: 200,
              data: {
                'updated': true,
                'targetRevision': version,
                'classTargets': {
                  for (final c in AssetClass.values)
                    c.label: c == AssetClass.etfs ? 100.0 : 0.0,
                },
              },
            ),
          );
        },
      ),
    );
    final client = PortfolioApiDataSourceImpl(dio);
    final result = await client.updateClassTargets(
      {AssetClass.etfs: 99.95},
      'u',
      7,
    );
    expect(result[AssetClass.etfs], 100);
    version = 7;
    await expectLater(
      client.updateClassTargets({AssetClass.etfs: 100}, 'u', 7),
      throwsFormatException,
    );
    dio.close();
  });
  test('ETFs e ações mantêm metas distintas', () {
    expect(AssetClass.fromContract('ETFs'), AssetClass.etfs);
    expect(
      normalizeTargets({
        AssetClass.etfs: 35,
        AssetClass.acoesBr: 65,
      })![AssetClass.etfs],
      35,
    );
  });
  test('centésimos, limites e resíduo estável', () {
    for (final v in [49.94, 49.95, 50.0, 50.05, 50.06]) {
      final result = normalizeTargets({
        AssetClass.fiis: 50,
        AssetClass.cripto: v,
      });
      expect(result != null, v >= 49.95 && v <= 50.05);
      if (result != null) {
        expect(
          result.values.map((x) => targetUnits(x)!).reduce((a, b) => a + b),
          10000,
        );
      }
    }
    expect(
      normalizeTargets({
        AssetClass.fiis: 49.975,
        AssetClass.acoesBr: 49.975,
      })![AssetClass.acoesBr],
      50.02,
    );
    expect(
      normalizeTargets({
        AssetClass.fiis: 33.314,
        AssetClass.cripto: 33.314,
        AssetClass.tesouro: 33.324,
      }),
      isNull,
    );
    for (final v in [double.nan, double.infinity, -1.0]) {
      expect(targetUnits(v), isNull);
    }
  });
  test('notas remotas exigem proprietário e nota inteira', () {
    final data = {
      'ownerId': 'a',
      'cerradoNotes': {'petr4': 7},
    };
    expect(CerradoNotesRepositoryImpl.decodeRemote(data, 'a'), {'PETR4': 7});
    expect(
      () => CerradoNotesRepositoryImpl.decodeRemote(data, 'b'),
      throwsFormatException,
    );
    expect(
      () => CerradoNotesRepositoryImpl.decodeRemote({
        'ownerId': 'a',
        'cerradoNotes': {'PETR4': 2.5},
      }, 'a'),
      throwsFormatException,
    );
  });
}
