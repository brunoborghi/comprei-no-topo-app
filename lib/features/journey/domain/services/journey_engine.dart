import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_input.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_pin.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_tops.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/closing_streaks.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/contribution_streak.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/income_trail.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/wealth_history.dart';

/// Um mês com saldo. [index] conta os meses desde o ano zero.
typedef KnownBalance = ({
  int index,
  DateTime date,
  double wealth,

  /// Superou todos os meses anteriores.
  bool summit,
});

/// Tira os marcos da história da carteira. Função pura: a mesma leitura dá os
/// mesmos marcos. Nenhum marco nasce de rentabilidade nem de número de
/// operações.
abstract final class JourneyEngine {
  /// Antes disto, quase todo mês seria novo topo ou recorde.
  static const _balancesBeforeSummit = 3, _monthsBeforeRecord = 6;

  /// Um recorde por poucos reais aconteceria quase todo mês.
  static const _recordStep = 1.2;

  /// [tops] é o que as velas já disseram de cada ativo.
  static List<JourneyPin> pins(
    JourneyInput input, {
    Iterable<TickerTops> tops = const [],
  }) {
    // Sem a história inteira não há "primeiro" nem "recorde".
    if (!input.complete) return const [];
    final start = _start(input);
    return List.unmodifiable(
      <JourneyPin>[
        ?start,
        ?_firstIncome(input),
        ..._summits(input),
        ..._incomeRecords(input),
        if (start != null) ..._anniversaries(start.date, input.now),
        for (final asset in tops) ..._tops(asset),
        ..._incomeSteps(input),
        ..._contributionStreaks(input),
        ..._closings(input),
      ]..sort((a, b) {
        final byDate = a.date.compareTo(b.date);
        if (byDate != 0) return byDate;
        final byKind = a.kind.index.compareTo(b.kind.index);
        return byKind != 0 ? byKind : a.id.compareTo(b.id);
      }),
    );
  }

  static JourneyPin? _start(JourneyInput input) {
    final purchases = input.settled.where(
      (row) => row.$2.type == TransactionType.compra,
    );
    if (purchases.isEmpty) return null;
    final day = purchases
        .map((row) => row.$1)
        .reduce((a, b) => b.isBefore(a) ? b : a);
    final tickers = {
      for (final (date, tx) in purchases)
        if (date == day) (tx.ticker ?? '').trim().toUpperCase(),
    };
    return JourneyPin(
      id: 'start',
      kind: JourneyKind.start,
      date: day,
      ticker: tickers.length == 1 && tickers.single.isNotEmpty
          ? tickers.single
          : null,
    );
  }

  static JourneyPin? _firstIncome(JourneyInput input) {
    // Com a lista cortada, o mais antigo que veio não é o primeiro.
    if (input.incomeEntriesSince != null) return null;
    final received = input.received.where((entry) => entry.totalBrl > 0);
    if (received.isEmpty) return null;
    final first = received.reduce((a, b) {
      final byDay = b.day.compareTo(a.day);
      return byDay < 0 || byDay == 0 && b.ticker.compareTo(a.ticker) < 0
          ? b
          : a;
    });
    return JourneyPin(
      id: 'first-income',
      kind: JourneyKind.firstIncome,
      date: first.day,
      ticker: first.ticker.isEmpty ? null : first.ticker,
    );
  }

  /// Os meses com saldo, em ordem. Mês sem saldo é lacuna: fica fora e não
  /// quebra nem cria sequência.
  static List<KnownBalance> balances(Iterable<MonthBalance> months) {
    final known = [
      for (final point in months)
        if ((ManagementReport.monthIndex(point.month), point.wealth)
            case (final index?, final wealth?) when wealth.isFinite)
          (index: index, date: _closing(index, point.date), wealth: wealth),
    ]..sort((a, b) => a.index.compareTo(b.index));
    var top = double.negativeInfinity;
    return [
      for (final (i, point) in known.indexed)
        () {
          final above = point.wealth > top;
          if (above) top = point.wealth;
          return (
            index: point.index,
            date: point.date,
            wealth: point.wealth,
            summit: above && i >= _balancesBeforeSummit,
          );
        }(),
    ];
  }

