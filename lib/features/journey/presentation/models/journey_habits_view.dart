import 'package:comprei_no_topo_app/core/utils/cnt_chart_parts.dart'
    show monthNames;
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_year_rings.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/contribution_streak.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_habits.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/prepare_month_closing.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:equatable/equatable.dart';

/// "novembro", ou "novembro de 2026" com [year], de um mês `AAAA-MM`.
String closingMonthName(String month, {bool year = false}) =>
    _monthName(ClosingMonths.index(month)!, year: year);

String _monthName(int index, {bool year = true}) =>
    '${monthNames[index % 12]}${year ? ' de ${index ~/ 12}' : ''}';

/// "Novembro".
String closingCapital(String month) =>
    '${month[0].toUpperCase()}${month.substring(1)}';

/// O que a aba Hábitos mostra, já apurado.
class JourneyHabitsView extends Equatable {
  const JourneyHabitsView({
    required this.years,
    required this.streak,
    required this.longest,
    required this.contributedMonths,
    required this.totalMonths,
    this.graceMonth,
    this.endedStreak,
    this.closings,
  });

  factory JourneyHabitsView.of(
    JourneyHabits habits, {
    bool announceEnd = false,
  }) {
    final streak = habits.contributions;
    final known = streak.months.keys;
    final first = known.isEmpty ? null : known.reduce((a, b) => a < b ? a : b);
    return JourneyHabitsView(
      years: [
        if (first != null)
          for (var year = first ~/ 12; year <= habits.today.year; year++)
            CntRingYear(year, [
              for (var month = 0; month < 12; month++)
                switch (streak.months[year * 12 + month]) {
                  ContributionStatus.contribution => CntRingMonth.contribution,
                  ContributionStatus.grace => CntRingMonth.grace,
                  ContributionStatus.missed => CntRingMonth.missed,
                  null => CntRingMonth.outside,
                },
            ]),
      ],
      streak: streak.length,
      longest: streak.longest,
      contributedMonths: streak.contributed,
      totalMonths: known.length,
      graceMonth: switch (streak.current?.grace) {
        final month? => _monthName(month),
        null => null,
      },
      endedStreak: announceEnd ? streak.ended?.length : null,
      closings: switch (habits.closings) {
        final reading? => JourneyClosingsView.of(reading, streak),
        null => null,
      },
    );
  }

  /// Do mais antigo ao mais recente. Vazio sem história.
  final List<CntRingYear> years;

  /// Meses seguidos com aporte, com a folga dentro da conta, e o recorde.
  final int streak, longest;

  /// Desde o primeiro mês da carteira. Meses sem informação ficam fora.
  final int contributedMonths, totalMonths;

  /// "agosto de 2025". Nulo quando a sequência atual não usou folga.
  final String? graceMonth;

  /// Os meses da sequência que acabou, quando é a vez de contar isso.
  final int? endedStreak;

  /// Nulo quando os fechamentos não puderam ser lidos.
  final JourneyClosingsView? closings;

  @override
  List<Object?> get props => [
    years,
    streak,
    longest,
    contributedMonths,
    totalMonths,
    graceMonth,
    endedStreak,
    closings,
  ];
}

/// O fechamento do mês e as sequências dele.
class JourneyClosingsView extends Equatable {
  const JourneyClosingsView({
    required this.month,
    required this.closed,
    required this.closedStreak,
    required this.balancedStreak,
    required this.taxStreak,
    this.latest,
    this.previous,
    this.closedSince,
  });

  factory JourneyClosingsView.of(
    ClosingsReading reading,
    ContributionStreak streak,
  ) => JourneyClosingsView(
    month: switch (reading.month) {
      final month? => closingMonthName(month),
      null => null,
    },
    closed: reading.closed,
    latest: JourneyClosingView.of(reading.latest, streak),
    previous: JourneyClosingView.of(reading.previous, streak),
    closedStreak: reading.closedRun?.length ?? 0,
    balancedStreak: reading.balancedRun?.length ?? 0,
    taxStreak: reading.taxRun?.length ?? 0,
    closedSince: switch (reading.closedRun?.start) {
      final month? => closingMonthName(month, year: true),
      null => null,
    },
  );

