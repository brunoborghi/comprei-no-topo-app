/// Monthly changes in the index's native currency, keyed by calendar month.
typedef BenchmarkHistory =
    Map<String, ({String currency, Map<String, double> returnsPct})>;

typedef LoadBenchmarkHistory = Future<BenchmarkHistory> Function(String owner);

typedef BenchmarkHistoryCallback = Future<BenchmarkHistory> Function();

abstract interface class BenchmarkHistoryLoader {
  Future<BenchmarkHistory> load(String owner);
}
