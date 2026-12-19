import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = PortfolioValuationService();
  final now = DateTime.utc(2026, 12, 18);

  PortfolioAssetEntity makeStock({
    String ticker = 'ITUB4',
    double qty = 100,
    double avgPrice = 30.0,
    double currentPrice = 30.0,
  }) {
    return PortfolioAssetEntity(
      id: 'asset_$ticker',
      ownerId: 'uid_1',
      ticker: ticker,
      name: ticker,
      assetClass: AssetClass.acoesBr,
      sector: 'Financeiro',
      currency: CurrencyCode.brl,
      quantity: qty,
      avgPrice: avgPrice,
      currentPrice: currentPrice,
      fxRate: 1.0,
      balanceBrl: qty * currentPrice,
      investedBrl: qty * avgPrice,
      dy12m: 7.0,
      createdAt: now,
      updatedAt: now,
    );
  }

  group('PortfolioValuationService', () {
    test('Compra updates weighted avgPrice from 30.00 to 35.00 and weights sum to 100%', () {
      final existing = makeStock(qty: 100, avgPrice: 30.0, currentPrice: 40.0);
      final updated = service.applyPositionUpdate(
        existing: existing,
        type: TransactionType.compra,
        quantity: 100,
        unitPrice: 40.0,
        totalBrl: 4000.0,
        timestamp: now,
      );

      expect(updated, isNotNull);
      expect(updated!.quantity, closeTo(200.0, 0.01));
      expect(updated.avgPrice, closeTo(35.0, 0.01));
      expect(updated.investedBrl, closeTo(7000.0, 0.01));

      final other = makeStock(
        ticker: 'WEGE3',
        qty: 50,
        avgPrice: 40.0,
        currentPrice: 40.0,
      );
      final reweighted = service.recalculateWeights([updated, other]);
      final sumWeight =
          reweighted.fold<double>(0.0, (sum, a) => sum + a.weightPct);
      expect(sumWeight, closeTo(100.0, 0.01));
    });

    test('applyLiveQuotes updates listed assets while preserving Previdência / Outros untouched', () {
      final stock = makeStock(
        ticker: 'ITUB4',
        qty: 100,
        avgPrice: 30.0,
        currentPrice: 30.0,
      );
      final prev = PortfolioAssetEntity(
        id: 'asset_VGBL',
        ownerId: 'uid_1',
        ticker: 'VGBL',
        name: 'Previdência VGBL',
        assetClass: AssetClass.previdenciaOutros,
        sector: 'Previdência',
        currency: CurrencyCode.brl,
        quantity: 1,
        avgPrice: 10000.0,
        currentPrice: 11129.25,
        fxRate: 1.0,
        balanceBrl: 11129.25,
        investedBrl: 10000.0,
        yieldCurve: const YieldCurveConfig(
          curveType: YieldCurveType.ipcaPlus,
          rateValue: 6.5,
        ),
        createdAt: now,
        updatedAt: now,
      );

      final updated = service.applyLiveQuotes(
        assets: [stock, prev],
        quotes: const {
          'ITUB4': QuoteUpdateInput(price: 40.0, changePct: 2.5),
          'VGBL': QuoteUpdateInput(price: 1.0, changePct: -99.0),
        },
      );

      final updatedStock = updated.firstWhere((a) => a.ticker == 'ITUB4');
      final updatedPrev = updated.firstWhere((a) => a.ticker == 'VGBL');

      expect(updatedStock.currentPrice, closeTo(40.0, 0.01));
      expect(updatedStock.balanceBrl, closeTo(4000.0, 0.01));
      expect(updatedStock.priceChangePct, closeTo(2.5, 0.01));

      // Custom-curve asset MUST remain untouched!
      expect(updatedPrev.currentPrice, closeTo(11129.25, 0.01));
      expect(updatedPrev.balanceBrl, closeTo(11129.25, 0.01));

      final summary = service.computeSummary(PortfolioSnapshot(assets: updated));
      expect(summary.totalBalanceBrl, closeTo(15129.25, 0.01));
      expect(summary.totalInvestedBrl, closeTo(13000.0, 0.01));
      expect(summary.totalProfitBrl, closeTo(2129.25, 0.01));
    });
  });
}
