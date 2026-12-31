import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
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
    Map<String, dynamic>? pricing,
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
      pricing: pricing,
      fxRate: 1.0,
      balanceBrl: qty * currentPrice,
      investedBrl: qty * avgPrice,
      dy12m: 7.0,
      createdAt: now,
      updatedAt: now,
    );
  }

  group('PortfolioValuationService', () {
    test('Cotação atualiza o sentido do pregão sem alterar a avaliação consolidada', () {
      final stock = makeStock(
        pricing: const {'valueBrl': 3000, 'costBrl': 3000},
      ).copyWith(dailyChangePct: 5);
      final updated = service.applyLiveQuotes(
        assets: [stock],
        quotes: const {
          'ITUB4': QuoteUpdateInput(price: 38, changePct: -5, currency: 'BRL'),
        },
      );
      expect(updated.single.currentPrice, 30);
      expect(updated.single.balanceBrl, 3000);
      final summary = service.computeSummary(
        PortfolioSnapshot(assets: updated),
      );
      expect(summary.topGainers, isEmpty);
      expect(summary.topLosers.single.dailyChangePct, -5);
      expect(stock, isNot(stock.copyWith(dailyChangePct: -5)));
    });

    test('Amortização reduz custo e saldo pelo mesmo valor', () {
      final bond = makeStock(
        ticker: 'CDB-TESTE',
        qty: 1,
        avgPrice: 1000,
      ).copyWith(balanceBrl: 1100);
      PortfolioAssetEntity? apply(double total) => service.applyPositionUpdate(
        existing: bond,
        type: TransactionType.fromContract('Amortização'),
        quantity: 0,
        unitPrice: 0,
        totalBrl: total,
        timestamp: now,
      );
      final next = apply(400)!;
      expect(next.quantity, 1);
      expect(next.investedBrl, closeTo(600, 0.01));
      expect(next.balanceBrl, closeTo(700, 0.01));
      expect(
        next.balanceBrl - next.investedBrl,
        closeTo(bond.balanceBrl - bond.investedBrl, 0.01),
      );
      expect(apply(1000)!.investedBrl, 0);
      expect(apply(1000)!.balanceBrl, closeTo(100, 0.01));
    });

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
      final sumWeight = reweighted.fold<double>(
        0.0,
        (sum, a) => sum + a.weightPct,
      );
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
          cdiReferencePct: 11.25,
          ipcaReferencePct: 4.5,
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
      expect(updatedPrev.priceChangePct, 0);
    });

    test('pulse de cotações não altera Tesouro nem Renda Fixa', () {
      final stock = makeStock();
      final tesouro = PortfolioAssetEntity(
        id: 'asset_TD',
        ownerId: 'uid_1',
        ticker: 'TESOURO-IPCA-2029',
        name: 'Tesouro IPCA+',
        assetClass: AssetClass.tesouro,
        sector: 'Tesouro',
        currency: CurrencyCode.brl,
        quantity: 1,
        avgPrice: 3000,
        currentPrice: 3200,
        fxRate: 1.0,
        balanceBrl: 3200,
        investedBrl: 3000,
        createdAt: now,
        updatedAt: now,
      );
      final rendaFixa = PortfolioAssetEntity(
        id: 'asset_CDB',
        ownerId: 'uid_1',
        ticker: 'CDB-BANCO',
        name: 'CDB',
        assetClass: AssetClass.rendaFixa,
        sector: 'Renda Fixa',
        currency: CurrencyCode.brl,
        quantity: 1,
        avgPrice: 1000,
        currentPrice: 1080,
        fxRate: 1.0,
        balanceBrl: 1080,
        investedBrl: 1000,
        yieldCurve: const YieldCurveConfig(
          curveType: YieldCurveType.pctCdi,
          rateValue: 110,
          cdiReferencePct: 11.25,
          ipcaReferencePct: 4.5,
        ),
        createdAt: now,
        updatedAt: now,
      );

      final updated = service.applyLiveQuotes(
        assets: [stock, tesouro, rendaFixa],
        quotes: const {
          'ITUB4': QuoteUpdateInput(price: 41.0, changePct: 1.8),
          'TESOURO-IPCA-2029': QuoteUpdateInput(price: 1.0, changePct: -50),
          'CDB-BANCO': QuoteUpdateInput(price: 1.0, changePct: -50),
        },
      );

      expect(
        updated.firstWhere((a) => a.ticker == 'ITUB4').priceChangePct,
        1.8,
      );
      expect(
        updated.firstWhere((a) => a.ticker == 'TESOURO-IPCA-2029').currentPrice,
        3200,
      );
      expect(
        updated.firstWhere((a) => a.ticker == 'CDB-BANCO').currentPrice,
        1080,
      );
      expect(
        updated
            .firstWhere((a) => a.ticker == 'TESOURO-IPCA-2029')
            .priceChangePct,
        0,
      );
      expect(
        updated.firstWhere((a) => a.ticker == 'CDB-BANCO').priceChangePct,
        0,
      );
    });

    test('ranks up to 5 daily gainers and 5 daily losers', () {
      final assets = <PortfolioAssetEntity>[
        for (var i = 1; i <= 6; i++)
          makeStock(
            ticker: 'UP$i',
            currentPrice: 10,
          ).copyWith(dailyChangePct: i.toDouble()),
        for (var i = 1; i <= 6; i++)
          makeStock(
            ticker: 'DN$i',
            currentPrice: 10,
          ).copyWith(dailyChangePct: -i.toDouble()),
      ];
      final summary = service.computeSummary(PortfolioSnapshot(assets: assets));
      expect(summary.topGainers.map((a) => a.ticker), [
        'UP6',
        'UP5',
        'UP4',
        'UP3',
        'UP2',
      ]);
      expect(summary.topLosers.map((a) => a.ticker), [
        'DN6',
        'DN5',
        'DN4',
        'DN3',
        'DN2',
      ]);
    });
  });
}
