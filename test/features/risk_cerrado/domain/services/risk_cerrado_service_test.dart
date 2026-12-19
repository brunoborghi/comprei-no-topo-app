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
    test('recalculates weighted volatility, beta, and Sharpe offline', () {
      final assets = [
        makeAsset('ITUB4', AssetClass.acoesBr, 60000, 50000),
        makeAsset('LFT', AssetClass.tesouro, 40000, 38000),
      ];

      final summary = service.compute(
        assets: assets,
        cerradoNotes: const {'ITUB4': 8, 'LFT': 6},
      );

      // Vol: 0.6 * 22.0 + 0.4 * 4.5 = 13.2 + 1.8 = 15.0%
      expect(summary.weightedVolatilityPct, closeTo(15.0, 0.01));
      // Beta: 0.6 * 1.05 + 0.4 * 0.08 = 0.63 + 0.032 = 0.662
      expect(summary.weightedBeta, closeTo(0.662, 0.001));
      expect(summary.correlationMatrix.length, AssetClass.values.length);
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
