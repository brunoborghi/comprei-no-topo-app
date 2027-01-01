import 'package:comprei_no_topo_app/core/contracts/connection_signal.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart'
    show BenchmarkReturnPoint;
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/letter.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/mirror_reading.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/what_if.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/findings_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/letter_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/mirror_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/questions_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/what_if_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/pages/compass_page.dart';
import 'package:material_ui/material_ui.dart';

/// Dados fictícios da Bússola. Nada aqui é calculado: cada aba recebe a visão
/// pronta, como vai receber da composição do app.
const _off = InsightAi(status: InsightAiStatus.off);

FindingView _finding(
  InsightKind kind,
  String subject,
  InsightTarget target,
  Map<String, num> metrics, {
  InsightLevel level = InsightLevel.info,
  String? other,
  DateTime? date,
  bool isNew = false,
}) => FindingView(
  Insight(
    id: insightId(
      kind,
      subject: subject,
      otherSubject: other,
      period: '2026T4',
    ),
    kind: kind,
    level: level,
    subject: subject,
    otherSubject: other,
    metrics: metrics,
    date: date,
    target: target,
  ),
  isNew: isNew,
);

final _weight = _finding(
  InsightKind.assetWeight,
  'PETR4',
  InsightTarget.asset,
  {InsightMetric.pct: 31, InsightMetric.limit: 25},
  level: InsightLevel.attention,
  isNew: true,
);
final _drift = _finding(
  InsightKind.classDrift,
  'Ações BR',
  InsightTarget.goals,
  {InsightMetric.pct: 51, InsightMetric.targetPct: 40, InsightMetric.gapPp: 11},
  level: InsightLevel.attention,
);
final _cut = _finding(InsightKind.incomeCut, 'TAEE11', InsightTarget.asset, {
  InsightMetric.pct: -35,
}, isNew: true);
final _twins = _finding(InsightKind.twinAssets, 'ITUB4', InsightTarget.risk, {
  InsightMetric.correlation: .91,
  InsightMetric.limit: .85,
  InsightMetric.months: 24,
}, other: 'BBDC4');
final _peak = _finding(InsightKind.belowPeak, '', InsightTarget.journeyLine, {
  InsightMetric.pct: 6.4,
});
final _cdi = _finding(InsightKind.behindCdi, '', InsightTarget.overview, {
  InsightMetric.gapPp: -3.2,
});
final _exDate = _finding(
  InsightKind.exDateSoon,
  'HGLG11',
  InsightTarget.receivables,
  {InsightMetric.days: 3},
  date: DateTime(2027, 1, 4),
);

final catalogFindings = FindingsView(
  findings: [_weight, _drift, _cut, _twins, _peak, _cdi, _exDate],
);

/// Os treze tipos, para conferir cada frase.
final catalogAllFindings = FindingsView(
  findings: [
    _weight,
    _finding(InsightKind.topThree, '', InsightTarget.positions, {
      InsightMetric.pct: 64,
      InsightMetric.limit: 60,
    }, level: InsightLevel.attention),
    _finding(InsightKind.sectorWeight, 'Bancos', InsightTarget.risk, {
      InsightMetric.pct: 42,
      InsightMetric.limit: 40,
    }, level: InsightLevel.attention),
    _drift,
    _finding(
      InsightKind.thesisChanged,
      'VALE3',
      InsightTarget.asset,
      const {},
      level: InsightLevel.attention,
      date: DateTime(2026, 12, 20),
    ),
    _cut,
    _finding(InsightKind.incomeRaise, 'ITUB4', InsightTarget.asset, {
      InsightMetric.pct: 22,
    }),
    _finding(InsightKind.incomeDependency, 'PETR4', InsightTarget.dividends, {
      InsightMetric.pct: 44,
      InsightMetric.limit: 40,
    }),
    _twins,
    _peak,
    _cdi,
    _exDate,
    _finding(InsightKind.vacancyUp, 'CNTF11', InsightTarget.asset, {
      InsightMetric.pct: 12,
      InsightMetric.gapPp: 5,
    }),
  ],
);

final catalogFundsSkipped = FindingsView(
  findings: [_drift, _peak],
  skippedFunds: 2,
);

