import 'package:comprei_no_topo_app/features/insights/domain/entities/what_if.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/wealth_history.dart';

/// Refaz a história da carteira com os mesmos aportes em outro rendimento:
/// `S(m) = S(m-1) × (1 + r(m)) + aporte(m)`.
abstract final class WhatIfService {
  static bool hasContributions(Iterable<MonthBalance> balances) =>
      balances.any((month) => (month.contribution ?? 0) > 0);

  /// [balances] em ordem. [cdi] e [ibov] vão de "AAAA-MM" ao percentual do mês.
  /// Um cenário sem nenhum mês comparável fica de fora.
  static List<WhatIf> scenarios(
    List<MonthBalance> balances, {
    required Map<String, double> cdi,
    required Map<String, double> ibov,
  }) => !hasContributions(balances)
      ? const []
      : [
          ?_scenario(WhatIfId.cdi, balances, cdi),
          ?_scenario(WhatIfId.ibov, balances, ibov),
        ];

  static WhatIf? _scenario(
    WhatIfId id,
    List<MonthBalance> balances,
    Map<String, double> rates,
  ) {
    // Um dado ausente interrompe a conta. O aporte do primeiro mês da história
    // ainda não rendeu, e o índice dele não faz falta.
    bool known(int i) =>
        balances[i].wealth != null &&
        balances[i].contribution != null &&
        (i == 0 || rates[balances[i].month] != null);
    bool follows(int i) {
      final month = ManagementReport.monthIndex(balances[i].month);
      final before = ManagementReport.monthIndex(balances[i - 1].month);
      return month != null && before != null && month == before + 1;
    }

    // O mês em andamento pode não ter índice: a comparação acaba antes dele.
    var end = balances.length - 1;
    while (end >= 0 && !known(end)) {
      end--;
    }
    if (end < 0) return null;
    var start = end;
    while (start > 0 && follows(start) && known(start - 1)) {
      start--;
    }

    // Depois de uma falha, parte do saldo da carteira no fim do mês que falhou.
    // Sem ele, as duas linhas saem juntas do primeiro mês conhecido.
    var balance = start > 0 && follows(start)
        ? balances[start - 1].wealth
        : null;
    var compared = false;
    final months = <WhatIfMonth>[];
    for (var i = start; i <= end; i++) {
      final wealth = balances[i].wealth!, added = balances[i].contribution!;
      if (balance != null) {
        balance = balance * (1 + rates[balances[i].month]! / 100) + added;
        compared = true;
      } else {
        // Um saldo que já existia, sem aporte no mês, também é ponto de partida.
        balance = i == 0 && added > 0 ? added : wealth;
      }
      final index = ManagementReport.monthIndex(balances[i].month);
      if (index == null) return null;
      months.add((
        month: DateTime(index ~/ 12, index % 12 + 1),
        portfolioBrl: wealth,
        scenarioBrl: balance,
      ));
    }
    final last = months.last;
    if (!compared || last.scenarioBrl <= 0) return null;
    return WhatIf(
      id: id,
      months: months,
      differencePct: (last.portfolioBrl / last.scenarioBrl - 1) * 100,
      partial: start > 0,
    );
  }
}
