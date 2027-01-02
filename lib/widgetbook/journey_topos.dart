import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_line_tab.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_recall_line.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_tops_tab.dart';
import 'package:comprei_no_topo_app/shared/showcase/journey_topos_fixture.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart'
    show storyNoop;
import 'package:material_ui/material_ui.dart';

/// Os corpos das abas novas da Travessia e a lembrança da Visão geral, com os
/// números fictícios do protótipo. O cabeçalho e as abas são da página.
enum CatalogJourneyPart {
  line('Linha'),
  tops('Topos'),
  recall('Lembrança na Visão geral');

  const CatalogJourneyPart(this.label);
  final String label;
}

class CatalogJourneyTops extends StatelessWidget {
  const CatalogJourneyTops(this.part, {super.key});

  final CatalogJourneyPart part;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.cnt.canvas,
    body: CntPageScaffold(
      body: [
        if (part == CatalogJourneyPart.recall)
          JourneyRecallLine(
            journeyRecallPrototype,
            onOpen: storyNoop,
            onDismiss: storyNoop,
          ),
      ],
      slivers: [
        switch (part) {
          CatalogJourneyPart.line => JourneyLineTab(journeyLinePrototype),
          CatalogJourneyPart.tops => JourneyTopsTab(
            journeyTopsPrototype,
            onOpen: storyNoop,
          ),
          CatalogJourneyPart.recall => const SliverToBoxAdapter(),
        },
      ],
    ),
  );
}
