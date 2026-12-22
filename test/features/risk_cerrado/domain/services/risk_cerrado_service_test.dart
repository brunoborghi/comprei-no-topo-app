import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = RiskCerradoService();
  final now = DateTime.utc(2026, 12, 18);

  PortfolioAssetEntity makeAsset(
    String ticker,
    AssetClass cls,
    double balance,
    double invested,
  ) {
    return PortfolioAssetEntity(
      id: 'asset_$ticker',
      ownerId: 'u',
      ticker: ticker,
      name: ticker,
      assetClass: cls,
      sector: 'Geral',
      currency: CurrencyCode.brl,
      quantity: 100,
      avgPrice: invested / 100,
      currentPrice: balance / 100,
      fxRate: 1.0,
      balanceBrl: balance,
      investedBrl: invested,
      createdAt: now,
      updatedAt: now,
    );
  }

  group('RiskCerradoService (risk-and-cerrado spec)', () {
    test('does not invent volatility, beta, or Sharpe without a price series', () {
      final assets = [
        makeAsset('ITUB4', AssetClass.acoesBr, 60000, 50000),
        makeAsset('LFT', AssetClass.tesouro, 40000, 38000),
      ];

      final summary = service.compute(
        assets: assets,
        cerradoNotes: const {'ITUB4': 8, 'LFT': 6},
      );

      expect(summary.weightedVolatilityPct, isNull);
      expect(summary.weightedBeta, isNull);
      expect(summary.estimatedSharpe, isNull);
      expect(summary.correlationMatrix.length, AssetClass.values.length);
    });

    test('realized volatility comes from the stored price series', () {
      final stock = makeAsset('ITUB4', AssetClass.acoesBr, 60000, 50000).copyWith(
        sparkline: const [30, 31, 29.5, 32, 31.2, 33],
      );
      final treasury = makeAsset('LFT', AssetClass.tesouro, 40000, 38000).copyWith(
        sparkline: const [100, 100.1, 100.2, 100.15, 100.3, 100.4],
      );

      final summary = service.compute(
        assets: [stock, treasury],
        cerradoNotes: const {'ITUB4': 8, 'LFT': 6},
      );

      expect(summary.weightedVolatilityPct, isNotNull);
      expect(summary.weightedVolatilityPct, isNot(closeTo(15.0, 0.01)));
      expect(summary.estimatedSharpe, isNotNull);
      expect(summary.weightedBeta, isNull);
    });

    test('Diagrama do Cerrado allocates R\$ 5.000 to underweight assets without negative buys', () {
      final assets = [
        makeAsset('ITUB4', AssetClass.acoesBr, 8000, 7000), // 80% current
        makeAsset('WEGE3', AssetClass.acoesBr, 2000, 1800), // 20% current
      ];

      // Equal conviction (5 and 5 -> ideal 50% / 50%): WEGE3 is heavily underweight (-30 p.p.)
      final allocations = service.computeCerradoContribution(
        assets: assets,
        cerradoNotes: const {'ITUB4': 5, 'WEGE3': 5},
        newContributionBrl: 5000.0,
      );

      final wege = allocations.firstWhere((a) => a.ticker == 'WEGE3');
      final itub = allocations.firstWhere((a) => a.ticker == 'ITUB4');

      expect(allocations.first.ticker, 'WEGE3'); // largest negative gap first
      expect(wege.suggestedContributionBrl, closeTo(5000.0, 0.01));
      expect(itub.suggestedContributionBrl, closeTo(0.0, 0.01));
      expect(
        allocations.every((a) => a.suggestedContributionBrl >= 0),
        isTrue,
      );
    });
  });
}
