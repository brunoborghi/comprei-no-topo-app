import 'dart:math' as math;

import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';

/// Saldo no fechamento de um mês, da carteira ou de uma posição.
typedef MonthBalance = ({
  String month,

  /// Nome do mês como veio da origem.
  String label,

  /// Fim do mês ou, no mês em andamento, até onde o relatório vai. Nula quando
  /// a origem não diz o mês.
  DateTime? date,
  double? wealth,
  double? invested,

  /// Entrada de dinheiro no mês. Uma retirada não é aporte: vale zero. Nulo
  /// quando a origem não informa o fluxo.
  double? contribution,
});

/// O saldo de agora, com a posição toda precificada.
typedef CurrentBalance = ({String month, double balance, double invested});

/// Séries mensais de saldo, com a data de cada ponto. Só organiza o que o
/// servidor já calculou.
abstract final class WealthHistory {
  /// A carteira inteira. [omitCurrent] tira o mês corrente: uma posição sem
  /// preço desenharia uma perda que não houve.
  static List<MonthBalance> wallet(
    List<MonthlyWealthPointEntity> history,
    ReturnReport? report, {
    CurrentBalance? current,
    bool omitCurrent = false,
  }) {
    final points = report?.portfolio?.points ?? const <ReturnPoint>[];
    final through = report?.through;
    final flows = {
      for (final point in points)
        if ((point.input.month, point.input.flow)
            case (final month?, final flow?) when flow.isFinite)
          month: math.max(0.0, flow),
    };
    final byMonth = <String, MonthBalance>{
      for (final p in history)
        p.month: (
          month: p.month,
          label: p.label,
          date: closing(p.month, through),
          wealth: p.wealthBrl,
          invested: p.investedBrl,
          contribution: flows[p.month],
        ),
    };
    for (final MonthBalance point in _months(points, through)) {
      byMonth.putIfAbsent(point.month, () => point);
    }
    if (omitCurrent && current != null) byMonth.remove(current.month);
    final keys = byMonth.keys.toList()..sort();
    // Só o ponto provisório acompanha a cotação de agora.
    final last = report?.management.daily?.months.lastOrNull;
    if (current != null &&
        current.balance.isFinite &&
        current.balance > 0 &&
        current.invested.isFinite &&
        keys.lastOrNull == current.month &&
        through != null &&
        through.startsWith('${current.month}-') &&
        last != null &&
        last.month == current.month &&
        last.provisional) {
      final old = byMonth[current.month]!;
      byMonth[current.month] = (
        month: old.month,
        label: old.label,
        date: old.date,
        wealth: current.balance,
        invested: current.invested,
        contribution: old.contribution,
      );
    }
    return [for (final key in keys) byMonth[key]!];
  }

  /// A carteira de [snapshot] com o saldo de agora. O mês corrente é o de
  /// Brasília.
  static List<MonthBalance> ofSnapshot(
    PortfolioSnapshot snapshot, {
    required double? balance,
    required double? invested,
    DateTime? now,
  }) => wallet(
    snapshot.consolidatedHistory,
    snapshot.returnReport,
    current: balance == null || invested == null
        ? null
        : (
            month: (now ?? DateTime.now())
                .toUtc()
                .subtract(const Duration(hours: 3))
                .toIso8601String()
                .substring(0, 7),
            balance: balance,
            invested: invested,
          ),
    omitCurrent: snapshot.assets.any((asset) => asset.lacksValuation),
  );

  /// A posição de [ticker], do relatório de retorno. Vazia quando o servidor
  /// não acompanha o ativo.
  static List<MonthBalance> position(ReturnReport? report, String ticker) {
    final key = ticker.trim().toUpperCase();
    final series = report?.instruments
        .where((series) => series.key?.trim().toUpperCase() == key)
        .firstOrNull;
    if (series == null) return const [];
    return _months(series.points, report!.through).toList()
      ..sort((a, b) => a.month.compareTo(b.month));
  }

  static Iterable<MonthBalance> _months(
    Iterable<ReturnPoint> points,
    String? through,
  ) sync* {
    for (final point in points) {
      final input = point.input, month = input.month;
      if (month == null || input.capital == null) continue;
      final date = closing(month, through);
      if (date == null) continue;
      final flow = input.flow;
      yield (
        month: month,
        label: month,
        date: date,
        wealth: input.balance,
        invested: input.capital,
        contribution: flow == null || !flow.isFinite
            ? null
            : math.max(0.0, flow),
      );
    }
  }

  /// Último dia de [month], ou [through] quando ele cai no mês. Nulo quando
  /// [month] não é `AAAA-MM`.
  static DateTime? closing(String month, String? through) {
    final index = ManagementReport.monthIndex(month);
    if (index == null) return null;
    final partial = through != null && through.startsWith('$month-')
        ? DateTime.tryParse(through)
        : null;
    return partial == null
        ? DateTime(index ~/ 12, index % 12 + 2, 0)
        : DateTime(partial.year, partial.month, partial.day);
  }
}
