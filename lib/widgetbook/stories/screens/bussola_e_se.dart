import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/widgetbook/insights_fixture.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:material_ui/material_ui.dart';

/// Bússola, aba E se.
const bussolaESeScreens = <ScreenStory>[
  ScreenStory('Bússola · E se', [
    ScreenState('Pronto', _ready),
    ScreenState('Índice incompleto', _partialIndex),
    ScreenState('Carregando', _loading),
    ScreenState('Sem aportes', _empty),
    ScreenState('Histórico parcial', _partial),
    ScreenState('Falha', _failure),
    ScreenState('Dado antigo', _stale),
    ScreenState('Valores ocultos', _ready, masked: true),
  ]),
];

Widget _ready(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaESeScreens_ready'),
  InsightTab.eSe,
);
Widget _partialIndex(BuildContext _) => CatalogCompassPage(
  key: const ValueKey('bussolaESeScreens_partialIndex'),
  InsightTab.eSe,
  whatIf: catalogWhatIfPartial,
);
Widget _loading(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaESeScreens_loading'),
  InsightTab.eSe,
  read: CatalogCompassRead.loading,
);
Widget _empty(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaESeScreens_empty'),
  InsightTab.eSe,
  read: CatalogCompassRead.empty,
);
Widget _partial(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaESeScreens_partial'),
  InsightTab.eSe,
  read: CatalogCompassRead.partial,
);
Widget _failure(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaESeScreens_failure'),
  InsightTab.eSe,
  read: CatalogCompassRead.failure,
);
Widget _stale(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaESeScreens_stale'),
  InsightTab.eSe,
  read: CatalogCompassRead.stale,
);
