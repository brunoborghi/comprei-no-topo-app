import 'package:comprei_no_topo_app/core/widgets/charts/cnt_year_rings.dart';

/// O que a aba Hábitos mostra, já apurado. Na etapa 0 vem de uma fixture de
/// protótipo.
class JourneyHabitsView {
  const JourneyHabitsView({
    required this.years,
    required this.streak,
    required this.contributedMonths,
    required this.totalMonths,
    required this.closing,
    required this.closed,
    required this.closedStreak,
    required this.balancedStreak,
    required this.taxStreak,
    this.graceMonth,
    this.closedSince,
  });

  /// Do mais antigo ao mais recente. Nunca vazio.
  final List<CntRingYear> years;

  /// Meses seguidos com aporte, com a folga dentro da conta.
  final int streak;

  /// Desde o primeiro mês da carteira.
  final int contributedMonths, totalMonths;

  /// "agosto de 2025". Nulo quando a sequência atual não usou folga.
  final String? graceMonth;

  /// O último mês que pode ser fechado, e se já foi.
  final JourneyClosingView closing;
  final bool closed;

  /// Fechamentos seguidos: todos, com a alocação na meta e com o imposto em dia.
  final int closedStreak, balancedStreak, taxStreak;

  /// "dezembro de 2025", o começo de [closedStreak].
  final String? closedSince;
}

/// Situação do imposto de um mês, pelos registros da própria pessoa.
enum JourneyTaxStatus {
  paid('DARF pago'),
  due('DARF a pagar'),
  below('Abaixo do mínimo'),
  none('Sem DARF');

  const JourneyTaxStatus(this.label);

  final String label;
}

/// O que o roteiro do fechamento mostra em cada passo.
class JourneyClosingView {
  const JourneyClosingView({
    required this.month,
    required this.incomeBrl,
    required this.payments,
    required this.contributed,
    this.allocation,
    this.tax,
  });

  /// "novembro".
  final String month;
  final double incomeBrl;
  final int payments;
  final bool contributed;

  /// Nulo sem metas por classe. [maxGapPp] é o maior desvio de uma classe.
  final ({bool balanced, double maxGapPp})? allocation;

  /// Nulo quando não foi possível conferir.
  final JourneyTaxStatus? tax;
}
