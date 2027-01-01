import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/widgetbook/insights_fixture.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:material_ui/material_ui.dart';

/// Bússola, aba Espelho.
const bussolaEspelhoScreens = <ScreenStory>[
  ScreenStory('Bússola · Espelho', [
    ScreenState('Pronto', _ready),
    ScreenState('Compras sem faixa de preço', _skipped),
    ScreenState('Histórico curto', _short),
    ScreenState('Carregando', _loading),
    ScreenState('Sem compras', _empty),
    ScreenState('Falha', _failure),
    ScreenState('Dado antigo', _stale),
    ScreenState('Valores ocultos', _ready, masked: true),
  ]),
];

Widget _ready(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaEspelhoScreens_ready'),
  InsightTab.espelho,
);
Widget _skipped(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaEspelhoScreens_skipped'),
  InsightTab.espelho,
  mirror: catalogMirrorSkipped,
);
Widget _short(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaEspelhoScreens_short'),
  InsightTab.espelho,
  mirror: catalogMirrorShort,
);
Widget _loading(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaEspelhoScreens_loading'),
  InsightTab.espelho,
  read: CatalogCompassRead.loading,
);
Widget _empty(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaEspelhoScreens_empty'),
  InsightTab.espelho,
  read: CatalogCompassRead.empty,
);
Widget _failure(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaEspelhoScreens_failure'),
  InsightTab.espelho,
  read: CatalogCompassRead.failure,
);
Widget _stale(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaEspelhoScreens_stale'),
  InsightTab.espelho,
  read: CatalogCompassRead.stale,
);