  /// "novembro", o mês que acabou por último. Nulo se a carteira é mais nova.
  final String? month;
  final bool closed;

  /// O roteiro de [month] e o do mês anterior, quando ainda podem ser fechados.
  final JourneyClosingView? latest, previous;

  /// Fechamentos seguidos: todos, com a alocação na meta e com o imposto em dia.
  final int closedStreak, balancedStreak, taxStreak;

  /// "dezembro de 2025", o começo de [closedStreak].
  final String? closedSince;

  @override
  List<Object?> get props => [
    month,
    closed,
    latest,
    previous,
    closedStreak,
    balancedStreak,
    taxStreak,
    closedSince,
  ];
}

/// Como o roteiro diz a situação do imposto. As mesmas palavras do Imposto de
/// Renda.
String closingTaxLabel(ClosingTax? tax) => switch (tax) {
  ClosingTax.paid => 'DARF pago',
  ClosingTax.due => 'DARF a pagar',
  ClosingTax.below => 'Abaixo do mínimo',
  ClosingTax.none => 'Sem DARF',
  null => 'A conferir',
};

/// O que o roteiro do fechamento mostra em cada passo. O imposto vem à parte.
class JourneyClosingView extends Equatable {
  const JourneyClosingView({
    required this.id,
    required this.month,
    required this.incomeBrl,
    required this.received,
    required this.contributed,
    this.incomeYear,
    this.contributionYear,
    this.streak = 0,
    this.hasTargets = true,
    this.allocation,
    this.classes = const [],
    this.magic = const [],
  });

  static JourneyClosingView? of(
    MonthClosingDraft? draft,
    ContributionStreak streak,
  ) => draft == null
      ? null
      : JourneyClosingView(
          id: draft.month,
          month: closingMonthName(draft.month),
          incomeBrl: draft.incomeBrl,
          received: draft.received,
          incomeYear: draft.incomeYear,
          contributed: draft.contributed,
          contributionYear: _contributionYear(draft.month, streak),
          streak: streak.length,
          hasTargets: draft.hasTargets,
          allocation: switch ((draft.balanced, draft.maxGapPp)) {
            (final balanced?, final gap?) => (
              balanced: balanced,
              maxGapPp: gap,
            ),
            _ => null,
          },
          classes: draft.classes,
          magic: draft.magic,
        );

  static List<bool?> _contributionYear(
    String month,
    ContributionStreak streak,
  ) {
    final last = ClosingMonths.index(month)!;
    return [
      for (var i = last - 11; i <= last; i++)
        switch (streak.months[i]) {
          ContributionStatus.contribution => true,
          ContributionStatus.grace || ContributionStatus.missed => false,
          null => null,
        },
    ];
  }

  /// `AAAA-MM`.
  final String id;

  /// "novembro".
  final String month;

  /// Nulos quando a origem não informa.
  final double? incomeBrl;
  final List<ClosingPayment>? received;
  final bool? contributed;

  /// Doze meses até [id]: o recebido e se houve aporte. Nulo é mês sem dado.
  final List<double?>? incomeYear;
  final List<bool?>? contributionYear;

  /// Meses seguidos com aporte, hoje.
  final int streak;

  /// Falso, a pessoa não definiu metas por classe.
  final bool hasTargets;

  /// [maxGapPp] é o maior desvio de uma classe. Nulo sem meta ou sem os pesos.
  final ({bool balanced, double maxGapPp})? allocation;

  /// O peso de cada classe diante da meta. Vazio sem [allocation].
  final List<ClassAllocationEntry> classes;

  /// Os tickers no Magic Number.
  final List<String> magic;

  /// De 1 a 12.
  int get number => ClosingMonths.index(id)! % 12 + 1;

  @override
  List<Object?> get props => [
    id,
    month,
    incomeBrl,
    received,
    contributed,
    incomeYear,
    contributionYear,
    streak,
    hasTargets,
    allocation,
    classes,
    magic,
  ];
}
