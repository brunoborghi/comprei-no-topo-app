import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_pin.dart';
import 'package:equatable/equatable.dart';

/// A retrospectiva de um ano. O que é nulo não tem dado e não aparece: nunca
/// vira zero. Os meses vão de 1 a 12.
final class JourneyYear extends Equatable {
  const JourneyYear({
    required this.year,
    required this.open,
    required this.monthsElapsed,
    required this.purchases,
    required this.incomeByMonth,
    required this.summitMonths,
    required this.wealthByMonth,
    required this.investingYears,
    required this.pins,
    this.contributionMonths,
    this.contributionsBrl,
    this.mostBought,
    this.incomeBrl,
    this.incomeGrowthPct,
    this.bestIncomeMonth,
    this.topPayer,
    this.topPayerSharePct,
    this.fromSummitPct,
    this.summitMonth,
    this.topsOvercome,
    this.longestCrossing,
  });

  final int year;

  /// O ano ainda não terminou.
  final bool open;
  final int monthsElapsed;

  /// Nulo quando a origem não informa as entradas de dinheiro.
  final Set<int>? contributionMonths;
  final double? contributionsBrl;
  final int purchases;
  final ({String ticker, int purchases})? mostBought;
  final double? incomeBrl;

  /// Doze posições. Nulo é mês sem provento.
  final List<double?> incomeByMonth;
  final double? incomeGrowthPct;
  final int? bestIncomeMonth;
  final String? topPayer;
  final double? topPayerSharePct;

  /// Meses que foram novo topo, antes de juntar as sequências.
  final Set<int> summitMonths;

  /// Quanto o último saldo do ano está abaixo do maior até ele. Zero é o topo.
  final double? fromSummitPct;

  /// Mês do maior saldo, quando é deste ano.
  final int? summitMonth;

  /// Doze posições, só para o desenho da linha.
  final List<double?> wealthByMonth;

  /// Anos completos desde a primeira compra, no fim do período.
  final int investingYears;
  final List<JourneyPin> pins;

  /// Topos superados no ano. Nulo antes de as velas chegarem.
  final int? topsOvercome;

  /// A maior travessia concluída no ano, com os dias em [JourneyPin.count].
  final JourneyPin? longestCrossing;

  @override
  List<Object?> get props => [
    year,
    open,
    monthsElapsed,
    contributionMonths,
    contributionsBrl,
    purchases,
    mostBought,
    incomeBrl,
    incomeByMonth,
    incomeGrowthPct,
    bestIncomeMonth,
    topPayer,
    topPayerSharePct,
    summitMonths,
    fromSummitPct,
    summitMonth,
    wealthByMonth,
    investingYears,
    pins,
    topsOvercome,
    longestCrossing,
  ];
}

/// A história inteira, pronta para a página.
final class Journey extends Equatable {
  const Journey({
    required this.pins,
    required this.years,
    required this.initialYear,
    this.months,
  });

  /// Do mais antigo ao mais recente.
  final List<JourneyPin> pins;

  /// Em ordem crescente. Vazio quando não há história.
  final List<JourneyYear> years;

  /// O ano que a página abre.
  final int initialYear;

  /// Meses completos desde a primeira compra. Nulo sem compra.
  final int? months;

  @override
  List<Object?> get props => [pins, years, initialYear, months];
}