final _letter = Letter(
  week: '2026-S53',
  weekStart: DateTime(2026, 12, 28),
  generatedAt: DateTime(2026, 12, 29),
  opening:
      'A semana passou e a carteira mudou pouco. Três pontos chamam atenção.',
  items: [
    LetterItem(
      findingId: _weight.insight.id,
      text:
          'PETR4 chegou a 31% da carteira. O limite que o app acompanha é 25%, '
          'e o ativo passou dele neste trimestre.',
    ),
    LetterItem(
      findingId: _cut.insight.id,
      text:
          'Os proventos de TAEE11 caíram 35% em 12 meses. A renda da carteira '
          'sente essa diferença.',
    ),
    LetterItem(
      findingId: _peak.insight.id,
      text:
          'A carteira está 6,4% abaixo do maior patrimônio. A linha da '
          'Travessia mostra quando foi o topo.',
    ),
  ],
  findingIds: [_weight.insight.id, _cut.insight.id, _peak.insight.id],
  closing: 'Na próxima semana, HGLG11 tem data-com em 04/01/2027.',
);

Letter _old(int week, DateTime monday, int items) => Letter(
  week: '2026-S$week',
  weekStart: monday,
  generatedAt: monday.add(const Duration(days: 1)),
  opening: 'Uma semana sem grandes mudanças na carteira.',
  items: _letter.items.take(items).toList(),
  findingIds: _letter.findingIds,
  closing: 'A próxima carta sai quando houver o que contar.',
);

final _archive = [
  _old(52, DateTime(2026, 12, 21), 2),
  _old(51, DateTime(2026, 12, 14), 1),
  _old(50, DateTime(2026, 12, 7), 3),
  _old(49, DateTime(2026, 11, 30), 2),
];
final _letterFindings = {
  for (final finding in [_weight, _cut, _peak]) finding.insight.id: finding,
};

final catalogLetter = LetterView(
  current: _letter,
  archive: _archive,
  findings: _letterFindings,
  ai: const InsightAi(remaining: 12),
);
final catalogLetterNotWritten = LetterView(
  archive: _archive,
  findings: _letterFindings,
  ai: const InsightAi(remaining: 2),
);
final catalogLetterWriting = LetterView(
  archive: _archive,
  ai: const InsightAi(status: InsightAiStatus.loading),
);
const catalogLetterFirst = LetterView();
final catalogLetterNothing = LetterView(archive: _archive, nothingNew: true);
final catalogLetterFailed = LetterView(
  archive: _archive,
  ai: const InsightAi(status: InsightAiStatus.failed),
);
final catalogLetterOff = LetterView(archive: _archive, ai: _off);
final catalogLetterLimit = LetterView(
  archive: _archive,
  ai: const InsightAi(status: InsightAiStatus.dailyLimit, remaining: 0),
);

