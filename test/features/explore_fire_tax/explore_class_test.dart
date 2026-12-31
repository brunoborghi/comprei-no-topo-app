import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_listings.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (raw, quoteType, currency, expected, dollar) in const [
    ('ETFs', 'ETF', 'BRL', AssetClass.etfs, false),
    ('BDRs', 'BDR', 'BRL', AssetClass.bdrs, false),
    ('Cripto', 'CRYPTOCURRENCY', 'USD', AssetClass.cripto, true),
    // A classe da API vale mesmo com o preço em dólar.
    ('ETFs', 'ETF', 'USD', AssetClass.etfs, true),
    ('FIIs', 'FII', 'BRL', AssetClass.fiis, false),
    ('Stocks EUA', 'EQUITY', 'USD', AssetClass.stocksEua, true),
    // Sem classe, decide a moeda.
    ('', 'EQUITY', 'USD', AssetClass.stocksEua, true),
    ('', 'EQUITY', 'BRL', AssetClass.acoesBr, false),
    ('', 'CRYPTOCURRENCY', 'USD', AssetClass.cripto, true),
  ]) {
    test('catálogo com "$raw" em $currency vira ${expected.label}', () {
      final item = ExploreListings.fromCatalog(
        MarketSearchItemEntity(
          symbol: 'TEST11',
          displayTicker: 'TEST11',
          name: 'Teste',
          exchange: 'B3',
          quoteType: quoteType,
          assetClass: raw,
          currency: currency,
          price: 10,
        ),
        DateTime.utc(2026, 12, 31),
      );
      expect((item.assetClass, item.inDollar), (expected, dollar));
    });
  }
}
