import 'package:comprei_no_topo_app/core/utils/cnt_return_charts.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/position_returns.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/insight_engine.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/benchmark_history.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_risk_metrics.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/entities/portfolio_exposure.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:equatable/equatable.dart';

/// Um nome e um percentual.
typedef NamedPct = ({String name, double pct});

/// Um nome e um valor em reais.
typedef NamedBrl = ({String name, double brl});

/// O peso e a meta de uma classe, em porcento.
typedef ClassGoal = ({String name, double actualPct, double targetPct});

/// O acumulado até um mês `AAAA-MM`, em porcento. Índice sem dado é nulo.
typedef IndexMonth = ({
  String month,
  double portfolioPct,
  double? cdiPct,
  double? ipcaPct,
  double? ibovPct,
});

/// O que as seis contas leem.
final class QuestionInput {
  const QuestionInput({
    required this.snapshot,
    required this.summary,
    required this.now,
    this.benchmarks = const {},
    this.sectors = const [],
  });

  final PortfolioSnapshot snapshot;
  final PortfolioSummaryEntity summary;

  /// O dia de hoje em Brasília.
  final DateTime now;

  /// Índices de bolsa por símbolo. Vazio enquanto não chegaram.
  final BenchmarkHistory benchmarks;

  /// Exposição por setor, com os fundos abertos. Vazia enquanto não chegou. Traz
  /// também classes e grupos, que a conta tira.
  final List<ExposureSlice> sectors;
}

/// O resultado de uma conta. Só [facts] pode ir à IA: nele não há reais.
sealed class QuestionAnswer extends Equatable {
  const QuestionAnswer();

  QuestionId get id;
  List<QuestionFact> get facts;
}

final class IncomeSources extends QuestionAnswer {
  const IncomeSources({
    required this.byClass,
    required this.payers,
    required this.totalBrl,
  });

  /// As partes de cada classe e de cada pagador, da maior à menor.
  final List<NamedPct> byClass, payers;
  final double totalBrl;

  @override
  QuestionId get id => QuestionId.incomeSources;

  @override
  List<QuestionFact> get facts => _shares(byClass, payers);

  @override
  List<Object?> get props => [byClass, payers, totalBrl];
}

final class Concentration extends QuestionAnswer {
  const Concentration({
    required this.byClass,
    required this.positions,
    this.sector,
    this.unpriced = 0,
  });

  /// As partes de cada classe e de cada posição, da maior à menor.
  final List<NamedPct> byClass, positions;
  final NamedPct? sector;

  /// Posições sem preço, fora da conta.
  final int unpriced;

  @override
  QuestionId get id => QuestionId.concentration;

  @override
  List<QuestionFact> get facts => [
    ..._shares(byClass, positions),
    if (sector case final sector?)
      QuestionFact('sectorPct', _tenth(sector.pct), subject: sector.name),
  ];

  @override
  List<Object?> get props => [byClass, positions, sector, unpriced];
}

final class GoalGap extends QuestionAnswer {
  const GoalGap({
    required this.classes,
    this.withoutGoal = 0,
    this.unpriced = 0,
  });

  /// Só as classes com meta, da mais acima à mais abaixo.
  final List<ClassGoal> classes;

  /// Classes com saldo e sem meta, e posições sem preço: fora da conta.
  final int withoutGoal, unpriced;

  /// Quatro fatos por classe, e o pedido leva até 24.
  static const maxFactClasses = 6;

  @override
  QuestionId get id => QuestionId.goalGap;

  @override
  List<QuestionFact> get facts {
    final farthest = [...classes]
      ..sort((a, b) => gapOf(b).abs().compareTo(gapOf(a).abs()));
    return [
      for (final (i, item) in farthest.take(maxFactClasses).indexed) ...[
        QuestionFact(
          'class${i + 1}Pct',
          _tenth(item.actualPct),
          subject: item.name,
        ),
        QuestionFact(
          'class${i + 1}TargetPct',
          _tenth(item.targetPct),
          subject: item.name,
        ),
        QuestionFact(
          'class${i + 1}GapPp',
          _tenth(gapOf(item)),
          subject: item.name,
        ),
      ],
    ];
  }

