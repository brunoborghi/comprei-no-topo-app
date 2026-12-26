import '../../../portfolio/domain/entities/portfolio_enums.dart';
import '../../../portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'stock_income.dart';

enum PaymentResult {
  matched('Conferem'),
  included('Incluídos pela referência'),
  outside('Fora do recorte do resumo'),
  adjusted('Parcelas conciliadas'),
  paired('Datas conciliadas'),
  principal('Amortização fora da renda'),
  different('Valores diferentes'),
  wallet('Só na carteira'),
  nearby('Datas próximas'),
  review('Revisar evento');

  const PaymentResult(this.label);
  final String label;
  bool get added => this == included || this == outside;
  bool get pending =>
      this == different || this == wallet || this == nearby || this == review;
}

typedef PaymentLine = ({
  String ticker,
  String day,
  double? wallet,
  double? reference,
  PaymentResult result,
  bool dated,
  int count,
  List<int> parts,
  String? linkedDay,
  int appliedCents,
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
  Set<String> automaticIds = const {},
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
  final protected = <_Key>{};
  final generated = <_Key, List<PortfolioTransactionEntity>>{};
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
    if (!['Pago', 'Confirmado'].contains(t.status)) {
      protected.add(k);
    }
    if (!['Pago', 'Confirmado'].contains(t.status) || !t.totalBrl.isFinite) {
      blocked.add(k);
      continue;
    }
    if (!automaticIds.contains(t.id)) {
      protected.add(k);
    } else {
      (generated[k] ??= []).add(t);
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
        final key = (r['ticker'].toString(), r['paymentDate'].toString());
        blocked.add(key);
        if (r['status'] != 'paid' || r['overrideId'] != null) {
          protected.add(key);
        }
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
    if (refs.containsKey(k)) {
      blocked.add(k);
      protected.add(k);
    }
    refs[k] = p;
  }
  final rows = <PaymentLine>[], result = [...ledger];
  final unmatched = wallet.keys.where((k) => !refs.containsKey(k)).toList();
  // The same credit can appear on adjacent dates, including as one
  // installment of a larger group. Only pair unique, exact cent amounts.
  final parts = <_Key, List<int>>{};
  for (final e in refs.entries) {
    final p = e.value;
    if (p['installments'] case final List raw) {
      final cents = [
        for (final n in raw.whereType<num>())
          if (n.isFinite && n > 0) (n * 100).round(),
      ];
      if (cents.length == p['count'] &&
          cents.length == raw.length &&
          cents.fold<int>(0, (a, b) => a + b) ==
              ((p['netBrl'] as num) * 100).round()) {
        parts[e.key] = cents;
      }
    }
  }
  bool safe(_Key k) =>
      !protected.contains(k) &&
      !ambiguous.contains(k.$1) &&
      classes.containsKey(k.$1);
  final candidates = <_Key, List<_Key>>{};
  for (final k in parts.keys) {
    if (!safe(k) || refs[k]!['blocked'] != false) continue;
    final multi = parts[k]!.length > 1;
    if (multi &&
        (classes[k.$1] != AssetClass.acoesBr ||
            refs[k]!['dated'] != true ||
            !generated.containsKey(k) ||
            (wallet[k]! - parts[k]!.fold<int>(0, (a, b) => a + b)).abs() <= 1 ||
            unmatched
                    .where(
                      (o) =>
                          o.$1 == k.$1 &&
                          DateTime.parse(o.$2)
                                  .difference(DateTime.parse(k.$2))
                                  .inDays
                                  .abs() <=
                              1,
                    )
                    .length !=
                1)) {
      continue;
    }
    if (!multi && (wallet.containsKey(k) || blocked.contains(k))) continue;
    for (final other in unmatched) {
      if (other.$1 != k.$1 ||
          !covered(other.$2) ||
          !safe(other) ||
          !generated.containsKey(other) ||
          other.$2.substring(0, 7) != k.$2.substring(0, 7) ||
          DateTime.parse(other.$2)
                  .difference(DateTime.parse(k.$2))
                  .inDays
                  .abs() !=
              1 ||
          parts[k]!.where((v) => v == wallet[other]).length != 1) {
        continue;
      }
      (candidates[k] ??= []).add(other);
      (candidates[other] ??= []).add(k);
    }
  }
  final links = {
    for (final e in candidates.entries)
      if (e.value.length == 1 && candidates[e.value.single]!.length == 1)
        e.key: e.value.single,
  };
  for (final k in {...refs.keys, ...wallet.keys.where((k) => covered(k.$2))}) {
    final (ticker, day) = k;
    final w = wallet[k], p = refs[k], asset = classes[ticker];
    final ref = p == null ? null : ((p['netBrl'] as num) * 100).round();
    final date = DateTime.parse(day);
    final PaymentResult status;
    final partner = links[k];
    final installments = parts[k] ?? const <int>[];
    int applied = w ?? 0;
    if (partner != null && (ref == null || installments.length == 1)) {
      status = PaymentResult.paired;
    } else if (ref != null &&
        p?['principal'] == true &&
        w == null &&
        safe(k) &&
        installments.length == 1) {
      status = PaymentResult.principal;
    } else if (ref == null) {
      status = PaymentResult.wallet;
    } else if (p?['blocked'] != false || ambiguous.contains(ticker)) {
      status = PaymentResult.review;
    } else if (w != null &&
        (w - ref).abs() > 1 &&
        asset == AssetClass.acoesBr &&
        safe(k) &&
        generated.containsKey(k) &&
        installments.length > 1 &&
        p?['dated'] == true &&
        (candidates[k] == null || partner != null) &&
        !unmatched.any(
          (o) =>
              o.$1 == ticker &&
              o != partner &&
              date.difference(DateTime.parse(o.$2)).inDays.abs() <= 1,
        )) {
      status = PaymentResult.adjusted;
      applied = ref - (wallet[partner] ?? 0);
      final originals = generated[k]!;
      result.removeWhere((tx) => originals.contains(tx));
      final types = originals.map((t) => t.type).toSet();
      result.add(
        PortfolioTransactionEntity(
          id: 'ref-group:$ticker:$day',
          ownerId: originals.first.ownerId,
          date: day,
          group: TransactionGroup.renda,
          type: types.length == 1 ? types.single : TransactionType.rendimento,
          ticker: ticker,
          assetClass: AssetClass.acoesBr,
          totalBrl: applied / 100,
          feesBrl: 0,
          status: 'Pago',
          notes: 'Investidor10 · líquido agregado para análise gerencial',
          createdAt: date,
          updatedAt: date,
        ),
      );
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
      applied = ref;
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
      parts: installments,
      linkedDay: partner?.$2,
      appliedCents: applied,
      dated: p?['dated'] == true,
      count: p?['count'] is int ? p!['count'] as int : 0,
    ));
  }
  rows.sort((a, b) => b.day.compareTo(a.day));
  return (ledger: result, lines: rows, through: through);
}

