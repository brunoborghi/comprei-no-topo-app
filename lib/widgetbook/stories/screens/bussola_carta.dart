import 'package:comprei_no_topo_app/features/insights/domain/entities/letter.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/letter_view.dart';
import 'package:comprei_no_topo_app/widgetbook/insights_fixture.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:material_ui/material_ui.dart';

/// Bússola, aba Carta.
const bussolaCartaScreens = <ScreenStory>[
  ScreenStory('Bússola · Carta', [
    ScreenState('Pronta', _ready),
    ScreenState('Poucas chamadas', _few),
    ScreenState('Só a Travessia', _journeyOnly),
    ScreenState('Achado que deixou de existir', _gone),
    ScreenState('Ainda não escrita', _notWritten),
    ScreenState('Escrevendo', _writing),
    ScreenState('Primeira carta', _first),
    ScreenState('Nada novo', _nothing),
    ScreenState('Falha da IA', _aiFailed),
    ScreenState('IA desligada', _aiOff),
    ScreenState('Teto do dia', _limit),
    ScreenState('Carregando', _loading),
    ScreenState('Falha', _failure),
    ScreenState('Histórico parcial', _partial),
    ScreenState('Dado antigo', _stale),
    ScreenState('Valores ocultos', _ready, masked: true),
  ]),
];

Widget _ready(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaCartaScreens_ready'),
  InsightTab.carta,
);
Widget _few(BuildContext _) => CatalogCompassPage(
  key: const ValueKey('bussolaCartaScreens_few'),
  InsightTab.carta,
  letter: LetterView(
    current: catalogLetter.current,
    archive: catalogLetter.archive,
    findings: catalogLetter.findings,
    ai: const InsightAi(remaining: 3),
  ),
);

/// Sem achado na semana, a carta conta só os marcos.
final _milestones = Letter(
  week: '2026-S53',
  weekStart: DateTime(2026, 12, 28),
  generatedAt: DateTime(2026, 12, 29),
  opening: 'Seis meses seguidos com aporte, e um novo topo do patrimônio.',
  items: const [],
  findingIds: const [],
  closing: 'Nenhum achado pediu atenção nesta semana.',
);
Widget _journeyOnly(BuildContext _) => CatalogCompassPage(
  key: const ValueKey('bussolaCartaScreens_journeyOnly'),
  InsightTab.carta,
  letter: LetterView(current: _milestones, archive: catalogLetter.archive),
);

/// O texto fica como foi escrito, sem o cartão do achado.
Widget _gone(BuildContext _) => CatalogCompassPage(
  key: const ValueKey('bussolaCartaScreens_gone'),
  InsightTab.carta,
  letter: LetterView(
    current: catalogLetter.current,
    archive: catalogLetter.archive,
  ),
);
Widget _partial(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaCartaScreens_partial'),
  InsightTab.carta,
  read: CatalogCompassRead.partial,
);
Widget _notWritten(BuildContext _) => CatalogCompassPage(
  key: const ValueKey('bussolaCartaScreens_notWritten'),
  InsightTab.carta,
  letter: catalogLetterNotWritten,
);
Widget _writing(BuildContext _) => CatalogCompassPage(
  key: const ValueKey('bussolaCartaScreens_writing'),
  InsightTab.carta,
  letter: catalogLetterWriting,
);
Widget _first(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaCartaScreens_first'),
  InsightTab.carta,
  letter: catalogLetterFirst,
);
Widget _nothing(BuildContext _) => CatalogCompassPage(
  key: const ValueKey('bussolaCartaScreens_nothing'),
  InsightTab.carta,
  letter: catalogLetterNothing,
);
Widget _aiFailed(BuildContext _) => CatalogCompassPage(
  key: const ValueKey('bussolaCartaScreens_aiFailed'),
  InsightTab.carta,
  letter: catalogLetterFailed,
);
Widget _aiOff(BuildContext _) => CatalogCompassPage(
  key: const ValueKey('bussolaCartaScreens_aiOff'),
  InsightTab.carta,
  letter: catalogLetterOff,
);
Widget _limit(BuildContext _) => CatalogCompassPage(
  key: const ValueKey('bussolaCartaScreens_limit'),
  InsightTab.carta,
  letter: catalogLetterLimit,
);
Widget _loading(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaCartaScreens_loading'),
  InsightTab.carta,
  read: CatalogCompassRead.loading,
);
Widget _failure(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaCartaScreens_failure'),
  InsightTab.carta,
  read: CatalogCompassRead.failure,
);
Widget _stale(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaCartaScreens_stale'),
  InsightTab.carta,
  read: CatalogCompassRead.stale,
);