  static double gapOf(ClassGoal item) => item.actualPct - item.targetPct;

  @override
  List<Object?> get props => [classes, withoutGoal, unpriced];
}

final class MonthMovers extends QuestionAnswer {
  const MonthMovers({
    required this.month,
    required this.risers,
    required this.fallers,
    this.skipped = 0,
  });

  /// `AAAA-MM`.
  final String month;

  /// Até três cada, da maior variação à menor.
  final List<NamedPct> risers, fallers;

  /// Posições com peso para entrar e sem retorno no mês.
  final int skipped;

  @override
  QuestionId get id => QuestionId.monthMovers;

  @override
  List<QuestionFact> get facts => [
    for (final (i, item) in risers.indexed)
      QuestionFact('riser${i + 1}Pct', _tenth(item.pct), subject: item.name),
    for (final (i, item) in fallers.indexed)
      QuestionFact('faller${i + 1}Pct', _tenth(item.pct), subject: item.name),
  ];

  @override
  List<Object?> get props => [month, risers, fallers, skipped];
}

final class VersusIndexes extends QuestionAnswer {
  const VersusIndexes(this.months);

  /// Doze meses seguidos, com o acumulado de cada um.
  final List<IndexMonth> months;

  @override
  QuestionId get id => QuestionId.versusIndexes;

  @override
  List<QuestionFact> get facts {
    final last = months.last;
    return [
      QuestionFact('portfolioPct', _tenth(last.portfolioPct)),
      if (last.cdiPct case final pct?) QuestionFact('cdiPct', _tenth(pct)),
      if (last.ipcaPct case final pct?) QuestionFact('ipcaPct', _tenth(pct)),
      if (last.ibovPct case final pct?) QuestionFact('ibovPct', _tenth(pct)),
      QuestionFact('months', months.length.toDouble()),
    ];
  }

  @override
  List<Object?> get props => [months];
}

final class MarketDrop extends QuestionAnswer {
  const MarketDrop({
    required this.todayBrl,
    required this.projectedBrl,
    required this.portfolioPct,
    required this.equityPct,
    required this.losses,
    this.unpriced = 0,
  });

  /// O choque em toda a renda variável.
  static const shock = -.2;

  final double todayBrl, projectedBrl;

  /// O efeito na carteira e a parte dela em renda variável, em porcento.
  final double portfolioPct, equityPct;

  /// O que cada classe perde, da maior perda à menor. Negativos.
  final List<NamedBrl> losses;
  final int unpriced;

  @override
  QuestionId get id => QuestionId.marketDrop;

  @override
  List<QuestionFact> get facts => [
    const QuestionFact('shockPct', shock * 100),
    QuestionFact('portfolioPct', _tenth(portfolioPct)),
    QuestionFact('equityPct', _tenth(equityPct)),
  ];

  @override
  List<Object?> get props => [
    todayBrl,
    projectedBrl,
    portfolioPct,
    equityPct,
    losses,
    unpriced,
  ];
}

/// Uma pergunta e a conta dela. Sem [answer], `question.gap` diz o que falta.
final class SolvedQuestion extends Equatable {
  SolvedQuestion(QuestionAnswer this.answer)
    : question = Question.answered(answer.id, facts: answer.facts);

  SolvedQuestion.missing(QuestionId id, QuestionGap gap)
    : answer = null,
      question = Question.unanswered(id, gap);

  final Question question;
  final QuestionAnswer? answer;

  @override
  List<Object?> get props => [question, answer];
}

/// As seis contas da aba Perguntas. Puras: a mesma carteira dá a mesma resposta.
/// O que falta nunca vira zero.
abstract final class PortfolioQuestions {
  static const windowMonths = 12;

  /// Peso mínimo de uma posição nas altas e baixas do mês, em porcento.
  static const moverMinPct = 1.0;
  static const maxMovers = 3;

  /// As seis, na ordem da lista.
  static List<SolvedQuestion> solve(QuestionInput input) => [
    for (final id in QuestionId.values) answer(id, input),
  ];

