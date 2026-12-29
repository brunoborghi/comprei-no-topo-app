import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_tops_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tops_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_line_tab.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_skeleton.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_tops_tab.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

JourneyTopsContent? _content(JourneyTopsState state) => switch (state) {
  JourneyTopsLoaded(:final content) => content,
  JourneyTopsWaiting() => null,
};

const _waiting = SliverToBoxAdapter(child: JourneySkeleton());

/// A aba Linha ligada ao [JourneyTopsCubit]. O progresso não a refaz.
class JourneyLineSliver extends StatelessWidget {
  const JourneyLineSliver({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocSelector<JourneyTopsCubit, JourneyTopsState, JourneyLineView?>(
        selector: (state) => _content(state)?.line,
        builder: (_, line) => line == null
            ? _waiting
            : SliverMainAxisGroup(
                slivers: [
                  const SliverToBoxAdapter(child: JourneyEvaluationStatus()),
                  JourneyLineTab(line),
                ],
              ),
      );
}

/// A aba Topos ligada ao [JourneyTopsCubit].
class JourneyTopsSliver extends StatelessWidget {
  const JourneyTopsSliver({super.key, required this.onOpen});

  /// Abre o Raio-X do ativo.
  final ValueChanged<String> onOpen;

  /// Sem compra na lista e com preços a chegar ou que falharam, dizer que não há
  /// nenhuma seria falso.
  static ({JourneyTopsView? tops, bool unsure}) _select(
    JourneyTopsState state,
  ) {
    final tops = _content(state)?.tops;
    final empty =
        tops != null && tops.crossing.isEmpty && tops.overcome.isEmpty;
    return (
      tops: tops,
      unsure:
          empty &&
          switch (state) {
            JourneyTopsEvaluating() => true,
            JourneyTopsEvaluated(:final failed) => failed > 0,
            JourneyTopsWaiting() => false,
          },
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocSelector<
        JourneyTopsCubit,
        JourneyTopsState,
        ({JourneyTopsView? tops, bool unsure})
      >(
        selector: _select,
        builder: (_, view) => switch (view.tops) {
          null => _waiting,
          final tops => SliverMainAxisGroup(
            slivers: [
              const SliverToBoxAdapter(child: JourneyEvaluationStatus()),
              if (!view.unsure) JourneyTopsTab(tops, onOpen: onOpen),
            ],
          ),
        },
      );
}

/// O andamento da avaliação e o que fazer depois dela.
class JourneyEvaluationStatus extends StatelessWidget {
  const JourneyEvaluationStatus({super.key});

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<JourneyTopsCubit, JourneyTopsState>(
    builder: (context, state) {
      final cubit = context.read<JourneyTopsCubit>();
      final child = switch (state) {
        JourneyTopsWaiting() => null,
        JourneyTopsEvaluating(:final done, :final total) => Text(
          'Avaliando $done de ${CntFormat.plural(total, 'ativo', 'ativos')}',
          style: context.cntText.label,
        ),
        JourneyTopsEvaluated(:final failed) when failed > 0 => CntNotice(
          type: CntNoticeType.warning,
          message:
              'Preços indisponíveis para '
              '${CntFormat.plural(failed, 'ativo', 'ativos')}. As compras '
              '${failed == 1 ? 'dele' : 'deles'} não foram avaliadas.',
          action: CntButton.ghost(
            label: 'Tentar de novo',
            icon: CntIcons.refresh,
            size: CntControlSize.sm,
            onPressed: cubit.retryFailed,
          ),
        ),
        JourneyTopsEvaluated() => Align(
          alignment: Alignment.centerRight,
          child: CntButton.ghost(
            label: 'Reavaliar',
            icon: CntIcons.refresh,
            size: CntControlSize.sm,
            onPressed: cubit.reevaluate,
          ),
        ),
      };
      return child == null
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.only(bottom: CntSpace.x4),
              child: child,
            );
    },
  );
}