final _answers = <QuestionId, AnswerView>{
  QuestionId.incomeSources: AnswerView(
    figures: [
      AnswerPercent('Maior pagador', 44, caption: 'PETR4'),
      AnswerPercent('Três maiores', 71, caption: 'PETR4, ITUB4 e HGLG11'),
      AnswerMoney('Recebido em 12 meses', 8420.5),
    ],
    chart: AnswerShares(
      byClass: [
        (name: 'Ações BR', pct: 68),
        (name: 'FIIs', pct: 27),
        (name: 'Stocks EUA', pct: 5),
      ],
      top: [
        (name: 'PETR4', pct: 44),
        (name: 'ITUB4', pct: 15),
        (name: 'HGLG11', pct: 12),
        (name: 'TAEE11', pct: 9),
        (name: 'KNRI11', pct: 8),
      ],
      topTitle: 'Cinco maiores pagadores',
      of: 'dos proventos',
    ),
    note: 'Proventos recebidos nos últimos 12 meses.',
  ),
  QuestionId.concentration: AnswerView(
    figures: [
      AnswerPercent('Maior posição', 31, caption: 'PETR4'),
      AnswerPercent('Três maiores', 58),
      AnswerPercent('Maior classe', 51, caption: 'Ações BR'),
    ],
    chart: AnswerShares(
      byClass: [
        (name: 'Ações BR', pct: 51),
        (name: 'FIIs', pct: 22),
        (name: 'Renda Fixa', pct: 18),
        (name: 'Stocks EUA', pct: 9),
      ],
      top: [
        (name: 'PETR4', pct: 31),
        (name: 'ITUB4', pct: 15),
        (name: 'HGLG11', pct: 12),
        (name: 'TAEE11', pct: 8),
        (name: 'KNRI11', pct: 6),
      ],
      topTitle: 'Cinco maiores posições',
      of: 'da carteira',
    ),
    note: 'Pesos pelo preço de hoje.',
  ),
  QuestionId.goalGap: AnswerView(
    figures: [
      AnswerPoints('Mais acima da meta', 11, caption: 'Ações BR'),
      AnswerPoints('Mais abaixo da meta', -12, caption: 'Renda Fixa'),
    ],
    chart: AnswerGoals([
      (name: 'Ações BR', actualPct: 51, targetPct: 40),
      (name: 'FIIs', actualPct: 22, targetPct: 20),
      (name: 'Renda Fixa', actualPct: 18, targetPct: 30),
      (name: 'Stocks EUA', actualPct: 9, targetPct: 10),
    ]),
    note: 'Peso de hoje diante da meta de cada classe.',
  ),
  QuestionId.monthMovers: AnswerView(
    figures: [
      AnswerPercent('Maior alta', 8.4, caption: 'ITUB4', signed: true),
      AnswerPercent('Maior baixa', -6.1, caption: 'VALE3', signed: true),
    ],
    chart: AnswerMovers(
      month: 'dez/2026',
      movers: [
        (name: 'ITUB4', pct: 8.4),
        (name: 'PETR4', pct: 5.2),
        (name: 'HGLG11', pct: 1.8),
        (name: 'KNRI11', pct: -1.1),
        (name: 'TAEE11', pct: -2.7),
        (name: 'VALE3', pct: -6.1),
      ],
    ),
    note: 'Último mês fechado: dez/2026.',
  ),
  QuestionId.versusIndexes: AnswerView(
    figures: [
      AnswerPercent('Carteira', 11.2, signed: true),
      AnswerPercent('CDI', 14.4, signed: true),
      AnswerPercent('IPCA', 4.6, signed: true),
      AnswerPercent('Ibovespa', 9.8, signed: true),
    ],
    chart: AnswerIndexes([
      BenchmarkReturnPoint(
        label: 'dez/25',
        personalPct: 0,
        cdiPct: 0,
        ipcaPct: 0,
        ibovPct: 0,
        ifixPct: 0,
        sp500Pct: 0,
      ),
      BenchmarkReturnPoint(
        label: 'mar/26',
        personalPct: 3.9,
        cdiPct: 3.3,
        ipcaPct: 1.5,
        ibovPct: 5.1,
        ifixPct: 2,
        sp500Pct: 1,
      ),
      BenchmarkReturnPoint(
        label: 'jun/26',
        personalPct: 2.4,
        cdiPct: 6.9,
        ipcaPct: 2.6,
        ibovPct: 1.7,
        ifixPct: 3,
        sp500Pct: 4,
      ),
      BenchmarkReturnPoint(
        label: 'set/26',
        personalPct: 7.8,
        cdiPct: 10.6,
        ipcaPct: 3.5,
        ibovPct: 6.2,
        ifixPct: 5,
        sp500Pct: 7,
      ),
      BenchmarkReturnPoint(
        label: 'dez/26',
        personalPct: 11.2,
        cdiPct: 14.4,
        ipcaPct: 4.6,
        ibovPct: 9.8,
        ifixPct: 8,
        sp500Pct: 9,
      ),
    ]),
    note: 'Retorno acumulado em 12 meses.',
  ),
  QuestionId.marketDrop: AnswerView(
    figures: [
      AnswerPercent('Efeito na carteira', -16.4, signed: true),
      AnswerMoney('Patrimônio depois', 103664),
    ],
    chart: AnswerDrop(
      todayBrl: 124000,
      losses: [
        (name: 'Ações BR', brl: -12648),
        (name: 'FIIs', brl: -5456),
        (name: 'Stocks EUA', brl: -2232),
      ],
    ),
    note: 'Queda de 20% em toda a renda variável. É uma conta, não previsão.',
  ),
};

QuestionsView catalogQuestions({
  InsightAi ai = const InsightAi(remaining: 12),
  bool explained = false,
}) => QuestionsView([
  for (final MapEntry(key: id, value: answer) in _answers.entries)
    QuestionView.answered(
      id,
      answer,
      ai: ai,
      explanation: explained
          ? QuestionExplanation(
              question: id,
              text:
                  'Mais de dois terços da renda vêm de ações, e PETR4 sozinha '
                  'paga 44% do total. Quando um pagador tem esse peso, um '
                  'corte nele muda a renda inteira do ano.',
              generatedAt: DateTime(2026, 12, 29),
            )
          : null,
    ),
]);

final catalogQuestionsShort = QuestionsView([
  const QuestionView.unanswered(QuestionId.incomeSources, QuestionGap.noIncome),
  QuestionView.answered(
    QuestionId.concentration,
    _answers[QuestionId.concentration]!,
  ),
  const QuestionView.unanswered(QuestionId.goalGap, QuestionGap.noGoals),
  const QuestionView.unanswered(
    QuestionId.monthMovers,
    QuestionGap.noClosedMonth,
  ),
  const QuestionView.unanswered(
    QuestionId.versusIndexes,
    QuestionGap.shortHistory,
  ),
  QuestionView.answered(
    QuestionId.marketDrop,
    _answers[QuestionId.marketDrop]!,
  ),
]);

