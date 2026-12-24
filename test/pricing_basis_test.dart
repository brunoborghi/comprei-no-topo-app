import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_asset_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Saldo manual zero atravessa cache e não recebe cotação', () {
    final model = PortfolioAssetModel.fromJson({
      'ticker': 'CDB-A',
      'assetClass': 'Renda Fixa',
      'manualBalanceBrl': 0,
      'pricing': {
        'method': 'manual',
        'version': 1,
        'valueBrl': 0,
        'costBrl': 1000,
        'asOf': '2025-05-02',
      },
    });
    final asset = PortfolioAssetModel.fromJson(model.toJson()).toEntity();
    expect(asset.hasPricingGap, false);
    expect(asset.pricingLabel, contains('Saldo informado'));
    expect(asset.pricingLabel, 'Saldo informado · 02/05/2025 · BRL');
    expect(asset.manualBalanceBrl, 0);
    expect(
      const PortfolioValuationService()
          .applyLiveQuotes(
            assets: [asset],
            quotes: const {'CDB-A': QuoteUpdateInput(price: 100)},
          )
          .single
          .currentPrice,
      0,
    );
  });
  test('PU ausente é diferente de saldo observado zero', () {
    final asset = PortfolioAssetModel.fromJson({
      'ticker': 'TESOURO',
      'assetClass': 'Tesouro',
      'investedBrl': 1000,
      'pricing': {
        'method': 'redemption',
        'version': 0,
        'valueBrl': null,
        'costBrl': 1000,
        'reason': 'missing_pu',
      },
    }).toEntity();
    expect(asset.hasPricingGap, true);
    expect(asset.pricingLabel, contains('PU indisponível'));
  });
}
