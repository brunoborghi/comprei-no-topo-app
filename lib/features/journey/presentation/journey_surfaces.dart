import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/arranged_screen.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_income_stairs.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_year_rings.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_scope.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:flutter/widgets.dart';

/// Os blocos das abas, por id. O id vai para a conta e não muda.
abstract final class JourneyBlock {
  static const chart = 'chart';
  static const stairs = 'stairs', snowball = 'snowball';
  static const constancy = 'constancy';
  static const closing = 'closing', streaks = 'streaks';
  static const stage = 'stage';
}

/// Ao lado de outro: um bloco grande ou, no menor, também um terço.
const _large = {CntSpan.half, CntSpan.twoThirds, CntSpan.full};
const _small = {CntSpan.third, CntSpan.half, CntSpan.full};

/// O título da bola de neve e a explicação dele numa linha.
const _snowballMin = 480.0;

/// O que se move em cada aba. Ficam fixos o alto da página, os avisos, a
/// abertura da aba e o seletor do ano. As listas preguiçosas são a cauda: os
/// marcos em Linha e Retrospectiva, e as duas coleções em Topos.
const _blocks = <JourneyTab, List<BlockSpec>>{
  JourneyTab.line: [
    BlockSpec(id: JourneyBlock.chart, title: 'Patrimônio e marcos'),
  ],
  JourneyTab.tops: [],
  JourneyTab.income: [
    BlockSpec(
      id: JourneyBlock.stairs,
      title: 'Degraus da renda',
      spans: _large,
      minWidth: CntIncomeStairs.fixedWidth,
    ),
    BlockSpec(
      id: JourneyBlock.snowball,
      title: 'Bola de neve',
      spans: _small,
      minWidth: _snowballMin,
    ),
  ],
  JourneyTab.habits: [
    BlockSpec(
      id: JourneyBlock.constancy,
      title: 'Constância',
      spans: _large,
      // Os anéis, com a margem do card.
      minWidth: CntYearRings.ringsMinWidth + CntSpace.x6 * 2,
    ),
    BlockSpec(
      id: JourneyBlock.closing,
      title: 'Fechamento mensal',
      spans: {CntSpan.third, CntSpan.half, CntSpan.twoThirds, CntSpan.full},
      minWidth: CntPageScaffold.asideMin,
    ),
    BlockSpec(
      id: JourneyBlock.streaks,
      title: 'Sequências',
      spans: _small,
      minWidth: CntPageScaffold.asideMin,
      region: BlockRegion.side,
      sideable: true,
    ),
  ],
  JourneyTab.retrospective: [
    BlockSpec(id: JourneyBlock.stage, title: 'O ano em destaques'),
  ],
};

/// A ordem das abas. A aba aberta continua na URL.
final journeyTabOrder = CntArrangeSurface(
  id: '${AppDestination.travessia.id}.abas',
  title: AppDestination.travessia.label,
  specs: [
    for (final tab in JourneyTab.values)
      BlockSpec(id: tab.id, title: tab.label, hideable: false),
  ],
  defaults: (_, _) => [for (final tab in JourneyTab.values) tab.id],
);

/// Com [grid], a aba diz as medidas que já tinha (Hábitos).
CntArrangeSurface journeySurface(JourneyTab tab, {CntArrangeGrid? grid}) =>
    CntArrangeSurface(
      id: '${AppDestination.travessia.id}.${tab.id}',
      title: '${AppDestination.travessia.label} · ${tab.label}',
      specs: _blocks[tab]!,
      defaults: (_, _) => [for (final block in _blocks[tab]!) block.id],
      grid: grid,
      parts: [journeyTabOrder],
    );

/// A primeira aba da ordem da pessoa, para a página aberta sem aba na URL. Não
/// acompanha mudanças: reordenar as abas não troca a que está aberta.
JourneyTab firstJourneyTab(BuildContext context) {
  final form = CntLayoutForm.forWidth(MediaQuery.sizeOf(context).width);
  final order = context.arrangeOrigin(journeyTabOrder, form).values.single.base;
  return JourneyTab.parse(order.order.first)!;
}

final journeyScreens = <ArrangedScreen>[
  for (final tab in JourneyTab.values)
    ArrangedScreen(surface: journeySurface(tab), path: tab.path),
];
