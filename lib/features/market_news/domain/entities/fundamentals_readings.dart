import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:equatable/equatable.dart';

/// Demonstrações por exercício ou por trimestre isolado, não acumulado.
enum StatementPeriod { annual, quarterly }

/// Indicadores de um fundo imobiliário. O nome é o da API.
enum FiiIndicator {
  price(ReadingUnit.brl),
  navPerShare(ReadingUnit.brl),
  pvp(ReadingUnit.multiple),
  dividendYield12mPct(ReadingUnit.percent),
  dividendYield1mPct(ReadingUnit.percent),
  totalInvestors(ReadingUnit.count),
  equityBn(ReadingUnit.brlBn);

  const FiiIndicator(this.unit);
  final ReadingUnit unit;
}

/// Leitura de um fundo imobiliário. Tudo aqui é público: nada some com os
/// valores ocultos. Ausente é nulo, nunca zero.
final class FiiInsight extends Equatable {
  const FiiInsight({
    required this.ticker,
    required this.source,
    required this.fetchedAt,
    this.name,
    this.cnpj,
    this.segmentType,
    this.segment,
    this.managementType,
    this.reasons = const [],
    this.asOfDate,
    this.indicators = const {},
    this.history = const [],
    this.vacancy,
    this.vacancyHistory = const [],
    this.properties = const [],
    this.allocations,
  });

  final String ticker, source;
  final DateTime fetchedAt;
  final String? name, cnpj;

  /// Como papel ou tijolo. Não decide se há imóveis: ver [hasProperties].
  final String? segmentType;
  final String? segment, managementType;

  /// O que falta na leitura. Texto em `readingReasonLabel`.
  final List<String> reasons;

  /// Data dos [indicators], que só trazem o que a fonte informou.
  final DateTime? asOfDate;
  final Map<FiiIndicator, double> indicators;

  /// Mensal, do mais antigo ao mais novo, até 60 meses.
  final List<FiiMonth> history;

  /// Nula sem imóveis. Com imóveis e sem taxa publicada, vem com as taxas nulas.
  final FiiVacancy? vacancy;

  /// Trimestral, do mais antigo ao mais novo.
  final List<FiiVacancyPoint> vacancyHistory;

  /// Até 50, por peso na receita.
  final List<FiiProperty> properties;
  final FiiAllocations? allocations;

  /// A API diz que o fundo não tem imóveis. Ausência por falha não conta.
  bool get hasNoProperties => reasons.contains('no_properties');

  @override
  List<Object?> get props => [
    ticker,
    source,
    fetchedAt,
    name,
    cnpj,
    segmentType,
    segment,
    managementType,
    reasons,
    asOfDate,
    indicators,
    history,
    vacancy,
    vacancyHistory,
    properties,
    allocations,
  ];
}

final class FiiMonth extends Equatable {
  const FiiMonth({
    required this.referenceDate,
    this.pvp,
    this.dividendYield12mPct,
    this.navPerShare,
    this.totalInvestors,
  });

  final DateTime referenceDate;
  final double? pvp, dividendYield12mPct;

  /// Em reais.
  final double? navPerShare;
  final int? totalInvestors;

  @override
  List<Object?> get props => [
    referenceDate,
    pvp,
    dividendYield12mPct,
    navPerShare,
    totalInvestors,
  ];
}

final class FiiVacancy extends Equatable {
  const FiiVacancy({
    required this.referenceDate,
    required this.propertyCount,
    this.vacancyPct,
    this.averageVacancyPct,
    this.totalAreaM2,
  });

  final DateTime referenceDate;
  final int propertyCount;
  final double? vacancyPct, averageVacancyPct, totalAreaM2;

  @override
  List<Object?> get props => [
    referenceDate,
    propertyCount,
    vacancyPct,
    averageVacancyPct,
    totalAreaM2,
  ];
}

final class FiiVacancyPoint extends Equatable {
  const FiiVacancyPoint(this.referenceDate, this.vacancyPct);
  final DateTime referenceDate;
  final double? vacancyPct;

  @override
  List<Object?> get props => [referenceDate, vacancyPct];
}

final class FiiProperty extends Equatable {
  const FiiProperty({
    required this.name,
    this.propertyClass,
    this.areaM2,
    this.vacancyPct,
    this.delinquencyPct,
    this.revenueSharePct,
  });

  final String name;
  final String? propertyClass;
  final double? areaM2, vacancyPct, delinquencyPct, revenueSharePct;

  @override
  List<Object?> get props => [
    name,
    propertyClass,
    areaM2,
    vacancyPct,
    delinquencyPct,
    revenueSharePct,
  ];
}

final class FiiAllocations extends Equatable {
  const FiiAllocations(this.referenceDate, this.items);
  final DateTime referenceDate;
  final List<FiiAllocation> items;

  @override
  List<Object?> get props => [referenceDate, items];
}

final class FiiAllocation extends Equatable {
  const FiiAllocation({required this.assetClass, this.valueBn, this.sharePct});

  /// O código da fonte, como `real_estate`.
  final String assetClass;