const catalogMirror = MirrorView(
  purchases: 40,
  readings: [
    MirrorReading(id: MirrorReadingId.nearHigh, count: 14, sample: 40),
    MirrorReading(id: MirrorReadingId.afterRise, count: 11, sample: 19),
    MirrorReading(id: MirrorReadingId.fewAssets, count: 22, sample: 40),
    MirrorReading(
      id: MirrorReadingId.untouched,
      count: 4,
      sample: 11,
      weightPct: 18,
    ),
  ],
);
const catalogMirrorSkipped = MirrorView(
  purchases: 40,
  skipped: 6,
  readings: [
    MirrorReading(id: MirrorReadingId.nearHigh, count: 12, sample: 34),
    MirrorReading(id: MirrorReadingId.afterRise, count: 11, sample: 19),
    MirrorReading(id: MirrorReadingId.fewAssets, count: 22, sample: 40),
    MirrorReading(
      id: MirrorReadingId.untouched,
      count: 4,
      sample: 11,
      weightPct: 18,
    ),
  ],
);
const catalogMirrorShort = MirrorView(purchases: 7);

WhatIf _whatIf(
  WhatIfId id,
  double difference,
  double Function(int month) scenario, {
  int first = 0,
}) => WhatIf(
  id: id,
  differencePct: difference,
  partial: first > 0,
  months: [
    for (var i = first; i < 24; i++)
      (
        month: DateTime(2025, 1 + i),
        portfolioBrl: 20000 + i * 4300 + (i % 5 - 2) * 1400,
        scenarioBrl: scenario(i),
      ),
  ],
);

final _cdiScenario = _whatIf(
  WhatIfId.cdi,
  -3.2,
  (i) => 20000 + i * 4460 + i * i * 6,
);
final catalogWhatIf = WhatIfView([
  _cdiScenario,
  _whatIf(WhatIfId.ibov, 2.6, (i) => 20000 + i * 4170 + (i % 7 - 3) * 1700),
]);
final catalogWhatIfPartial = WhatIfView([
  _whatIf(WhatIfId.cdi, -2.1, (i) => 20000 + i * 4410 + i * i * 4, first: 6),
]);

/// Como a carteira respondeu a uma aba.
enum CatalogCompassRead { loading, empty, partial, failure, stale }

/// A página de verdade com as fontes de exemplo. As outras abas também abrem.
class CatalogCompassPage extends StatefulWidget {
  const CatalogCompassPage(
    this.tab, {
    super.key,
    this.read,
    this.missing,
    this.findings,
    this.letter,
    this.questions,
    this.mirror,
    this.whatIf,
    this.offline = false,
    this.linked = true,
  });

  final InsightTab tab;

  /// Nula, cada aba tem o seu conteúdo.
  final CatalogCompassRead? read;

  /// A parte que não veio, com [CatalogCompassRead.stale].
  final InsightMissing? missing;
  final FindingsView? findings;
  final LetterView? letter;
  final QuestionsView? questions;
  final MirrorView? mirror;
  final WhatIfView? whatIf;
  final bool offline;

  /// Sem as fontes, como no app até cada aba ser ligada.
  final bool linked;

  @override
  State<CatalogCompassPage> createState() => _CatalogCompassPageState();
}

class _CatalogCompassPageState extends State<CatalogCompassPage> {
  late var _tab = widget.tab;

  static void _nothing() {}

  InsightSource<T> _source<T>(T view) {
    final state = switch (widget.read) {
      null => InsightTabReady(view),
      CatalogCompassRead.loading => InsightTabLoading<T>(),
      CatalogCompassRead.empty => InsightTabEmpty<T>(),
      CatalogCompassRead.partial => InsightTabPartial<T>(onRetry: _nothing),
      CatalogCompassRead.failure => InsightTabFailure<T>(onRetry: _nothing),
      CatalogCompassRead.stale => InsightTabReady(
        view,
        onRetry: _nothing,
        missing: widget.missing,
      ),
    };
    return (_) => state;
  }

  @override
  Widget build(BuildContext context) {
    final page = CompassPage(
      tab: _tab,
      onTabChanged: (tab) => setState(() => _tab = tab),
      sources: !widget.linked
          ? const InsightSources()
          : InsightSources(
              findings: _source(widget.findings ?? catalogFindings),
              letter: _source(widget.letter ?? catalogLetter),
              questions: _source(widget.questions ?? catalogQuestions()),
              mirror: _source(widget.mirror ?? catalogMirror),
              whatIf: _source(widget.whatIf ?? catalogWhatIf),
            ),
    );
    return widget.offline
        ? ConnectionScope(
            signal: const FixedConnection(offline: true),
            child: page,
          )
        : page;
  }
}
