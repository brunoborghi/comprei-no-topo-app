import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';

const _noTicker = Err<Never>(
  ValidationFailure(code: 'ticker_required', message: 'Informe o ativo.'),
);
const _noOwner = Err<Never>(
  ValidationFailure(
    code: 'owner_required',
    message: 'Entre na sua conta para ver a carteira.',
  ),
);

/// Demonstrações por exercício ou por trimestre de uma empresa da B3.
class LoadFinancials {
  const LoadFinancials(this._repository);
  final MarketIntelligenceRepository _repository;

  Future<Result<Reading<CvmFinancialsEntity>>> call(
    String ticker, {
    StatementPeriod period = StatementPeriod.annual,
    MarketRead? read,
  }) async => ticker.trim().isEmpty
      ? _noTicker
      : _repository.getFinancials(ticker, period: period, read: read);
}

/// Indicadores, vacância, imóveis e composição de um fundo imobiliário.
class LoadFiiInsight {
  const LoadFiiInsight(this._repository);
  final MarketIntelligenceRepository _repository;

  Future<Result<Reading<FiiInsight>>> call(
    String ticker, {
    MarketRead? read,
  }) async => ticker.trim().isEmpty
      ? _noTicker
      : _repository.getFiiInsight(ticker, read: read);
}

/// Busca com filtros. Recusa aqui o que a API recusaria com `400`: indicador de
/// outro mercado, mínimo acima do máximo e página fora do limite.
class SearchScreener {
  const SearchScreener(this._repository);
  final MarketIntelligenceRepository _repository;

  Future<Result<Reading<ScreenerPage>>> call(
    ScreenerQuery query, {
    MarketRead? read,
  }) async {
    final keys = query.market.keys, metric = query.sort?.metric;
    final foreign =
        (metric != null && !keys.contains(metric)) ||
        query.ranges.keys.any((key) => !keys.contains(key));
    if (foreign) {
      return const Err(
        ValidationFailure(
          code: 'screener_key',
          message: 'Este filtro não existe neste mercado.',
        ),
      );
    }
    final inverted = query.ranges.values.any(
      (range) =>
          range.min != null && range.max != null && range.min! > range.max!,
    );
    if (inverted) {
      return const Err(
        ValidationFailure(
          code: 'screener_range',
          message: 'O mínimo precisa ser menor que o máximo.',
        ),
      );
    }
    if (query.page < 1 ||
        query.page > ScreenerQuery.maxPage ||
        query.limit < 1 ||
        query.limit > ScreenerQuery.maxLimit) {
      return const Err(
        ValidationFailure(
          code: 'screener_page',
          message: 'Esta página não existe.',
        ),
      );
    }
    return _repository.searchScreener(query, read: read);
  }
}

/// Indicadores de um ativo, com a origem de cada um.
class LoadTickerFundamentals {
  const LoadTickerFundamentals(this._repository);
  final MarketIntelligenceRepository _repository;

  Future<Result<Reading<TickerFundamentals>>> call(
    String ticker, {
    MarketRead? read,
  }) async => ticker.trim().isEmpty
      ? _noTicker
      : _repository.getTickerFundamentals(ticker, read: read);
}

/// Indicadores das posições da carteira, pelo ticker.
class LoadPortfolioFundamentals {
  const LoadPortfolioFundamentals(this._repository);
  final MarketIntelligenceRepository _repository;

  Future<Result<Reading<List<PositionFundamentals>>>> call(
    String ownerId, {
    MarketRead? read,
  }) async => ownerId.trim().isEmpty
      ? _noOwner
      : _repository.getPortfolioFundamentals(ownerId, read: read);
}
