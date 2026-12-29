import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/ai_journey_note.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_closing_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_habits_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_closing_flow.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_habits_tab.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_header.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_note_header.dart';
import 'package:comprei_no_topo_app/widgetbook/journey_habitos_fixture.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

void _say(BuildContext context, String message) =>
    ScaffoldMessenger.of(context).showSnackBar(cntSnackBar(message));

/// O roteiro sem relatório fiscal nem conta: responde [tax] e [failure].
JourneyClosingCubit catalogClosingCubit({ClosingTax? tax, Failure? failure}) =>
    JourneyClosingCubit(
      tax: (read: () async => tax, cancel: () {}, dispose: () {}),
      save: (_) async => failure,
    );

/// O roteiro do fechamento. Um aviso diz para onde cada atalho iria no app.
Future<void> openCatalogClosing(
  BuildContext context,
  JourneyClosingView closing,
  VoidCallback onClosed, {
  ClosingTax? tax = journeyClosingTaxPrototype,
  Failure? failure,
}) async {
  final exit = await showJourneyClosing(
    context,
    closing,
    create: () => catalogClosingCubit(tax: tax, failure: failure),
  );
  if (exit == null || !context.mounted) return;
  switch (exit) {
    case JourneyClosingExit.closed || JourneyClosingExit.conflict:
      onClosed();
    case JourneyClosingExit.income:
      _say(context, 'No app, abre Proventos.');
    case JourneyClosingExit.contribution:
      _say(context, 'No app, abre o registro de aporte.');
    case JourneyClosingExit.tax:
      _say(context, 'No app, abre Imposto de Renda.');
  }
}

/// A aba Hábitos com o roteiro do fechamento. Fechar o mês muda só este estado
/// local.
class CatalogJourneyHabits extends StatefulWidget {
  const CatalogJourneyHabits({
    super.key,
    this.closed = false,
    this.closing,
    this.failure,
  });

  final bool closed;

  /// Nulo, o mês do protótipo. Outro vem sem a situação do imposto.
  final JourneyClosingView? closing;

  /// O que a gravação responde. Nulo, confirma.
  final Failure? failure;

  @override
  State<CatalogJourneyHabits> createState() => _CatalogJourneyHabitsState();
}

class _CatalogJourneyHabitsState extends State<CatalogJourneyHabits> {
  late var _closed = widget.closed;

  Future<void> _open(JourneyClosingView closing) => openCatalogClosing(
    context,
    closing,
    () => setState(() => _closed = true),
    tax: widget.closing == null ? journeyClosingTaxPrototype : null,
    failure: widget.failure,
  );

  @override
  Widget build(BuildContext context) {
    final closing = widget.closing;
    final view = closing == null
        ? journeyHabitsPrototype(closed: _closed)
        : journeyHabitsPrototype(closed: _closed, closing: closing);
    return Scaffold(
      backgroundColor: context.cnt.canvas,
      body: CntPageScaffold(
        body: [JourneyHabitsTab(view: view, onClose: _open)],
      ),
    );
  }
}

/// A constância com a sequência encerrada e sem os fechamentos.
class CatalogJourneyHabitsEnded extends StatelessWidget {
  const CatalogJourneyHabitsEnded({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.cnt.canvas,
    body: CntPageScaffold(
      body: [JourneyHabitsTab(view: journeyHabitsEnded, onClose: (_) {})],
    ),
  );
}

/// O alto da página Travessia com a nota e os próximos passos.
class CatalogJourneyNote extends StatelessWidget {
  const CatalogJourneyNote({
    super.key,
    this.withNote = true,
    this.withSteps = true,
  });

  final bool withNote, withSteps;

  @override
  Widget build(BuildContext context) {
    final voice = CntVoice.of(context);
    return Scaffold(
      backgroundColor: context.cnt.canvas,
      body: CntPageScaffold(
        body: [
          const JourneyHeader(months: 45, pinCount: 6),
          JourneyNoteHeader(
            note: withNote
                ? (
                    text: journeyNotePrototype(playful: voice.playful),
                    generatedAt: journeyNoteDate,
                  )
                : null,
            steps: [
              if (withSteps) ...[
                (
                  text: voice.nextClosing('novembro'),
                  onTap: () => _say(context, 'No app, abre o fechamento.'),
                ),
                (
                  text: voice.nextIncomeStep(9, 'Conta de luz'),
                  onTap: () => _say(context, 'No app, abre a aba Renda.'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// A seção "Sua travessia" depois de "Impacto na carteira", como ficaria no
/// cartão do boletim. O cartão real não é usado aqui: ele pede a IA.
class CatalogBriefingJourneyNote extends StatelessWidget {
  const CatalogBriefingJourneyNote({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return Scaffold(
      backgroundColor: context.cnt.canvas,
      body: CntPageScaffold(
        body: [
          CntCardSurface(
            tone: CntCardTone.featured,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x4,
              children: [
                Text('Resumo do dia', style: t.sectionTitle),
                Text(
                  'Bolsa de lado à espera da decisão de juros.',
                  style: t.bodyStrong,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: CntSpace.x1_5,
                  children: [
                    Text('Impacto na carteira', style: t.bodyStrong),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: CntSpace.x2,
                      children: [
                        SizedBox(
                          height: MediaQuery.textScalerOf(context)
                              .scale(t.body.fontSize! * t.body.height!),
                          child: Icon(
                            LucideIcons.briefcase,
                            size: CntSize.iconSm,
                            color: context.cnt.focus,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'Fundos imobiliários tendem a reagir primeiro à '
                            'mudança nos juros.',
                            style: t.body,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                AiJourneyNote(
                  journeyNotePrototype(playful: CntVoice.of(context).playful),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
