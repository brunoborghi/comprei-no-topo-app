import 'package:equatable/equatable.dart';

/// Os proventos que a Visão geral mostra, já calculados pela mesma conta da tela
/// Proventos. A carteira não conhece aquela área: quem monta a tela entrega.
final class OverviewIncome extends Equatable {
  OverviewIncome({
    required this.year,
    required Iterable<double> receivedByMonth,
    required Iterable<double> announcedByMonth,
    required this.averageYearBrl,
    required this.received12mBrl,
    required this.average12mBrl,
    required this.yieldOnCostPct,
    this.currentMonth,
    this.partial = false,
  }) : receivedByMonth = List.unmodifiable(receivedByMonth),
       announcedByMonth = List.unmodifiable(announcedByMonth);

  final int year;

  /// De janeiro a dezembro de [year]. O anunciado ainda não foi pago.
  final List<double> receivedByMonth, announcedByMonth;

  /// Recebido em [year] dividido por 12, a média da tela Proventos.
  final double averageYearBrl;
  final double received12mBrl, average12mBrl;

  /// Nulo sem valor investido.
  final double? yieldOnCostPct;

  /// De 0 a 11, quando [year] é o ano corrente.
  final int? currentMonth;

  /// O registro de proventos está incompleto.
  final bool partial;

  bool get hasYear =>
      receivedByMonth.any((v) => v > 0) || announcedByMonth.any((v) => v > 0);

  @override
  List<Object?> get props => [
    year,
    receivedByMonth,
    announcedByMonth,
    averageYearBrl,
    received12mBrl,
    average12mBrl,
    yieldOnCostPct,
    currentMonth,
    partial,
  ];
}
