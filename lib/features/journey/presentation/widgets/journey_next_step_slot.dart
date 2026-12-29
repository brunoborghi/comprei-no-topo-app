import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_income_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_income_mapper.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_next_step_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// O cartão "Próximo degrau" ligado ao cubit, para Proventos. Some quando não há
/// próximo degrau, provento ou leitura completa, e quando a leitura dos degraus
/// próprios falhou.
class JourneyNextStepSlot extends StatelessWidget {
  const JourneyNextStepSlot({super.key, required this.onOpen, this.padding});

  /// Abre a aba Renda da Travessia.
  final VoidCallback onOpen;

  /// O espaço em volta, que some junto com o cartão.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final next = context.select<JourneyIncomeCubit, JourneyIncomeReady?>(
      (cubit) => switch (cubit.state) {
        final JourneyIncomeReady ready when ready.nextStepKnown => ready,
        _ => null,
      },
    );
    final step = next == null ? null : journeyNextStep(next.income.trail);
    return step == null
        ? const SizedBox.shrink()
        : Padding(
            padding: padding ?? EdgeInsets.zero,
            child: JourneyNextStepCard(step, onTap: onOpen),
          );
  }
}
