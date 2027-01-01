import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_year_rings.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_legend.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stage.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_step_heading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_step_rail.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/journey_surfaces.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_habits_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_blocks.dart';
import 'package:material_ui/material_ui.dart';

/// Os quatro passos do fechamento, na ordem do roteiro.
const journeyClosingSteps = ['Proventos', 'Aporte', 'Alocação', 'Imposto'];

/// O corpo da aba Hábitos: a constância, o fechamento do mês e as sequências.
/// Recebe tudo pronto e não rola: a rolagem é da página.
class JourneyHabitsTab extends StatelessWidget {
  const JourneyHabitsTab({
    super.key,
    required this.view,
    required this.onClose,
    this.onEndShown,
  });

  final JourneyHabitsView view;

  /// Abre o roteiro de um mês.
  final ValueChanged<JourneyClosingView> onClose;

  /// O fim da sequência apareceu na tela.
  final VoidCallback? onEndShown;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => JourneyBlocks(
      JourneyTab.habits,
      {
        JourneyBlock.constancy: view.contributedMonths == 0
            ? const CntEmptyState(
                kind: CntEmptyKind.unavailable,
                title: 'Nenhum aporte no histórico',
              )
            : _Constancy(view, onEndShown: onEndShown),
        if (view.closings case final closings?) ...{
          JourneyBlock.closing: _Closing(closings, onClose: onClose),
          JourneyBlock.streaks: _Streaks(closings),
        },
      },
      grid: CntArrangeGrid(
        gap: JourneyHabitsLayout.gap,
        rowGap: JourneyHabitsLayout.gap,
        side: JourneyHabitsLayout.sideFor(context, box) ?? 0,
      ),
    ),
  );
}

/// O arranjo padrão da aba, para a carga. Em área larga, [side] vira coluna
/// lateral. Senão, vem depois. Com os dados, os cards são blocos com as mesmas
/// medidas.
class JourneyHabitsLayout extends StatelessWidget {
  const JourneyHabitsLayout({super.key, required this.main, this.side});

  final List<Widget> main;
  final Widget? side;

  static const gap = CntSpace.x4;

  /// Os anéis e a constância lado a lado, sem a margem do card.
  static const _constancy =
      CntYearRings.ringsMinWidth + CntSpace.x10 + CntPageScaffold.asideMin;

  /// A largura da coluna lateral, ou nula se ela não cabe ao lado dos anéis.
  static double? sideFor(BuildContext context, BoxConstraints box) {
    final room = _room(context, box);
    final least = _constancy + context.cntDensity.cardPadding * 2 + gap;
    return room < least + CntPageScaffold.asideMin
        ? null
        : (room - least).clamp(
                CntPageScaffold.asideMin,
                CntPageScaffold.asideMax,
              ) *
              (box.maxWidth / room);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = side == null ? null : sideFor(context, box);
      final beside = width != null;
      return Flex(
        direction: beside ? Axis.horizontal : Axis.vertical,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: beside
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.stretch,
        spacing: gap,
        children: [
          Flexible(
            flex: beside ? 1 : 0,
            fit: beside ? FlexFit.tight : FlexFit.loose,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: gap,
              children: main,
            ),
          ),
          if (side case final side?) SizedBox(width: width, child: side),
        ],
      );
    },
  );
}

/// Largura dividida pela escala de texto, para o arranjo lado a lado só valer
/// quando o texto ampliado também cabe.
double _room(BuildContext context, BoxConstraints box) =>
    box.maxWidth / math.max(1, MediaQuery.textScalerOf(context).scale(1));

class _Constancy extends StatefulWidget {
  const _Constancy(this.view, {this.onEndShown});

  final JourneyHabitsView view;
  final VoidCallback? onEndShown;

  @override
  State<_Constancy> createState() => _ConstancyState();
}

class _ConstancyState extends State<_Constancy> {
  /// A apresentação escolhida no botão. Nulo segue a largura e o texto.
  CntYearRingsView? _chosen;

  @override
  void initState() {
    super.initState();
    _tell();
  }

  @override
  void didUpdateWidget(_Constancy old) {
    super.didUpdateWidget(old);
    if (widget.view.endedStreak != old.view.endedStreak) _tell();
  }

