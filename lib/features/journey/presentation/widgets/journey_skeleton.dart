import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:material_ui/material_ui.dart';

/// O palco e o índice enquanto a carteira não chega.
class JourneySkeleton extends StatelessWidget {
  const JourneySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final window = MediaQuery.sizeOf(context).width;
    final wide = window >= CntBreakpoint.tablet.min;
    const card = Expanded(
      child: CntCardSurface(
        padding: EdgeInsets.all(CntSpace.x4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x2,
          children: [CntBone(.6, CntSpace.x6), CntBone(.8, CntSpace.x3)],
        ),
      ),
    );
    return CntAreaSkeleton.custom(
      label: 'Carregando a Travessia',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x4,
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: CntSkeleton(width: CntSpace.x16 * 2, height: CntSpace.x12),
          ),
          CntCardSurface(
            padding: EdgeInsets.all(wide ? CntSpace.x10 : CntSpace.x5),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x5,
              children: [
                CntBone(1, CntSpace.x1),
                CntBone(.2, CntSpace.x3),
                CntBone(.5, CntSpace.x16),
                CntBone(.4, CntSpace.x5),
                CntBone(.7, CntSpace.x12),
              ],
            ),
          ),
          Row(
            spacing: CntSpace.x3,
            children: [
              for (
                var i = 0;
                i <
                    (!wide
                        ? 2
                        : window < CntBreakpoint.desktop.min
                        ? 4
                        : 7);
                i++
              )
                card,
            ],
          ),
        ],
      ),
    );
  }
}
