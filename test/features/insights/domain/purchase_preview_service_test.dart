import 'package:comprei_no_topo_app/features/insights/domain/entities/purchase_preview.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/purchase_preview_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:flutter_test/flutter_test.dart';

final _day = DateTime(2026, 12, 1);

PortfolioAssetEntity _asset(
  String ticker,
  AssetClass assetClass, {
  required double quantity,
  required double price,
  double? average,
  double? invested,
  double fx = 1,
  double? dy,
  Map<String, dynamic>? pricing,
}) => PortfolioAssetEntity(
  id: ticker,
  ownerId: 'teste',
  ticker: ticker,
  name: ticker,
  assetClass: assetClass,
  sector: '',
  currency: fx == 1 ? CurrencyCode.brl : CurrencyCode.usd,
  quantity: quantity,
  avgPrice: average ?? price,
  currentPrice: price,
  fxRate: fx,
  balanceBrl: quantity * price * fx,
  investedBrl: invested ?? quantity * (average ?? price) * fx,
  dy12m: dy,
  pricing: pricing,
  createdAt: _day,
  updatedAt: _day,
);

/// R$ 10.000: HGLG11 com 8%, WEGE3 com 20%, AAPL com 10% e o resto em Tesouro.
final _assets = [
  _asset(
    'HGLG11',
    AssetClass.fiis,
    quantity: 8,
    price: 100,
    average: 90,
    dy: 12,
  ),
  _asset('WEGE3', AssetClass.acoesBr, quantity: 50, price: 40),
  _asset(
    'AAPL',
    AssetClass.stocksEua,
    quantity: 1,
    price: 200,
    average: 150,
    invested: 720,
    fx: 5,
  ),
  _asset('IPCA2035', AssetClass.tesouro, quantity: 1, price: 6200),
];

PurchasePreview? _preview(
  String ticker,
  AssetClass assetClass, {
  required double quantity,
  required double priceBrl,
  double? price,
  CurrencyCode currency = CurrencyCode.brl,
  ({double price, String currency})? high,
  List<PortfolioAssetEntity>? assets,
  Map<AssetClass, double> targets = const {AssetClass.fiis: 20},
}) {
  final snapshot = PortfolioSnapshot(
    assets: assets ?? _assets,
    classTargets: targets,
  );
  return const PurchasePreviewService().preview(
    snapshot,
    const PortfolioValuationService().computeSummary(snapshot),
    (
      ticker: ticker,
      assetClass: assetClass,
      quantity: quantity,
      priceBrl: priceBrl,
      price: price ?? priceBrl,
      currency: currency,
    ),
    high52w: high,
  );
}

