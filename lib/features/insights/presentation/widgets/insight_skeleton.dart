import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_flow_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/findings_tab.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/letter_tab.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/mirror_tab.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/questions_tab.dart';
import 'package:material_ui/material_ui.dart';

Widget insightStack(List<Widget> children, {double spacing = CntSpace.x3}) =>
    Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing,
      children: children,
    );

/// A primeira carga, com a forma da aba que vai abrir.
class InsightSkeleton extends StatelessWidget {
  const InsightSkeleton(this.tab, {super.key});

  final InsightTab tab;

  static const _lead = CntReadingWidth(child: CntBone(.7, CntSpace.x8));

  static Widget _cards(int count, double minWidth, {int? maxColumns}) =>
      CntFlowGrid(
        minItemWidth: minWidth,
        maxColumns: maxColumns,
        gap: CntSpace.x4,
        rowGap: CntSpace.x4,
        fillLastRow: true,
        children: [
          for (var i = 0; i < count; i++)
            CntCardSurface(
              child: insightStack(const [
                CntBone(.3, CntSpace.x5),
                CntBone(.5, CntSpace.x5),
                CntBone(.9, CntSpace.x10),
              ]),
            ),
        ],
      );

  @override
  Widget build(BuildContext context) => CntAreaSkeleton.custom(
    label: 'Carregando ${tab.label}',
    child: insightStack(spacing: context.cntDensity.sectionGap, switch (tab) {
      InsightTab.achados => [
        _lead,
        const CntReadingWidth(child: CntBone(1, CntSpace.x16)),
        _cards(3, FindingsTab.minCard, maxColumns: FindingsTab.maxColumns),
      ],
      InsightTab.carta => [
        CntCardSurface(
          child: insightStack(spacing: CntSpace.x6, const [
            CntReadingWidth(child: CntBone(.4, CntSpace.x6)),
            CntReadingWidth(child: CntShapedSkeleton.lines(count: 3)),
          ]),
        ),
        _cards(3, LetterTab.minItem),
      ],
      InsightTab.perguntas => [
        QuestionsLayout(
          list: CntCardSurface(child: const CntShapedSkeleton.lines(count: 6)),
          answer: CntCardSurface(
            child: insightStack(spacing: CntSpace.x6, const [
              CntBone(.5, CntSpace.x6),
              CntBone(.8, CntSpace.x12),
              CntShapedSkeleton.columns(height: CntChartTheme.heightMedium),
            ]),
          ),
        ),
      ],
      InsightTab.espelho => [_lead, _cards(4, MirrorTab.minCard)],
      InsightTab.eSe => [
        _lead,
        const CntReadingWidth(child: CntBone(.3, CntSpace.x16)),
        CntCardSurface(
          child: insightStack(spacing: CntSpace.x4, const [
            CntBone(.3, CntSpace.x6),
            CntShapedSkeleton.curve(height: CntChartTheme.heightMedium),
          ]),
        ),
      ],
    }),
  );
}
