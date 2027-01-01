import 'package:comprei_no_topo_app/core/utils/cnt_paths.dart'
    show goalDriftMinPp, topPositionMinPct;
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight_input.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/thesis.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';

/// Tira os achados da carteira já lida. Função pura: a mesma carteira dá os
/// mesmos achados, com os mesmos identificadores. Um dado que falta nunca vale
/// zero: o detector dele fica calado.
abstract final class InsightEngine {
  /// A partir de quanto os três maiores viram achado, e em quantas posições.
  static const topThreeMinPct = 60.0, topThreeMinPositions = 6;
  static const sectorMinPct = 40.0;

  /// A leitura por setor traz também, com o nome da classe ou do grupo, o que
  /// não é de empresa. Isso não é um setor.
  static final _notSectors = {
    for (final item in AssetClass.values) item.label.toLowerCase(),
    'caixa',
    'derivativos',
    'commodities',
    'outros',
    'sem classificação',
  };

  /// Se o nome, vindo da leitura por setor, é mesmo de um setor.
  static bool isSector(String name) {
    final key = name.trim().toLowerCase();
    return key.isNotEmpty && !_notSectors.contains(key);
  }

  /// A partir de quantos pontos o desvio da meta pede atenção.
  static const goalDriftAttentionPp = 10.0;

  /// Quanto os proventos de um ativo precisam mudar em 12 meses.
  static const incomeChangeMinPct = 20.0, incomeMinPayments = 2;
  static const incomeDependencyMinPct = 40.0;

  static const twinMinCorrelation = .85, twinMinMonths = 12, twinMinPct = 5.0;
  static const belowPeakMinPct = 10.0, belowPeakAttentionPct = 20.0;
  static const behindCdiMinPp = 2.0;
  static const exDateMaxDays = 7, thesisMaxDays = 30;

  static const vacancyMinPp = 2.0, vacancyAttentionPp = 5.0;
  static const vacancyGapMonths = 6;

  /// O informe é trimestral e sai com atraso. Mais velho que isto, não diz como
  /// o fundo está.
  static const vacancyMaxAgeMonths = 9;

  static const _year = 12;

  /// O mês fechado mais recente pode ainda não ter sido publicado.
  static const _returnsMaxAgeMonths = 2;

  static List<Insight> findings(InsightInput input) {
    // Sem a história inteira, nenhum peso nem comparação é certo.
    if (!input.complete) return const [];
    final found =
        <(Insight, double)>[
          ..._assetWeight(input),
          ..._topThree(input),
          ..._sectorWeight(input),
          ..._classDrift(input),
          ..._incomeChange(input),
          ..._incomeDependency(input),
          ..._twins(input),
          ..._belowPeak(input),
          ..._behindCdi(input),
          ..._exDates(input),
          ..._theses(input),
          ..._vacancy(input),
        ]..sort((a, b) {
          final byLevel = a.$1.level.index.compareTo(b.$1.level.index);
          if (byLevel != 0) return byLevel;
          final byKind = a.$1.kind.index.compareTo(b.$1.kind.index);
          if (byKind != 0) return byKind;
          final bySize = b.$2.compareTo(a.$2);
          return bySize != 0 ? bySize : a.$1.id.compareTo(b.$1.id);
        });
    return List.unmodifiable([for (final (insight, _) in found) insight]);
  }

  static Iterable<(Insight, double)> _assetWeight(InsightInput input) sync* {
    for (final asset in input.assets) {
      if (!_reaches(asset.weightPct, topPositionMinPct)) continue;
      yield _make(
        input,
        InsightKind.assetWeight,
        subject: asset.ticker,
        level: InsightLevel.attention,
        target: InsightTarget.asset,
        size: asset.weightPct,
        metrics: {
          InsightMetric.pct: asset.weightPct,
          InsightMetric.limit: topPositionMinPct,
        },
      );
    }
  }

  static Iterable<(Insight, double)> _topThree(InsightInput input) sync* {
    final share = input.topThreePct;
    final positions = input.assets.where((asset) => asset.weightPct > 0).length;
    if (share == null ||
        positions < topThreeMinPositions ||
        !_reaches(share, topThreeMinPct)) {
      return;
    }
    yield _make(
      input,
      InsightKind.topThree,
      target: InsightTarget.positions,
      size: share,
      metrics: {InsightMetric.pct: share, InsightMetric.limit: topThreeMinPct},
    );
  }

  static Iterable<(Insight, double)> _sectorWeight(InsightInput input) sync* {
    for (final sector in input.sectors ?? const <InsightShare>[]) {
      if (!isSector(sector.name) || !_reaches(sector.sharePct, sectorMinPct)) {
        continue;
      }
      yield _make(
        input,
        InsightKind.sectorWeight,
        subject: sector.name,
        level: InsightLevel.attention,
        target: InsightTarget.risk,
        size: sector.sharePct,
        metrics: {
          InsightMetric.pct: sector.sharePct,
          InsightMetric.limit: sectorMinPct,
        },
      );
    }
  }

