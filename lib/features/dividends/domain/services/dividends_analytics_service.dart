import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:equatable/equatable.dart';

final class MonthlyDividendComparison extends Equatable {
  const MonthlyDividendComparison({
    required this.month,
    required this.currentYearBrl,
    required this.previousYearBrl,
  });

  /// 1 = Jan .. 12 = Dec.
  final int month;
  final double currentYearBrl;
  final double previousYearBrl;

  @override
  List<Object?> get props => [month, currentYearBrl, previousYearBrl];
}

final class DividendPayerRank extends Equatable {
  const DividendPayerRank({
    required this.ticker,
    required this.assetClass,
    required this.totalBrl,
    required this.sharePct,
  });

  final String ticker;
  final AssetClass assetClass;
  final double totalBrl;
  final double sharePct;

  @override
  List<Object?> get props => [ticker, assetClass, totalBrl, sharePct];
}

final class DividendHeatmapRow extends Equatable {
  const DividendHeatmapRow({
    required this.ticker,
    required this.monthlyValues,
    required this.monthlyLevels,
    required this.annualTotalBrl,
  });

  final String ticker;

  /// Length 12 (index 0 = Jan .. index 11 = Dec).
  final List<double> monthlyValues;

  /// Intensity level, from 0 (none) to 5.
  final List<int> monthlyLevels;

  final double annualTotalBrl;

  @override
  List<Object?> get props => [
    ticker,
    monthlyValues,
    monthlyLevels,
    annualTotalBrl,
  ];
}

final class IncomeMonth extends Equatable {
  const IncomeMonth({this.received = const [], this.expected = const []});
  final List<PortfolioTransactionEntity> received, expected;

  double get expectedBrl =>
      expected.fold<double>(0, (sum, tx) => sum + tx.totalBrl);

  @override
  List<Object?> get props => [received, expected];
}

/// Why two years cannot be compared.
enum AnnualComparisonGap { recordsStartLater, partialIncome, noPreviousIncome }

typedef AnnualClassIncome = ({double acoes, double fiis, double stocks});
typedef IncomeShare = ({AssetClass key, double value, double percentage});

