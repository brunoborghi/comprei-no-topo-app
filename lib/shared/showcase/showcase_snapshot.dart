/// A carteira de exemplo inteira, nas entidades do app: quatro ativos que somam
/// o patrimônio de [showcaseSummary], as compras e os proventos de 2026.
library;

import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_summit_chart.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/wealth_daily.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/shared/showcase/showcase_market.dart';
import 'package:comprei_no_topo_app/shared/showcase/showcase_portfolio.dart';

const _owner = 'exemplo';
const showcaseTreasury = 'Tesouro IPCA+ 2035';

PortfolioTransactionEntity _entry(
  String date,
  TransactionType type,
  String ticker,
  AssetClass assetClass, {
  double? quantity,
  double? price,
  double? total,
}) => PortfolioTransactionEntity(
  id: '$date-$ticker-${type.name}',
  ownerId: _owner,
  date: date,
  group: type.defaultGroup,
  type: type,
  ticker: ticker,
  assetClass: assetClass,
  quantity: quantity,
  unitPrice: price,
  totalBrl: total ?? quantity! * price!,
  feesBrl: 0,
  status: 'Confirmada',
  notes: '',
  createdAt: showcaseNow,
  updatedAt: showcaseNow,
);

/// As compras dos ativos de bolsa. A de agosto de 2026 foi perto da máxima.
final showcasePurchases = List<PortfolioTransactionEntity>.unmodifiable([
  for (final (date, ticker, assetClass, quantity, price) in const [
    ('2026-08-19', 'TOPO3', AssetClass.acoesBr, 695.0, 41.90),
    ('2026-04-09', 'CUME11', AssetClass.fiis, 363.0, 101.30),
    ('2026-02-11', 'TRVS34', AssetClass.bdrs, 348.0, 55.70),
    ('2025-08-28', 'TOPO3', AssetClass.acoesBr, 1200.0, 28.70),
    ('2025-06-05', 'TRVS34', AssetClass.bdrs, 500.0, 49.40),
    ('2025-05-14', 'CUME11', AssetClass.fiis, 400.0, 95.00),
    ('2025-03-27', 'TOPO3', AssetClass.acoesBr, 1600.0, 24.10),
  ])
    _entry(
      date,
      TransactionType.compra,
      ticker,
      assetClass,
      quantity: quantity,
      price: price,
    ),
]);

/// Os proventos de 2026, do mais novo ao mais antigo.
final showcaseIncome = List<PortfolioTransactionEntity>.unmodifiable([
  for (var month = 12; month >= 1; month--) ...[
    if (month % 3 == 0)
      _entry(
        '2026-${'$month'.padLeft(2, '0')}-28',
        TransactionType.jcp,
        'TOPO3',
        AssetClass.acoesBr,
        total: 712.40 + month * 15.5,
      ),
    if (month == 5 || month == 11)
      _entry(
        '2026-${'$month'.padLeft(2, '0')}-20',
        TransactionType.dividendo,
        'TRVS34',
        AssetClass.bdrs,
        total: 129.74,
      ),
    _entry(
      '2026-${'$month'.padLeft(2, '0')}-14',
      TransactionType.rendimento,
      'CUME11',
      AssetClass.fiis,
      total: month < 5 ? 303.20 : 578.35 + (month - 5) * 6.1,
    ),
  ],
]);

double _invested(String ticker) => showcasePurchases
    .where((tx) => tx.ticker == ticker)
    .fold(0, (sum, tx) => sum + tx.totalBrl);

double _quantity(String ticker) => showcasePurchases
    .where((tx) => tx.ticker == ticker)
    .fold(0, (sum, tx) => sum + tx.quantity!);

