import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/portfolio_questions.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/questions_mapper.dart';
import 'package:comprei_no_topo_app/widgetbook/insights_fixture.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:material_ui/material_ui.dart';

/// Bússola, aba Perguntas.
const bussolaPerguntasScreens = <ScreenStory>[
  ScreenStory('Bússola · Perguntas', [
    ScreenState('Pronto', _ready),
    ScreenState('Explicada', _explained),
    ScreenState('Explicando', _explaining),
    ScreenState('Perguntas sem resposta', _short),
    ScreenState('Carteira incompleta', _incomplete),
    ScreenState('Poucas leituras', _few),
    ScreenState('Falha da IA', _aiFailed),
    ScreenState('IA desligada', _aiOff),
    ScreenState('Teto do dia', _limit),
    ScreenState('Carregando', _loading),
    ScreenState('Nenhuma resposta', _empty),
    ScreenState('Histórico parcial', _partial),
    ScreenState('Falha', _failure),
    ScreenState('Dado antigo', _stale),
    ScreenState('Valores ocultos', _ready, masked: true),
  ]),
];

Widget _ready(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaPerguntasScreens_ready'),
  InsightTab.perguntas,
);
Widget _explained(BuildContext _) => CatalogCompassPage(
  key: const ValueKey('bussolaPerguntasScreens_explained'),
  InsightTab.perguntas,
  questions: catalogQuestions(explained: true),
);
Widget _explaining(BuildContext _) => CatalogCompassPage(
  key: const ValueKey('bussolaPerguntasScreens_explaining'),
  InsightTab.perguntas,
  questions: catalogQuestions(
    ai: const InsightAi(status: InsightAiStatus.loading),
  ),
);
Widget _short(BuildContext _) => CatalogCompassPage(
  key: const ValueKey('bussolaPerguntasScreens_short'),
  InsightTab.perguntas,
  questions: catalogQuestionsShort,
);

/// Escrita pelo mesmo caminho do app, com o que costuma faltar: posição sem
/// preço, ativo sem retorno no mês, classe sem meta e Ibovespa.
final _incompleteView = questionsView([
  SolvedQuestion.missing(QuestionId.incomeSources, QuestionGap.noIncome),
  SolvedQuestion(
    const Concentration(
      byClass: [(name: 'Ações BR', pct: 62.4), (name: 'Renda Fixa', pct: 37.6)],
      positions: [
        (name: 'PETR4', pct: 40.2),
        (name: 'CDB 2029', pct: 37.6),
        (name: 'ITUB4', pct: 22.2),
      ],
      sector: (name: 'Petróleo e gás', pct: 40.2),
      unpriced: 1,
    ),
  ),
  SolvedQuestion(
    const GoalGap(
      classes: [(name: 'Ações BR', actualPct: 62.4, targetPct: 50)],
      withoutGoal: 1,
      unpriced: 1,
    ),
  ),
  SolvedQuestion(
    const MonthMovers(
      month: '2026-12',
      risers: [(name: 'PETR4', pct: 5.2)],
      fallers: [],
      skipped: 2,
    ),
  ),
  SolvedQuestion(
    VersusIndexes([
      for (var i = 0; i < 12; i++)
        (
          month: '2026-${'${i + 1}'.padLeft(2, '0')}',
          portfolioPct: i * 1.1 - 2,
          cdiPct: (i + 1) * 1.1,
          ipcaPct: (i + 1) * .4,
          ibovPct: null,
        ),
    ]),
  ),
  SolvedQuestion(
    const MarketDrop(
      todayBrl: 50000,
      projectedBrl: 43760,
      portfolioPct: -12.48,
      equityPct: 62.4,
      losses: [(name: 'Ações BR', brl: -6240)],
      unpriced: 1,
    ),
  ),
], aiOf: (_) => (ai: const InsightAi(), explanation: null));

Widget _incomplete(BuildContext _) => CatalogCompassPage(
  key: const ValueKey('bussolaPerguntasScreens_incomplete'),
  InsightTab.perguntas,
  questions: _incompleteView,
);
Widget _partial(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaPerguntasScreens_partial'),
  InsightTab.perguntas,
  read: CatalogCompassRead.partial,
);
Widget _few(BuildContext _) => CatalogCompassPage(
  key: const ValueKey('bussolaPerguntasScreens_few'),
  InsightTab.perguntas,
  questions: catalogQuestions(ai: const InsightAi(remaining: 2)),
);
Widget _aiFailed(BuildContext _) => CatalogCompassPage(
  key: const ValueKey('bussolaPerguntasScreens_aiFailed'),
  InsightTab.perguntas,
  questions: catalogQuestions(
    ai: const InsightAi(status: InsightAiStatus.failed),
  ),
);
Widget _aiOff(BuildContext _) => CatalogCompassPage(
  key: const ValueKey('bussolaPerguntasScreens_aiOff'),
  InsightTab.perguntas,
  questions: catalogQuestions(ai: const InsightAi(status: InsightAiStatus.off)),
);
Widget _limit(BuildContext _) => CatalogCompassPage(
  key: const ValueKey('bussolaPerguntasScreens_limit'),
  InsightTab.perguntas,
  questions: catalogQuestions(
    ai: const InsightAi(status: InsightAiStatus.dailyLimit),
  ),
);
Widget _loading(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaPerguntasScreens_loading'),
  InsightTab.perguntas,
  read: CatalogCompassRead.loading,
);
Widget _empty(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaPerguntasScreens_empty'),
  InsightTab.perguntas,
  read: CatalogCompassRead.empty,
);
Widget _failure(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaPerguntasScreens_failure'),
  InsightTab.perguntas,
  read: CatalogCompassRead.failure,
);
Widget _stale(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaPerguntasScreens_stale'),
  InsightTab.perguntas,
  read: CatalogCompassRead.stale,
);
