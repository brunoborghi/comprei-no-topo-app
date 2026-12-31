import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:equatable/equatable.dart';

export 'package:comprei_no_topo_app/features/assets/domain/entities/reference_securities.dart'
    show ScreenerMetric, ScreenerSecurityEntity;

/// O que a lista de Explorar pede. Em Ações BR, FIIs e Fundos Listados, o
/// buscador da API filtra e ordena. Nas demais classes há só o catálogo, sem
/// indicadores.
final class ExploreCriteria extends Equatable {
  const ExploreCriteria({
    this.assetClass = AssetClass.acoesBr,
    this.query = '',
    this.sector,
    this.limits = const {},
    this.chosenSort,
  });

  /// Nula, todas as classes do catálogo.
  final AssetClass? assetClass;
  final String query;

  /// Setor, segmento do FII ou tipo do Fundo Listado, como a API escreve.
  final String? sector;

  /// Um limite por indicador: máximo em [ceilings], mínimo nos demais.
  final Map<ScreenerKey, double> limits;
  final ScreenerSort? chosenSort;

  /// Indicadores em que menos é melhor.
  static const ceilings = {
    ScreenerKey.pl,
    ScreenerKey.pvp,
    ScreenerKey.netDebtToEbitda,
    ScreenerKey.evEbitda,
  };

  ScreenerMarket? get market => switch (assetClass) {
    AssetClass.acoesBr => ScreenerMarket.acoes,
    AssetClass.fiis => ScreenerMarket.fiis,
    AssetClass.fundosListados => ScreenerMarket.fundosListados,
    _ => null,
  };

  /// Sem escolha, a ordem padrão da API para o mercado.
  ScreenerSort get sort =>
      chosenSort ??
      switch (market) {
        null => const ScreenerSort.column(ScreenerColumn.symbol),
        ScreenerMarket.acoes => const ScreenerSort.metric(
          ScreenerKey.marketCapBn,
        ),
        ScreenerMarket.fiis || ScreenerMarket.fundosListados =>
          const ScreenerSort.metric(ScreenerKey.dailyTradedValueMn),
      };

  /// Outra classe leva só o que também existe nela.
  ExploreCriteria inClass(AssetClass? next) {
    if (next == assetClass) return this;
    final keys = ExploreCriteria(assetClass: next).market?.keys ?? const {};
    return ExploreCriteria(
      assetClass: next,
      query: query,
      limits: {
        for (final MapEntry(:key, :value) in limits.entries)
          if (keys.contains(key)) key: value,
      },
    );
  }

  /// Nulo retira o limite.
  ExploreCriteria withLimit(ScreenerKey key, double? value) => withLimits({
    for (final entry in limits.entries)
      if (entry.key != key) entry.key: entry.value,
    key: ?value,
  });

  ExploreCriteria withLimits(Map<ScreenerKey, double> next) => ExploreCriteria(
    assetClass: assetClass,
    query: query,
    sector: sector,
    chosenSort: chosenSort,
    limits: next,
  );

  ExploreCriteria withQuery(String next) => ExploreCriteria(
    assetClass: assetClass,
    query: next.trim(),
    sector: sector,
    limits: limits,
    chosenSort: chosenSort,
  );

  ExploreCriteria withSector(String? next) => ExploreCriteria(
    assetClass: assetClass,
    query: query,
    sector: next,
    limits: limits,
    chosenSort: chosenSort,
  );

  ExploreCriteria sortedBy(ScreenerSort? next) => ExploreCriteria(
    assetClass: assetClass,
    query: query,
    sector: sector,
    limits: limits,
    chosenSort: next,
  );

  ScreenerQuery toQuery(
    ScreenerMarket market, {
    required int page,
    required int limit,
  }) => ScreenerQuery(
    market: market,
    search: query,
    sector: sector,
    sort: sort,
    ranges: {
      for (final MapEntry(:key, :value) in limits.entries)
        key: ceilings.contains(key)
            ? (min: null, max: value)
            : (min: value, max: null),
    },
    page: page,
    limit: limit,
  );

  /// Há busca, setor ou limite a limpar.
  bool get narrowed => query.isNotEmpty || sector != null || limits.isNotEmpty;

  /// A mesma classe, sem busca, setor nem limite.
  ExploreCriteria get cleared =>
      ExploreCriteria(assetClass: assetClass, chosenSort: chosenSort);

  @override
  List<Object?> get props => [assetClass, query, sector, limits, chosenSort];
}
