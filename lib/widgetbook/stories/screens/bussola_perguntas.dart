import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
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
    ScreenState('Poucas leituras', _few),
    ScreenState('Falha da IA', _aiFailed),
    ScreenState('IA desligada', _aiOff),
    ScreenState('Teto do dia', _limit),
    ScreenState('Carregando', _loading),
    ScreenState('Nenhuma resposta', _empty),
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
