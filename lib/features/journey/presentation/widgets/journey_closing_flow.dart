import 'dart:async';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_step_heading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_step_rail.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_closing_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_habits_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_habits_tab.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Como a pessoa saiu do roteiro: fechou o mês ou seguiu um atalho. Quem abriu
/// decide o destino. Nulo, saiu sem fechar.
enum JourneyClosingExit {
  closed,

  /// Outro aparelho já tinha fechado o mês.
  conflict,
  income,
  contribution,
  tax,
}

/// Abre o roteiro do fechamento: painel lateral a partir de 1200 px, página
/// cheia abaixo.
Future<JourneyClosingExit?> showJourneyClosing(
  BuildContext context,
  JourneyClosingView view, {
  required JourneyClosingCubit Function() create,
}) {
  final title = 'Fechamento de ${view.month}';
  if (MediaQuery.sizeOf(context).width >= CntBreakpoint.desktop.min) {
    return showCntRightDrawer<JourneyClosingExit>(
      context: context,
      title: title,
      scrollBody: false,
      body: JourneyClosingFlow(view: view, create: create),
    );
  }
  return Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<JourneyClosingExit>(
      builder: (context) => Scaffold(
        backgroundColor: context.cnt.canvas,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: CntPageScaffold.marginFor(
                MediaQuery.sizeOf(context).width,
              ),
              vertical: CntSpace.x3,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x4,
              children: [
                Row(
                  spacing: CntSpace.x3,
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        namesRoute: true,
                        child: Text(title, style: context.cntText.pageTitle),
                      ),
                    ),
                    CntIconButton(
                      icon: CntIcons.close,
                      tooltip: 'Fechar roteiro',
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ],
                ),
                Expanded(
                  child: JourneyClosingFlow(view: view, create: create),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Um passo por vez e o resumo no fim. Nenhum passo bloqueia o seguinte. O
/// passo em que a pessoa está é só estado local.
class JourneyClosingFlow extends StatefulWidget {
  const JourneyClosingFlow({
    super.key,
    required this.view,
    required this.create,
  });

  final JourneyClosingView view;
  final JourneyClosingCubit Function() create;

  @override
  State<JourneyClosingFlow> createState() => _JourneyClosingFlowState();
}

class _JourneyClosingFlowState extends State<JourneyClosingFlow> {
  late final _cubit = widget.create();
  var _step = 0;

  static final _taxStep = journeyClosingSteps.length - 1;

  void _leave(JourneyClosingExit exit) => Navigator.of(context).pop(exit);

  void _go(int step) {
    setState(() => _step = step);
    if (step == _taxStep) {
      unawaited(_cubit.enterTax());
    } else {
      _cubit.leaveTax();
    }
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<JourneyClosingCubit, JourneyClosingState>(
        bloc: _cubit,
        listenWhen: (before, after) =>
            after.closed || after.failure is ConflictFailure,
        listener: (context, state) {
          // A pessoa já pode ter fechado o painel.
          if (ModalRoute.of(context)?.isCurrent ?? false) {
            _leave(
              state.closed
                  ? JourneyClosingExit.closed
                  : JourneyClosingExit.conflict,
            );
          }
        },
        builder: _build,
      );

  Widget _build(BuildContext context, JourneyClosingState state) {
    final last = _step == journeyClosingSteps.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            // Cada passo começa no alto.
            key: ValueKey(_step),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x8,
              children: [
                CntStepRail(
                  steps: [
                    for (final (i, label) in journeyClosingSteps.indexed)
                      CntRailStep(label, switch (i.compareTo(_step)) {
                        < 0 => CntStepState.done,
                        0 => CntStepState.current,
                        _ => CntStepState.pending,
                      }),
                  ],
                ),
                CntReadingWidth(
                  child: Semantics(
                    container: true,
                    liveRegion: true,
                    child: last
                        ? _summary(context, state)
                        : _content(context, state),
                  ),
                ),
              ],
            ),
          ),
        ),
        const CntDivider(),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: CntSpace.x3),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: CntSpace.x3,
            runSpacing: CntSpace.x2,
            children: [
              CntButton.secondary(
                label: 'Voltar',
                size: CntControlSize.lg,
                onPressed: _step == 0 || state.saving
                    ? null
                    : () => _go(_step - 1),
              ),
              CntButton(
                label: last ? 'Fechar ${widget.view.month}' : 'Continuar',
                size: CntControlSize.lg,
                loading: state.saving,
                onPressed: last ? _cubit.save : () => _go(_step + 1),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static const _unknown = 'A conferir';

  String get _contribution => switch (widget.view.contributed) {
    true => 'Com aporte',
    false => 'Sem aporte',
    null => _unknown,
  };
  String get _gap => switch (widget.view.allocation) {
    null => widget.view.hasTargets ? _unknown : 'Sem meta',
    final it => '${CntFormat.decimal(it.maxGapPp, decimals: 1)} p.p.',
  };

  Widget _content(BuildContext context, JourneyClosingState state) {
    final JourneyClosingView(:month, :incomeBrl, :payments, :contributed) =
        widget.view;
    return switch (_step) {
      0 => _Step(
        label: 'Recebido em $month',
        value: incomeBrl == null
            ? null
            : CntAmount(incomeBrl, size: CntAmountSize.posterSm),
        text: _unknown,
        note: switch (payments) {
          _ when incomeBrl == null =>
            'Não foi possível ler os proventos. O mês pode ser fechado assim.',
          null => 'O número de pagamentos do mês não está disponível.',
          0 => 'Nenhum pagamento no mês.',
          final count =>
            '${CntFormat.plural(count, 'pagamento', 'pagamentos')} no mês.',
        },
        action: 'Ver proventos',
        onAction: () => _leave(JourneyClosingExit.income),
      ),
      1 => _Step(
        label: 'Aporte em $month',
        text: _contribution,
        note: switch (contributed) {
          true => 'O mês conta para a sua constância.',
          false => 'Se houve aporte, registre antes de fechar.',
          null => 'O histórico não informa os aportes deste mês.',
        },
        action: 'Registrar aporte',
        onAction: () => _leave(JourneyClosingExit.contribution),
      ),
      2 => _Step(
        label: 'Maior desvio da meta',
        text: _gap,
        note: switch (widget.view.allocation) {
          null when widget.view.hasTargets =>
            'Falta o preço de um ativo para calcular os pesos. Este mês não '
                'conta para a sequência dentro da meta.',
          null =>
            'Não há meta por classe. Este mês não conta para a sequência '
                'dentro da meta.',
          (balanced: true, maxGapPp: _) =>
            'Dentro da meta: todas as classes estão a até 5 pontos '
                'percentuais.',
          _ =>
            'Fora da meta: ao menos uma classe está a mais de 5 pontos '
                'percentuais.',
        },
      ),
      _ => _Step(
        label: 'Imposto de $month',
        text: state.readingTax ? 'Conferindo' : closingTaxLabel(state.tax),
        note: state.readingTax
            ? 'Lendo os seus registros de imposto.'
            : state.tax == null
            ? 'Não foi possível conferir agora. O mês pode ser fechado assim.'
            : 'Pelos seus registros, e não pela Receita.',
        action: 'Ver Imposto de Renda',
        onAction: () => _leave(JourneyClosingExit.tax),
      ),
    };
  }

  Widget _summary(BuildContext context, JourneyClosingState state) {
    final c = context.cnt, t = context.cntText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: [
        Text(
          'Resumo de ${widget.view.month}',
          textScaler: CntTextStyles.displayScaler(context),
          style: t.figure,
        ),
        CntKeyValueList(
          children: [
            CntKeyValue(
              label: 'Proventos',
              value: switch (widget.view.incomeBrl) {
                final income? => CntAmount(income),
                null => const Text(_unknown),
              },
            ),
            CntKeyValue(label: 'Aporte', value: Text(_contribution)),
            CntKeyValue(label: 'Maior desvio da meta', value: Text(_gap)),
            CntKeyValue(
              label: 'Imposto',
              value: Text(closingTaxLabel(state.tax)),
            ),
          ],
        ),
        Text(
          'Um mês fechado não é reaberto. O registro não guarda valores em '
          'reais nem quantidades.',
          style: t.body.copyWith(color: c.textSecondary),
        ),
        if (state.failure case final failure?)
          CntNotice(
            type: CntNoticeType.error,
            title: '${closingCapital(widget.view.month)} continua aberto',
            message: failure.message,
          ),
      ],
    );
  }
}

/// Um dado em cartaz, a explicação e o atalho.
class _Step extends StatelessWidget {
  const _Step({
    required this.label,
    this.value,
    this.text = '',
    required this.note,
    this.action,
    this.onAction,
  });

  final String label, text, note;

  /// No lugar de [text], quando o valor precisa de máscara.
  final Widget? value;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CntSpace.x3,
      children: [
        Text(label, style: t.label),
        value ??
            Text(
              text,
              textScaler: CntTextStyles.displayScaler(context),
              style: t.posterSm,
            ),
        Text(note, style: t.body.copyWith(color: context.cnt.textSecondary)),
        if (action case final action?)
          CntButton.secondary(
            label: action,
            trailingIcon: LucideIcons.arrowRight,
            onPressed: onAction,
          ),
      ],
    );
  }
}