final class DividendsSummaryEntity extends Equatable {
  const DividendsSummaryEntity({
    required this.referenceYear,
    required this.total12mBrl,
    required this.monthlyAverageBrl,
    required this.yoyGrowthPct,
    required this.averageDyPct,
    required this.averageYocPct,
    required this.projectedAnnualBrl,
    required this.monthlyComparison,
    required this.topPayers,
    required this.distributionByClass,
    required this.heatmapRows,
    this.incomeMonths = const {},
    this.annualByClass = const {},
    this.announcedByMonth = const [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    this.announcedYearBrl = 0,
    this.compareYear,
    this.comparisonGap,
    this.recordsFrom,
    this.comparedThrough,
    this.availableYears = const [],
  });

  final Map<int, AnnualClassIncome> annualByClass;
  double get receivedYearBrl =>
      monthlyComparison.fold<double>(0, (n, m) => n + m.currentYearBrl);
  double get averagePerMonthBrl => receivedYearBrl / 12;
  double get averagePerDayBrl =>
      receivedYearBrl /
      DateTime.utc(referenceYear + 1)
          .difference(DateTime.utc(referenceYear))
          .inDays;
  int? get bestMonthIndex => monthlyComparison.isEmpty
      ? null
      : monthlyComparison
                .reduce((a, b) => a.currentYearBrl >= b.currentYearBrl ? a : b)
                .month -
            1;

  ({double total, List<IncomeShare> entries}) get classShares {
    final entries =
        distributionByClass.entries.where((e) => e.value > 0).toList()
          ..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold<double>(0, (n, e) => n + e.value);
    return (
      total: total,
      entries: [
        for (final e in entries)
          (key: e.key, value: e.value, percentage: 100 * e.value / total),
      ],
    );
  }

  final int referenceYear;
  final double total12mBrl;
  final double monthlyAverageBrl;

  /// Same calendar interval in both years. Null whenever [comparisonGap] is set.
  final double? yoyGrowthPct;
  final double averageDyPct;
  final double averageYocPct;
  final double projectedAnnualBrl;
  final List<MonthlyDividendComparison> monthlyComparison;
  final List<DividendPayerRank> topPayers;
  final Map<AssetClass, double> distributionByClass;
  final List<DividendHeatmapRow> heatmapRows;

  /// Keyed by payer and one-based month in the selected year.
  final Map<(String, int), IncomeMonth> incomeMonths;

  List<DividendHeatmapRow> get mapRows {
    final paid = heatmapRows.map((row) => row.ticker).toSet();
    return [
      ...heatmapRows,
      for (final ticker
          in incomeMonths.keys.map((key) => key.$1).toSet().difference(paid))
        DividendHeatmapRow(
          ticker: ticker,
          monthlyValues: List.filled(12, 0.0),
          monthlyLevels: List.filled(12, 0),
          annualTotalBrl: 0,
        ),
    ];
  }

  final List<double> announcedByMonth;
  final double announcedYearBrl;
  final int? compareYear;
  final AnnualComparisonGap? comparisonGap;

  /// Earliest known record of the portfolio.
  final DateTime? recordsFrom;

  /// Last day compared in [compareYear]. Null when both years are closed.
  final DateTime? comparedThrough;
  final List<int> availableYears;

  @override
  List<Object?> get props => [
    referenceYear,
    annualByClass,
    total12mBrl,
    monthlyAverageBrl,
    yoyGrowthPct,
    averageDyPct,
    averageYocPct,
    projectedAnnualBrl,
    monthlyComparison,
    topPayers,
    distributionByClass,
    heatmapRows,
    incomeMonths,
    announcedByMonth,
    announcedYearBrl,
    compareYear,
    comparisonGap,
    recordsFrom,
    comparedThrough,
    availableYears,
  ];
}

/// Pure Dart analytics & ledger filtering service for `dividends-and-ledger`.
final class DividendsAnalyticsService {
  const DividendsAnalyticsService();

  /// Computes the exact quantity of [ticker] held on or before [exDate]
  /// (`YYYY-MM-DD`) by replaying buys, sells, splits, reverse splits, and bonuses.
  double quantityHeldOnDate({
    required List<PortfolioTransactionEntity> transactions,
    required String ticker,
    required String exDate,
  }) {
    final cleanTicker = ticker.trim().toUpperCase();
    if (cleanTicker.isEmpty || exDate.trim().isEmpty) return 0.0;

    final eligible =
        transactions
            .where(
              (tx) =>
                  (tx.ticker ?? '').trim().toUpperCase() == cleanTicker &&
                  tx.date.isNotEmpty &&
                  tx.date.compareTo(exDate) <= 0,
            )
            .toList()
          ..sort((a, b) {
            final cmp = a.date.compareTo(b.date);
            if (cmp != 0) return cmp;
            return _sameDayRank(a.type).compareTo(_sameDayRank(b.type));
          });

    var qty = 0.0;
    for (final tx in eligible) {
      final q = (tx.quantity ?? 0.0).abs();
      switch (tx.type) {
        case TransactionType.compra:
        case TransactionType.aporte:
          qty += q;
        case TransactionType.venda:
        case TransactionType.retirada:
          qty = (qty - q).clamp(0.0, double.infinity);
        case TransactionType.desdobramento:
          if (qty > 0) {
            final f = tx.eventFactor;
            if (f != null && f > 0) {
              qty *= f;
            } else if (q > 0) {
              qty += q;
            }
          }
        case TransactionType.grupamento:
          if (qty > 0) {
            final f = tx.eventFactor;
            if (f != null && f > 0 && f < 1) {
              qty *= f;
            } else if (f != null && f > 1) {
              qty /= f;
            } else if (q > 0) {
              qty = (qty - q).clamp(0.0, double.infinity);
            }
          }
        case TransactionType.bonificacao:
          qty += q;
        case TransactionType.dividendo:
        case TransactionType.rendimento:
        case TransactionType.jcp:
        case TransactionType.taxaCorretagem:
        case TransactionType.amortizacao:
          break;
      }
    }

    return qty;
  }