  static Iterable<(Insight, double)> _classDrift(InsightInput input) sync* {
    for (final item in input.classes) {
      final gap = item.deviationPp;
      if (item.targetPct <= 0 || !_reaches(gap.abs(), goalDriftMinPp)) continue;
      yield _make(
        input,
        InsightKind.classDrift,
        subject: item.assetClass.label,
        level: _level(_reaches(gap.abs(), goalDriftAttentionPp)),
        target: InsightTarget.goals,
        size: gap.abs(),
        metrics: {
          InsightMetric.pct: item.actualPct,
          InsightMetric.targetPct: item.targetPct,
          InsightMetric.gapPp: gap,
        },
      );
    }
  }

  /// As duas janelas terminam no último mês que acabou: um pagamento que ainda
  /// vai cair neste mês não parece corte.
  static Iterable<(Insight, double)> _incomeChange(InsightInput input) sync* {
    final now = input.now;
    final end = DateTime.utc(now.year, now.month);
    final middle = DateTime.utc(now.year - 1, now.month);
    final start = DateTime.utc(now.year - 2, now.month);
    final since = input.incomeEntriesSince;
    // Até o dia do mais antigo que veio, podem faltar pagamentos.
    if (since != null && !since.isBefore(start)) return;
    final owned = _owned(input);
    final totals = <String, ({double before, int payments, double after})>{};
    for (final entry in input.incomeEntries) {
      final ticker = _code(entry.ticker), day = entry.date;
      if (!entry.received ||
          !entry.totalBrl.isFinite ||
          !owned.contains(ticker) ||
          day.isBefore(start) ||
          !day.isBefore(end)) {
        continue;
      }
      final old = totals[ticker] ?? (before: 0, payments: 0, after: 0);
      totals[ticker] = day.isBefore(middle)
          ? (
              before: old.before + entry.totalBrl,
              payments: old.payments + 1,
              after: old.after,
            )
          : (
              before: old.before,
              payments: old.payments,
              after: old.after + entry.totalBrl,
            );
    }
    for (final MapEntry(key: ticker, :value) in totals.entries) {
      if (value.payments < incomeMinPayments || value.before <= 0) continue;
      final change = (value.after / value.before - 1) * 100;
      if (!_reaches(change.abs(), incomeChangeMinPct)) continue;
      final cut = change < 0;
      yield _make(
        input,
        cut ? InsightKind.incomeCut : InsightKind.incomeRaise,
        subject: ticker,
        period: _lastMonth(now),
        level: _level(cut),
        target: InsightTarget.asset,
        size: change.abs(),
        metrics: {InsightMetric.pct: change},
      );
    }
  }

  static Iterable<(Insight, double)> _incomeDependency(
    InsightInput input,
  ) sync* {
    for (final payer in input.incomeShare) {
      if (!_reaches(payer.sharePct, incomeDependencyMinPct)) continue;
      yield _make(
        input,
        InsightKind.incomeDependency,
        subject: payer.name,
        period: _lastMonth(input.now),
        target: InsightTarget.dividends,
        size: payer.sharePct,
        metrics: {
          InsightMetric.pct: payer.sharePct,
          InsightMetric.limit: incomeDependencyMinPct,
        },
      );
    }
  }

  static Iterable<(Insight, double)> _twins(InsightInput input) sync* {
    final heavy = {
      for (final asset in input.assets)
        if (_reaches(asset.weightPct, twinMinPct)) _code(asset.ticker),
    };
    for (final pair in input.pairs) {
      final codes = [_code(pair.first), _code(pair.second)]..sort();
      if (codes.first == codes.last ||
          pair.months < twinMinMonths ||
          !heavy.containsAll(codes) ||
          !_reaches(pair.correlation, twinMinCorrelation)) {
        continue;
      }
      yield _make(
        input,
        InsightKind.twinAssets,
        subject: codes.first,
        otherSubject: codes.last,
        target: InsightTarget.risk,
        size: pair.correlation,
        metrics: {
          InsightMetric.correlation: pair.correlation,
          InsightMetric.limit: twinMinCorrelation,
          InsightMetric.months: pair.months,
        },
      );
    }
  }

  static Iterable<(Insight, double)> _belowPeak(InsightInput input) sync* {
    final below = -(input.fromPeakPct ?? 0);
    if (!_reaches(below, belowPeakMinPct)) return;
    yield _make(
      input,
      InsightKind.belowPeak,
      level: _level(_reaches(below, belowPeakAttentionPct)),
      target: InsightTarget.journeyLine,
      size: below,
      metrics: {InsightMetric.pct: below},
    );
  }

  static Iterable<(Insight, double)> _behindCdi(InsightInput input) sync* {
    final months = input.months;
    if (months.length < _year) return;
    final window = months.sublist(months.length - _year);
    final last = ManagementReport.monthIndex(window.last.month);
    if (last == null || _monthOf(input.now) - last > _returnsMaxAgeMonths) {
      return;
    }
    var portfolio = 1.0, cdi = 1.0;
    for (final (i, item) in window.indexed) {
      final rate = item.cdiPct;
      if (rate == null ||
          ManagementReport.monthIndex(item.month) != last - _year + 1 + i) {
        return;
      }
      portfolio *= 1 + item.portfolioPct / 100;
      cdi *= 1 + rate / 100;
    }
    final gap = (portfolio - cdi) * 100;
    if (!_reaches(-gap, behindCdiMinPp)) return;
    yield _make(
      input,
      InsightKind.behindCdi,
      target: InsightTarget.overview,
      size: -gap,
      metrics: {InsightMetric.gapPp: gap},
    );
  }