  static SolvedQuestion answer(QuestionId id, QuestionInput input) =>
      switch (id) {
        QuestionId.incomeSources => _incomeSources(input),
        QuestionId.concentration => _concentration(input),
        QuestionId.goalGap => _goalGap(input),
        QuestionId.monthMovers => _monthMovers(input),
        QuestionId.versusIndexes => _versusIndexes(input),
        QuestionId.marketDrop => _marketDrop(input),
      };

  // A parte que a API publica por ativo é a de toda a história. A de 12 meses
  // sai do total de 12 meses de cada um.
  static SolvedQuestion _incomeSources(QuestionInput input) {
    final rows = [
      for (final row
          in input.snapshot.dividendsSummary?.byTicker ??
              const <ConsolidatedDividendsByTickerEntity>[])
        if (row.total12mBrl.isFinite && row.total12mBrl > 0) row,
    ];
    if (rows.isEmpty) {
      return SolvedQuestion.missing(
        QuestionId.incomeSources,
        QuestionGap.noIncome,
      );
    }
    final total = rows.fold(0.0, (sum, row) => sum + row.total12mBrl);
    final classes = <AssetClass, double>{};
    for (final row in rows) {
      classes[row.assetClass] =
          (classes[row.assetClass] ?? 0) + row.total12mBrl;
    }
    return SolvedQuestion(
      IncomeSources(
        byClass: _ranked({
          for (final item in classes.entries) item.key.label: item.value,
        }, total),
        payers: _ranked({
          for (final row in rows) row.ticker: row.total12mBrl,
        }, total),
        totalBrl: total,
      ),
    );
  }

  static SolvedQuestion _concentration(QuestionInput input) {
    final assets = input.snapshot.assets;
    final total = PortfolioRiskMetrics.positiveBalance(assets);
    if (total <= 0) {
      return SolvedQuestion.missing(
        QuestionId.concentration,
        QuestionGap.noPositions,
      );
    }
    final positions = <String, double>{}, classes = <String, double>{};
    for (final asset in assets) {
      if (asset.balanceBrl <= 0) continue;
      final name = asset.assetClass.label;
      positions[asset.ticker] =
          (positions[asset.ticker] ?? 0) + asset.balanceBrl;
      classes[name] = (classes[name] ?? 0) + asset.balanceBrl;
    }
    final sectors = _sorted([
      for (final slice in input.sectors)
        if (slice.weightPct > 0 && InsightEngine.isSector(slice.name))
          (name: slice.name, pct: slice.weightPct),
    ]);
    return SolvedQuestion(
      Concentration(
        byClass: _ranked(classes, total),
        positions: _ranked(positions, total),
        sector: sectors.firstOrNull,
        unpriced: _unpriced(input),
      ),
    );
  }

  static SolvedQuestion _goalGap(QuestionInput input) {
    final snapshot = input.snapshot;
    if (PortfolioRiskMetrics.positiveBalance(snapshot.assets) <= 0) {
      return SolvedQuestion.missing(
        QuestionId.goalGap,
        QuestionGap.noPositions,
      );
    }
    final allocations = input.summary.allocations;
    final classes = <ClassGoal>[
      for (final row in allocations)
        if (row.targetPct > 0)
          (
            name: row.assetClass.label,
            actualPct: row.actualPct,
            targetPct: row.targetPct,
          ),
    ]..sort((a, b) => GoalGap.gapOf(b).compareTo(GoalGap.gapOf(a)));
    if (classes.isEmpty || !_hasOwnGoals(snapshot)) {
      return SolvedQuestion.missing(QuestionId.goalGap, QuestionGap.noGoals);
    }
    return SolvedQuestion(
      GoalGap(
        classes: classes,
        withoutGoal: allocations
            .where((row) => row.targetPct <= 0 && row.balanceBrl > 0)
            .length,
        unpriced: _unpriced(input),
      ),
    );
  }

  /// Quem nunca gravou metas recebe as sugeridas, que não são dela.
  static bool _hasOwnGoals(PortfolioSnapshot snapshot) =>
      snapshot.targetRevision > 0 ||
      AssetClass.values.any(
        (item) =>
            (snapshot.classTargets[item] ?? 0) !=
            (PortfolioSnapshot.defaultClassTargets[item] ?? 0),
      );

