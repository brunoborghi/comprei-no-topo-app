import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/query_tax_report.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/prepare_month_closing.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_closing_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_habits_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_income_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_tops_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_habits_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_income_mapper.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_income_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tops_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_closing_flow.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_income_editor.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_read_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

// As fontes de `JourneySources` ligadas à carteira. Precisam de um
// `JourneyTopsHost`, de um `JourneyIncomeScope` e de um `JourneyHabitsScope`
// acima da página.

JourneyTopsContent? _content(JourneyTopsState state) => switch (state) {
  JourneyTopsLoaded(:final content) => content,
  JourneyTopsWaiting() => null,
};

/// A história com os marcos de topos que os preços já confirmaram.
JourneyView? journeyHistory(BuildContext context) =>
    context.select((JourneyTopsCubit cubit) => _content(cubit.state)?.view);

/// Existe antes dos preços, que só acrescentam marcos.
JourneyTabState<JourneyLineView> journeyLineSource(BuildContext context) =>
    context.select(
      (JourneyTopsCubit cubit) => switch (_content(cubit.state)?.line) {
        null => const JourneyTabLoading(),
        final line when line.points.every((p) => p.wealth == null) =>
          const JourneyTabEmpty(),
        final line => JourneyTabReady(line),
      },
    );

/// Sem compra na lista e com preços a chegar ou que falharam, dizer que não há
/// nenhuma seria falso.
JourneyTabState<JourneyTopsView> journeyTopsSource(BuildContext context) =>
    context.select(
      (JourneyTopsCubit cubit) => switch (cubit.state) {
        JourneyTopsLoaded(content: JourneyTopsContent(:final tops))
            when tops.crossing.isNotEmpty || tops.overcome.isNotEmpty =>
          JourneyTabReady(tops),
        JourneyTopsWaiting() ||
        JourneyTopsEvaluating() => const JourneyTabLoading(),
        JourneyTopsEvaluated(:final failed) when failed > 0 =>
          const JourneyTabUnknown(),
        JourneyTopsEvaluated(:final content) => JourneyTabReady(content.tops),
      },
    );

/// O andamento da avaliação e o que não pôde ser avaliado.
Widget? journeyLineNotice(BuildContext context) {
  final cubit = context.watch<JourneyTopsCubit>();
  return switch (cubit.state) {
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
    JourneyTopsWaiting() || JourneyTopsEvaluated() => null,
  };
}

/// O mesmo, e a ação de pedir os preços de novo.
Widget? journeyTopsNotice(BuildContext context) {
  final cubit = context.watch<JourneyTopsCubit>();
  return switch (cubit.state) {
    JourneyTopsEvaluated(failed: 0) => Align(
      alignment: Alignment.centerRight,
      child: CntButton.ghost(
        label: 'Reavaliar',
        icon: CntIcons.refresh,
        size: CntControlSize.sm,
        onPressed: cubit.reevaluate,
      ),
    ),
    _ => journeyLineNotice(context),
  };
}

JourneyTabState<JourneyIncomeView> journeyIncomeSource(BuildContext context) {
  final voice = CntVoice.of(context);
  return switch (context.select((JourneyIncomeCubit cubit) => cubit.state)) {
    // Com a história incompleta, a página inteira já avisa.
    JourneyIncomeLoading() ||
    JourneyIncomePartial() => const JourneyTabLoading(),
    JourneyIncomeFailure() => JourneyTabFailure(
      retrying: context.select((PortfolioFeed feed) => feed.state.pending),
      onRetry: () => context.read<PortfolioRefresh>().retry(
        context.read<PortfolioFeed>().state,
      ),
    ),
    JourneyIncomeReady(:final income) when !income.trail.hasIncome =>
      const JourneyTabEmpty(),
    JourneyIncomeReady(:final income) => JourneyTabReady(
      journeyIncomeView(income, voice),
    ),
  };
}

