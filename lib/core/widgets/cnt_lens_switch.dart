import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Troca a lente. Fica no cabeçalho das telas que mudam de ordem e em Conta. Só
/// ele se reconstrói na troca. Sem [LensCubit] acima, não aparece.
class CntLensSwitch extends StatelessWidget {
  const CntLensSwitch({super.key, this.expand = false});

  final bool expand;

  @override
  Widget build(BuildContext context) {
    final lens = context.select<LensCubit?, CntLens?>((cubit) => cubit?.state);
    if (lens == null) return const SizedBox.shrink();
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Visão',
      child: CntSegmentedTabs<CntLens>(
        expand: expand,
        selected: lens,
        items: [
          for (final lens in CntLens.values) (id: lens, label: lens.label),
        ],
        onChanged: context.read<LensCubit>().setLens,
      ),
    );
  }
}

/// O que muda de ordem com a lente. A ordem troca de uma vez e só a opacidade
/// anima: um `AnimatedSwitcher` teria as duas na tela, e [child] perderia o
/// estado.
class CntLensFade extends StatefulWidget {
  const CntLensFade({super.key, required this.lens, required this.child});

  final CntLens lens;
  final Widget child;

  @override
  State<CntLensFade> createState() => _CntLensFadeState();
}

class _CntLensFadeState extends State<CntLensFade>
    with SingleTickerProviderStateMixin {
  late final _fade = AnimationController(vsync: this, value: 1);
  late final _opacity = _fade.drive(CurveTween(curve: CntMotion.enter));

  @override
  void didUpdateWidget(CntLensFade old) {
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
  Widget build(BuildContext context) =>
      FadeTransition(opacity: _opacity, child: widget.child);
}