  void _tell() {
    if (widget.view.endedStreak != null) widget.onEndShown?.call();
  }

  @override
  Widget build(BuildContext context) {
    return CntStage(
      builder: (_) => LayoutBuilder(
        builder: (context, box) {
          final beside = _room(context, box) >= JourneyHabitsLayout._constancy;
          final list =
              (!beside && box.maxWidth < CntYearRings.ringsMinWidth) ||
              MediaQuery.textScalerOf(context).scale(1) >=
                  CntYearRings.listTextScale;
          final shown =
              _chosen ??
              (list ? CntYearRingsView.list : CntYearRingsView.rings);
          // A mesma árvore nos dois arranjos: redimensionar não repete a
          // entrada dos anéis. Empilhado, o número vem antes do desenho.
          final content = Flex(
            direction: beside ? Axis.horizontal : Axis.vertical,
            verticalDirection: VerticalDirection.up,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: beside
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.stretch,
            spacing: beside ? CntSpace.x10 : CntSpace.x6,
            children: [
              SizedBox(
                width: beside ? CntYearRings.ringsMinWidth : null,
                child: CntYearRings(
                  years: widget.view.years,
                  streak: widget.view.streak,
                  streakLabel: widget.view.streak == 1 ? 'mês' : 'meses',
                  view: shown,
                  onViewChanged: (view) => setState(() => _chosen = view),
                ),
              ),
              Flexible(
                flex: beside ? 1 : 0,
                fit: beside ? FlexFit.tight : FlexFit.loose,
                child: _text(context, shown),
              ),
            ],
          );
          // Numa linha mais alta, o conteúdo fica no alto do card.
          return Align(
            alignment: Alignment.topCenter,
            heightFactor: 1,
            child: content,
          );
        },
      ),
    );
  }

  String _explain(CntYearRingsView shown) {
    final view = widget.view, years = view.years;
    final String shape;
    if (shown == CntYearRingsView.list) {
      shape = 'Cada linha é um ano e cada marca, um mês.';
    } else if (years.length == 1) {
      shape = 'O anel é o ano de ${years.single.year}.';
    } else {
      final first = years[math.max(0, years.length - CntYearRings.maxRings)];
      shape =
          'Cada anel é um ano, de ${first.year} no centro a '
          '${years.last.year} na borda.';
    }
    return '$shape São ${view.contributedMonths} de ${view.totalMonths} meses '
        'com aporte desde o começo.';
  }

  Widget _text(BuildContext context, CntYearRingsView shown) {
    final c = context.cnt, t = context.cntText;
    final streak = widget.view.streak;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CntSpace.x4,
      children: [
        MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CntSpace.x2,
            children: [
              Semantics(
                header: true,
                child: Text('Constância', style: t.label),
              ),
              Text(
                switch (streak) {
                  0 => 'Nenhuma sequência em andamento',
                  1 => '1 mês seguido com aporte',
                  _ => '$streak meses seguidos com aporte',
                },
                textScaler: CntTextStyles.displayScaler(context),
                style: t.posterSm,
              ),
            ],
          ),
        ),
        if (widget.view.graceMonth case final month?)
          Text(CntVoice.of(context).graceUsed(month), style: t.bodyStrong),
        if (widget.view.endedStreak case final months?)
          Text(CntVoice.of(context).streakEnded(months), style: t.body),
        if (widget.view.longest > streak)
          Text(
            'Maior sequência: '
            '${CntFormat.plural(widget.view.longest, 'mês', 'meses')}',
            style: t.bodyStrong,
          ),
        CntReadingWidth(
          child: Text(
            _explain(shown),
            style: t.body.copyWith(color: c.textSecondary),
          ),
        ),
        CntLegend(
          items: [
            CntLegendItem(
              label: 'Aporte',
              color: c.primary,
              mark: CntLegendMark.square,
            ),
            CntLegendItem(
              label: 'Folga',
              color: c.primary,
              mark: CntLegendMark.line,
              dash: CntChartTheme.investedDash,
            ),
            CntLegendItem(
              label: 'Sem aporte',
              color: _off(c),
              mark: CntLegendMark.square,
            ),
          ],
        ),
      ],
    );
  }
}

