import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/widgetbook/insights_fixture.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:material_ui/material_ui.dart';

/// Bússola, aba Achados.
const bussolaAchadosScreens = <ScreenStory>[
  ScreenStory('Bússola · Achados', [
    ScreenState('Pronto', _ready),
    ScreenState('Todos os tipos', _all),
    ScreenState('Fundos sem avaliação', _funds),
    ScreenState('Carregando', _loading),
    ScreenState('Nada fora do lugar', _empty),
    ScreenState('Histórico parcial', _partial),
    ScreenState('Falha', _failure),
    ScreenState('Dado antigo', _stale),
    ScreenState('Sem conexão', _offline),
    ScreenState('Aba sem fonte', _unlinked),
    ScreenState('Valores ocultos', _ready, masked: true),
  ]),
];

Widget _ready(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaAchadosScreens_ready'),
  InsightTab.achados,
);
Widget _all(BuildContext _) => CatalogCompassPage(
  key: const ValueKey('bussolaAchadosScreens_all'),
  InsightTab.achados,
  findings: catalogAllFindings,
);
Widget _funds(BuildContext _) => CatalogCompassPage(
  key: const ValueKey('bussolaAchadosScreens_funds'),
  InsightTab.achados,
  findings: catalogFundsSkipped,
);
Widget _loading(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaAchadosScreens_loading'),
  InsightTab.achados,
  read: CatalogCompassRead.loading,
);
Widget _empty(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaAchadosScreens_empty'),
  InsightTab.achados,
  read: CatalogCompassRead.empty,
);
Widget _partial(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaAchadosScreens_partial'),
  InsightTab.achados,
  read: CatalogCompassRead.partial,
);
Widget _failure(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaAchadosScreens_failure'),
  InsightTab.achados,
  read: CatalogCompassRead.failure,
);
Widget _stale(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaAchadosScreens_stale'),
  InsightTab.achados,
  read: CatalogCompassRead.stale,
);
Widget _offline(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaAchadosScreens_offline'),
  InsightTab.achados,
  offline: true,
);
Widget _unlinked(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaAchadosScreens_unlinked'),
  InsightTab.achados,
  linked: false,
);
