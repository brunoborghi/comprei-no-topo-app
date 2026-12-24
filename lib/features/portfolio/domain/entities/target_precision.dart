import 'portfolio_enums.dart';

/// Hundredths of a percentage point. Decimal digits avoid binary midpoint drift.
int? targetUnits(double value) {
  if (!value.isFinite || value < 0 || value > 100) return null;
  if (value < 0.005) return 0;
  final parts = value.toString().split('.');
  final digits = (parts.length == 1 ? '' : parts.last).padRight(3, '0');
  return int.parse(parts.first) * 100 +
      int.parse(digits.substring(0, 2)) +
      (int.parse(digits[2]) >= 5 ? 1 : 0);
}

Map<AssetClass, double>? normalizeTargets(Map<AssetClass, double> input) {
  if (input.isEmpty) return null;
  final units = <AssetClass, int>{};
  for (final key in AssetClass.values) {
    final value = targetUnits(input[key] ?? 0);
    if (value == null) return null;
    units[key] = value;
  }
  final residue = 10000 - units.values.reduce((a, b) => a + b);
  if (residue.abs() > 5) return null;
  final largest = units.keys.reduce((a, b) => units[a]! >= units[b]! ? a : b);
  units[largest] = units[largest]! + residue;
  return {for (final k in input.keys) k: units[k]! / 100};
}