/// O que falta ou não houve, na mesma cor dos anéis.
Color _off(CntColors c) => c.highContrast ? c.borderStrong : c.borderSubtle;

class _Closing extends StatelessWidget {
  const _Closing(this.view, {required this.onClose});

  final JourneyClosingsView view;
  final ValueChanged<JourneyClosingView> onClose;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText, voice = CntVoice.of(context);
    final month = view.month, latest = view.latest, previous = view.previous;
    final title = MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: CntSpace.x1,
        children: [
          Semantics(
            header: true,
            child: Text('Fechamento mensal', style: t.label),
          ),
          Text(
            month == null
                ? 'O primeiro abre quando este mês acabar'
                : view.closed
                ? voice.monthClosed(month)
                : voice.monthOpen(month),
            textScaler: CntTextStyles.displayScaler(context),
            style: t.figure,
          ),
        ],
      ),
    );
    final rail = CntStepRail(
      steps: [
        for (final label in journeyClosingSteps)
          CntRailStep(
            label,
            view.closed ? CntStepState.done : CntStepState.pending,
          ),
      ],
    );
    final buttons = [
      if (latest != null)
        CntButton(
          label: 'Fechar ${latest.month}',
          size: CntControlSize.lg,
          onPressed: () => onClose(latest),
        ),
      // O mês anterior ainda cabe na janela.
      if (previous != null)
        CntButton.secondary(
          label: 'Fechar ${previous.month}',
          size: CntControlSize.lg,
          onPressed: () => onClose(previous),
        ),
    ];
    final button = buttons.isEmpty
        ? null
        : Wrap(
            spacing: CntSpace.x3,
            runSpacing: CntSpace.x2,
            children: buttons,
          );
    return CntCardSurface(
      child: LayoutBuilder(
        builder: (context, box) =>
            _room(context, box) >=
                (buttons.length > 1
                    ? CntBreakpoint.desktop.min
                    : CntBreakpoint.tablet.min)
            ? Row(
                spacing: CntSpace.x8,
                children: [
                  Expanded(flex: 2, child: title),
                  Expanded(flex: 3, child: rail),
                  ?button,
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CntSpace.x5,
                children: [
                  title,
                  rail,
                  if (button != null)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: button,
                    ),
                ],
              ),
      ),
    );
  }
}

class _Streaks extends StatelessWidget {
  const _Streaks(this.view);

  final JourneyClosingsView view;

  @override
  Widget build(BuildContext context) {
    final voice = CntVoice.of(context);
    final cards = [
      _Streak(
        'Meses fechados',
        view.closedStreak,
        voice.closedStreakNote(view.closedSince),
      ),
      _Streak(
        'Dentro da meta',
        view.balancedStreak,
        voice.balancedStreakNote(view.balancedStreak),
      ),
      _Streak('Imposto em dia', view.taxStreak, voice.taxStreakNote),
    ];
    return LayoutBuilder(
      builder: (context, box) => _room(context, box) >= CntBreakpoint.medium.min
          ? IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CntSpace.x4,
                children: [for (final card in cards) Expanded(child: card)],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x3,
              children: cards,
            ),
    );
  }
}

class _Streak extends StatelessWidget {
  const _Streak(this.label, this.count, this.note);

  final String label, note;
  final int count;

  static const _ticks = 12;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    return CntCardSurface(
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: CntSpace.x2,
          children: [
            Semantics(header: true, child: Text(label, style: t.label)),
            Text(
              '$count',
              textScaler: CntTextStyles.displayScaler(context),
              style: t.posterSm,
            ),
            // O número já diz a contagem.
            Row(
              spacing: CntSpace.x1,
              children: [
                for (var i = 0; i < _ticks; i++)
                  Expanded(
                    child: Container(
                      height: CntSpace.x1,
                      decoration: BoxDecoration(
                        color: i < count ? c.primary : _off(c),
                        borderRadius: CntRadius.pills,
                      ),
                    ),
                  ),
              ],
            ),
            Text(note, style: t.body.copyWith(color: c.textSecondary)),
          ],
        ),
      ),
    );
  }
}
