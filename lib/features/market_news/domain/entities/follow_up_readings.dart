import 'package:equatable/equatable.dart';

// Leituras da mudança brapi-acompanhamento. Tudo aqui é público: nada some com
// os valores ocultos. Ausente é nulo, nunca zero.

/// Quem negociou, no agrupamento do formulário da CVM.
enum InsiderRole {
  controller,
  board,
  director,
  fiscalCouncil,
  statutoryBody,
  unknown,
}

enum InsiderDirection {
  buy('credit'),
  sell('debit');

  const InsiderDirection(this.wire);
  final String wire;
}

/// Total de um mês, por grupo e por sentido.
final class InsiderMonth extends Equatable {
  const InsiderMonth({
    required this.month,
    required this.role,
    required this.direction,
    this.quantity,
    this.volumeBrl,
  });

  /// Primeiro dia do mês.
  final DateTime month;
  final InsiderRole role;
  final InsiderDirection direction;
  final double? quantity, volumeBrl;

  @override
  List<Object?> get props => [month, role, direction, quantity, volumeBrl];
}

final class InsiderActivity extends Equatable {
  const InsiderActivity({this.latestReportDate, this.months = const []});

  /// Data do formulário mais recente.
  final DateTime? latestReportDate;

  /// Do mais antigo ao mais novo, até 24 meses. Mês sem negociação não vem.
  final List<InsiderMonth> months;

  @override
  List<Object?> get props => [latestReportDate, months];
}

final class OwnershipHolder extends Equatable {
  const OwnershipHolder({
    required this.name,
    this.kind,
    this.isController,
    this.totalPct,
    this.commonPct,
    this.preferredPct,
  });

  final String name;
  final String? kind;
  final bool? isController;
  final double? totalPct, commonPct, preferredPct;

  @override
  List<Object?> get props => [
    name,
    kind,
    isController,
    totalPct,
    commonPct,
    preferredPct,
  ];
}

final class OwnershipCounts extends Equatable {
  const OwnershipCounts({this.individuals, this.companies, this.institutions});
  final int? individuals, companies, institutions;

  @override
  List<Object?> get props => [individuals, companies, institutions];
}

final class OwnershipStructure extends Equatable {
  const OwnershipStructure({
    this.referenceDate,
    this.freeFloatPct,
    this.holders = const [],
    this.holderCounts,
  });

  final DateTime? referenceDate;
  final double? freeFloatPct;

  /// Até 15, na ordem da API.
  final List<OwnershipHolder> holders;
  final OwnershipCounts? holderCounts;

  @override
  List<Object?> get props => [
    referenceDate,
    freeFloatPct,
    holders,
    holderCounts,
  ];
}

/// Administradores e acionistas de uma ação da B3. Cada bloco pode faltar.
final class CompanyOwnership extends Equatable {
  const CompanyOwnership({
    required this.ticker,
    required this.source,
    required this.fetchedAt,
    this.companyName,
    this.reasons = const [],
    this.insiders,
    this.shareholders,
  });

  final String ticker, source;
  final DateTime fetchedAt;
  final String? companyName;

  /// O que falta na leitura. Texto em `readingReasonLabel`.
  final List<String> reasons;
  final InsiderActivity? insiders;
  final OwnershipStructure? shareholders;

  @override
  List<Object?> get props => [
    ticker,
    source,
    fetchedAt,
    companyName,
    reasons,
    insiders,
    shareholders,
  ];
}

enum OptionSide { call, put }

/// Onde a volatilidade implícita de hoje está na janela. Percentuais em pontos.
final class OptionVolatility extends Equatable {
  const OptionVolatility({
    this.date,
    this.impliedPct,
    this.rank,
    this.percentile,
    this.windowDays,
  });

  final DateTime? date;
  final double? impliedPct;

  /// De 0 a 100.
  final double? rank, percentile;
  final int? windowDays;

  @override
  List<Object?> get props => [date, impliedPct, rank, percentile, windowDays];
}

/// Vencimentos abertos de um ativo. Sem opções, [expirations] vem vazio e
/// [reasons] traz `no_options`.
final class OptionsOverview extends Equatable {
  const OptionsOverview({
    required this.ticker,
    required this.source,
    required this.fetchedAt,
    this.referenceDate,
    this.reasons = const [],
    this.expirations = const [],
    this.volatility,
  });

  final String ticker, source;
  final DateTime fetchedAt;

  /// Data de [volatility].
  final DateTime? referenceDate;
  final List<String> reasons;
  final List<DateTime> expirations;
  final OptionVolatility? volatility;

  @override
  List<Object?> get props => [
    ticker,
    source,
    fetchedAt,
    referenceDate,
    reasons,
    expirations,
    volatility,
  ];
}

/// Uma série. Sem negócio no pregão, preço e volume vêm nulos, e
/// [openInterest] pode existir.
final class OptionSeries extends Equatable {
  const OptionSeries({
    required this.symbol,
    required this.side,
    this.style,
    this.strike,
    this.close,
    this.bid,
    this.ask,
    this.trades,
    this.volume,
    this.openInterest,
    this.impliedVolatilityPct,
    this.delta,
    this.gamma,
    this.theta,
    this.vega,
  });

  final String symbol;
  final OptionSide side;
  final String? style;
  final double? strike, close, bid, ask, trades, volume, openInterest;
  final double? impliedVolatilityPct, delta, gamma;

  /// [theta] é por ano; [vega], por 1,00 de volatilidade.
  final double? theta, vega;

  @override
  List<Object?> get props => [
    symbol,
    side,
    style,
    strike,
    close,
    bid,
    ask,
    trades,
    volume,
    openInterest,
    impliedVolatilityPct,
    delta,
    gamma,
    theta,
    vega,
  ];
}

/// As séries de um vencimento, na ordem da API.
final class OptionChain extends Equatable {
  const OptionChain({
    required this.ticker,
    required this.expiration,
    required this.source,
    required this.fetchedAt,
    this.referenceDate,
    this.underlyingPrice,
    this.reasons = const [],
    this.series = const [],
  });

  final String ticker, source;
  final DateTime expiration, fetchedAt;

  /// Pregão das séries.
  final DateTime? referenceDate;
  final double? underlyingPrice;
  final List<String> reasons;
  final List<OptionSeries> series;

  @override
  List<Object?> get props => [
    ticker,
    expiration,
    source,
    fetchedAt,
    referenceDate,
    underlyingPrice,
    reasons,
    series,
  ];
}
