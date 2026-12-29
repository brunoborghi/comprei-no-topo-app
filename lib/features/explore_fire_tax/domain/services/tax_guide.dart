import '../entities/tax_report.dart';

/// Situação da guia de um mês, pelos registros da própria pessoa.
enum TaxGuide { paid, due, below, none, toCheck }

/// Lê a situação do fechamento que a API calculou.
TaxGuide taxGuideOf(TaxFields? settlement) {
  final principal = settlement?['principal'] as num?;
  if (principal == null) return TaxGuide.toCheck;
  if (principal > 0) {
    final open = settlement?['outstanding'] as num?;
    if (open == 0) return TaxGuide.paid;
    return open != null && open < 0 ? TaxGuide.toCheck : TaxGuide.due;
  }
  return (settlement?['deferred'] as num? ?? 0) > 0
      ? TaxGuide.below
      : TaxGuide.none;
}

/// A situação do mês [month], de 1 a 12, para guardar como definitiva. Um mês
/// que o relatório não cobre inteiro, ou que a API marca como provisório, fica a
/// conferir.
TaxGuide settledTaxGuide(TaxReport report, int month) {
  final end = DateTime.utc(report.year, month + 1, 0);
  final asOf = report.asOf;
  final through = DateTime.utc(asOf.year, asOf.month, asOf.day);
  final assessment = report.fields['assessment'];
  if (through.isBefore(end) || assessment is! TaxFields) {
    return TaxGuide.toCheck;
  }
  final periods = assessment['periods'];
  if (periods is! List) return TaxGuide.toCheck;
  for (final period in periods) {
    if (period is! TaxFields || period['month'] != month) continue;
    final settlement = period['settlement'];
    return settlement is! TaxFields || settlement['provisional'] == true
        ? TaxGuide.toCheck
        : taxGuideOf(settlement);
  }
  return TaxGuide.toCheck;
}
