import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';

import 'dividends_analytics_service.dart';

/// Includes former payers in the year total, even when only current positions are shown.
final class IncomeByPosition {
  IncomeByPosition({
    required DividendsSummaryEntity? summary,
    required List<PortfolioAssetEntity> assets,
    required int year,
    required String query,
    required bool onlyHeld,
    required bool frequencyFirst,
    DateTime? now,
  }) {
    final today = now ?? DateTime.now().toUtc();
    elapsed = year == today.year
        ? today.month
        : year < today.year
        ? 12
        : 0;
    final names = {
      for (final a in assets)
        a.ticker.trim().toUpperCase(): a.name.toUpperCase(),
    };
    final entries = <String, DividendHeatmapRow>{
      for (final row in summary?.mapRows ?? const <DividendHeatmapRow>[])
        row.ticker: row,
    };
    for (final ticker in names.keys) {
      entries.putIfAbsent(
        ticker,
        () => DividendHeatmapRow(
          ticker: ticker,
          monthlyValues: List.filled(12, 0.0),
          monthlyLevels: List.filled(12, 0),
          annualTotalBrl: 0,
        ),
      );
    }
    final term = query.trim().toUpperCase();
    for (final row in entries.values) {
      yearTotal += row.annualTotalBrl;
      final name = names[row.ticker];
      if (name != null) heldTotal += row.annualTotalBrl;
      if (onlyHeld && name == null) continue;
      if (!row.ticker.contains(term) && !(name ?? '').contains(term)) continue;
      rows.add(row);
      total += row.annualTotalBrl;
      if (row.annualTotalBrl > 0) payers++;
    }
    rows.sort((a, b) {
      if (frequencyFirst) {
        final order = frequency(b).compareTo(frequency(a));
        if (order != 0) return order;
      }
      final amount = b.annualTotalBrl.compareTo(a.annualTotalBrl);
      return amount != 0 ? amount : a.ticker.compareTo(b.ticker);
    });
  }
  final rows = <DividendHeatmapRow>[];
  double total = 0, yearTotal = 0, heldTotal = 0;
  late final int elapsed;
  int payers = 0;
  double get outside => yearTotal - heldTotal;
  double average(double amount) => elapsed > 0 ? amount / elapsed : 0;
  int frequency(DividendHeatmapRow row) =>
      row.monthlyValues.take(elapsed).where((value) => value > 0).length;
}
