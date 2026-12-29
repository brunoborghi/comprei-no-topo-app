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

/// A situação do mês [month], de 1 a 12, como o cartão do mês em Imposto de
/// Renda a mostra. Sem o mês no relatório, fica a conferir.
TaxGuide taxGuideOfMonth(TaxReport report, int month) {
  final assessment = report.fields['assessment'];
  final periods = assessment is TaxFields ? assessment['periods'] : null;
  if (periods is! List) return TaxGuide.toCheck;
  for (final period in periods) {
    if (period is! TaxFields || period['month'] != month) continue;
    final settlement = period['settlement'];
    return taxGuideOf(settlement is TaxFields ? settlement : null);
  }
  return TaxGuide.toCheck;
}
