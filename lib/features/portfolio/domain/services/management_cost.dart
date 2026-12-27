/// Remaining BRL cost from the same management report as the positions.
/// The server already applied daily PTAX, fees and proportional reductions
/// for sales. Never convert this capital again with the current exchange rate.
Map<String, double> managementCosts(Map? report) {
  final through = report?['through'];
  final instruments = report?['instruments'];
  if (through is! String ||
      DateTime.tryParse(through) == null ||
      through.length != 10 ||
      instruments is! List) {
    return const {};
  }
  final month = through.substring(0, 7);
  final result = <String, double>{};
  final seen = <String>{};
  for (final instrument in instruments.whereType<Map>()) {
    final ticker = instrument['key'];
    if (ticker is! String || instrument['scope'] != 'instrument') continue;
    if (!seen.add(ticker)) {
      result.remove(ticker);
      continue;
    }
    final points = instrument['points'];
    if (points is! List || points.isEmpty || points.last is! Map) continue;
    final current = points.last['input'];
    if (current is! Map ||
        current['month'] != month ||
        current['estimate'] != 'ptax') {
      continue;
    }
    final cost = current['capital'];
    if (cost is! num || !cost.isFinite || cost <= 0) continue;
    // A missing dividend or historical close can block returns independently
    // of the cost. Unsupported transactions and conversions cannot be ignored.
    final inputs = points
        .whereType<Map>()
        .map((p) => p['input'])
        .whereType<Map>();
    if (inputs.any(
      (p) => p['gap'] == 'unsupported_book' || p['gap'] == 'conversion_basis',
    )) {
      continue;
    }
    if (!inputs.any(
      (p) =>
          p['fxEvidence'] is String && (p['fxEvidence'] as String).isNotEmpty,
    )) {
      continue;
    }
    result[ticker] = cost.toDouble();
  }
  return result;
}
