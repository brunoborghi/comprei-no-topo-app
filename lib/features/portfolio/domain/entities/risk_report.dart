import 'package:equatable/equatable.dart';

final class RiskMetric extends Equatable {
  const RiskMetric({
    this.n,
    this.value,
    this.reason,
    this.estimate,
    this.estimatedN,
  });
  final int? n;

  /// Quantos dos [n] meses são estimados. Nulo quando a API não informa.
  final int? estimatedN;
  final double? value;
  final String? reason, estimate;

  @override
  List<Object?> get props => [n, value, reason, estimate, estimatedN];
}

final class RiskRow extends Equatable {
  const RiskRow({
    this.scope,
    this.key,
    this.volatility,
    this.sharpe,
    this.beta,
  });
  final String? scope, key;
  final RiskMetric? volatility, sharpe, beta;
  RiskMetric? metric(String key) => switch (key) {
    'volatility' => volatility,
    'sharpe' => sharpe,
    'beta' => beta,
    _ => null,
  };
  @override
  List<Object?> get props => [scope, key, volatility, sharpe, beta];
}

final class RiskPair extends Equatable {
  const RiskPair({this.scope, this.left, this.right, this.correlation});
  final String? scope, left, right;
  final RiskMetric? correlation;

  @override
  List<Object?> get props => [scope, left, right, correlation];
}

final class RateExposure extends Equatable {
  const RateExposure({
    this.key,
    this.indexer,
    this.maturity,
    this.source,
    this.vertex,
    this.balance,
    this.duration,
    this.impact200Bp,
  });
  final String? key, indexer, maturity, source, vertex;
  final double? balance, duration, impact200Bp;

  @override
  List<Object?> get props => [
    key,
    indexer,
    maturity,
    source,
    vertex,
    balance,
    duration,
    impact200Bp,
  ];
}

/// The risk window ends at the last complete month, not the daily return cutoff.
final class RiskReport extends Equatable {
  RiskReport({
    this.revision,
    this.from,
    this.through,
    this.source,
    this.benchmarkSource,
    this.minimum,
    this.omittedInstruments,
    this.portfolio,
    Iterable<RiskRow> rows = const [],
    Iterable<RiskPair> pairs = const [],
    Iterable<RateExposure> rates = const [],
  }) : rows = List.unmodifiable(rows),
       pairs = List.unmodifiable(pairs),
       rates = List.unmodifiable(rates);
  final String? revision, from, through, source, benchmarkSource;
  final int? minimum, omittedInstruments;
  final RiskRow? portfolio;
  final List<RiskRow> rows;
  final List<RiskPair> pairs;
  final List<RateExposure> rates;

  @override
  List<Object?> get props => [
    revision,
    from,
    through,
    source,
    benchmarkSource,
    minimum,
    omittedInstruments,
    portfolio,
    rows,
    pairs,
    rates,
  ];
}