  static SolvedQuestion _monthMovers(QuestionInput input) {
    final report = input.snapshot.returnReport, month = _lastClosed(input);
    final assets = input.snapshot.assets;
    final total = PortfolioRiskMetrics.positiveBalance(assets);
    final moves = <NamedPct>[];
    var skipped = 0;
    if (month != null) {
      for (final ticker in {for (final asset in assets) asset.ticker}) {
        final balance = assets
            .where((asset) => asset.ticker == ticker && asset.balanceBrl > 0)
            .fold(0.0, (sum, asset) => sum + asset.balanceBrl);
        if (PortfolioRiskMetrics.weightPct(balance, total) < moverMinPct) {
          continue;
        }
        final point = positionMonths(report, ticker)
            .where(
              (m) => m.known && ManagementReport.monthIndex(_key(m)) == month,
            )
            .firstOrNull;
        if (point == null) {
          skipped++;
        } else {
          moves.add((name: ticker, pct: point.pct!));
        }
      }
    }
    if (month == null || moves.isEmpty) {
      return SolvedQuestion.missing(
        QuestionId.monthMovers,
        total > 0 ? QuestionGap.noClosedMonth : QuestionGap.noPositions,
      );
    }
    final ranked = _sorted(moves);
    return SolvedQuestion(
      MonthMovers(
        month: _monthOf(month),
        risers: ranked.where((m) => m.pct > 0).take(maxMovers).toList(),
        fallers: ranked.reversed
            .where((m) => m.pct < 0)
            .take(maxMovers)
            .toList(),
        skipped: skipped,
      ),
    );
  }

  static SolvedQuestion _versusIndexes(QuestionInput input) {
    final report = input.snapshot.returnReport, last = _lastClosed(input);
    Map<int, double> rates(Iterable<(String?, double?)> months) => {
      for (final (month, pct) in months)
        if ((ManagementReport.monthIndex(month), pct)
            case (final index?, final value?)
            when value.isFinite && value > -100)
          index: value,
    };
    final own = rates([
      for (final month
          in input.snapshot.managementReturns.primary?.months ??
              const <ManagementMonth>[])
        if (month.available && !month.provisional)
          (month.month, month.returnPct),
    ]);
    final bovespa = input.benchmarks['^BVSP'];
    final indexes = [
      rates([
        for (final point in report?.portfolio?.points ?? const <ReturnPoint>[])
          (point.input.month, point.input.cdiPct),
      ]),
      rates([
        for (final month
            in report?.management.daily?.months ?? const <ManagementMonth>[])
          (month.month, month.ipcaPct),
      ]),
      rates([
        if (bovespa != null && bovespa.currency == 'BRL')
          for (final item in bovespa.returnsPct.entries) (item.key, item.value),
      ]),
    ];
    bool covers(Map<int, double> series, int end) =>
        [for (var i = 0; i < windowMonths; i++) end - i]
            .every(series.containsKey);

    // O IPCA sai semanas depois do fim do mês. Um mês a menos, com todos os
    // índices, compara melhor do que o último sem um deles.
    int? end;
    var best = -1;
    for (var back = 0; last != null && back <= 2; back++) {
      if (!covers(own, last - back)) continue;
      final known = indexes.where((s) => covers(s, last - back)).length;
      if (known > best) (end, best) = (last - back, known);
    }
    if (end == null) {
      return SolvedQuestion.missing(
        QuestionId.versusIndexes,
        QuestionGap.shortHistory,
      );
    }
    final first = end - windowMonths + 1;
    List<double> link(Map<int, double> series) {
      var factor = 1.0;
      return [
        for (var i = first; i <= end!; i++)
          ((factor *= 1 + series[i]! / 100) - 1) * 100,
      ];
    }

    final portfolio = link(own);
    final linked = [
      for (final series in indexes) covers(series, end) ? link(series) : null,
    ];
    return SolvedQuestion(
      VersusIndexes([
        for (var i = 0; i < windowMonths; i++)
          (
            month: _monthOf(first + i),
            portfolioPct: portfolio[i],
            cdiPct: linked[0]?[i],
            ipcaPct: linked[1]?[i],
            ibovPct: linked[2]?[i],
          ),
      ]),
    );
  }

