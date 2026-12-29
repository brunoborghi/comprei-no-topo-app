import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_step_heading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_step_rail.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_habits_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_habits_tab.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Como a pessoa saiu do roteiro: fechou o mês ou seguiu um atalho. Quem abriu
/// decide o destino. Nulo, saiu sem fechar.
enum JourneyClosingExit { closed, income, contribution, tax }

/// Abre o roteiro do fechamento: painel lateral a partir de 1200 px, página
/// cheia abaixo.
Future<JourneyClosingExit?> showJourneyClosing(
  BuildContext context,
  JourneyClosingView view,
) {
  final title = 'Fechamento de ${view.month}';
  if (MediaQuery.sizeOf(context).width >= CntBreakpoint.desktop.min) {
    return showCntRightDrawer<JourneyClosingExit>(
      context: context,
      title: title,
      scrollBody: false,
      body: JourneyClosingFlow(view: view),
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
                Expanded(child: JourneyClosingFlow(view: view)),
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
  const JourneyClosingFlow({super.key, required this.view});

  final JourneyClosingView view;

  @override
  State<JourneyClosingFlow> createState() => _JourneyClosingFlowState();
}

class _JourneyClosingFlowState extends State<JourneyClosingFlow> {
  var _step = 0;

  void _leave(JourneyClosingExit exit) => Navigator.of(context).pop(exit);

  @override
  Widget build(BuildContext context) {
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
                    child: last ? _summary(context) : _content(context),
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
                onPressed: _step == 0 ? null : () => setState(() => _step--),
              ),
              CntButton(
                label: last ? 'Fechar ${widget.view.month}' : 'Continuar',
                size: CntControlSize.lg,
                onPressed: last
                    ? () => _leave(JourneyClosingExit.closed)
                    : () => setState(() => _step++),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String get _contribution =>
      widget.view.contributed ? 'Com aporte' : 'Sem aporte';
  String get _tax => widget.view.tax?.label ?? 'A conferir';
  String get _gap => switch (widget.view.allocation) {
    null => 'Sem meta',
    final it => '${CntFormat.decimal(it.maxGapPp, decimals: 1)} p.p.',
  };

  Widget _content(BuildContext context) {
    final JourneyClosingView(:month, :incomeBrl, :payments, :contributed) =
        widget.view;
    return switch (_step) {
      0 => _Step(
        label: 'Recebido em $month',
        value: CntAmount(incomeBrl, size: CntAmountSize.posterSm),
        note: payments == 0
            ? 'Nenhum pagamento no mês.'
            : '${CntFormat.plural(payments, 'pagamento', 'pagamentos')} '
                  'no mês.',
        action: 'Ver proventos',
        onAction: () => _leave(JourneyClosingExit.income),
      ),
      1 => _Step(
        label: 'Aporte em $month',
        text: _contribution,
        note: contributed
            ? 'O mês conta para a sua constância.'
            : 'Se houve aporte, registre antes de fechar.',
        action: 'Registrar aporte',
        onAction: () => _leave(JourneyClosingExit.contribution),
      ),
      2 => _Step(
        label: 'Maior desvio da meta',
        text: _gap,
        note: switch (widget.view.allocation) {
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
        text: _tax,
        note: widget.view.tax == null
            ? 'Não foi possível conferir agora. O mês pode ser fechado assim.'
            : 'Pelos seus registros, e não pela Receita.',
        action: 'Ver Imposto de Renda',
        onAction: () => _leave(JourneyClosingExit.tax),
      ),
    };
  }

  Widget _summary(BuildContext context) {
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
              value: CntAmount(widget.view.incomeBrl),
            ),
            CntKeyValue(label: 'Aporte', value: Text(_contribution)),
            CntKeyValue(label: 'Maior desvio da meta', value: Text(_gap)),
            CntKeyValue(label: 'Imposto', value: Text(_tax)),
          ],
        ),
        Text(
          'Um mês fechado não é reaberto. O registro não guarda valores em '
          'reais nem quantidades.',
          style: t.body.copyWith(color: c.textSecondary),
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
