import 'package:equatable/equatable.dart';

/// Saldo de fechamento de um dia. Dia sem saldo calculável não existe na série:
/// nunca vira zero.
final class WealthDay extends Equatable {
  const WealthDay({
    required this.date,
    required this.balanceBrl,
    this.netFlowBrl,
    this.estimated = false,
    this.adjusted = false,
  });

  final DateTime date;
  final double balanceBrl;

  /// Compras menos vendas do dia. Nulo quando a origem não informou.
  final double? netFlowBrl;

  /// Algum ativo sem preço do próprio dia.
  final bool estimated;

  /// O saldo recebeu um ajuste de fechamento ou um saldo informado.
  final bool adjusted;

  @override
  List<Object?> get props => [
    date,
    balanceBrl,
    netFlowBrl,
    estimated,
    adjusted,
  ];
}

/// O patrimônio por dia de um período, de uma só revisão da carteira.
final class WealthDailySeries extends Equatable {
  WealthDailySeries({
    this.revision,
    this.from,
    this.through,
    this.unavailable = false,
    Iterable<WealthDay> days = const [],
  }) : days = List.unmodifiable(days);

  final int? revision;
  final DateTime? from, through;

  /// Carteira ainda sem a série. Não é erro.
  final bool unavailable;
  final List<WealthDay> days;

  /// O saldo do primeiro dia mais os aportes líquidos desde então: quanto a
  /// carteira teria sem rendimento. O fluxo do primeiro dia já está no saldo
  /// dele. Nulo quando falta o fluxo de algum dia.
  List<double>? get contributed {
    if (days.isEmpty) return null;
    var total = days.first.balanceBrl;
    final result = [total];
    for (final day in days.skip(1)) {
      final flow = day.netFlowBrl;
      if (flow == null) return null;
      result.add(total += flow);
    }
    return List.unmodifiable(result);
  }

  @override
  List<Object?> get props => [revision, from, through, unavailable, days];
}

/// O maior saldo de toda a série diária.
final class WealthPeak extends Equatable {
  const WealthPeak({
    required this.date,
    required this.balanceBrl,
    this.estimated = false,
  });

  final DateTime date;
  final double balanceBrl;
  final bool estimated;

  @override
  List<Object?> get props => [date, balanceBrl, estimated];
}

/// A maior queda do índice de retorno diário, em porcento e sem sinal.
final class MaxDrawdown extends Equatable {
  const MaxDrawdown({
    required this.pct,
    required this.peakDate,
    required this.troughDate,
    this.estimated = false,
    this.partial = false,
  });

  final double pct;
  final DateTime peakDate, troughDate;
  final bool estimated;

  /// Um mês sem cálculo dividiu a série. Vale o pior trecho.
  final bool partial;

  @override
  List<Object?> get props => [pct, peakDate, troughDate, estimated, partial];
}
