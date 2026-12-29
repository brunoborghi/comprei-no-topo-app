import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_parts.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_crossing_span.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_journey_pin.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/income_step.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_pin.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_year.dart';

/// O texto que não depende da preferência de tom.
const dryVoice = CntVoiceCopy();

/// O que a página Travessia mostra, já apurado pelo motor. O catálogo e os
/// testes visuais o preenchem com os números do protótipo.
class JourneyView {
  const JourneyView({
    required this.months,
    required this.pinCount,
    required this.years,
  });

  factory JourneyView.of(Journey journey) => JourneyView(
    months: journey.months,
    pinCount: journey.pins.length,
    years: [for (final year in journey.years) JourneyYearView.of(year)],
  );

  /// Meses completos desde a primeira compra. Nulo sem compra.
  final int? months;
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
    this.open = false,
    this.marks = const [],
    this.topsOvercome,
    this.longestCrossing,
  });

  factory JourneyYearView.of(JourneyYear year) => JourneyYearView(
    year: year.year,
    open: year.open,
    monthsElapsed: year.monthsElapsed,
    contributionMonths: year.contributionMonths,
    incomeBrl: year.incomeBrl,
    incomeByMonth: year.incomeByMonth,
    bestIncomeMonth: year.bestIncomeMonth,
    incomeGrowthPct: year.incomeGrowthPct,
    summitMonths: year.summitMonths,
    topPayer: switch ((year.topPayer, year.topPayerSharePct)) {
      (final ticker?, final share?) => (ticker: ticker, sharePct: share),
      _ => null,
    },
    mostBought: year.mostBought,
    fromSummitPct: year.fromSummitPct,
    summitMonth: year.summitMonth,
    investingYears: year.investingYears,
    wealth: year.wealthByMonth,
    marks: [for (final pin in year.pins.reversed) JourneyMarkView.of(pin)],
    topsOvercome: year.topsOvercome,
    longestCrossing: switch (year.longestCrossing) {
      JourneyPin(:final ticker?, :final count?, :final date) => (
        ticker: ticker,
        days: count,
        from: date.subtract(Duration(days: count)),
        to: date,
      ),
      _ => null,
    },
  );

  final int year;

  /// O ano ainda não terminou.
  final bool open;
  final int monthsElapsed;

  /// Meses de 1 a 12. Nulo quando a origem não informa os aportes.
  final Set<int>? contributionMonths;
  final Set<int> summitMonths;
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

  /// Topos superados no ano. Nulo enquanto os preços não chegam.
  final int? topsOvercome;

  /// A maior travessia concluída no ano, da compra à volta ao preço pago.
  final ({String ticker, int days, DateTime from, DateTime to})?
  longestCrossing;
}

class JourneyMarkView {
  const JourneyMarkView({
    required this.group,
    required this.date,
    required this.title,
    this.amountBrl,
    this.detail,
  });

  factory JourneyMarkView.of(JourneyPin pin) => JourneyMarkView(
    group: switch (pin.kind.group) {
      JourneyGroup.tops => CntJourneyGroup.tops,
      JourneyGroup.marks => CntJourneyGroup.marks,
      JourneyGroup.habits => CntJourneyGroup.habits,
    },
    date: pin.date,
    title: (voice) => switch (pin.kind) {
      JourneyKind.start => voice.journeyStart,
      JourneyKind.firstIncome => voice.firstIncome,
      JourneyKind.wealthSummit => voice.wealthSummit(pin.count ?? 1),
      JourneyKind.incomeRecord => voice.incomeRecord,
      JourneyKind.anniversary => voice.investingYears(pin.count ?? 1),
      JourneyKind.topOvercome => voice.topOvercome(
        crossingSpan(pin.count ?? 0),
      ),
      JourneyKind.heldThroughDrop => voice.heldThroughDrop(_drop(pin)),
      JourneyKind.boughtTheDrop => voice.boughtTheDrop(_drop(pin)),
      JourneyKind.incomeStep => _stepTitle(pin, voice),
      JourneyKind.contributionStreak => voice.contributionStreak(
        pin.count ?? 0,
      ),
      JourneyKind.closingStreak => voice.closingStreak(pin.count ?? 0),
      JourneyKind.balancedStreak => voice.balancedStreak(pin.count ?? 0),
      JourneyKind.taxClear => voice.taxClear,
      JourneyKind.magicNumber => voice.magicNumber(pin.ticker ?? ''),
    },
    amountBrl: pin.amountBrl,
    detail: switch (pin.kind) {
      JourneyKind.start || JourneyKind.firstIncome => pin.ticker,
      JourneyKind.wealthSummit => _summitSpan(pin),
      JourneyKind.incomeRecord =>
        'recebidos em ${monthNames[pin.date.month - 1]}',
      JourneyKind.anniversary => 'Desde a primeira compra',
      JourneyKind.topOvercome => '${pin.ticker} · ${_gain(pin.pct ?? 0)}',
      JourneyKind.heldThroughDrop =>
        '${pin.ticker} · '
            '${CntFormat.plural(pin.count ?? 0, 'dia', 'dias')} do pico à '
            'recuperação',
      JourneyKind.boughtTheDrop =>
        '${pin.ticker} · '
            '${CntFormat.plural(pin.count ?? 0, 'compra', 'compras')}',
      JourneyKind.incomeStep => 'Na média de 12 meses',
      JourneyKind.contributionStreak ||
      JourneyKind.closingStreak ||
      JourneyKind.balancedStreak => _since(pin),
      JourneyKind.taxClear => 'Pelos seus registros',
      JourneyKind.magicNumber => 'No fechamento mensal',
    },
  );

  static String? _since(JourneyPin pin) => switch (pin.since) {
    final since? => 'Desde ${monthNames[since.month - 1]} de ${since.year}',
    null => null,
  };

  static String _drop(JourneyPin pin) =>
      CntFormat.percent((pin.pct ?? 0).abs(), decimals: 0);

  static String _gain(double pct) {
    final rate = CntFormat.percent(pct.abs(), decimals: 1);
    return rate.contains(RegExp('[1-9]'))
        ? '$rate acima do preço pago'
        : 'no preço pago';
  }

  /// Nos degraus da meta, o texto é o seco nas duas vozes.
  static String _stepTitle(JourneyPin pin, CntVoiceCopy voice) {
    final step = pin.id.split('/').last, label = pin.label ?? 'o degrau';
    if (step == IncomeStep.wholeGoalId) return CntVoiceCopy.incomeGoal;
    return (IncomeStep.isGoalId(step) ? dryVoice : voice).incomeStep(label);
  }

  /// "Agosto a outubro". Com um mês só, a data já diz qual é.
  static String? _summitSpan(JourneyPin pin) {
    final date = pin.date, since = pin.since;
    if (since == null) {
      return date.month == 12 && date.day == 31
          ? 'O ano terminou no ponto mais alto'
          : null;
    }
    final first = monthNames[since.month - 1];
    return '${first[0].toUpperCase()}${first.substring(1)}'
        '${since.year == date.year ? '' : ' de ${since.year}'}'
        ' a ${monthNames[date.month - 1]}';
  }

  final CntJourneyGroup group;
  final DateTime date;
  final String Function(CntVoiceCopy voice) title;
  final double? amountBrl;
  final String? detail;
}
