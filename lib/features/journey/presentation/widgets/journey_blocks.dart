import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_host.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_scope.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/journey_surfaces.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Os blocos de uma aba, no arranjo da pessoa. Fora da página, como no catálogo,
/// vale o padrão e não há modo Organizar.
class JourneyBlocks extends StatelessWidget {
  const JourneyBlocks(this.tab, this.blocks, {super.key, this.grid});

  final JourneyTab tab;

  /// Os que a aba tem agora, por id.
  final Map<String, Widget> blocks;

  /// As medidas da aba, se não forem as gerais.
  final CntArrangeGrid? grid;

  @override
  Widget build(BuildContext context) {
    final arranged = CntArrangeBlocks(
      surface: journeySurface(tab, grid: grid),
      blocks: blocks,
    );
    return context.read<ArrangeCubit?>() == null
        ? BlocProvider(create: (_) => ArrangeCubit(), child: arranged)
        : arranged;
  }

  /// Na montagem: [id] está à vista, pelo arranjo ou por um caminho que o mostra
  /// nesta visita.
  static bool shows(BuildContext context, JourneyTab tab, String id) {
    final hidden = context.arranged(journeySurface(tab)).hidden.contains(id);
    final revealed = context.select<ArrangeCubit?, bool>(
      (cubit) => cubit?.state.revealed.contains(id) ?? false,
    );
    return !hidden || revealed;
  }
}

/// A parte fixa de uma aba que já é sliver: no modo Organizar não recebe toque
/// nem foco.
class JourneyInertSliver extends StatelessWidget {
  const JourneyInertSliver({super.key, required this.sliver});
  final Widget sliver;

  @override
  Widget build(BuildContext context) {
    final inert = context.arranging;
    return ExcludeFocus(
      excluding: inert,
      child: SliverIgnorePointer(ignoring: inert, sliver: sliver),
    );
  }
}