  /// Nulos em `real_estate`, de que a fonte só traz a contagem. A fração das
  /// demais é sobre a soma das classes com valor, e não sobre o fundo inteiro.
  final double? valueBn, sharePct;

  @override
  List<Object?> get props => [assetClass, valueBn, sharePct];
}

enum ScreenerMarket {
  acoes('acoes'),
  fiis('fiis'),
  fundosListados('fundos-listados');

  const ScreenerMarket(this.code);
  final String code;

  Set<ScreenerKey> get keys => switch (this) {
    acoes => const {
      ScreenerKey.pl,
      ScreenerKey.pvp,
      ScreenerKey.dividendYieldPct,
      ScreenerKey.roePct,
      ScreenerKey.netMarginPct,
      ScreenerKey.ebitdaMarginPct,
      ScreenerKey.netDebtToEbitda,
      ScreenerKey.evEbitda,
      ScreenerKey.revenueGrowthPct,
      ScreenerKey.marketCapBn,
    },
    fiis || fundosListados => const {
      ScreenerKey.pvp,
      ScreenerKey.dividendYieldPct,
      ScreenerKey.lastDividend,
      ScreenerKey.equityBn,
      ScreenerKey.totalInvestors,
      ScreenerKey.dailyTradedValueMn,
      ScreenerKey.change12mPct,
    },
  };
}

/// Indicadores que o buscador filtra, ordena e devolve. O nome é o da API.
enum ScreenerKey {
  pl(ReadingUnit.multiple),
  pvp(ReadingUnit.multiple),
  dividendYieldPct(ReadingUnit.percent),
  roePct(ReadingUnit.percent),
  netMarginPct(ReadingUnit.percent),
  ebitdaMarginPct(ReadingUnit.percent),
  netDebtToEbitda(ReadingUnit.multiple),
  evEbitda(ReadingUnit.multiple),
  revenueGrowthPct(ReadingUnit.percent),
  marketCapBn(ReadingUnit.brlBn),
  lastDividend(ReadingUnit.brl),
  equityBn(ReadingUnit.brlBn),
  totalInvestors(ReadingUnit.count),
  dailyTradedValueMn(ReadingUnit.brlMn),
  change12mPct(ReadingUnit.percent);

  const ScreenerKey(this.unit);
  final ReadingUnit unit;
}

enum ScreenerColumn { symbol, name, price, changePct }

/// A coluna que ordena: um indicador do mercado ou um dado do ativo.
final class ScreenerSort extends Equatable {
  const ScreenerSort.metric(ScreenerKey this.metric, {this.descending = true})
    : column = null;
  const ScreenerSort.column(
    ScreenerColumn this.column, {
    this.descending = false,
  }) : metric = null;

  final ScreenerKey? metric;
  final ScreenerColumn? column;
  final bool descending;

  String get code => metric?.name ?? column!.name;

  @override
  List<Object?> get props => [metric, column, descending];
}

/// Limites inclusivos. Percentual em pontos percentuais: 15, e não 0,15.
typedef ScreenerRange = ({double? min, double? max});

final class ScreenerQuery extends Equatable {
  const ScreenerQuery({
    required this.market,
    this.search = '',
    this.sector,
    this.sort,
    this.ranges = const {},
    this.page = 1,
    this.limit = 20,
  });

  static const maxLimit = 60, maxPage = 10000;

  final ScreenerMarket market;
  final String search;

  /// Um dos nomes que a página anterior trouxe em `sectors`.
  final String? sector;

  /// Nula, vale a ordem padrão da API para o mercado.
  final ScreenerSort? sort;
  final Map<ScreenerKey, ScreenerRange> ranges;
  final int page, limit;

  @override
  List<Object?> get props => [
    market,
    search,
    sector,
    sort,
    ranges,
    page,
    limit,
  ];
}

final class ScreenerPage extends Equatable {
  const ScreenerPage({
    required this.items,
    required this.totalCount,
    required this.page,
    required this.hasMore,
    required this.sectors,
    required this.source,
    required this.fetchedAt,
  });

  final List<ScreenerListing> items;
  final int totalCount, page;
  final bool hasMore;

  /// Os setores do que passa pelos limites. Em FIIs, o segmento. Em Fundos
  /// Listados, o tipo do fundo.
  final List<String> sectors;
  final String source;
  final DateTime fetchedAt;

  @override
  List<Object?> get props => [
    items,
    totalCount,
    page,
    hasMore,
    sectors,
    source,
    fetchedAt,
  ];
}

final class ScreenerListing extends Equatable {
  const ScreenerListing({
    required this.symbol,
    required this.name,
    required this.assetClass,
    this.sector,
    this.price,
    this.changePct,
    this.metrics = const {},
  });

  final String symbol, name;

  /// Como a API escreve: `Ações BR`, `FIIs` ou `Fundos Listados`.
  final String assetClass;
  final String? sector;

  /// Preço de mercado, público.
  final double? price;
  final double? changePct;

