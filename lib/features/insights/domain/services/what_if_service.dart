import 'package:comprei_no_topo_app/features/insights/domain/entities/what_if.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/wealth_history.dart';

/// Refaz a história da carteira com o mesmo dinheiro em outro rendimento:
/// `S(m) = S(m-1) × (1 + r(m)) + fluxo(m)`, em que o fluxo é o que entrou menos
/// o que saiu no mês.
abstract final class WhatIfService {
  static bool hasContributions(Iterable<double> flows) =>
      flows.any((flow) => flow > 0);

  /// [balances] em ordem. [flows] vai de "AAAA-MM" aos aportes menos as
  /// retiradas do mês, em reais; [cdi] e [ibov], ao percentual do mês. Um
  /// cenário sem nenhum mês comparável fica de fora.
  static List<WhatIf> scenarios(
    List<MonthBalance> balances, {
    required Map<String, double> flows,
    required Map<String, double> cdi,
    required Map<String, double> ibov,
  }) {
    if (!hasContributions(flows.values)) return const [];
    // Antes do primeiro aporte não há o que comparar.
    final history = balances
        .skipWhile((m) => m.wealth == 0 && (flows[m.month] ?? 0) == 0)
        .toList();
    return [
      ?_scenario(WhatIfId.cdi, history, flows, cdi),
      ?_scenario(WhatIfId.ibov, history, flows, ibov),
    ];
  }

  static WhatIf? _scenario(
    WhatIfId id,
    List<MonthBalance> balances,
    Map<String, double> flows,
    Map<String, double> rates,
  ) {
    var months = <WhatIfMonth>[];
    var compared = false, partial = false, broken = false;
    double? balance;
    int? before;
    for (final (i, point) in balances.indexed) {
      final month = ManagementReport.monthIndex(point.month);
      if (month == null) return null;
      if (before != null && month != before + 1) {
        balance = null;
        broken = true;
      }
      before = month;
      final wealth = point.wealth, flow = flows[point.month];
      // O aporte do primeiro mês da história ainda não rendeu, e o índice dele
      // não faz falta.
      final rate = i == 0 ? 0.0 : rates[point.month];
      final previous = balance;
      final next = wealth == null || flow == null || rate == null
          ? null
          : previous != null
          ? previous * (1 + rate / 100) + flow
          // Um saldo que já existia, sem aporte no mês, também é ponto de
          // partida. Depois de um mês sem saldo, as duas linhas saem juntas.
          : i == 0 && flow > 0
          ? flow
          : wealth;
      // Um dado ausente interrompe a conta, e também a retirada que zera a
      // carteira ou o cenário. Ela recomeça do saldo da carteira no fim do mês
      // que falhou; sem mês seguinte, acaba antes dele.
      if (wealth == null || wealth <= 0 || next == null || next <= 0) {
        balance = wealth;
        broken = true;
        continue;
      }
      if (broken) {
        months = [];
        compared = broken = false;
        partial = true;
      }
      compared = compared || previous != null;
      balance = next;
      months.add((
        month: DateTime(month ~/ 12, month % 12 + 1),
        portfolioBrl: wealth,
        scenarioBrl: next,
      ));
    }
    if (!compared) return null;
    final last = months.last;
    return WhatIf(
      id: id,
      months: months,
      differencePct: (last.portfolioBrl / last.scenarioBrl - 1) * 100,
      partial: partial,
    );
  }
}
