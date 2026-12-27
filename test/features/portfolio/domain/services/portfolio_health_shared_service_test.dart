import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('TWR estimado explicita origem e meses por indicador', () {
    final summary = const RiskCerradoService().compute(
      assets: const [],
      cerradoNotes: const {},
      report: decodeRiskReport({
        'benchmarkSource': 'IBOV',
        'portfolio': {
          'volatility': {
            'value': 6.6,
            'n': 36,
            'estimate': 'daily_twr_with_rdb',
          },
          'sharpe': {'value': -0.4, 'n': 34, 'estimate': 'daily_twr_with_rdb'},
          'beta': {'value': 0.0, 'n': 12, 'estimate': 'daily_twr_with_rdb'},
        },
      }),
    );
    expect(summary.weightedVolatilityPct, 6.6);
    expect(summary.estimatedSharpe, -0.4);
    expect(summary.weightedBeta, 0);
    expect(
      summary.caption('sharpe'),
      'Excesso sobre CDI · Estimado · TWR com RDB · 34 meses',
    );
    expect(summary.caption('beta'), 'Estimado · TWR com RDB · 12 meses');
  });

  final now = DateTime.utc(2026, 12, 18);

  PortfolioAssetEntity asset({
    required String ticker,
    required AssetClass assetClass,
    required double balance,
    required double invested,
    required List<double> sparkline,
  }) {
    return PortfolioAssetEntity(
      id: 'asset_$ticker',
      ownerId: 'uid',
      ticker: ticker,
      name: ticker,
      assetClass: assetClass,
      sector: 'Geral',
      currency: CurrencyCode.brl,
      quantity: 100,
      avgPrice: invested / 100,
      currentPrice: balance / 100,
      fxRate: 1,
      balanceBrl: balance,
      investedBrl: invested,
      sparkline: sparkline,
      createdAt: now,
      updatedAt: now,
    );
  }

  test('Visão Geral e Risco compartilham volatilidade, Sharpe e beta', () {
    final assets = [
      asset(
        ticker: 'ITUB4',
        assetClass: AssetClass.acoesBr,
        balance: 60000,
        invested: 50000,
        sparkline: const [30, 31, 29.5, 32, 31.2, 33],
      ),
      asset(
        ticker: 'HGLG11',
        assetClass: AssetClass.fiis,
        balance: 40000,
        invested: 42000,
        sparkline: const [150, 149, 151, 152, 150.5, 153],
      ),
    ];

    const verified = {
      'revision': 'r1',
      'portfolio': {
        'volatility': {'n': 12, 'value': 5.2},
        'sharpe': {'n': 12, 'value': 1.3},
      },
    };
    final overview = const PortfolioValuationService().computeSummary(
      PortfolioSnapshot(
        assets: assets,
        returnReport: decodeReturnReport({'revision': 'r1'}, risk: verified),
      ),
    );
    final risk = const RiskCerradoService().compute(
      report: decodeRiskReport(verified),
      assets: assets,
      cerradoNotes: const {},
    );

    expect(overview.estimatedVolatilityPct, risk.weightedVolatilityPct);
    expect(overview.estimatedSharpe, risk.estimatedSharpe);
    expect(overview.estimatedVolatilityPct, 5.2);
    expect(risk.weightedBeta, isNull);
    expect(overview.weightedFundamentalScore, isNull);
  });
}
