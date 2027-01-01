import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/mirror_reading.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/mirror_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/mirror_view.dart';
import 'package:comprei_no_topo_app/widgetbook/insights_fixture.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:material_ui/material_ui.dart';

/// Bússola, aba Espelho.
const bussolaEspelhoScreens = <ScreenStory>[
  ScreenStory('Bússola · Espelho', [
    ScreenState('Pronto', _ready),
    ScreenState('Compras sem faixa de preço', _skipped),
    ScreenState('Preços de dois ativos', _twoPrices),
    ScreenState('Preços indisponíveis', _noPrices),
    ScreenState('Tom descontraído', _playful),
    ScreenState('Histórico curto', _short),
    ScreenState('Histórico parcial', _partial),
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

Widget _twoPrices(BuildContext _) => CatalogCompassPage(
  key: const ValueKey('bussolaEspelhoScreens_twoPrices'),
  InsightTab.espelho,
  read: CatalogCompassRead.stale,
  missing: MirrorCopy.pricesMissing(2),
  mirror: catalogMirrorSkipped,
);

/// Nenhum preço veio: a primeira leitura não existe, e as outras continuam.
Widget _noPrices(BuildContext _) => CatalogCompassPage(
  key: const ValueKey('bussolaEspelhoScreens_noPrices'),
  InsightTab.espelho,
  read: CatalogCompassRead.stale,
  missing: MirrorCopy.pricesMissing(11),
  mirror: const MirrorView(
    purchases: 40,
    skipped: 40,
    readings: [
      MirrorReading(id: MirrorReadingId.afterRise, count: 11, sample: 19),
      MirrorReading(id: MirrorReadingId.fewAssets, count: 22, sample: 40),
      MirrorReading(
        id: MirrorReadingId.untouched,
        count: 1,
        sample: 11,
        weightPct: 4.5,
      ),
    ],
  ),
);
Widget _playful(BuildContext _) => const CntVoice(
  playful: true,
  child: CatalogCompassPage(
    key: ValueKey('bussolaEspelhoScreens_playful'),
    InsightTab.espelho,
  ),
);
Widget _partial(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaEspelhoScreens_partial'),
  InsightTab.espelho,
  read: CatalogCompassRead.partial,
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