  /// Só o que a fonte informou. Indicador restrito não aparece.
  final Map<ScreenerKey, double> metrics;

  @override
  List<Object?> get props => [
    symbol,
    name,
    assetClass,
    sector,
    price,
    changePct,
    metrics,
  ];
}

/// Indicadores por ativo. O nome é o da API.
enum FundamentalKey {
  pl(ReadingUnit.multiple),
  pvp(ReadingUnit.multiple),
  roePct(ReadingUnit.percent),
  dividendYieldPct(ReadingUnit.percent),
  evEbitda(ReadingUnit.multiple),
  roicPct(ReadingUnit.percent),
  ffoYieldPct(ReadingUnit.percent),
  vacancyPct(ReadingUnit.percent),
  lpa(ReadingUnit.brl),
  vpa(ReadingUnit.brl);

  const FundamentalKey(this.unit);
  final ReadingUnit unit;
}

/// O resultado da conferência interna de um indicador.
enum IndicatorAgreement { single, consistent, divergent, unknown }

final class IndicatorOrigin extends Equatable {
  const IndicatorOrigin({required this.source, required this.agreement});

  /// A fonte escolhida. Com o indicador retido, é [withheld].
  final String source;
  final IndicatorAgreement agreement;

  static const withheld = 'withheld';

  /// A fonte principal da API. As outras são o cálculo próprio dela.
  static const provider = 'brapi';

  @override
  List<Object?> get props => [source, agreement];
}

/// A vacância que o gestor do fundo informa, pelo aluguel. A física é
/// [FundamentalKey.vacancyPct].
final class FinancialVacancy extends Equatable {
  const FinancialVacancy({
    required this.valuePct,
    required this.referenceMonth,
    required this.validUntil,
    this.source,
    this.document,
  });

  final double valuePct;
  final DateTime referenceMonth;

  /// O último dia em que ela vale, no horário de São Paulo.
  final DateTime validUntil;
  final String? source;

  /// O endereço do relatório.
  final String? document;

  bool get fromManager => source == 'manager_report';

  /// A API já não manda a vencida. A conferência cobre a resposta guardada.
  bool validAt(DateTime now) {
    final local = now.toUtc().subtract(const Duration(hours: 3));
    return !DateTime(local.year, local.month, local.day).isAfter(validUntil);
  }

  @override
  List<Object?> get props => [
    valuePct,
    referenceMonth,
    validUntil,
    source,
    document,
  ];
}

/// Por que a BRAPI não trouxe os indicadores de um ativo.
enum ProviderGap {
  /// Não há coleta do mercado.
  notCollected('brapi_not_collected'),

  /// A coleta não tem o ativo.
  notListed('brapi_not_listed'),

  /// A coleta tem mais de um dia.
  stale('brapi_stale');

  const ProviderGap(this.code);

  /// O nome na API.
  final String code;
}

/// Indicadores de um ativo, com a origem de cada um.
final class TickerFundamentals extends Equatable {
  const TickerFundamentals({
    required this.ticker,
    required this.assetClass,
    required this.source,
    required this.collectedAt,
    required this.stale,
    this.name,
    this.values = const {},
    this.origins = const {},
    this.financialVacancy,
    this.yieldOrigin,
    this.providerGap,
  });

  final String ticker, assetClass, source;
  final String? name;
  final DateTime collectedAt;

  /// A coleta tem mais de um dia.
  final bool stale;
  final Map<FundamentalKey, double> values;

  /// Vazia fora da B3: a API não confere esses indicadores.
  final Map<FundamentalKey, IndicatorOrigin> origins;
  final FinancialVacancy? financialVacancy;

  /// Só quando o DY veio da leitura do fundo.
  final YieldOrigin? yieldOrigin;
  final ProviderGap? providerGap;

  /// A conferência interna difere. O valor é o da API assim mesmo.
  bool divergent(FundamentalKey key) =>
      origins[key]?.agreement == IndicatorAgreement.divergent;

  /// A API tem o número e não o publica.
  bool withheld(FundamentalKey key) =>
      origins[key]?.source == IndicatorOrigin.withheld;

  @override
  List<Object?> get props => [
    ticker,
    assetClass,
    source,
    name,
    collectedAt,
    stale,
    values,
    origins,
    financialVacancy,
    yieldOrigin,
    providerGap,
  ];
}

/// Indicadores de uma posição, do cálculo próprio da API. Saldos que a resposta
/// também traz ficam de fora: são dinheiro da pessoa e a carteira já os tem.
final class PositionFundamentals extends Equatable {
  const PositionFundamentals({
    required this.ticker,
    required this.assetClass,
    required this.source,
    required this.collectedAt,
    this.values = const {},
    this.provisional = const {},
  });

  final String ticker, assetClass, source;
  final DateTime collectedAt;
  final Map<FundamentalKey, double> values;

  /// Os indicadores que a API marca como provisórios.
  final Set<FundamentalKey> provisional;

  @override
  List<Object?> get props => [
    ticker,
    assetClass,
    source,
    collectedAt,
    values,
    provisional,
  ];
}
