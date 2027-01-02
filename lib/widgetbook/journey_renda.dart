import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_income_tab.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_next_step_card.dart';
import 'package:comprei_no_topo_app/shared/showcase/journey_renda_fixture.dart';
import 'package:material_ui/material_ui.dart';

/// A aba Renda com os números fictícios do protótipo, para aprovação visual.
/// Sem [playful], vale o tom de quem está acima.
class CatalogJourneyIncome extends StatelessWidget {
  const CatalogJourneyIncome({super.key, this.playful});

  final bool? playful;

  @override
  Widget build(BuildContext context) => _voiced(
    playful,
    CntPageScaffold(
      body: [
        JourneyIncomeTab(
          view: journeyIncome,
          onEditSteps: () {},
          onOpenAsset: (_) {},
        ),
      ],
    ),
  );
}

/// O cartão de Proventos na largura de uma coluna.
class CatalogJourneyNextStep extends StatelessWidget {
  const CatalogJourneyNextStep({super.key, this.playful});

  final bool? playful;

  @override
  Widget build(BuildContext context) => _voiced(
    playful,
    CntPageScaffold(
      body: [
        Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: CntSize.dialog),
            child: JourneyNextStepCard(journeyNextStep, onTap: () {}),
          ),
        ),
      ],
    ),
  );
}

Widget _voiced(bool? playful, Widget child) =>
    playful == null ? child : CntVoice(playful: playful, child: child);