  /// Topos seguidos viram um marco só, no último mês da sequência.
  static Iterable<JourneyPin> _summits(JourneyInput input) sync* {
    final run = <KnownBalance>[];
    JourneyPin close() => JourneyPin(
      id: 'summit/${_month(run.last.index)}',
      kind: JourneyKind.wealthSummit,
      date: run.last.date,
      since: run.length > 1 ? run.first.date : null,
      count: run.length,
    );
    for (final point in balances(input.balances)) {
      if (point.summit) {
        run.add(point);
      } else if (run.isNotEmpty) {
        yield close();
        run.clear();
      }
    }
    if (run.isNotEmpty) yield close();
  }

  static Iterable<JourneyPin> _incomeRecords(JourneyInput input) sync* {
    final now = input.now, current = now.year * 12 + now.month - 1;
    final months = [
      for (final point in input.incomeMonths)
        if (ManagementReport.monthIndex(point.month) case final index?
            when index <= current && point.total.isFinite && point.total > 0)
          (index: index, total: point.total),
    ]..sort((a, b) => a.index.compareTo(b.index));
    // O maior mês até ali, tenha virado marco ou não.
    var best = 0.0;
    for (final point in months) {
      // Compara em centavos: 20% exatos contam.
      final record =
          (point.total * 100).round() >= (best * _recordStep * 100).round();
      if (point.total <= best) continue;
      best = point.total;
      if (!record) continue;
      if (point.index - months.first.index < _monthsBeforeRecord) continue;
      final end = _closing(point.index, null);
      yield JourneyPin(
        id: 'income-record/${_month(point.index)}',
        kind: JourneyKind.incomeRecord,
        // O mês corrente ainda não terminou.
        date: end.isAfter(now) ? now : end,
        amountBrl: point.total,
      );
    }
  }

  /// A primeira vez que a renda média cobriu cada degrau. Se ela cair depois, o
  /// marco continua.
  static Iterable<JourneyPin> _incomeSteps(JourneyInput input) sync* {
    if (input.incomeSteps.isEmpty) return;
    final trail = IncomeTrail(input);
    for (final step in input.incomeSteps) {
      final date = trail.coveredAt(step);
      if (date == null) continue;
      yield JourneyPin(
        id: 'income-step/${step.id}',
        kind: JourneyKind.incomeStep,
        date: date,
        label: step.label,
      );
    }
  }

  static Iterable<JourneyPin> _anniversaries(
    DateTime start,
    DateTime now,
  ) sync* {
    for (var n = 1; ; n++) {
      final date = addMonths(start, n * 12);
      if (date.isAfter(now)) return;
      yield JourneyPin(
        id: 'anniversary/$n',
        kind: JourneyKind.anniversary,
        date: date,
        count: n,
      );
    }
  }

  /// Aos 6 meses e a cada 12.
  static Iterable<JourneyPin> _contributionStreaks(JourneyInput input) sync* {
    final now = input.now;
    final streak = ContributionStreak.of(input.balances, now);
    for (final run in streak.runs) {
      for (var n = 6; n <= run.length; n += n == 6 ? 6 : 12) {
        final end = _closing(streak.completed(run, n)!, null);
        yield JourneyPin(
          id: 'streak/${_month(run.start)}/$n',
          kind: JourneyKind.contributionStreak,
          // O mês corrente ainda não terminou.
          date: end.isAfter(now) ? now : end,
          since: _closing(run.start, null),
          count: n,
        );
      }
    }
  }

