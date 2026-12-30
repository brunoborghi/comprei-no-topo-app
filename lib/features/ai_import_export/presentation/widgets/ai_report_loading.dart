import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:material_ui/material_ui.dart';

/// The report has a verdict, an explanation, topic lists and model metadata.
/// Only a market briefing includes a separate sentiment alongside its headline.
class AiReportLoading extends StatelessWidget {
  const AiReportLoading({super.key, required this.briefing});
  final bool briefing;

  @override
  Widget build(BuildContext context) => CntReadingWidth(
    child: CntAreaSkeleton.custom(
      label: briefing ? 'Carregando o resumo do dia' : 'Carregando análise',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (briefing)
            const Row(
              children: [
                Expanded(flex: 4, child: CntBone(.86, 16)),
                Expanded(child: CntBone(1, 12)),
              ],
            )
          else
            const CntBone(.38, 16),
          const SizedBox(height: CntSpace.x2),
          const CntBone(1, 12),
          const SizedBox(height: CntSpace.x1),
          const CntBone(.74, 12),
          for (var group = 0; group < (briefing ? 1 : 2); group++) ...[
            const SizedBox(height: CntSpace.x4),
            CntBone(briefing ? .78 : .3, 11),
            const SizedBox(height: CntSpace.x2),
            const Row(
              children: [
                SizedBox(width: CntSpace.x2, child: CntBone(.7, 6)),
                Expanded(child: CntBone(.82, 12)),
              ],
            ),
          ],
          const SizedBox(height: CntSpace.x4),
          const CntBone(.35, 10),
        ],
      ),
    ),
  );
}