PortfolioAssetEntity _asset({
  required String ticker,
  required String name,
  required AssetClass assetClass,
  required String sector,
  required double quantity,
  required double balance,
  required double invested,
  required double target,
  double? dy,
  double change = 0,
}) => PortfolioAssetEntity(
  id: ticker,
  ownerId: _owner,
  ticker: ticker,
  name: name,
  assetClass: assetClass,
  sector: sector,
  currency: CurrencyCode.brl,
  quantity: quantity,
  avgPrice: invested / quantity,
  currentPrice: balance / quantity,
  fxRate: 1,
  balanceBrl: balance,
  investedBrl: invested,
  priceChangePct: change,
  personalReturnPct: (balance / invested - 1) * 100,
  profitabilityPct: (balance / invested - 1) * 100,
  weightPct: balance / showcaseSummary.totalBalanceBrl * 100,
  targetPct: target,
  dy12m: dy,
  createdAt: showcaseNow,
  updatedAt: showcaseNow,
);

final List<PortfolioAssetEntity> _assets = () {
  final listed = [
    for (final (position, assetClass, sector, target) in [
      (showcasePositions[0], AssetClass.acoesBr, 'Bens industriais', 35.0),
      (showcasePositions[1], AssetClass.fiis, 'Logística', 25.0),
      (showcasePositions[2], AssetClass.bdrs, 'Tecnologia', 15.0),
    ])
      _asset(
        ticker: position.ticker,
        name: position.name,
        assetClass: assetClass,
        sector: sector,
        quantity: _quantity(position.ticker),
        balance: position.balanceBrl,
        invested: _invested(position.ticker),
        target: target,
        dy: position.dyPct,
        change: position.variationPct,
      ),
  ];
  double rest(double total, double Function(PortfolioAssetEntity) read) =>
      listed.fold(total, (left, asset) => left - read(asset));
  return [
    ...listed,
    _asset(
      ticker: showcaseTreasury,
      name: showcaseTreasury,
      assetClass: AssetClass.tesouro,
      sector: 'Título público',
      quantity: 62,
      balance: rest(showcaseSummary.totalBalanceBrl, (a) => a.balanceBrl),
      invested: rest(showcaseSummary.totalInvestedBrl, (a) => a.investedBrl),
      target: 25,
    ),
  ];
}();

final showcaseSnapshot = PortfolioSnapshot(
  revision: 1,
  targetRevision: 1,
  assets: _assets,
  transactions: [...showcaseIncome, ...showcasePurchases],
  classTargets: {
    for (final asset in _assets) asset.assetClass: asset.targetPct,
  },
  consolidatedHistory: [
    for (final point in showcaseMonthlyWealth)
      MonthlyWealthPointEntity(
        month: point.label,
        label: point.label,
        wealthBrl: point.wealth!,
        investedBrl: point.invested!,
      ),
  ],
  totalProfitabilityPct: showcaseOverview.returnPct,
  maxDrawdown: MaxDrawdown(
    pct: -8.6,
    peakDate: DateTime.utc(2026, 8, 31),
    troughDate: DateTime.utc(2026, 10, 27),
  ),
);

/// Os totais, calculados pela conta do app.
final showcaseValuation = const PortfolioValuationService().computeSummary(
  showcaseSnapshot,
);

/// O saldo de TOPO3 mês a mês: a quantidade comprada até ali pelo preço do fim
/// do mês.
final List<WealthPoint> showcasePositionMonths = () {
  final purchases = showcasePurchases.where((tx) => tx.ticker == 'TOPO3');
  return [
    for (var month = 3; month <= 24; month++)
      if (DateTime.utc(2025, month + 1, 0) case final end)
        () {
          final held = purchases.where((tx) => !tx.parsedDate!.isAfter(end));
          return WealthPoint(
            label: CntFormat.month(end),
            date: end,
            wealth:
                held.fold<double>(0, (sum, tx) => sum + tx.quantity!) *
                showcaseMonthlyPrices[month],
            invested: held.fold<double>(0, (sum, tx) => sum + tx.totalBrl),
          );
        }(),
  ];
}();
