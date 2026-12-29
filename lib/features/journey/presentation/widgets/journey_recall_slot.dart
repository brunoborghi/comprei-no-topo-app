import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_memory.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_recall_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_reading.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_recall_line.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// O espaço da lembrança na Visão geral, com a carteira que já está em memória.
/// Sem lembrança, a altura é zero: o respiro abaixo da linha
/// é dela, e não de quem a coloca.
class JourneyRecallSlot extends StatelessWidget {
  const JourneyRecallSlot({
    super.key,
    required this.onOpen,
    this.create = ScreenFactory.journeyRecallCubit,
    this.now = DateTime.now,
  });

  /// Vai para a Travessia. [closing] diz que a lembrança é a do fechamento.
  final void Function({required bool closing}) onOpen;
  final JourneyRecallCubit Function() create;
  final DateTime Function() now;

  void _show(JourneyRecallCubit cubit, PortfolioView view) => cubit.show(
    ownerId: view.ownerId,
    authenticated: view.isAuthenticated,
    input: journeyReading(view, now: now()).input,
    assets: view.snapshot.assets,
  );

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) {
      final cubit = create();
      _show(cubit, context.read<PortfolioFeed>().state);
      return cubit;
    },
    child: BlocListener<PortfolioFeed, PortfolioView>(
      listenWhen: (before, after) =>
          journeyFields(before) != journeyFields(after) ||
          before.snapshot.assets != after.snapshot.assets,
      listener: (context, view) =>
          _show(context.read<JourneyRecallCubit>(), view),
      child: BlocBuilder<JourneyRecallCubit, JourneyRecallState>(
        builder: (context, state) => switch (state) {
          JourneyRecallNone() => const SizedBox.shrink(),
          JourneyRecallShown(:final view, :final memory) => Padding(
            padding: EdgeInsets.only(bottom: context.cntDensity.sectionGap),
            child: JourneyRecallLine(
              view,
              onOpen: () => onOpen(closing: memory is ClosingMemory),
              onDismiss: context.read<JourneyRecallCubit>().dismiss,
            ),
          ),
        },
      ),
    ),
  );
}