/// Pure-domain aggregation for the Investor10 payment reconciliation summary card.
final class PaymentReconciliationSummary {
  const PaymentReconciliationSummary({
    required this.rows,
    required this.counts,
    required this.addedCount,
    required this.addedAmount,
    required this.adjustedCount,
    required this.adjustedDelta,
    required this.pendingCount,
    required this.classifiedCount,
    required this.selectedFilter,
    required this.visibleRows,
  });

  final List<PaymentLine> rows;
  final Map<PaymentResult, int> counts;
  final int addedCount;
  final double addedAmount;
  final int adjustedCount;
  final double adjustedDelta;
  final int pendingCount;
  final int classifiedCount;
  final PaymentResult? selectedFilter;
  final List<PaymentLine> visibleRows;

  factory PaymentReconciliationSummary.compute({
    required List<PaymentLine> lines,
    required int year,
    required bool allHistory,
    required PaymentResult? filter,
  }) {
    final rows = lines
        .where((r) => allHistory || r.day.startsWith('$year-'))
        .toList(growable: false);
    final counts = <PaymentResult, int>{};
    var addedCount = 0;
    var addedAmount = 0.0;
    var adjustedCount = 0;
    var adjustedDelta = 0.0;
    var pendingCount = 0;

    for (final r in rows) {
      counts.update(r.result, (n) => n + 1, ifAbsent: () => 1);
      if (r.result.added) {
        addedCount++;
        addedAmount += r.reference ?? 0;
      }
      if (r.result == PaymentResult.adjusted) {
        adjustedCount++;
        adjustedDelta += r.appliedCents / 100 - (r.wallet ?? 0);
      }
      if (r.result.pending) {
        pendingCount++;
      }
    }

    final matchedCount = counts[PaymentResult.matched] ?? 0;
    final classifiedCount = rows.length - addedCount - pendingCount - matchedCount;
    final selected = counts.containsKey(filter) ? filter : null;
    final visibleRows = rows
        .where((r) => selected == null ? r.result.pending : r.result == selected)
        .toList(growable: false);

    return PaymentReconciliationSummary(
      rows: rows,
      counts: counts,
      addedCount: addedCount,
      addedAmount: addedAmount,
      adjustedCount: adjustedCount,
      adjustedDelta: adjustedDelta,
      pendingCount: pendingCount,
      classifiedCount: classifiedCount,
      selectedFilter: selected,
      visibleRows: visibleRows,
    );
  }
}
