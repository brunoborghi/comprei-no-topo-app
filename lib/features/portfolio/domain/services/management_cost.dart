import '../entities/portfolio_reports.dart';

/// Remaining BRL cost from the same management report as the positions.
/// The server already applied daily PTAX, fees and proportional reductions
/// for sales. Never convert this capital again with the current exchange rate.
Map<String, double> managementCosts(ReturnReport? report) {
  final through = report?.through;
  final instruments = report?.instruments;
  if (through is! String ||
      DateTime.tryParse(through) == null ||
      through.length != 10 ||
      instruments == null) {
    return const {};
  }
  final month = through.substring(0, 7);
  final result = <String, double>{};
  final seen = <String>{};
  for (final instrument in instruments) {
    final ticker = instrument.key;
    if (ticker == null || instrument.scope != 'instrument') continue;
    if (!seen.add(ticker)) {
      result.remove(ticker);
      continue;
    }
    final current = instrument.points.lastOrNull?.input;
    if (current == null ||
        current.month != month ||
        current.estimate != 'ptax') {
      continue;
    }
    final cost = current.capital;
    if (cost == null || cost <= 0) continue;
    // A missing dividend or historical close can block returns independently
    // of the cost. Unsupported transactions and conversions cannot be ignored.
    final inputs = instrument.points.map((p) => p.input);
    if (inputs.any(
      (p) => p.gap == 'unsupported_book' || p.gap == 'conversion_basis',
    )) {
      continue;
    }
    if (!inputs.any((p) => p.fxEvidence?.isNotEmpty == true)) {
      continue;
    }
    result[ticker] = cost;
  }
  return result;
}
