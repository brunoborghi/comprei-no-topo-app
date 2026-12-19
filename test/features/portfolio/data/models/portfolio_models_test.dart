import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/features/market_news/data/models/live_quote_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/custom_product_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_asset_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_transaction_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Firestore Contract Models (firestore-contract.json)', () {
    test('PortfolioAssetModel parses Firestore document and enforces limits', () {
      final model = PortfolioAssetModel.fromFirestore(
        {
          'ownerId': 'uid_1',
          'ticker': 'ITUB4',
          'name': 'Itaú Unibanco PN',
          'assetClass': 'Ações BR',
          'sector': 'Financeiro',
          'currency': 'BRL',
          'quantity': 100,
          'avgPrice': 30.5,
          'currentPrice': 35.0,
          'fxRate': 1,
          'balanceBrl': 3500,
          'investedBrl': 3050,
          'dy12m': 7.5,
          'sparkline': [31, 32, 35],
          'yieldCurve': {'curveType': 'ipca_plus', 'rateValue': 6.5},
          'createdAt': Timestamp.fromDate(DateTime.utc(2026, 1, 1)),
          'updatedAt': Timestamp.fromDate(DateTime.utc(2026, 12, 1)),
        },
        documentId: 'asset_ITUB4',
      );

      final entity = model.toEntity();
      expect(entity.ticker, 'ITUB4');
      expect(entity.assetClass, AssetClass.acoesBr);
      expect(entity.yieldCurve?.curveType, YieldCurveType.ipcaPlus);

      final createMap = model.toFirestore(isCreate: true);
      expect(createMap['createdAt'], isA<FieldValue>());
      expect(createMap['updatedAt'], isA<FieldValue>());
    });

    test('PortfolioTransactionModel parses legacy documents with minimal fields', () {
      final model = PortfolioTransactionModel.fromFirestore(
        const {
          'ownerId': 'uid_1',
          'date': '2026-08-10',
          'type': 'Dividendo',
          'assetClass': 'Ações BR',
          'totalBrl': 125.5,
        },
        documentId: 'tx_1',
      );

      final entity = model.toEntity();
      expect(entity.group, TransactionGroup.renda);
      expect(entity.type, TransactionType.dividendo);
      expect(entity.totalBrl, closeTo(125.5, 0.01));
    });

    test('CustomProductModel clamps rateValue between 0 and 500', () {
      final model = CustomProductModel.fromFirestore(
        const {
          'ownerId': 'uid_1',
          'code': 'VGBL-1',
          'name': 'Previdência Top',
          'category': 'VGBL',
          'institution': 'BTG',
          'curveType': 'pct_cdi',
          'rateValue': 999.0,
        },
        documentId: 'prod_1',
      );

      expect(model.rateValue, 500.0);
      expect(model.toEntity().curveType, YieldCurveType.pctCdi);
    });
  });

  group('OpenAPI Market Models (openapi.yaml)', () {
    test('LiveQuoteModel & MarketSearchItemModel parse valid JSON', () {
      final quote = LiveQuoteModel.fromJson(const {
        'ticker': 'ITUB4',
        'price': 36.2,
        'changePct': 1.45,
        'currency': 'BRL',
        'source': 'brapi',
        'updatedAt': '2026-12-18T13:00:00Z',
      }).toEntity();

      expect(quote.ticker, 'ITUB4');
      expect(quote.price, closeTo(36.2, 0.01));
      expect(quote.source, 'brapi');

      final item = MarketSearchItemModel.fromJson(const {
        'symbol': 'WEGE3.SA',
        'displayTicker': 'WEGE3',
        'name': 'WEG S.A.',
        'exchange': 'B3',
        'quoteType': 'EQUITY',
      }).toEntity();

      expect(item.displayTicker, 'WEGE3');
      expect(item.exchange, 'B3');
    });
  });
}
