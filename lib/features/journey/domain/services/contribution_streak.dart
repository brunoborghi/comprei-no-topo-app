import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/wealth_history.dart';
import 'package:equatable/equatable.dart';

enum ContributionStatus {
  contribution,

  /// Sem aporte, mas perdoado.
  grace,
  missed,
}

/// Uma sequência de meses com aporte. As pontas são meses com aporte, contados
/// desde o ano zero.
final class ContributionRun extends Equatable {
  const ContributionRun({required this.months, this.grace});

  /// Os meses que contam, em ordem: os com aporte e a folga entre eles.
  final List<int> months;

  /// A última folga usada, mesmo no fim da sequência.
  final int? grace;

  int get start => months.first;
  int get length => months.length;

  @override
  List<Object?> get props => [months, grace];
}

/// A constância de aportes, lida dos saldos mensais. Função pura: nada é gravado.
final class ContributionStreak extends Equatable {
  const ContributionStreak._({
    required this.months,
    required this.runs,
    required this.active,
  });

  /// [now] é o dia de hoje. Um mês com aporte conta. Um mês sem aporte é folga se
  /// não houve outra nos 11 anteriores e se o seguinte não repete. Um mês sem
  /// informação não conta, e a sequência só atravessa um de cada vez. O mês
  /// corrente só entra com aporte.
  factory ContributionStreak.of(Iterable<MonthBalance> balances, DateTime now) {
    final current = now.year * 12 + now.month - 1;
    final known = <int, bool>{};
    int? first;
    for (final point in balances) {
      final index = ClosingMonths.index(point.month);
      if (index == null || index > current) continue;
      if (first == null || index < first) first = index;
      if (point.contribution case final value? when value.isFinite) {
        known[index] = value > 0;
      }
    }
    if (known[current] == false) known.remove(current);
    final status = <int, ContributionStatus>{};
    final runs = <ContributionRun>[];
    var counted = <int>[];
    int? grace, lastGrace;
    void close() {
      if (counted.isNotEmpty) {
        runs.add(
          ContributionRun(months: List.unmodifiable(counted), grace: grace),
        );
      }
      counted = [];
      grace = null;
    }

    for (var i = first ?? current + 1; i <= current; i++) {
      switch (known[i]) {
        case true:
          // A folga só vale na contagem quando a sequência continua depois.
          if (grace case final day? when counted.isNotEmpty) {
            if (day > counted.last) counted.add(day);
          }
          counted.add(i);
          status[i] = ContributionStatus.contribution;
        case false:
          final repeated = known[i - 1] == false;
          final rested = lastGrace != null && i - lastGrace <= 11;
          if (counted.isNotEmpty && !repeated && !rested) {
            status[i] = ContributionStatus.grace;
            grace = lastGrace = i;
            continue;
          }
          // Dois seguidos: nem o primeiro foi folga.
          if (repeated && status[i - 1] == ContributionStatus.grace) {
            status[i - 1] = ContributionStatus.missed;
            grace = lastGrace = null;
            for (final entry in status.entries) {
              if (entry.value != ContributionStatus.grace) continue;
              lastGrace = entry.key;
              if (counted.isNotEmpty && entry.key > counted.first) {
                grace = entry.key;
              }
            }
          }
          status[i] = ContributionStatus.missed;
          close();
        case null when i != current:
          if (i > first! && known[i - 1] == null) close();
        case null:
          break;
      }
    }
    final active = counted.isNotEmpty;
    close();
    return ContributionStreak._(
      months: Map.unmodifiable(status),
      runs: List.unmodifiable(runs),
      active: active,
    );
  }

  /// A situação de cada mês conhecido. Um mês sem informação e o corrente sem
  /// aporte ficam fora.
  final Map<int, ContributionStatus> months;

  /// Todas as sequências, em ordem.
  final List<ContributionRun> runs;

  /// A última sequência ainda está de pé.
  final bool active;

  ContributionRun? get current => active ? runs.last : null;
  int get length => current?.length ?? 0;

  /// A que acabou por último, enquanto outra não começa.
  ContributionRun? get ended => active ? null : runs.lastOrNull;

  int get longest =>
      runs.fold(0, (best, run) => run.length > best ? run.length : best);

  /// O mês em que [run] completou [count]. Uma folga só conta quando vem outro
  /// aporte, e é ele que completa.
  int? completed(ContributionRun run, int count) => run.length < count
      ? null
      : run.months
            .skip(count - 1)
            .firstWhere((i) => months[i] == ContributionStatus.contribution);

  int get contributed => months.values
      .where((status) => status == ContributionStatus.contribution)
      .length;

  @override
  List<Object?> get props => [months, runs, active];
}
