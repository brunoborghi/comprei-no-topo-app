import '../../domain/entities/portfolio_enums.dart';

double? parseContribution(String text) {
  final grouped = RegExp(r'^\d{1,3}(\.\d{3})+(,\d{1,2})?$');
  final simple = RegExp(r'^\d+([.,]\d{1,2})?$');
  if (grouped.hasMatch(text)) {
    text = text.replaceAll('.', '');
  } else if (!simple.hasMatch(text)) {
    return null;
  }
  final amount = double.tryParse(text.replaceAll(',', '.'));
  return amount != null && amount.isFinite && amount <= 999999999999.99
      ? amount
      : null;
}

// Largest remainders, with stable ties in display order.
Map<AssetClass, double> distributeUnits(
  Map<AssetClass, double> weights,
  int units,
) {
  final total = weights.values.fold<double>(0, (a, b) => a + b);
  final exact = {
    for (final key in AssetClass.values)
      key: total > 0 ? ((weights[key] ?? 0) / total) * units : 0.0,
  };
  final result = exact.map((key, v) => MapEntry(key, v.floorToDouble()));
  final order = AssetClass.values.where((k) => exact[k]! > 0).toList()
    ..sort((a, b) {
      final comparison = (exact[b]! - result[b]!).compareTo(
        exact[a]! - result[a]!,
      );
      return comparison == 0 ? a.index.compareTo(b.index) : comparison;
    });
  final remaining = units - result.values.fold<int>(0, (a, b) => a + b.toInt());
  for (final k in order.take(remaining)) {
    result[k] = result[k]! + 1;
  }
  return result;
}
