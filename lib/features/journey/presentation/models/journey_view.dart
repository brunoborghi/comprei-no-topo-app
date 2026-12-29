import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_journey_pin.dart';

/// O que a página Travessia mostra, já apurado. Na etapa 0 vem de uma fixture
/// de protótipo. O motor (tarefas 1 e 2) passa a preenchê-lo.
class JourneyView {
  const JourneyView({
    required this.months,
    required this.pinCount,
    required this.years,
  });

  /// Meses completos desde a primeira compra.
  final int months;
  final int pinCount;

  /// Em ordem crescente. Nunca vazio.
  final List<JourneyYearView> years;
}

/// Os números de um ano. O que é nulo não vira tela.
class JourneyYearView {
  const JourneyYearView({
    required this.year,
    required this.monthsElapsed,
    required this.contributionMonths,
    required this.incomeBrl,
    required this.incomeByMonth,
    required this.summitMonths,
    required this.investingYears,
    required this.wealth,
    this.bestIncomeMonth,
    this.incomeGrowthPct,
    this.topPayer,
    this.mostBought,
    this.fromSummitPct,
    this.summitMonth,
    this.marks = const [],
  });

  final int year;
  final int monthsElapsed;

  /// Meses de 1 a 12.
  final Set<int> contributionMonths, summitMonths;
  final double? incomeBrl;
  final List<double?> incomeByMonth;
  final int? bestIncomeMonth;
  final double? incomeGrowthPct;
  final ({String ticker, double sharePct})? topPayer;
  final ({String ticker, int purchases})? mostBought;

  /// Quanto o ano terminou abaixo do maior saldo. Zero é o próprio topo.
  final double? fromSummitPct;

  /// Mês do maior saldo, quando é deste ano.
  final int? summitMonth;

  /// Anos completos desde a primeira compra, no fim do período.
  final int investingYears;

  /// Saldo de cada mês, só para o desenho do cartão. Nunca vira texto.
  final List<double?> wealth;

  /// Do mais recente ao mais antigo.
  final List<JourneyMarkView> marks;
}

class JourneyMarkView {
  const JourneyMarkView({
    required this.group,
    required this.date,
    required this.title,
    this.amountBrl,
    this.detail,
  });

  final CntJourneyGroup group;
  final DateTime date;
  final String Function(CntVoiceCopy voice) title;
  final double? amountBrl;
  final String? detail;
}
