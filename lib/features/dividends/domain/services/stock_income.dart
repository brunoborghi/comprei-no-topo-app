import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';

import '../../../portfolio/domain/entities/portfolio_enums.dart';
import '../../../portfolio/domain/entities/portfolio_transaction_entity.dart';

String? _date(String? raw, DateTime now) {
  if (raw == null || raw.length != 10) return null;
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
  IncomeEvidence? data,
  IncomeBook? book,
  DateTime now,
) {
  if (data == null || data.managementOnly != true || ledger.isEmpty) {
    return ledger;
  }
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
    for (final r in book?.rights ?? const <IncomeRight>[])
      if (r.status != 'missing_fx') (r.ticker, r.paymentDate),
  };
  final result = [...ledger];
  for (final p in data.stockPayments) {
    final ticker = p.ticker, net = p.netBrl;
    final day = _date(p.date, now);
    if (ticker == null ||
        !symbols.contains(ticker) ||
        day == null ||
        net == null ||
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

List<StockGross> stockGross(IncomeEvidence? data, int year, DateTime now) {
  if (data == null || data.managementOnly != true) return [];
  final rates = {
    for (final c in data.contributions)
      if (c.fxRate case final num rate when rate.isFinite && rate > 0)
        (c.ticker, c.pay): rate.toDouble(),
  };
  final seen = <(String, String, String)>{};
  final rows = <StockGross>[];
  for (final e in data.evidence) {
    if (e.currency != 'USD' || e.status != 'estimated') continue;
    final day = _date(e.pay, now), ex = _date(e.eligibilityDay, now);
    final ticker = e.ticker, gross = e.estimatedGross;
    if (day == null ||
        ex == null ||
        ex.compareTo(day) > 0 ||
        !day.startsWith('$year-') ||
        ticker == null ||
        ticker.isEmpty ||
        gross == null ||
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

final class StockIncomeSummary {
  const StockIncomeSummary._(
    this.year,
    this.paid,
    this.gross,
    this.net,
    this.usd,
  );
  final int year;
  final List<PortfolioTransactionEntity> paid;
  final List<StockGross> gross;
  final double net, usd;

  static StockIncomeSummary? calculate(
    List<PortfolioTransactionEntity> ledger,
    IncomeEvidence? data,
    int year,
    DateTime now,
  ) {
    if (!ledger.any((t) => t.assetClass == AssetClass.stocksEua)) return null;
    final gross = stockGross(data, year, now);
    final paid =
        ledger
            .where(
              (t) =>
                  t.assetClass == AssetClass.stocksEua &&
                  t.type.isIncome &&
                  t.parsedDate?.year == year &&
                  t.date.compareTo(now.toIso8601String().substring(0, 10)) <=
                      0 &&
                  ['Pago', 'Confirmado'].contains(t.status),
            )
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    final net = paid.fold<double>(0, (v, t) => v + t.totalBrl);
    final usd = gross.fold<double>(0, (v, t) => v + t.usd);
    return StockIncomeSummary._(
      year,
      List.unmodifiable(paid),
      List.unmodifiable(gross),
      net,
      usd,
    );
  }
}
