import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Os blocos da Visão geral que mudam de lugar com a lente.
enum OverviewBlock {
  returns,
  monthlyReturns,
  riskReturn,
  contribution,
  allocation,
  monthlyIncome,
  income,
  positions,
  health;

  /// Os seis primeiros são os da lente (`lentes.md` 3). Os demais vêm depois: a
  /// lente muda a ordem e não esconde nada.
  static List<OverviewBlock> order(CntLens lens) => switch (lens) {
    CntLens.price => const [
      returns,
      monthlyReturns,
      riskReturn,
      contribution,
      allocation,
      monthlyIncome,
      health,
      income,
      positions,
    ],
    CntLens.business => const [
      monthlyIncome,
      income,
      allocation,
      positions,
      returns,
      riskReturn,
      health,
      monthlyReturns,
      contribution,
    ],
  };
}

/// A lente da tela. Sem [LensCubit] acima, vale a padrão.
CntLens overviewLens(BuildContext context) =>
    context.select<LensCubit?, CntLens?>((cubit) => cubit?.state) ??
    CntLens.business;

/// Põe os blocos na ordem da lente. Só ele se reconstrói na troca: cada bloco
/// muda de lugar com a mesma chave e o mesmo estado.
class OverviewLensBlocks extends StatelessWidget {
  const OverviewLensBlocks({super.key, required this.blocks});

  final Map<OverviewBlock, Widget> blocks;

  @override
  Widget build(BuildContext context) =>
      _Reordered(lens: overviewLens(context), blocks: blocks);
}

/// Mostra [child] só em [lens]: um indicador que a faixa do topo não traz nela.
class OverviewLensOnly extends StatelessWidget {
  const OverviewLensOnly({super.key, required this.lens, required this.child});

  final CntLens lens;
  final Widget child;

  @override
  Widget build(BuildContext context) => overviewLens(context) == lens
      ? Padding(
          padding: const EdgeInsets.only(bottom: CntSpace.x4),
          child: child,
        )
      : const SizedBox.shrink();
}

class _Reordered extends StatefulWidget {
  const _Reordered({required this.lens, required this.blocks});
  final CntLens lens;
  final Map<OverviewBlock, Widget> blocks;

  @override
  State<_Reordered> createState() => _ReorderedState();
}

/// Um `AnimatedSwitcher` teria as duas ordens na tela ao mesmo tempo, e os
/// blocos perderiam o estado. A ordem troca de uma vez e só a opacidade anima.
class _ReorderedState extends State<_Reordered>
    with SingleTickerProviderStateMixin {
  late final _fade = AnimationController(vsync: this, value: 1);

  @override
  void didUpdateWidget(_Reordered old) {
    super.didUpdateWidget(old);
    if (old.lens != widget.lens) {
      _fade
        ..duration = CntMotion.of(context).base
        ..forward(from: 0);
    }
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _fade,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.cntDensity.sectionGap,
      children: [
        for (final block in OverviewBlock.order(widget.lens))
          if (widget.blocks[block] case final child?)
            KeyedSubtree(key: ValueKey(block), child: child),
      ],
    ),
  );
}