  static int _sameDayRank(TransactionType type) => switch (type) {
    TransactionType.compra || TransactionType.aporte => 0,
    TransactionType.bonificacao ||
    TransactionType.desdobramento ||
    TransactionType.grupamento => 1,
    TransactionType.venda || TransactionType.retirada => 2,
    _ => 3,
  };

  DividendsSummaryEntity computeSummary({
    required List<PortfolioAssetEntity> assets,
    required List<PortfolioTransactionEntity> transactions,
    DateTime? now,
    int? year,
    int? compareYear,
    DateTime? recordsFrom,
    bool partialIncome = false,
  }) {
    final refNow = (now ?? DateTime.now().toUtc());
    final currentYear = year ?? refNow.year;
    final previousYear = compareYear ?? (currentYear - 1);
    final twelveMonthsAgo = DateTime(
      refNow.year - 1,
      refNow.month,
      refNow.day.clamp(1, DateTime(refNow.year - 1, refNow.month + 1, 0).day),
    );

    final incomeTxs = transactions
        .where((tx) => tx.group == TransactionGroup.renda || tx.type.isIncome)
        .toList(growable: false);
    final availableYears = <int>{
      for (final tx in incomeTxs)
        if (tx.parsedDate != null) tx.parsedDate!.year,
      currentYear,
    }.toList()..sort((a, b) => b.compareTo(a));

    var total12m = 0.0;
    var currentYearTotal = 0.0;
    var comparedCurrent = 0.0;
    var comparedPrevious = 0.0;
    // An open year is compared up to today, on the same calendar day.
    final openYear = currentYear == refNow.year || previousYear == refNow.year;
    bool compared(DateTime day) =>
        !openYear ||
        day.month < refNow.month ||
        (day.month == refNow.month && day.day <= refNow.day);

    final currentYearByMonth = List<double>.filled(12, 0.0);
    final previousYearByMonth = List<double>.filled(12, 0.0);
    final announcedByMonth = List<double>.filled(12, 0.0);
    final byTicker = <String, double>{};
    final tickerClass = <String, AssetClass>{};
    final byClass = <AssetClass, double>{};
    final annualByClass = <int, AnnualClassIncome>{};
    final incomeMonths = <(String, int), IncomeMonth>{};
    final heatmapByTicker = <String, List<double>>{};
    final today = DateTime(refNow.year, refNow.month, refNow.day);

    for (final tx in incomeTxs) {
      final parsed = tx.parsedDate;
      if (parsed == null) continue;
      final value = tx.totalBrl;
      final txDay = DateTime(parsed.year, parsed.month, parsed.day);
      final upcoming = isUpcoming(tx, refNow);

      if (parsed.year == currentYear) {
        final key = ((tx.ticker ?? 'OUTROS').toUpperCase(), parsed.month);
        final month = incomeMonths.putIfAbsent(
          key,
          () => IncomeMonth(received: [], expected: []),
        );
        (upcoming ? month.expected : month.received).add(tx);
      }
      if (upcoming) {
        if (parsed.year == currentYear) {
          announcedByMonth[parsed.month - 1] += value;
        }
        continue;
      }

      final cur =
          annualByClass[parsed.year] ?? (acoes: 0.0, fiis: 0.0, stocks: 0.0);
      annualByClass[parsed.year] = switch (tx.assetClass) {
        AssetClass.acoesBr => (
          acoes: cur.acoes + value,
          fiis: cur.fiis,
          stocks: cur.stocks,
        ),
        AssetClass.fiis => (
          acoes: cur.acoes,
          fiis: cur.fiis + value,
          stocks: cur.stocks,
        ),
        _ => (acoes: cur.acoes, fiis: cur.fiis, stocks: cur.stocks + value),
      };
      if (txDay.isAfter(twelveMonthsAgo) && !txDay.isAfter(today)) {
        total12m += value;
      }

      if (parsed.year == currentYear) {
        currentYearTotal += value;
        if (compared(parsed)) comparedCurrent += value;
        currentYearByMonth[parsed.month - 1] += value;

        final ticker = (tx.ticker ?? 'OUTROS').toUpperCase();
        byTicker[ticker] = (byTicker[ticker] ?? 0.0) + value;
        tickerClass[ticker] = tx.assetClass;
        byClass[tx.assetClass] = (byClass[tx.assetClass] ?? 0.0) + value;

        final row = heatmapByTicker.putIfAbsent(
          ticker,
          () => List<double>.filled(12, 0.0),
        );
        row[parsed.month - 1] += value;
      } else if (parsed.year == previousYear) {
        if (compared(parsed)) comparedPrevious += value;
        previousYearByMonth[parsed.month - 1] += value;
      }
    }

    final announcedYearTotal = announcedByMonth.fold<double>(
      0.0,
      (s, v) => s + v,
    );

    final monthlyAvg = total12m / 12.0;
    var firstRecord = recordsFrom;
    for (final tx in transactions) {
      final day = tx.parsedDate;
      if (day != null && (firstRecord == null || day.isBefore(firstRecord))) {
        firstRecord = day;
      }
    }
    final firstYear = currentYear < previousYear ? currentYear : previousYear;
    final comparisonGap =
        firstRecord == null || firstRecord.isAfter(DateTime(firstYear))
        ? AnnualComparisonGap.recordsStartLater
        : partialIncome
        ? AnnualComparisonGap.partialIncome
        : comparedPrevious <= 0
        ? AnnualComparisonGap.noPreviousIncome
        : null;
    final yoyGrowth = comparisonGap == null
        ? ((comparedCurrent - comparedPrevious) / comparedPrevious) * 100.0
        : null;
    final lastDay = DateTime(previousYear, refNow.month + 1, 0).day;
    final comparedThrough = openYear
        ? DateTime(
            previousYear,
            refNow.month,
            refNow.day > lastDay ? lastDay : refNow.day,
          )
        : null;

    final totalBalance = assets.fold<double>(0.0, (s, a) => s + a.balanceBrl);
    final totalInvested = assets.fold<double>(0.0, (s, a) => s + a.investedBrl);

    var weightedDy = 0.0;
    var projectedAnnual = 0.0;
    for (final asset in assets) {
      final dy = asset.dy12m ?? 0.0;
      if (totalBalance > 0) {
        weightedDy += dy * (asset.balanceBrl / totalBalance);
      }
      projectedAnnual += asset.balanceBrl * (dy / 100.0);
    }

    final effectiveWeightedDy = weightedDy > 0.01
        ? weightedDy
        : (totalBalance > 0 && total12m > 0
              ? (total12m / totalBalance) * 100.0
              : 0.0);
    final effectiveProjectedAnnual = projectedAnnual;

    final averageYoc = totalInvested > 0
        ? ((total12m > 0 ? total12m : effectiveProjectedAnnual) /
                  totalInvested) *
              100.0
        : 0.0;

    final monthlyComparison = List<MonthlyDividendComparison>.generate(
      12,
      (index) => MonthlyDividendComparison(
        month: index + 1,
        currentYearBrl: currentYearByMonth[index],
        previousYearBrl: previousYearByMonth[index],
      ),
    );

    final payers =
        byTicker.entries
            .map(
              (entry) => DividendPayerRank(
                ticker: entry.key,
                assetClass: tickerClass[entry.key] ?? AssetClass.acoesBr,
                totalBrl: entry.value,
                sharePct: currentYearTotal > 0
                    ? (entry.value / currentYearTotal) * 100.0
                    : 0.0,
              ),
            )
            .toList()
          ..sort((a, b) => b.totalBrl.compareTo(a.totalBrl));

    // Compute heatmap intensity levels 0..5 across all cells
    var maxCell = 0.0;
    for (final values in heatmapByTicker.values) {
      for (final v in values) {
        if (v > maxCell) maxCell = v;
      }
    }

    final heatmapRows = heatmapByTicker.entries.map((entry) {
      final values = entry.value;
      final levels = values
          .map((v) {
            if (v <= 0 || maxCell <= 0) return 0;
            final ratio = v / maxCell;
            if (ratio <= 0.20) return 1;
            if (ratio <= 0.40) return 2;
            if (ratio <= 0.60) return 3;
            if (ratio <= 0.80) return 4;
            return 5;
          })
          .toList(growable: false);
      final total = values.fold<double>(0.0, (s, v) => s + v);
      return DividendHeatmapRow(
        ticker: entry.key,
        monthlyValues: List.unmodifiable(values),
        monthlyLevels: List.unmodifiable(levels),
        annualTotalBrl: total,
      );
    }).toList()..sort((a, b) => b.annualTotalBrl.compareTo(a.annualTotalBrl));

    return DividendsSummaryEntity(
      referenceYear: currentYear,
      total12mBrl: total12m,
      monthlyAverageBrl: monthlyAvg,
      yoyGrowthPct: yoyGrowth,
      averageDyPct: effectiveWeightedDy,
      averageYocPct: averageYoc,
      projectedAnnualBrl: effectiveProjectedAnnual,
      monthlyComparison: List.unmodifiable(monthlyComparison),
      topPayers: List.unmodifiable(payers),
      distributionByClass: Map.unmodifiable(byClass),
      heatmapRows: List.unmodifiable(heatmapRows),
      annualByClass: Map.unmodifiable(annualByClass),
      incomeMonths: Map.unmodifiable(
        incomeMonths.map(
          (k, m) => MapEntry(
            k,
            IncomeMonth(
              received: List.unmodifiable(m.received),
              expected: List.unmodifiable(m.expected),
            ),
          ),
        ),
      ),
      announcedByMonth: List.unmodifiable(announcedByMonth),
      announcedYearBrl: announcedYearTotal,
      compareYear: previousYear,
      comparisonGap: comparisonGap,
      recordsFrom: firstRecord,
      comparedThrough: comparedThrough,
      availableYears: List.unmodifiable(availableYears),
    );
  }

