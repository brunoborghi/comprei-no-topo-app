import 'package:comprei_no_topo_app/core/config/remote_defaults/platform_defaults.dart';
import 'package:comprei_no_topo_app/core/network/settings_api.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_asset_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/custom_curve_engine.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _stored = {'cdiReferencePct': 11.25, 'ipcaReferencePct': 4.2};
const _curve = {'curveType': 'pct_cdi', 'rateValue': 110};

void main() {
  group('readYieldCurve', () {
    test('a referência gravada manda na da configuração', () {
      final curve = PortfolioAssetModel.readYieldCurve(
        {..._curve, ..._stored},
        cdiFallbackPct: 9,
        ipcaFallbackPct: 3,
      )!;
      expect((curve.cdiReferencePct, curve.ipcaReferencePct), (11.25, 4.2));
    });

    test('sem referência, vale a da configuração', () {
      final curve = PortfolioAssetModel.readYieldCurve(
        _curve,
        cdiFallbackPct: 9,
        ipcaFallbackPct: 3,
      )!;
      expect((curve.cdiReferencePct, curve.ipcaReferencePct), (9, 3));
    });

    test('sem configuração, vale o padrão do código: CDI 12,15', () {
      final curve = PortfolioAssetModel.readYieldCurve(_curve)!;
      expect(curve.cdiReferencePct, 12.15);
      expect(curve.ipcaReferencePct, PlatformDefaults.ipcaFallbackPct);
    });

    test('sem tipo ou sem taxa, não há curva', () {
      expect(PortfolioAssetModel.readYieldCurve(null), isNull);
      expect(
        PortfolioAssetModel.readYieldCurve({'curveType': 'pct_cdi'}),
        isNull,
      );
      expect(PortfolioAssetModel.readYieldCurve({'rateValue': 1}), isNull);
    });
  });

  group('carteira lida da API', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    Future<PortfolioSnapshot> read({Map<String, Object?>? settings}) async {
      final dio = Dio();
      addTearDown(dio.close);
      Map<String, Object?> item(String ticker, Map<String, Object?> extra) => {
        'id': ticker,
        'ownerId': 'a',
        'ticker': ticker,
        'date': '2026-12-01',
        'yieldCurve': {..._curve, ...extra},
      };
      final rows = [item('NOVO', const {}), item('ANTIGO', _stored)];
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) => handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: request,
              statusCode: 200,
              data: request.path == '/api/v1/config'
                  ? {'revision': 2, 'values': settings}
                  : {
                      'ownerId': 'a',
                      'assets': rows,
                      'transactions': rows,
                      'customProducts': const <Object?>[],
                      'corporateEventOverrides': const <Object?>[],
                      'coverage': {
                        'status': 'current',
                        'revision': 1,
                        'projectionRevision': 1,
                        'targetRevision': 1,
                        'complete': true,
                        'rejected': 0,
                        'assetCount': 2,
                        'transactionCount': 2,
                      },
                    },
            ),
          ),
        ),
      );
      if (settings != null) await SettingsApi(dio).read();
      return PortfolioApiDataSourceImpl(dio).fetchPortfolio(ownerId: 'a');
    }

    const engine = CustomCurveEngine();

    for (final (name, settings, cdi) in [
      ('com a configuração', {'finance.cdiFallbackPct': 10.0}, 10.0),
      ('sem a chave', <String, Object?>{}, 12.15),
      ('sem resposta da configuração', null, 12.15),
    ]) {
      test('$name, a conta usa CDI $cdi e a gravada não muda', () async {
        final book = await read(settings: settings);
        for (final curves in [
          {for (final asset in book.assets) asset.ticker: asset.yieldCurve!},
          {for (final tx in book.transactions) tx.ticker: tx.yieldCurve!},
        ]) {
          expect(
            engine.effectiveAnnualRateDecimal(curves['NOVO']!),
            closeTo(cdi / 100 * 1.1, 1e-9),
          );
          expect(
            engine.effectiveAnnualRateDecimal(curves['ANTIGO']!),
            closeTo(.1125 * 1.1, 1e-9),
          );
        }
      });
    }
  });
}
