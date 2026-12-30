/// JSON sections are kept intact for the existing CSV, PDF and form renderers.
/// The report identity and all operation inputs are typed independently.
typedef TaxFields = Map<String, Object?>;

Object? _freeze(Object? value) => switch (value) {
  Map<String, Object?> fields => freezeTaxFields(fields),
  List<Object?> items => List<Object?>.unmodifiable(items.map(_freeze)),
  null || String() || num() || bool() => value,
  _ => throw const FormatException('Campo fiscal inválido.'),
};

TaxFields freezeTaxFields(TaxFields fields) =>
    Map<String, Object?>.unmodifiable(
      fields.map((key, value) => MapEntry(key, _freeze(value))),
    );

final class TaxReport {
  TaxReport({
    required this.year,
    required this.exercise,
    required this.revision,
    required this.asOf,
    required this.version,
    required Iterable<int> years,
    required TaxFields fields,
  }) : years = List.unmodifiable(years),
       fields = freezeTaxFields(fields);

  final int year;
  final int exercise;
  final int revision;
  final DateTime asOf;
  final String version;
  final List<int> years;
  final TaxFields fields;
}

/// Regra que a API aplicou a uma linha de Fundos Listados. Uma modalidade que o
/// app não conhece fica [toCheck].
enum TaxListedRule { exempt, toCheck }

/// Vendas de Fundos Listados de um mês, fora das três modalidades. Valor nulo
/// está a conferir.
final class TaxListedFund {
  const TaxListedFund({
    required this.rule,
    required this.sales,
    required this.fees,
    required this.cost,
    required this.result,
    required this.exempt,
    required this.estimatedFees,
  });
  final TaxListedRule rule;
  final num? sales, fees, cost, result, exempt;
  final bool estimatedFees;
}

/// Fundo gravado numa classe diferente da que o catálogo indica.
final class TaxClassNotice {
  const TaxClassNotice({
    required this.ticker,
    required this.assetClass,
    required this.kind,
    required this.message,
  });
  final String ticker, assetClass, kind, message;
}

final class TaxScenario {
  const TaxScenario({
    required this.year,
    required this.month,
    required this.category,
    required this.sales,
    required this.cost,
    required this.sellingFees,
    required this.priorLoss,
  });
  final int year, month;
  final String category;
  final num sales, cost, sellingFees, priorLoss;
}

final class TaxIllustration {
  const TaxIllustration({
    required this.result,
    required this.exemptGain,
    required this.appliedLoss,
    required this.remainingLoss,
    required this.basis,
    required this.ratePercent,
    required this.estimatedBeforeCredits,
  });
  final num result,
      exemptGain,
      appliedLoss,
      remainingLoss,
      basis,
      ratePercent,
      estimatedBeforeCredits;
}