/// Os degraus próprios que não puderam ser lidos, ou o convite a criar o
/// primeiro.
Widget? journeyIncomeNotice(BuildContext context) {
  final cubit = context.watch<JourneyIncomeCubit>();
  final state = cubit.state;
  if (state is! JourneyIncomeReady) return null;
  final trail = state.income.trail;
  if (state.settings == null) {
    return CntNotice(
      type: CntNoticeType.warning,
      title: 'Degraus próprios indisponíveis',
      message: trail.steps.isEmpty
          ? 'Não foi possível ler os degraus gravados na conta.'
          : 'Não foi possível ler os degraus gravados na conta. Os degraus da '
                'meta continuam valendo.',
      action: CntButton.ghost(
        label: 'Tentar de novo',
        icon: CntIcons.refresh,
        size: CntControlSize.sm,
        loading: state.retrying,
        onPressed: cubit.retrySettings,
      ),
    );
  }
  return trail.hasIncome && trail.steps.isEmpty
      ? CntEmptyState(
          title: 'Crie o primeiro degrau',
          message:
              'Dê nome e valor a uma despesa do mês. A trilha mostra quanto '
              'dela os proventos já cobrem.',
          actionLabel: 'Criar degrau',
          onAction: () => editJourneySteps(context),
        )
      : null;
}

/// Abre o editor de degraus. Sem a leitura dos gravados não há de onde partir:
/// ela vem antes.
Future<void> editJourneySteps(BuildContext context) async {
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

/// A constância não espera os fechamentos: sem eles, a aba avisa e segue.
JourneyTabState<JourneyHabitsView> journeyHabitsSource(BuildContext context) =>
    switch (context.select((JourneyHabitsCubit cubit) => cubit.state)) {
      // Com a história incompleta, a página inteira já avisa.
      JourneyHabitsLoading() ||
      JourneyHabitsPartial() => const JourneyTabLoading(),
      JourneyHabitsFailure() => JourneyTabFailure(
        retrying: context.select((PortfolioFeed feed) => feed.state.pending),
        onRetry: () => context.read<PortfolioRefresh>().retry(
          context.read<PortfolioFeed>().state,
        ),
      ),
      JourneyHabitsReady(:final habits)
          when habits.contributions.contributed == 0 &&
              habits.closings?.month == null &&
              habits.closings != null =>
        const JourneyTabEmpty(),
      JourneyHabitsReady(:final habits, :final announceEnd) => JourneyTabReady(
        JourneyHabitsView.of(habits, announceEnd: announceEnd),
      ),
    };

/// Os fechamentos que não puderam ser lidos.
Widget? journeyHabitsNotice(BuildContext context) {
  final cubit = context.watch<JourneyHabitsCubit>();
  return switch (cubit.state) {
    JourneyHabitsReady(settings: null, :final retrying) => CntNotice(
      type: CntNoticeType.warning,
      title: 'Fechamentos indisponíveis',
      message:
          'Não foi possível ler os meses fechados na conta. A constância '
          'continua valendo.',
      action: CntButton.ghost(
        label: 'Tentar de novo',
        icon: CntIcons.refresh,
        size: CntControlSize.sm,
        loading: retrying,
        onPressed: cubit.retrySettings,
      ),
    ),
    _ => null,
  };
}

/// Abre o roteiro de [closing] e avisa se outro aparelho já fechou o mês.
/// Devolve o atalho seguido, que é de quem chama.
Future<JourneyClosingExit?> closeJourneyMonth(
  BuildContext context,
  JourneyClosingView closing, {
  required QueryTaxReport Function() taxReport,
}) async {
  final cubit = context.read<JourneyHabitsCubit>();
  final state = cubit.state;
  if (state is! JourneyHabitsReady) return null;
  final base = state.settings, months = state.habits.closings;
  final draft = [
    months?.latest,
    months?.previous,
  ].nonNulls.where((draft) => draft.month == closing.id).firstOrNull;
  if (base == null || draft == null) return null;
  final messenger = ScaffoldMessenger.of(context);
  final exit = await showJourneyClosing(
    context,
    closing,
    create: () {
      final query = taxReport();
      return JourneyClosingCubit(
        tax: (
          read: () => PrepareMonthClosing.readTax(query, draft.month),
          cancel: query.cancelRead,
          dispose: query.dispose,
        ),
        save: (tax) => cubit.closeMonth(draft, tax, base: base),
      );
    },
  );
  if (exit == JourneyClosingExit.conflict && messenger.mounted) {
    messenger.showSnackBar(
      cntSnackBar(
        'O mês de ${closing.month} já foi fechado em outro aparelho.',
      ),
    );
  }
  return exit;
}
