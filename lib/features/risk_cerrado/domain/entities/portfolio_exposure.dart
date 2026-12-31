import 'package:equatable/equatable.dart';

/// A carteira com os fundos abertos por empresa, setor e país. Só há
/// percentuais: tudo continua visível com os valores ocultos.
final class PortfolioExposure extends Equatable {
  const PortfolioExposure({
    required this.asOf,
    required this.source,
    this.fetchedAt,
    this.coveragePct,
    this.reasons = const [],
    this.companies = const [],
    this.sectors = const [],
    this.countries = const [],
    this.funds = const [],
  });

  final DateTime asOf;
  final String source;
  final DateTime? fetchedAt;

  /// Parte da carteira que a leitura alcança. Nula sem posição com preço.
  final double? coveragePct;

  /// O que ficou de fora. Texto em `readingReasonLabel`.
  final List<String> reasons;
  final List<CompanyExposure> companies;
  final List<ExposureSlice> sectors, countries;
  final List<ExposureFund> funds;

  @override
  List<Object?> get props => [
    asOf,
    source,
    fetchedAt,
    coveragePct,
    reasons,
    companies,
    sectors,
    countries,
    funds,
  ];
}

final class CompanyExposure extends Equatable {
  const CompanyExposure({
    required this.name,
    required this.weightPct,
    required this.directPct,
    required this.indirectPct,
    this.symbol,
    this.via = const [],
  });

  final String name;

  /// Nulo quando a fonte do fundo não diz o código da empresa.
  final String? symbol;
  final double weightPct, directPct, indirectPct;

  /// Os fundos da carteira que têm a empresa.
  final List<String> via;

  @override
  List<Object?> get props => [
    name,
    symbol,
    weightPct,
    directPct,
    indirectPct,
    via,
  ];
}

final class ExposureSlice extends Equatable {
  const ExposureSlice(this.name, this.weightPct);
  final String name;
  final double weightPct;

  @override
  List<Object?> get props => [name, weightPct];
}

final class ExposureFund extends Equatable {
  const ExposureFund({
    required this.symbol,
    required this.covered,
    this.referenceDate,
  });

  final String symbol;

  /// A composição do fundo entrou na conta.
  final bool covered;
  final DateTime? referenceDate;

  @override
  List<Object?> get props => [symbol, covered, referenceDate];
}
