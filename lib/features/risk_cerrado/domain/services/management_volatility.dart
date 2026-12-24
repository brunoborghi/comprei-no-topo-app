import 'dart:math';

import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';

/// Separate from the API's risk metrics. Never supplies Sharpe or beta.
typedef ManagementVolatility = ({double pct, int months});

ManagementVolatility? estimateVolatility(Map<String, dynamic>? report) {
  final series = ManagementReport.read(report).daily?.months;
  if (series == null || series.isEmpty) return null;
  var count = 0;
  var mean = 0.0;
  var sumSquares = 0.0;
  for (final m in series.reversed.skip(series.last.provisional ? 1 : 0)) {
    if (!m.available || m.provisional) break;
    final value = m.returnPct!;
    final delta = value - mean;
    count++;
    mean += delta / count;
    sumSquares += delta * (value - mean);
    if (count == 36) break;
  }
  if (count < 12) return null;
  final pct = sqrt(12 * sumSquares / (count - 1));
  return pct.isFinite ? (pct: pct, months: count) : null;
}
