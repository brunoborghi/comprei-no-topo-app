import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_income_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_income_mapper.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_income_editor.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_income_tab.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_next_step_card.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_read_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// A aba Renda ligada ao cubit, com os estados e a edição dos degraus. Precisa
/// de um [JourneyIncomeCubit] acima, e quem usa traz a margem e a rolagem.
class JourneyIncomePane extends StatelessWidget {
  const JourneyIncomePane({
    super.key,
    required this.onOpenAsset,
    this.entrance = true,
  });

  final ValueChanged<String> onOpenAsset;
  final bool entrance;

  /// Sem a leitura dos degraus gravados não há de onde partir: ela vem antes.
  static Future<void> _edit(BuildContext context) async {
    final cubit = context.read<JourneyIncomeCubit>();
    if (cubit.state case JourneyIncomeReady(settings: null)) {
      await cubit.retrySettings();
    }
    if (!context.mounted) return;
    if (cubit.state case JourneyIncomeReady(settings: final base?)) {
      await showIncomeStepsEditor(
        context,
        base: base,
        onSave: (steps) => cubit.saveSteps(steps, base: base),
      );
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<JourneyIncomeCubit, JourneyIncomeState>(
        builder: (context, state) => switch (state) {
          JourneyIncomeLoading() => const CntShapedSkeleton.lines(count: 6),
          JourneyIncomeFailure() => const PortfolioReadFailure(),
          JourneyIncomePartial() => const CntNotice(
            type: CntNoticeType.warning,
            title: 'Histórico parcial',
            message:
                'A carteira não trouxe a história inteira. A trilha aparece '
                'quando ela estiver completa.',
          ),
          JourneyIncomeReady() => _ready(context, state),
        },
      );

  Widget _ready(BuildContext context, JourneyIncomeReady state) {
    final voice = CntVoice.of(context), trail = state.income.trail;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.cntDensity.sectionGap,
      children: [
        if (state.settings == null)
          CntNotice(
            type: CntNoticeType.warning,
            title: 'Degraus próprios indisponíveis',
            message: trail.steps.isEmpty
                ? 'Não foi possível ler os degraus gravados na conta.'
                : 'Não foi possível ler os degraus gravados na conta. Os '
                      'degraus da meta continuam valendo.',
            action: CntButton.ghost(
              label: 'Tentar de novo',
              icon: CntIcons.refresh,
              size: CntControlSize.sm,
              loading: state.retrying,
              onPressed: context.read<JourneyIncomeCubit>().retrySettings,
            ),
          )
        else if (trail.hasIncome && trail.steps.isEmpty)
          CntEmptyState(
            title: 'Crie o primeiro degrau',
            message:
                'Dê nome e valor a uma despesa do mês. A trilha mostra quanto '
                'dela os proventos já cobrem.',
            actionLabel: 'Criar degrau',
            onAction: () => _edit(context),
          ),
        if (trail.hasIncome)
          JourneyIncomeTab(
            // O aviso acima vai e vem sem refazer a entrada.
            key: const ValueKey('trail'),
            view: journeyIncomeView(state.income, voice),
            onEditSteps: () => _edit(context),
            onOpenAsset: onOpenAsset,
            entrance: entrance,
          )
        else
          CntEmptyState(title: voice.noIncomeYet),
      ],
    );
  }
}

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