  /// Só do que foi gravado: nada é estimado para antes do primeiro fechamento.
  static Iterable<JourneyPin> _closings(JourneyInput input) sync* {
    final closings = input.closings;
    if (closings.isEmpty) return;
    // O dia é o de Brasília, como em `now`.
    DateTime day(DateTime instant) {
      final local = instant.toUtc().subtract(const Duration(hours: 3));
      final date = DateTime.utc(local.year, local.month, local.day);
      return date.isAfter(input.now) ? input.now : date;
    }

    Iterable<JourneyPin> streaks(
      String id,
      JourneyKind kind,
      bool Function(MonthClosing) test,
      Iterable<int> Function(int length) steps,
    ) sync* {
      for (final run in closingRuns(closings, test)) {
        for (final n in steps(run.length)) {
          if (n > run.length) break;
          final date = run.completedAt(n);
          if (date == null) continue;
          yield JourneyPin(
            id: '$id/${run.start}/$n',
            kind: kind,
            date: day(date),
            since: _closing(ClosingMonths.index(run.start)!, null),
            count: n,
          );
        }
      }
    }

    yield* streaks(
      'closing',
      JourneyKind.closingStreak,
      closingAny,
      (length) => [3, 6, for (var n = 12; n <= length; n += 12) n],
    );
    yield* streaks(
      'balanced',
      JourneyKind.balancedStreak,
      closingBalanced,
      (_) => const [3, 6, 12],
    );
    yield* streaks(
      'tax',
      JourneyKind.taxClear,
      closingTaxClear,
      (_) => const [12],
    );

    final reached = <String>{};
    for (final closing in closings) {
      for (final ticker in closing.record.magic) {
        if (!reached.add(ticker)) continue;
        if (closing.closedAt case final date?) {
          yield JourneyPin(
            id: 'magic/$ticker',
            kind: JourneyKind.magicNumber,
            date: day(date),
            ticker: ticker,
          );
        }
      }
    }
  }

  static Iterable<JourneyPin> _tops(TickerTops asset) sync* {
    final ticker = asset.ticker;
    for (final (:crossing, prices: _) in asset.crossings) {
      final date = crossing.overcomeOn;
      if (date == null) continue;
      yield JourneyPin(
        id: 'top/$ticker/${_day(crossing.boughtOn)}/${crossing.order}',
        kind: JourneyKind.topOvercome,
        date: date,
        ticker: ticker,
        count: crossing.days,
        pct: crossing.changePct,
      );
    }
    for (final drop in asset.drops) {
      final peak = _day(drop.peakOn);
      if (drop.held) {
        yield JourneyPin(
          id: 'held/$ticker/$peak',
          kind: JourneyKind.heldThroughDrop,
          date: drop.recoveredOn,
          ticker: ticker,
          count: drop.days,
          pct: drop.depthPct,
        );
      }
      if (drop.boughtDuring > 0) {
        yield JourneyPin(
          id: 'dip/$ticker/$peak',
          kind: JourneyKind.boughtTheDrop,
          date: drop.recoveredOn,
          ticker: ticker,
          count: drop.boughtDuring,
          pct: drop.depthPct,
        );
      }
    }
  }

  static String _day(DateTime day) => day.toIso8601String().substring(0, 10);

  /// O mesmo dia, [months] depois, ou o último do mês quando ele não existe: 29
  /// de fevereiro vira 28.
  static DateTime addMonths(DateTime day, int months) {
    final last = DateTime.utc(day.year, day.month + months + 1, 0);
    return last.day <= day.day
        ? last
        : DateTime.utc(last.year, last.month, day.day);
  }

  /// Meses completos de [from] a [to].
  static int monthsBetween(DateTime from, DateTime to) {
    if (to.isBefore(from)) return 0;
    final months = (to.year - from.year) * 12 + to.month - from.month;
    return addMonths(from, months).isAfter(to) ? months - 1 : months;
  }

  static DateTime _closing(int index, DateTime? date) => date == null
      ? DateTime.utc(index ~/ 12, index % 12 + 2, 0)
      : DateTime.utc(date.year, date.month, date.day);

  static String _month(int index) =>
      '${index ~/ 12}-${'${index % 12 + 1}'.padLeft(2, '0')}';
}