  static bool isUpcoming(PortfolioTransactionEntity tx, DateTime now) {
    final parsed = tx.parsedDate;
    return tx.status.trim().toLowerCase() == 'a receber' ||
        (parsed != null &&
            DateTime.utc(
              parsed.year,
              parsed.month,
              parsed.day,
            ).isAfter(DateTime.utc(now.year, now.month, now.day)));
  }

  /// Synchronously filters ledger transactions by [group] and free-text [query].
  List<PortfolioTransactionEntity> filterLedger({
    required List<PortfolioTransactionEntity> transactions,
    TransactionGroup? group,
    String query = '',
  }) {
    final normalizedQuery = query.trim().toLowerCase();
    final filtered = transactions.where((tx) {
      if (group != null && tx.group != group) return false;
      if (normalizedQuery.isEmpty) return true;

      final tickerMatch = (tx.ticker ?? '').toLowerCase().contains(
        normalizedQuery,
      );
      final notesMatch = tx.notes.toLowerCase().contains(normalizedQuery);
      final typeMatch = tx.type.label.toLowerCase().contains(normalizedQuery);
      final classMatch = tx.assetClass.label.toLowerCase().contains(
        normalizedQuery,
      );
      return tickerMatch || notesMatch || typeMatch || classMatch;
    }).toList();

    filtered.sort((a, b) => b.date.compareTo(a.date));
    return filtered;
  }
}