  /// As entradas são as do simulador de estresse de Risco e metas.
  static SolvedQuestion _marketDrop(QuestionInput input) {
    final total = input.summary.totalBalanceBrl;
    final rows = const RiskCerradoService().computeCerradoContribution(
      assets: input.snapshot.assets,
      cerradoNotes: const {},
      newContributionBrl: 0,
    );
    if (total <= 0) {
      return SolvedQuestion.missing(
        QuestionId.marketDrop,
        QuestionGap.noPositions,
      );
    }
    ({double exposed, double impact, double projected}) shock(
      List<CerradoAssetAllocation> rows,
    ) {
      final result = RiskCerradoService.simulate(
        rows: rows,
        total: total,
        equityShock: MarketDrop.shock,
      );
      return (
        exposed: result.exposed,
        impact: result.impact,
        projected: result.projected,
      );
    }

    final whole = shock(rows);
    final losses = <NamedBrl>[
      for (final item in AssetClass.values)
        (
          name: item.label,
          brl: shock([
            for (final row in rows)
              if (row.assetClass == item) row,
          ]).impact,
        ),
    ]..removeWhere((loss) => loss.brl >= 0);
    return SolvedQuestion(
      MarketDrop(
        todayBrl: total,
        projectedBrl: whole.projected,
        portfolioPct: whole.impact / total * 100,
        equityPct: whole.exposed / total * 100,
        losses: losses..sort((a, b) => a.brl.compareTo(b.brl)),
        unpriced: _unpriced(input),
      ),
    );
  }

  static int _unpriced(QuestionInput input) =>
      input.snapshot.assets.where((asset) => asset.lacksValuation).length;

  /// O último mês que o relatório cobre até o último dia e que já acabou.
  static int? _lastClosed(QuestionInput input) {
    final through = DateTime.tryParse(
      input.snapshot.returnReport?.through ?? '',
    );
    if (through == null) return null;
    final whole =
        through.day == DateTime.utc(through.year, through.month + 1, 0).day;
    final covered = through.year * 12 + through.month - 1 - (whole ? 0 : 1);
    final ended = input.now.year * 12 + input.now.month - 2;
    return covered < ended ? covered : ended;
  }

  static String _key(CntMonthReturn m) => _monthOf(m.year * 12 + m.month - 1);

  static String _monthOf(int index) =>
      '${index ~/ 12}-${'${index % 12 + 1}'.padLeft(2, '0')}';

  static List<NamedPct> _ranked(Map<String, double> amounts, double total) =>
      _sorted([
        for (final item in amounts.entries)
          (name: item.key, pct: item.value / total * 100),
      ]);

  /// Do maior ao menor. No empate, pelo nome.
  static List<NamedPct> _sorted(List<NamedPct> items) =>
      [...items]..sort((a, b) {
        final order = b.pct.compareTo(a.pct);
        return order == 0 ? a.name.compareTo(b.name) : order;
      });
}

/// O pedido leva até 24 fatos: cabem oito classes e cinco nomes.
List<QuestionFact> _shares(List<NamedPct> byClass, List<NamedPct> top) => [
  for (final (i, item) in byClass.take(8).indexed)
    QuestionFact('class${i + 1}Pct', _tenth(item.pct), subject: item.name),
  for (final (i, item) in top.take(5).indexed)
    QuestionFact('asset${i + 1}Pct', _tenth(item.pct), subject: item.name),
  if (topThreePct(top) case final pct?)
    QuestionFact('topThreePct', _tenth(pct)),
];

/// A soma dos três maiores. Nula com três nomes ou menos: seria sempre 100%.
double? topThreePct(List<NamedPct> ranked) => ranked.length <= 3
    ? null
    : ranked.take(3).fold<double>(0, (sum, item) => sum + item.pct);

/// A IA recebe o número como a tela o escreve.
double _tenth(double value) => (value * 10).round() / 10;
