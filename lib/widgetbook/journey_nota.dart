import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/ai_market_briefing_card.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/journey_next.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_header.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_next_source.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_note_header.dart';
import 'package:comprei_no_topo_app/shared/showcase/journey_habitos_fixture.dart';
import 'package:material_ui/material_ui.dart';

/// O alto da Travessia sem a nota, com os passos que o app calcularia.
class CatalogJourneySteps extends StatelessWidget {
  const CatalogJourneySteps(this.steps, {super.key});

  final List<JourneyNext> steps;

  @override
  Widget build(BuildContext context) {
    final voice = CntVoice.of(context);
    return Scaffold(
      backgroundColor: context.cnt.canvas,
      body: CntPageScaffold(
        body: [
          const JourneyHeader(months: 45, pinCount: 6),
          JourneyNoteHeader(
            steps: [
              for (final step in steps)
                (
                  text: journeyNextText(step, voice),
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    cntSnackBar(switch (step) {
                      NextClosing() => 'No app, abre o fechamento.',
                      NextIncomeStep() => 'No app, abre a aba Renda.',
                      NextContribution() =>
                        'No app, abre o registro de aporte.',
                      NextTop() => 'No app, abre o Raio-X.',
                    }),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// O conteúdo real do boletim com a nota da Travessia, sem pedir nada à IA.
class CatalogBriefingWithNote extends StatelessWidget {
  const CatalogBriefingWithNote({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.cnt.canvas,
    body: CntPageScaffold(
      body: [
        CntCardSurface(
          tone: CntCardTone.featured,
          child: AiBriefingContent(
            AiMarketBriefingEntity(
              headline: 'Bolsa de lado à espera da decisão de juros.',
              summary: 'O dia teve poucos negócios e o dólar ficou estável.',
              sentiment: 'Neutro',
              macroHighlights: const ['Decisão de juros na quarta-feira'],
              portfolioImpact:
                  'Fundos imobiliários tendem a reagir primeiro à mudança nos '
                  'juros.',
              watchToday: const ['Divulgação do IPCA'],
              generatedAt: DateTime.utc(2026, 12, 28, 15),
              model: 'modelo-exemplo',
              usedFallback: false,
              cached: false,
              journeyNote: journeyNotePrototype(
                playful: CntVoice.of(context).playful,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
