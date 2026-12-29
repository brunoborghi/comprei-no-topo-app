import 'package:equatable/equatable.dart';

enum JourneyGroup { tops, marks, habits }

/// O que um marco registra. As próximas mudanças acrescentam valores. Não
/// renomear os existentes.
enum JourneyKind {
  start(JourneyGroup.marks),
  firstIncome(JourneyGroup.marks),
  wealthSummit(JourneyGroup.tops),
  incomeRecord(JourneyGroup.marks),
  anniversary(JourneyGroup.marks),
  topOvercome(JourneyGroup.tops),
  heldThroughDrop(JourneyGroup.tops),
  boughtTheDrop(JourneyGroup.tops),
  incomeStep(JourneyGroup.marks),
  contributionStreak(JourneyGroup.habits),
  closingStreak(JourneyGroup.habits),
  balancedStreak(JourneyGroup.habits),
  taxClear(JourneyGroup.habits),
  magicNumber(JourneyGroup.habits);

  const JourneyKind(this.group);
  final JourneyGroup group;
}

/// Um marco. Não traz o texto: a apresentação escolhe a frase pelo [kind] e pela
/// voz.
final class JourneyPin extends Equatable {
  const JourneyPin({
    required this.id,
    required this.kind,
    required this.date,
    this.since,
    this.ticker,
    this.pct,
    this.amountBrl,
    this.count,
    this.label,
  });

  /// O mesmo entre leituras, sem valor nem dado pessoal.
  final String id;
  final JourneyKind kind;

  /// Dia em UTC.
  final DateTime date;

  /// Fim do primeiro mês, quando o marco reúne uma sequência.
  final DateTime? since;
  final String? ticker;

  /// Percentual, sempre visível.
  final double? pct;

  /// Dinheiro, sempre mascarável.
  final double? amountBrl;

  /// Meses, anos, vezes ou, nas travessias e quedas, dias.
  final int? count;

  /// O nome do degrau da renda.
  final String? label;

  @override
  List<Object?> get props => [
    id,
    kind,
    date,
    since,
    ticker,
    pct,
    amountBrl,
    count,
    label,
  ];
}
