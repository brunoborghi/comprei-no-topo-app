// Android and iOS have a single application queue.
Future<T> withPortfolioLock<T>(String owner, Future<T> Function() intent) =>
    intent();
