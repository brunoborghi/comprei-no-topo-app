import 'package:comprei_no_topo_app/features/assets/presentation/bloc/cvm_financials_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/data/models/dados_de_mercado_models.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MacroSnapshotModel.fromJson', () {
    test('parses BCB SGS rates, Focus table, and ETTJ yield curves defensively', () {
      final macro = MacroSnapshotModel.fromJson({
        'source': 'bcb_public',
        'referenceDate': '2026-12-19',
        'currentRates': {
          'selicPct': 12.25,
          'cdiPct': '12,15',
          'ipca12mPct': 4.4,
          'usdBrl': 5.68,
        },
        'focus': [
          {
            'id': 'ipca',
            'indicator': 'IPCA',
            'unit': '%',
            'y2026': 4.4,
            'y2027': 4.0,
            'y2028': 3.8,
            'weeklyDelta': 0.02,
            'trend4w': 'Alta',
          },
        ],
        'yieldCurves': [
          {
            'maturityMonths': 12,
            'label': '1A',
            'preRatePct': 13.1,
            'ipcaRealRatePct': 7.2,
            'impliedInflationPct': 5.5,
          },
        ],
      });

      expect(macro.source, 'bcb_public');
      expect(macro.currentRates.selicPct, 12.25);
      expect(macro.currentRates.cdiPct, 12.15);
      expect(macro.focus.single.indicator, 'IPCA');
      expect(macro.yieldCurves.single.label, '1A');
      expect(macro.yieldCurves.single.preRatePct, 13.1);
    });

    test('preserves absence on empty map without throwing', () {
      final macro = MacroSnapshotModel.fromJson(const {});
      expect(macro.currentRates.selicPct, isNull);
      expect(macro.focus, isEmpty);
      expect(macro.yieldCurves, isEmpty);
    });
  });

  group('CvmFinancialsModel.fromJson & B3 ticker regex', () {
    test('parses 10y CVM financials, nullable ratios, and documents safely', () {
      final cvm = CvmFinancialsModel.fromJson({
        'ticker': 'wegE3',
        'companyName': 'WEG S.A.',
        'cvmCode': 5410,
        'source': 'dump',
        'ratios': {
          'roePct': 28.4,
          'netMarginPct': 16.2,
          'netDebtToEbitda': null,
          'cagrRevenue5yPct': 18.5,
        },
        'incomes': [
          {
            'year': 2025,
            'revenueBn': 38.2,
            'ebitdaBn': 8.4,
            'netIncomeBn': 6.2,
            'netMarginPct': 16.2,
          },
        ],
        'balances': [
          {
            'year': 2025,
            'totalAssetsBn': 34.5,
            'cashAndEquivalentsBn': 6.1,
            'grossDebtBn': 3.0,
            'netDebtBn': -3.1,
            'equityBn': 21.8,
          },
        ],
        'cashFlows': [
          {
            'year': 2025,
            'operatingCfBn': 7.5,
            'investingCfBn': -2.1,
            'financingCfBn': -3.4,
            'freeCashFlowBn': 5.4,
          },
        ],
        'documents': [
          {
            'id': 'doc-1',
            'date': '2026-02-20',
            'category': 'DFP',
            'title': 'Demonstrações Financeiras Padronizadas 2025',
            'url': 'https://www.rad.cvm.gov.br/ENET/doc/123',
          },
        ],
      });

      expect(cvm.ticker, 'WEGE3');
      expect(cvm.cvmCode, 5410);
      expect(cvm.ratios.roePct, 28.4);
      expect(cvm.ratios.netDebtToEbitda, isNull);
      expect(cvm.incomes.single.year, 2025);
      expect(cvm.balances.single.netDebtBn, -3.1);
      expect(cvm.cashFlows.single.freeCashFlowBn, 5.4);
      expect(cvm.documents.single.url, startsWith('https://'));
    });

    test('distingue ausente de zero nos demonstrativos', () {
      CvmFinancialsEntity read(Map<String, Object?> row) =>
          CvmFinancialsModel.fromJson({
            'ticker': 'WEGE3',
            'incomes': [
              {'year': 2025, ...row},
            ],
            'cashFlows': [
              {'year': 2025, ...row},
            ],
          });
      List<double?> values(CvmFinancialsEntity cvm) => [
        cvm.incomes.single.revenueBn,
        cvm.incomes.single.netIncomeBn,
        cvm.cashFlows.single.operatingCfBn,
        cvm.cashFlows.single.investingCfBn,
        cvm.cashFlows.single.financingCfBn,
        cvm.cashFlows.single.freeCashFlowBn,
      ];
      const keys = [
        'revenueBn',
        'netIncomeBn',
        'operatingCfBn',
        'investingCfBn',
        'financingCfBn',
        'freeCashFlowBn',
      ];
      expect(values(read(const {})), everyElement(isNull));
      expect(
        values(read({for (final key in keys) key: null})),
        everyElement(isNull),
      );
      expect(
        values(read({for (final key in keys) key: 0})),
        everyElement(0.0),
      );
      expect(
        values(read({for (final key in keys) key: -1.5})),
        everyElement(-1.5),
      );
    });

    test('validates B3 ticker pattern accurately', () {
      expect(CvmFinancialsBloc.isB3Ticker('WEGE3'), isTrue);
      expect(CvmFinancialsBloc.isB3Ticker('HGLG11'), isTrue);
      expect(CvmFinancialsBloc.isB3Ticker('PETR4.SA'), isTrue);
      expect(CvmFinancialsBloc.isB3Ticker('AAPL'), isFalse);
      expect(CvmFinancialsBloc.isB3Ticker('VOO'), isFalse);
      expect(CvmFinancialsBloc.isB3Ticker('TD-IPCA35'), isFalse);
    });
  });
}
