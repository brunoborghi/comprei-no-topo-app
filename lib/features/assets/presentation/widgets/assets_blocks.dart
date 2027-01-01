import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_hidden.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_host.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_scope.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Um dos quadros de Meus ativos. Com todos os blocos dele ocultos, mostra só a
/// linha de ocultos: o saldo e a lista continuam na tela, e "Todos os blocos
/// estão ocultos" não seria verdade.
class AssetsBlocks extends StatelessWidget {
  const AssetsBlocks({super.key, required this.surface, required this.blocks});
  final CntArrangeSurface surface;
  final Map<String, Widget> blocks;

  @override
  Widget build(BuildContext context) {
    final present = blocks.keys.toSet();
    final layout = context.arranged(surface);
    final revealed = context.select<ArrangeCubit, Set<String>>(
      (cubit) => cubit.state.revealed,
    );
    if (!context.arranging &&
        layout.visible(present).isEmpty &&
        revealed.intersection(present).isEmpty) {
      return CntArrangeHiddenLine(
        count: layout.hiddenIn(present).length,
        onArrange: () => context.read<ArrangeHub?>()?.state.host?.start(),
      );
    }
    return CntArrangeBlocks(surface: surface, blocks: blocks);
  }
}
