import 'dart:async';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_parts.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_mini_bars.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_month_dots.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_drift_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_step_heading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_step_rail.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/prepare_month_closing.dart';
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
    final JourneyClosingView(:month, :incomeBrl, :received, :contributed) =
        widget.view;
    return switch (_step) {
      0 => _Step(
        label: 'Recebido em $month',
        value: incomeBrl == null
            ? null
            : CntAmount(incomeBrl, size: CntAmountSize.posterSm),
        text: _unknown,
        note: switch (received?.length) {
          _ when incomeBrl == null =>
            'Não foi possível ler os proventos. O mês pode ser fechado assim.',
          null => 'O número de pagamentos do mês não está disponível.',
          0 => 'Nenhum pagamento no mês.',
          final count =>
            '${CntFormat.plural(count, 'pagamento', 'pagamentos')} no mês.',
        },
        body: _IncomeBody.of(widget.view),
        action: (received?.length ?? 0) > _IncomeBody.limit
            ? 'Ver todos os proventos'
            : 'Ver proventos',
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
        body: widget.view.contributionYear?.nonNulls.isEmpty ?? true
            ? null
            : _ContributionBody(widget.view),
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
        body: widget.view.classes.isEmpty
            ? null
            : CntDriftChart(
                tolerance: PrepareMonthClosing.balancedGapPp,
                items: [
                  for (final entry in widget.view.classes)
                    CntDriftItem(
                      label: entry.assetClass.label,
                      current: entry.actualPct,
                      target: entry.targetPct,
                    ),
                ],
              ),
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
        if (widget.view.magic.isNotEmpty)
          _Block(
            title: 'Magic Number atingido',
            child: Wrap(
              spacing: CntSpace.x2,
              runSpacing: CntSpace.x2,
              children: [
                for (final ticker in widget.view.magic)
                  CntBadge(CntFormat.friendlyTicker(ticker)),
              ],
            ),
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

/// Um dado em cartaz, a explicação, os detalhes e o atalho.
class _Step extends StatelessWidget {
  const _Step({
    required this.label,
    this.value,
    this.text = '',
    required this.note,
    this.body,
    this.action,
    this.onAction,
  });

  final String label, text, note;

  /// No lugar de [text], quando o valor precisa de máscara.
  final Widget? value;

  /// Os detalhes, na largura do passo.
  final Widget? body;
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
        if (body case final body?)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: CntSpace.x3),
            child: SizedBox(width: double.infinity, child: body),
          ),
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

/// Um detalhe do passo, com o seu título.
class _Block extends StatelessWidget {
  const _Block({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CntSpace.x3,
    children: [
      Text(title, style: context.cntText.labelStrong),
      child,
    ],
  );
}

/// Os doze meses até o que está sendo fechado e os pagamentos dele.
class _IncomeBody extends StatelessWidget {
  const _IncomeBody(this.view);

  /// Nulo quando não há o que detalhar.
  static Widget? of(JourneyClosingView view) =>
      _paid(view) || (view.received?.isNotEmpty ?? false)
      ? _IncomeBody(view)
      : null;

  static bool _paid(JourneyClosingView view) =>
      view.incomeYear?.any((value) => (value ?? 0) > 0) ?? false;

  /// Quantos pagamentos cabem no passo. Os outros ficam em Proventos.
  static const limit = 5;

  final JourneyClosingView view;

  @override
  Widget build(BuildContext context) {
    final masked = context.select<PrivacyCubit?, bool>(
      (cubit) => cubit?.state ?? false,
    );
    final year = view.incomeYear ?? const [];
    final received = view.received ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x6,
      children: [
        if (_paid(view))
          _Block(
            title: 'Últimos 12 meses',
            child: CntMiniBars(
              values: year,
              endsAt: view.number,
              label: masked
                  ? 'Proventos por mês, com valores ocultos'
                  : [
                      for (final (i, value) in year.indexed)
                        if (value != null)
                          '${closingCapital(_nameAt(view, i))}: '
                              '${CntFormat.moneySpoken(value)}',
                    ].join('. '),
            ),
          ),
        if (received.isNotEmpty)
          _Block(
            title: received.length > limit
                ? '$limit pagamentos mais recentes'
                : 'Pagamentos',
            child: CntKeyValueList(
              children: [
                for (final entry in received.take(limit))
                  CntKeyValue(
                    label:
                        '${CntFormat.friendlyTicker(entry.ticker)} em '
                        '${CntFormat.dateBr(entry.day)}',
                    value: CntAmount(entry.totalBrl),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Os doze meses até o que está sendo fechado e a sequência de hoje.
class _ContributionBody extends StatelessWidget {
  const _ContributionBody(this.view);

  final JourneyClosingView view;

  @override
  Widget build(BuildContext context) {
    final year = view.contributionYear ?? const <bool?>[];
    final known = year.nonNulls.length;
    List<int> where(bool? status) => [
      for (final (i, value) in year.indexed)
        if (value == status) i,
    ];
    final contributed = where(true);
    String names(List<int> at) =>
        joinNames([for (final i in at) _nameAt(view, i)]);
    Set<int> months(List<int> at) => {
      for (final i in at) _monthAt(view, i) + 1,
    };
    return _Block(
      title: 'Últimos 12 meses',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x4,
        children: [
          CntMonthDots(
            months: months(contributed),
            unknown: months(where(null)),
            endsAt: view.number,
            label: [
              contributed.isEmpty
                  ? 'Nenhum mês com aporte'
                  : 'Aporte em ${names(contributed)}',
              if (where(null) case final missing when missing.isNotEmpty)
                'Sem informação em ${names(missing)}',
            ].join('. '),
          ),
          CntKeyValueList(
            children: [
              CntKeyValue(
                label: 'Meses com aporte',
                value: Text('${contributed.length} de $known'),
              ),
              CntKeyValue(
                label: 'Sequência atual',
                value: Text(CntFormat.plural(view.streak, 'mês', 'meses')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// O mês da coluna [i] de doze, de 0 a 11.
int _monthAt(JourneyClosingView view, int i) => (view.number + i) % 12;

String _nameAt(JourneyClosingView view, int i) => monthNames[_monthAt(view, i)];
