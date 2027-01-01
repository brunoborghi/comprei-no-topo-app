import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/arranged_screen.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/assets_surfaces.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/dividends_surfaces.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/explore_fire_tax_surfaces.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/journey_surfaces.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/market_news_surfaces.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/issues_surfaces.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/portfolio_surfaces.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/risk_cerrado_surfaces.dart';

/// Todas as telas organizáveis, para a busca e para a Conta. Cada área declara
/// as suas no próprio arquivo.
final arrangedScreens = <ArrangedScreen>[
  ...portfolioScreens,
  ...issuesScreens,
  ...assetsScreens,
  ...dividendsScreens,
  ...riskScreens,
  ...marketScreens,
  ...exploreScreens,
  ...journeyScreens,
];

typedef HiddenBlock = ({ArrangedScreen screen, BlockSpec block});

/// O que a pessoa ocultou na visão e na forma em uso. Um bloco desligado na
/// plataforma não entra.
List<HiddenBlock> hiddenBlocks({
  required LayoutDocument document,
  required CntLens lens,
  required CntLayoutForm form,
  required RemoteSettings settings,
}) {
  final found = <HiddenBlock>[];
  for (final screen in arrangedScreens) {
    final surface = screen.surface;
    final stored = document.read(surface.keyFor(lens), form);
    if (stored == null || stored.hidden.isEmpty) continue;
    final hidden = surface.resolve(lens, form, stored).hidden;
    final absent = screen.absent?.call(settings) ?? const {};
    for (final block in surface.specsFor(lens, form)) {
      if (hidden.contains(block.id) && !absent.contains(block.id)) {
        found.add((screen: screen, block: block));
      }
    }
  }
  return found;
}