void main() {
  test('peso do ativo e da classe somam a compra ao saldo e ao total', () {
    final result = _preview(
      'hglg11',
      AssetClass.fiis,
      quantity: 10,
      priceBrl: 100,
    )!;
    expect(result.ticker, 'HGLG11');
    expect(result.assetWeightPct.before, closeTo(8, 1e-9));
    expect(result.assetWeightPct.after, closeTo(1800 / 11000 * 100, 1e-9));
    expect(result.className, 'FIIs');
    expect(result.classWeightPct!.before, closeTo(8, 1e-9));
    expect(result.classWeightPct!.after, closeTo(1800 / 11000 * 100, 1e-9));
    expect(result.classTargetPct, 20);
  });

  test('classe sem meta não mostra meta zero', () {
    final result = _preview(
      'WEGE3',
      AssetClass.acoesBr,
      quantity: 1,
      priceBrl: 40,
      targets: const {AssetClass.acoesBr: 0},
    )!;
    expect(result.classTargetPct, isNull);
  });

  test('a meta sugerida não é da pessoa', () {
    final result = _preview(
      'HGLG11',
      AssetClass.fiis,
      quantity: 1,
      priceBrl: 100,
      targets: PortfolioSnapshot.defaultClassTargets,
    )!;
    expect(result.classWeightPct, isNotNull);
    expect(result.classTargetPct, isNull);
  });

  test('preço médio é a média ponderada', () {
    final result = _preview(
      'HGLG11',
      AssetClass.fiis,
      quantity: 2,
      priceBrl: 110,
    )!;
    expect(result.averagePriceBrl!.before, 90);
    expect(result.averagePriceBrl!.after, closeTo(94, 1e-9));
  });

  test('Magic Number: 100 cotas a 12% ao ano, e para em 100%', () {
    PurchasePreview buy(double quantity) =>
        _preview('HGLG11', AssetClass.fiis, quantity: quantity, priceBrl: 100)!;
    expect(buy(10).magicNumberPct, (before: 8, after: 18));
    expect(buy(91.5).magicNumberPct!.after, 99);
    expect(buy(200).magicNumberPct!.after, 100);
  });

  test('sem rendimento não há Magic Number', () {
    final result = _preview(
      'WEGE3',
      AssetClass.acoesBr,
      quantity: 1,
      priceBrl: 40,
    )!;
    expect(result.magicNumberPct, isNull);
  });

  test('primeira compra: peso a partir de 0% e só o preço depois', () {
    final result = _preview(
      'ITUB4',
      AssetClass.acoesBr,
      quantity: 10,
      priceBrl: 36,
    )!;
    expect(result.assetWeightPct.before, 0);
    expect(result.assetWeightPct.after, closeTo(360 / 10360 * 100, 1e-9));
    expect(result.averagePriceBrl, (before: null, after: 36));
    expect(result.magicNumberPct, isNull);
  });

  test('carteira vazia vai de 0% a 100%', () {
    final result = _preview(
      'ITUB4',
      AssetClass.acoesBr,
      quantity: 10,
      priceBrl: 36,
      assets: const [],
    )!;
    expect(result.assetWeightPct, (before: 0, after: 100));
    expect(result.classWeightPct, (before: 0, after: 100));
  });

  test('posição encerrada conta como primeira compra', () {
    final result = _preview(
      'WEGE3',
      AssetClass.acoesBr,
      quantity: 10,
      priceBrl: 36,
      assets: [
        _asset('WEGE3', AssetClass.acoesBr, quantity: 0, price: 40),
        _assets.first,
      ],
    )!;
    expect(result.averagePriceBrl, (before: null, after: 36));
  });

  test('compra em dólar: peso e médio em reais, máxima em dólar', () {
    final result = _preview(
      'AAPL',
      AssetClass.stocksEua,
      quantity: 1,
      priceBrl: 1000,
      price: 190,
      currency: CurrencyCode.usd,
      high: (price: 200, currency: 'USD'),
    )!;
    expect(result.assetWeightPct.before, closeTo(10, 1e-9));
    expect(result.assetWeightPct.after, closeTo(2000 / 11000 * 100, 1e-9));
    // O custo em reais é o da carteira, e não o médio em dólar.
    expect(result.averagePriceBrl!.before, 720);
    expect(result.averagePriceBrl!.after, closeTo(860, 1e-9));
    expect(result.belowHighPct, closeTo(5, 1e-9));
    expect(result.nearHigh, isTrue);
  });

  test('máxima em outra moeda, ausente ou inválida não vira linha', () {
    for (final high in <({double price, String currency})?>[
      null,
      (price: 50, currency: 'USD'),
      (price: 0, currency: 'BRL'),
      (price: double.nan, currency: 'BRL'),
    ]) {
      final result = _preview(
        'WEGE3',
        AssetClass.acoesBr,
        quantity: 1,
        priceBrl: 48,
        high: high,
      )!;
      expect(result.belowHighPct, isNull);
      expect(result.nearHigh, isFalse);
    }
  });

  test('marca da máxima: 5% conta, acima de 5% não, e acima dela conta', () {
    for (final (price, near) in [
      (95.0, true),
      (94.9, false),
      (97.0, true),
      (104.0, true),
    ]) {
      final result = _preview(
        'WEGE3',
        AssetClass.acoesBr,
        quantity: 1,
        priceBrl: price,
        high: (price: 100, currency: 'BRL'),
      )!;
      expect(result.belowHighPct, closeTo(100 - price, 1e-9));
      expect(result.nearHigh, near, reason: '$price');
    }
  });

  group('marca do peso', () {
    // R$ 900 em outro ativo: com R$ 300 em WEGE3, o peso é 25%.
    List<PortfolioAssetEntity> book(double held) => [
      _asset('WEGE3', AssetClass.acoesBr, quantity: 1, price: held),
      _asset('OUTRO', AssetClass.tesouro, quantity: 1, price: 900),
    ];
    bool crosses(double held, double bought) => _preview(
      'WEGE3',
      AssetClass.acoesBr,
      quantity: 1,
      priceBrl: bought,
      assets: book(held),
    )!.crossesWeightLimit;

    test('chegar a 25% conta', () => expect(crosses(200, 100), isTrue));
    test('ficar abaixo não', () => expect(crosses(200, 99), isFalse));
    test('já estar em 25% não', () => expect(crosses(300, 100), isFalse));
  });

  test('saldo desconhecido do próprio ativo não vira 0%', () {
    final result = _preview(
      'WEGE3',
      AssetClass.acoesBr,
      quantity: 1,
      priceBrl: 40,
      assets: [
        _asset(
          'WEGE3',
          AssetClass.acoesBr,
          quantity: 5,
          price: 0,
          pricing: const {'valueBrl': null, 'costBrl': 200},
        ),
      ],
    );
    expect(result, isNull);
  });

  test('custo desconhecido tira só a linha do preço médio', () {
    final result = _preview(
      'WEGE3',
      AssetClass.acoesBr,
      quantity: 1,
      priceBrl: 40,
      assets: [
        _asset(
          'WEGE3',
          AssetClass.acoesBr,
          quantity: 5,
          price: 40,
          pricing: const {'valueBrl': 200, 'costBrl': null},
        ),
      ],
    )!;
    expect(result.averagePriceBrl, isNull);
    expect(result.assetWeightPct.before, 100);
  });

  test('só ativo listado, com quantidade e preço', () {
    for (final assetClass in const [
      AssetClass.tesouro,
      AssetClass.rendaFixa,
      AssetClass.previdenciaOutros,
    ]) {
      expect(_preview('X', assetClass, quantity: 1, priceBrl: 10), isNull);
    }
    PurchasePreview? buy(String ticker, double quantity, double price) =>
        _preview(
          ticker,
          AssetClass.acoesBr,
          quantity: quantity,
          priceBrl: price,
        );
    expect(buy('WEGE3', 0, 10), isNull);
    expect(buy('WEGE3', 1, 0), isNull);
    expect(buy('WEGE3', double.infinity, 10), isNull);
    expect(buy(' ', 1, 10), isNull);
  });
}
