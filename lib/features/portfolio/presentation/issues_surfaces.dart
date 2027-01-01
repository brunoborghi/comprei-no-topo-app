import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/arranged_screen.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';

/// As três seções de Pendências, por id. Os itens dentro delas são uma
/// sequência e não se movem.
abstract final class IssuesBlock {
  static const review = 'review', updates = 'updates', history = 'history';
}

/// Com [beside], as atualizações automáticas começam na coluna lateral, ao lado
/// das conferências. Sem nada a mostrar nelas, ficam na área principal.
CntArrangeSurface issuesSurface({bool beside = true}) => CntArrangeSurface(
  id: AppDestination.pendencias.id,
  title: AppDestination.pendencias.label,
  beside: 1,
  specs: [
    BlockSpec(
      id: IssuesBlock.review,
      title: 'A conferir',
      spans: const {CntSpan.half, CntSpan.twoThirds, CntSpan.full},
      minWidth: CntBreakpoint.medium.min,
    ),
    BlockSpec(
      id: IssuesBlock.updates,
      title: 'Atualizações automáticas',
      spans: const {CntSpan.third, CntSpan.half, CntSpan.full},
      // Já cabe na coluna lateral.
      minWidth: CntPageScaffold.asideMin,
      region: beside ? BlockRegion.side : BlockRegion.main,
      sideable: true,
    ),
    const BlockSpec(
      id: IssuesBlock.history,
      title: 'Histórico de rentabilidade',
    ),
  ],
  defaults: (_, _) => const [
    IssuesBlock.review,
    IssuesBlock.updates,
    IssuesBlock.history,
  ],
);

final issuesScreens = <ArrangedScreen>[
  ArrangedScreen(
    surface: issuesSurface(),
    path: AppDestination.pendencias.path,
  ),
];
