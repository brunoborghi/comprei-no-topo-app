import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/follow_up_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/news_reading.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';

const _noTicker = Err<Never>(
  ValidationFailure(code: 'ticker_required', message: 'Informe o ativo.'),
);

/// Versão 3 do feed de notícias. Recusa aqui o que a API recusaria com `400`.
class LoadNewsFeed {
  const LoadNewsFeed(this._repository);
  final LiveMarketRepository _repository;

  Future<Result<FeedItems<NewsItemEntity>>> call(
    NewsFeedQuery query, {
    MarketRead? read,
  }) async {
    final importance = query.minImportance, max = query.maxItems;
    final invalid =
        (importance != null && (importance < 1 || importance > 5)) ||
        (max != null && max < 1) ||
        query.tickers.length > NewsFeedQuery.maxTickers;
    return invalid
        ? const Err(
            ValidationFailure(
              code: 'news_filter',
              message: 'Este filtro de notícias não existe.',
            ),
          )
        : _repository.fetchNewsFeed(query, read: read);
  }
}

/// O próximo balanço de um ativo, com data e ainda não divulgado.
class LoadNextEarnings {
  const LoadNextEarnings(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now;
  final LiveMarketRepository _repository;
  final DateTime Function() _now;

  static const category = 'Balanços';

  Future<Result<Reading<MarketEventEntity>>> call(
    String ticker, {
    MarketRead? read,
  }) async {
    final clean = ticker.trim().toUpperCase();
    if (clean.isEmpty) return _noTicker;
    final now = _now();
    final today = _day(now);
    final result = await _repository.fetchMarketCalendar(
      tickers: [clean],
      category: category,
      from: today,
      to: _day(DateTime(now.year + 1, now.month, now.day)),
      read: read,
    );
    switch (result) {
      case Err(:final failure):
        return Err(failure);
      case Success(:final data):
        final next =
            data
                .where(
                  (event) =>
                      event.category == category &&
                      event.ticker?.toUpperCase() == clean &&
                      event.status != EarningsStatus.published &&
                      event.date.compareTo(today) >= 0,
                )
                .toList()
              ..sort((a, b) => a.date.compareTo(b.date));
        return Success(
          next.isEmpty
              ? const ReadingMissing(ReadingGap.notAvailable)
              : ReadingReady(next.first),
        );
    }
  }

  static String _day(DateTime date) => DateTime.utc(
    date.year,
    date.month,
    date.day,
  ).toIso8601String().substring(0, 10);
}

/// Administradores, acionistas e free float de uma ação da B3.
class LoadOwnership {
  const LoadOwnership(this._repository);
  final MarketIntelligenceRepository _repository;

  Future<Result<Reading<CompanyOwnership>>> call(
    String ticker, {
    MarketRead? read,
  }) async => ticker.trim().isEmpty
      ? _noTicker
      : _repository.getOwnership(ticker, read: read);
}

/// Vencimentos e volatilidade implícita das opções de um ativo.
class LoadOptions {
  const LoadOptions(this._repository);
  final MarketIntelligenceRepository _repository;

  Future<Result<Reading<OptionsOverview>>> call(
    String ticker, {
    MarketRead? read,
  }) async => ticker.trim().isEmpty
      ? _noTicker
      : _repository.getOptions(ticker, read: read);
}

/// As séries de um vencimento, dos dois lados ou de um só.
class LoadOptionChain {
  const LoadOptionChain(this._repository);
  final MarketIntelligenceRepository _repository;

  Future<Result<Reading<OptionChain>>> call(
    String ticker,
    DateTime expiration, {
    OptionSide? side,
    MarketRead? read,
  }) async => ticker.trim().isEmpty
      ? _noTicker
      : _repository.getOptionChain(ticker, expiration, side: side, read: read);
}
