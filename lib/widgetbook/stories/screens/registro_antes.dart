import 'package:comprei_no_topo_app/features/insights/domain/entities/purchase_preview.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/purchase_preview_panel.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x_tese.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:material_ui/material_ui.dart';

/// O painel do registro de compra, na largura da camada.
const registroAntesScreens = <ScreenStory>[
  ScreenStory('Antes de comprar', [
    ScreenState('Sem marca', _calm),
    ScreenState('Com as duas marcas', _marked),
    ScreenState('Primeira compra, sem máxima', _first),
    ScreenState('Lendo a máxima', _reading),
    ScreenState('Valores ocultos', _marked, masked: true),
  ]),
];

Widget _calm(BuildContext _) => const RaioXBlockStage(
  child: PurchasePreviewPanel(
    PurchasePreview(
      ticker: 'HGLG11',
      assetWeightPct: (before: 8, after: 11),
      className: 'FIIs',
      classWeightPct: (before: 18, after: 21),
      classTargetPct: 20,
      averagePriceBrl: (before: 158.2, after: 159.05),
      belowHighPct: 9.4,
      magicNumberPct: (before: 31, after: 44),
    ),
  ),
);
Widget _marked(BuildContext _) => const RaioXBlockStage(
  child: PurchasePreviewPanel(
    PurchasePreview(
      ticker: 'PETR4',
      assetWeightPct: (before: 22, after: 26.3),
      className: 'Ações BR',
      classWeightPct: (before: 47, after: 50.5),
      classTargetPct: 40,
      averagePriceBrl: (before: 31.4, after: 33.12),
      belowHighPct: 3,
      magicNumberPct: (before: 12, after: 15),
      crossesWeightLimit: true,
      nearHigh: true,
    ),
  ),
);
Widget _first(BuildContext _) => const RaioXBlockStage(
  child: PurchasePreviewPanel(
    PurchasePreview(
      ticker: 'ITUB4',
      assetWeightPct: (before: 0, after: 4.2),
      className: 'Ações BR',
      classWeightPct: (before: 47, after: 49.1),
      averagePriceBrl: (before: null, after: 36.42),
    ),
  ),
);
Widget _reading(BuildContext _) => const RaioXBlockStage(
  child: PurchasePreviewPanel(
    PurchasePreview(
      ticker: 'ITUB4',
      assetWeightPct: (before: 0, after: 4.2),
      averagePriceBrl: (before: null, after: 36.42),
    ),
    loadingHigh: true,
  ),
);
