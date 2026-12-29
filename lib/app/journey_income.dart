import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_next_step_slot.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_income_scope.dart';
import 'package:flutter/widgets.dart';

/// O próximo degrau da renda para a página de Proventos, que não conhece a
/// Travessia. Ocupa espaço só quando há um degrau a mostrar.
class AppJourneyNextStep extends StatelessWidget {
  const AppJourneyNextStep({super.key, required this.onOpen, this.padding});

  /// Leva à aba Renda da Travessia.
  final VoidCallback onOpen;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => JourneyIncomeScope(
    child: JourneyNextStepSlot(onOpen: onOpen, padding: padding),
  );
}
