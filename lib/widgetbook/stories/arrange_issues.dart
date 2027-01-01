import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/issues_surfaces.dart';
import 'package:comprei_no_topo_app/widgetbook/portfolio_issues_preview.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/arrange_journey.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:material_ui/material_ui.dart';

/// Pendências de verdade, com o arranjo dado.
class CntArrangedIssues extends StatelessWidget {
  const CntArrangedIssues({
    super.key,
    required this.size,
    this.order = const [
      IssuesBlock.review,
      IssuesBlock.updates,
      IssuesBlock.history,
    ],
    this.spans = const {},
    this.hidden = const {},
    this.side = const {},
    this.arranging = false,
  });

  final Size size;
  final List<String> order;
  final Map<String, CntSpan> spans;
  final Set<String> hidden, side;
  final bool arranging;

  @override
  Widget build(BuildContext context) => StoryStage(
    size: size,
    child: ArrangedPage(
      arranging: arranging,
      layouts: {
        issuesSurface().id: ScreenLayout(
          order: order,
          spans: spans,
          hidden: hidden,
          side: side,
        ),
      },
      child: const CatalogIssues(),
    ),
  );
}

/// Histórias do modo Organizar de Pendências.
final issuesArrangeStories = <CatalogStory>[
  CatalogStory(
    'CntArrangedIssues',
    StoryFamily.surface,
    'Pendências organizada: as três seções nas larguras permitidas.\n'
        'Os itens de cada seção são uma sequência e não se movem.',
    (_) => const [
      (
        'Dois terços e um terço · 1440 px',
        CntArrangedIssues(
          size: Size(1440, 900),
          spans: {
            IssuesBlock.review: CntSpan.twoThirds,
            IssuesBlock.updates: CntSpan.third,
          },
        ),
      ),
      (
        'Meia, com o histórico antes · 1920 px',
        CntArrangedIssues(
          size: Size(1920, 900),
          order: [IssuesBlock.history, IssuesBlock.updates, IssuesBlock.review],
          spans: {
            IssuesBlock.review: CntSpan.half,
            IssuesBlock.updates: CntSpan.half,
          },
        ),
      ),
      (
        'Inteira, sem o histórico · 390 px',
        CntArrangedIssues(
          size: Size(390, 1100),
          order: [IssuesBlock.updates, IssuesBlock.review, IssuesBlock.history],
          hidden: {IssuesBlock.history},
        ),
      ),
      (
        'Modo Organizar · 1440 px',
        CntArrangedIssues(
          size: Size(1440, 1100),
          side: {IssuesBlock.updates},
          arranging: true,
        ),
      ),
    ],
  ),
];
