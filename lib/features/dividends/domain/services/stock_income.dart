import '../../../portfolio/domain/entities/portfolio_enums.dart';
import '../../../portfolio/domain/entities/portfolio_transaction_entity.dart';

Iterable<Map> _rows(Object? data) =>
    data is List ? data.whereType<Map>() : const [];

String? _date(Object? raw, DateTime now) {
  if (raw is! String || raw.length != 10) return null;
  final d = DateTime.tryParse(raw);
  if (d == null ||
      d.toIso8601String().substring(0, 10) != raw ||
      d.isAfter(DateTime(now.year, now.month, now.day))) {
    return null;
  }
  return raw;
}

List<PortfolioTransactionEntity> withStockPayments(
  List<PortfolioTransactionEntity> ledger,
  Map? data,
  Map? book,
  DateTime now,
) {
  if (data?['managementOnly'] != true || ledger.isEmpty) return ledger;
  final symbols = {
    for (final t in ledger)
      if (t.assetClass == AssetClass.stocksEua &&
          t.type == TransactionType.compra)
        t.ticker?.toUpperCase(),
  };
  final seen = {
    for (final t in ledger)
      if (t.type.isIncome || t.group == TransactionGroup.renda)
        (t.ticker?.toUpperCase(), t.date),
    for (final r in _rows(book?['rights']))
      if (r['status'] != 'missing_fx') (r['ticker'], r['paymentDate']),
  };
  final result = [...ledger];
  for (final p in _rows(data?['stockPayments'])) {
    final ticker = p['ticker'], net = p['netBrl'];
    final day = _date(p['date'], now);
    if (ticker is! String ||
        !symbols.contains(ticker) ||
        day == null ||
        net is! num ||
        !net.isFinite ||
        net <= 0 ||
        !seen.add((ticker, day))) {
      continue;
    }
    final date = DateTime.parse(day);
    result.add(
      PortfolioTransactionEntity(
        id: 'ref-stock:$ticker:$day',
        ownerId: ledger.first.ownerId,
        date: day,
        group: TransactionGroup.renda,
        type: TransactionType.dividendo,
        ticker: ticker,
        assetClass: AssetClass.stocksEua,
        totalBrl: net.toDouble(),
        feesBrl: 0,
        status: 'Pago',
        notes: 'Investidor10 · líquido de referência em reais',
        createdAt: date,
        updatedAt: date,
      ),
    );
  }
  return result;
}

typedef StockGross = ({String ticker, String day, double usd, double? brl});

List<StockGross> stockGross(Map? data, int year, DateTime now) {
  if (data?['managementOnly'] != true) return [];
  final rates = {
    for (final c in _rows(data?['contributions']))
      if (c['fxRate'] case final num rate when rate.isFinite && rate > 0)
        (c['ticker'], c['pay']): rate.toDouble(),
  };
  final seen = <(String, String, String)>{};
  final rows = <StockGross>[];
  for (final e in _rows(data?['evidence'])) {
    if (e['currency'] != 'USD' || e['status'] != 'estimated') continue;
    final day = _date(e['pay'], now), ex = _date(e['eligibilityDay'], now);
    final ticker = e['ticker'], gross = e['estimatedGross'];
    if (day == null ||
        ex == null ||
        ex.compareTo(day) > 0 ||
        !day.startsWith('$year-') ||
        ticker is! String ||
        ticker.isEmpty ||
        gross is! num ||
        !gross.isFinite ||
        gross <= 0 ||
        !seen.add((ticker, day, ex))) {
      continue;
    }
    rows.add((
      ticker: ticker,
      day: day,
      usd: gross.toDouble(),
      brl: rates[(ticker, day)] == null
          ? null
          : gross.toDouble() * rates[(ticker, day)]!,
    ));
  }
  return rows..sort((a, b) => b.day.compareTo(a.day));
}
