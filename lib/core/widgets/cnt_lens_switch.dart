import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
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
      label: 'Lente',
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
