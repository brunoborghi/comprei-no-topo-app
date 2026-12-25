/// Monthly changes in the index's native currency, keyed by calendar month.
typedef BenchmarkHistory =
    Map<String, ({String currency, Map<String, double> returnsPct})>;
