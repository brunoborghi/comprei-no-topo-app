import '../../../portfolio/domain/entities/portfolio_enums.dart';
import '../../../portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'stock_income.dart';

enum PaymentResult {
  matched('Conferem'),
  included('Incluídos pela referência'),
  outside('Fora do recorte do resumo'),
  different('Valores diferentes'),
  wallet('Só na carteira'),
  nearby('Datas próximas'),
  review('Revisar evento');

  const PaymentResult(this.label);
  final String label;
  bool get added => this == included || this == outside;
  bool get pending => this != matched && !added;
}

typedef PaymentLine = ({
  String ticker,
  String day,
  double? wallet,
  double? reference,
  PaymentResult result,
  bool dated,
  int count,
});
typedef PaymentReport = ({
  List<PortfolioTransactionEntity> ledger,
  List<PaymentLine> lines,
  String through,
});
typedef _Key = (String, String);

bool _valid(String day) =>
    day.length == 10 &&
    DateTime.tryParse(day)?.toIso8601String().substring(0, 10) == day;

PaymentReport reconcileIncome(
  List<PortfolioTransactionEntity> ledger,
  Map? data,
  Map? book,
  DateTime now, {
  String? truncatedAt,
}) {
  final history = data?['paymentHistory'];
  if (data?['managementOnly'] != true ||
      history is! Map ||
      history['days'] is! List ||
      history['symbols'] is! List ||
      ledger.isEmpty) {
    return (
      ledger: withStockPayments(ledger, data, book, now),
      lines: <PaymentLine>[],
      through: '',
    );
  }
  final from = history['from'].toString(),
      through = history['through'].toString();
  if (!_valid(from) || !_valid(through) || from.compareTo(through) > 0) {
    return (ledger: ledger, lines: <PaymentLine>[], through: '');
  }
  final today = now.toIso8601String().substring(0, 10);
  bool covered(String d) =>
      _valid(d) &&
      d.compareTo(from) >= 0 &&
      d.compareTo(through) <= 0 &&
      d.compareTo(today) <= 0;
  final scope = (history['symbols'] as List).whereType<String>().toSet();
  final classes = <String, AssetClass>{};
  final ambiguous = <String>{};
  final wallet = <_Key, int>{};
  final blocked = <_Key>{};
  for (final t in ledger) {
    final symbol = t.ticker?.trim().toUpperCase();
    if (symbol == null || !scope.contains(symbol)) continue;
    if (t.type == TransactionType.compra) {
      if (classes.putIfAbsent(symbol, () => t.assetClass) != t.assetClass) {
        ambiguous.add(symbol);
      }
    }
    if (!t.type.isIncome && t.group != TransactionGroup.renda) continue;
    final k = (symbol, t.date);
    if (!['Pago', 'Confirmado'].contains(t.status) || !t.totalBrl.isFinite) {
      blocked.add(k);
      continue;
    }
    if (_valid(t.date)) {
      wallet.update(
        k,
        (n) => n + (t.totalBrl * 100).round(),
        ifAbsent: () => (t.totalBrl * 100).round(),
      );
    }
  }
  if (book?['rights'] case final List rights) {
    for (final r in rights.whereType<Map>()) {
      if ([
        'ignored',
        'review',
        'upcoming',
        'linked',
        if (truncatedAt == null ||
            r['paymentDate'].toString().compareTo(truncatedAt) > 0)
          'paid',
      ].contains(r['status'])) {
        blocked.add((r['ticker'].toString(), r['paymentDate'].toString()));
      }
    }
  }
  final refs = <_Key, Map>{};
  for (final p in (history['days'] as List).whereType<Map>()) {
    final k = (p['ticker'].toString(), p['date'].toString());
    if (!scope.contains(k.$1) || !covered(k.$2) || p['netBrl'] is! num) {
      continue;
    }
    final n = p['netBrl'] as num;
    if (!n.isFinite || n <= 0) continue;
    if (refs.containsKey(k)) blocked.add(k);
    refs[k] = p;
  }
  final rows = <PaymentLine>[], result = [...ledger];
  final unmatched = wallet.keys.where((k) => !refs.containsKey(k)).toList();
  for (final k in {...refs.keys, ...wallet.keys.where((k) => covered(k.$2))}) {
    final (ticker, day) = k;
    final w = wallet[k], p = refs[k], asset = classes[ticker];
    final ref = p == null ? null : ((p['netBrl'] as num) * 100).round();
    final date = DateTime.parse(day);
    final PaymentResult status;
    if (ref == null) {
      status = PaymentResult.wallet;
    } else if (p?['blocked'] != false || ambiguous.contains(ticker)) {
      status = PaymentResult.review;
    } else if (w != null) {
      status = (ref - w).abs() <= 1
          ? PaymentResult.matched
          : PaymentResult.different;
    } else if (asset == null || blocked.contains(k)) {
      status = PaymentResult.review;
    } else if (unmatched.any((other) {
      if (other.$1 != ticker) return false;
      final days = date.difference(DateTime.parse(other.$2)).inDays.abs();
      return days <= 7 || days <= 31 && (wallet[other]! - ref).abs() <= 1;
    })) {
      status = PaymentResult.nearby;
    } else {
      status = truncatedAt != null && day.compareTo(truncatedAt) <= 0
          ? PaymentResult.outside
          : PaymentResult.included;
      final prefix = asset == AssetClass.stocksEua ? 'ref-stock' : 'ref-income';
      result.add(
        PortfolioTransactionEntity(
          id: '$prefix:$ticker:$day',
          ownerId: ledger.first.ownerId,
          date: day,
          group: TransactionGroup.renda,
          type: asset == AssetClass.fiis
              ? TransactionType.rendimento
              : TransactionType.dividendo,
          ticker: ticker,
          assetClass: asset,
          totalBrl: ref / 100,
          feesBrl: 0,
          status: 'Pago',
          notes: 'Investidor10 · líquido gerencial por ativo e dia',
          createdAt: date,
          updatedAt: date,
        ),
      );
    }
    rows.add((
      ticker: ticker,
      day: day,
      wallet: w == null ? null : w / 100,
      reference: ref == null ? null : ref / 100,
      result: status,
      dated: p?['dated'] == true,
      count: p?['count'] is int ? p!['count'] as int : 0,
    ));
  }
  rows.sort((a, b) => b.day.compareTo(a.day));
  return (ledger: result, lines: rows, through: through);
}