  static Iterable<(Insight, double)> _exDates(InsightInput input) sync* {
    final told = <(String, DateTime)>{};
    for (final entry in input.incomeEntries) {
      final exDate = entry.exDate;
      if (entry.received || exDate == null) continue;
      final day = DateTime.utc(exDate.year, exDate.month, exDate.day);
      final days = day.difference(input.now).inDays;
      final ticker = _code(entry.ticker);
      if (day.isBefore(input.now) ||
          days > exDateMaxDays ||
          ticker.isEmpty ||
          !told.add((ticker, day))) {
        continue;
      }
      yield _make(
        input,
        InsightKind.exDateSoon,
        subject: ticker,
        period: _day(day),
        target: InsightTarget.receivables,
        // A mais próxima vem antes.
        size: -days.toDouble(),
        date: day,
        metrics: {InsightMetric.days: days},
      );
    }
  }

  static Iterable<(Insight, double)> _theses(InsightInput input) sync* {
    final owned = _owned(input);
    for (final thesis in input.theses ?? const <Thesis>[]) {
      final check = thesis.check, ticker = _code(thesis.ticker);
      if (check == null || !owned.contains(ticker)) continue;
      final broken = check.status == ThesisStatus.broken;
      if (!broken && check.status != ThesisStatus.doubtful) continue;
      final local = check.checkedAt.toUtc().subtract(const Duration(hours: 3));
      final day = DateTime.utc(local.year, local.month, local.day);
      final age = input.now.difference(day).inDays;
      if (age > thesisMaxDays) continue;
      yield _make(
        input,
        InsightKind.thesisChanged,
        subject: ticker,
        period: _day(day),
        level: _level(broken),
        target: InsightTarget.asset,
        size: -age.toDouble(),
        date: day,
        metrics: const {},
      );
    }
  }

  static Iterable<(Insight, double)> _vacancy(InsightInput input) sync* {
    final read = input.vacancy;
    if (read == null) return;
    for (final asset in input.assets) {
      if (asset.assetClass != AssetClass.fiis) continue;
      final months = {
        for (final item
            in read[_code(asset.ticker)] ?? const <InsightVacancy>[])
          if (ManagementReport.monthIndex(item.month) case final index?
              when item.vacancyPct.isFinite)
            index: item,
      };
      if (months.isEmpty) continue;
      final last = months.keys.reduce((a, b) => a > b ? a : b);
      final now = months[last]!, before = months[last - vacancyGapMonths];
      if (before == null || _monthOf(input.now) - last > vacancyMaxAgeMonths) {
        continue;
      }
      final gap = now.vacancyPct - before.vacancyPct;
      if (!_reaches(gap, vacancyMinPp)) continue;
      yield _make(
        input,
        InsightKind.vacancyUp,
        subject: asset.ticker,
        period: now.month,
        level: _level(_reaches(gap, vacancyAttentionPp)),
        target: InsightTarget.asset,
        size: gap,
        metrics: {InsightMetric.pct: now.vacancyPct, InsightMetric.gapPp: gap},
      );
    }
  }

  static (Insight, double) _make(
    InsightInput input,
    InsightKind kind, {
    String subject = '',
    String? otherSubject,
    String? period,
    InsightLevel level = InsightLevel.info,
    required InsightTarget target,
    required Map<String, num> metrics,
    required double size,
    DateTime? date,
  }) => (
    Insight(
      id: insightId(
        kind,
        subject: subject,
        otherSubject: otherSubject,
        period: period ?? _quarter(input.now),
      ),
      kind: kind,
      level: level,
      subject: subject,
      otherSubject: otherSubject,
      metrics: Map.unmodifiable(metrics),
      target: target,
      date: date,
    ),
    size,
  );

  /// 24,999999999 é o 25 de uma soma de saldos.
  static bool _reaches(double value, double limit) =>
      value.isFinite && value >= limit - 1e-9;

  static InsightLevel _level(bool attention) =>
      attention ? InsightLevel.attention : InsightLevel.info;

  static String _code(String ticker) => ticker.trim().toUpperCase();

  static Set<String> _owned(InsightInput input) => {
    for (final asset in input.assets) _code(asset.ticker),
  };

  static int _monthOf(DateTime day) => day.year * 12 + day.month - 1;
  static String _quarter(DateTime day) =>
      '${day.year}T${(day.month - 1) ~/ 3 + 1}';
  static String _day(DateTime day) => day.toIso8601String().substring(0, 10);
  static String _lastMonth(DateTime now) =>
      _day(DateTime.utc(now.year, now.month - 1)).substring(0, 7);
}
