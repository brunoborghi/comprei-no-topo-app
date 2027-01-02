import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_text.dart'
    show chartSummary;
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_high_water.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_summit_text.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_journey_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_summit_chart.dart'
    show WealthPoint;
import 'package:comprei_no_topo_app/core/widgets/cnt_choice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_journey_pin.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_journey_timeline.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stage.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/journey_surfaces.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tops_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_blocks.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Filtro da linha.
enum _Filter {
  all('Todos', null),
  tops('Topos', CntJourneyGroup.tops),
  marks('Marcos', CntJourneyGroup.marks),
  habits('Hábitos', CntJourneyGroup.habits);

  const _Filter(this.label, this.group);
  final String label;
  final CntJourneyGroup? group;
}

/// A aba Linha: o patrimônio mês a mês com os marcos como alfinetes, e a
/// história inteira abaixo. É um sliver, para `CntPageScaffold.slivers`.
class JourneyLineTab extends StatefulWidget {
  const JourneyLineTab(this.view, {super.key, this.plotHeight});

  final JourneyLineView view;

  /// Com ela, sobram a leitura do alto e o desenho, nessa altura: sem filtro,
  /// marcos do mês nem a história. Para a miniatura da entrada.
  final double? plotHeight;

  @override
  State<JourneyLineTab> createState() => _JourneyLineTabState();
}

class _JourneyLineTabState extends State<JourneyLineTab> {
  final _reading = ValueNotifier<int?>(null);
  var _filter = _Filter.all;
  int? _picked;
  late CntHighWater? _high = WealthPoint.highWater(widget.view.points);

  @override
  void didUpdateWidget(JourneyLineTab old) {
    super.didUpdateWidget(old);
    if (widget.view.points != old.view.points) {
      _high = WealthPoint.highWater(widget.view.points);
    }
  }

  @override
  void dispose() {
    _reading.dispose();
    super.dispose();
  }

  /// Os marcos de cada mês da série, na ordem dela.
  Map<int, List<JourneyMarkView>> _byMonth(List<JourneyMarkView> marks) {
    (int, int) key(DateTime date) => (date.year, date.month);
    final months = <(int, int), List<JourneyMarkView>>{};
    for (final mark in marks) {
      (months[key(mark.date)] ??= []).add(mark);
    }
    return {
      for (final (i, point) in widget.view.points.indexed)
        if (point.date case final date?) i: ?months[key(date)],
    };
  }

  /// "1,4% abaixo do topo". Um mês passado é medido contra o topo de hoje.
  String _distance(int i, {required bool today}) {
    final high = _high, wealth = widget.view.points[i].wealth;
    if (high == null || wealth == null) return '';
    return wealth >= high.top
        ? 'No topo'
        : '${summitDistance(high.below(wealth))} abaixo do topo'
              '${today ? '' : ' de hoje'}';
  }

  @override
  Widget build(BuildContext context) {
    final JourneyLineView(:points, :marks) = widget.view;
    final voice = CntVoice.of(context);
    final masked = context.select<PrivacyCubit, bool>((cubit) => cubit.state);
    // Sem o gráfico não há onde trocar o filtro: a lista volta inteira.
    final filtered = JourneyBlocks.shows(
      context,
      JourneyTab.line,
      JourneyBlock.chart,
    );
    final group = filtered ? _filter.group : null;
    final shown = [
      for (final mark in marks)
        if (group == null || mark.group == group) mark,
    ];
    final months = _byMonth(shown);
    // Sem escolha neste filtro, vale o mais recente.
    final selected = months.containsKey(_picked)
        ? _picked
        : months.keys.lastOrNull;
    final wide = MediaQuery.sizeOf(context).width >= CntBreakpoint.tablet.min;
    final plotHeight = widget.plotHeight, brief = plotHeight != null;
    final inset = brief
        ? CntSpace.x4
        : wide
        ? CntSpace.x8
        : CntSpace.x5;
    final today = points.lastIndexWhere((p) => p.wealth != null);
    final head = _Head(
      reading: _reading,
      points: points,
      today: today,
      distance: _distance,
    );
    final filters = CntChoiceChips<_Filter>(
      label: 'Marcos no gráfico',
      options: {for (final filter in _Filter.values) filter: filter.label},
      value: _filter,
      leading: (filter) => _Glyph(filter.group),
      onChanged: (filter) => setState(() => _filter = filter),
    );
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(
              bottom: brief ? 0 : context.cntDensity.sectionGap,
            ),
            child: JourneyBlocks(JourneyTab.line, {
              JourneyBlock.chart: CntStage(
                padding: EdgeInsets.zero,
                builder: (context) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        inset,
                        inset,
                        inset,
                        brief ? CntSpace.x2 : CntSpace.x4,
                      ),
                      child: brief
                          ? head
                          : wide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: CntSpace.x6,
                              children: [
                                Expanded(child: head),
                                Flexible(
                                  child: Align(
                                    alignment: Alignment.topRight,
                                    heightFactor: 1,
                                    child: filters,
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: CntSpace.x3,
                              children: [head, filters],
                            ),
                    ),
                    CntJourneyChart(
                      height: plotHeight,
                      data: points,
                      pins: [
                        for (final MapEntry(:key, :value) in months.entries)
                          // A lista vem do mais recente: o primeiro é o último.
                          (
                            index: key,
                            group: value.last.group,
                            count: value.length,
                          ),
                      ],
                      selected: selected,
                      onSelected: (i) => setState(() => _picked = i),
                      reading: _reading,
                      label: chartSummary(
                        title: 'Patrimônio',
                        labels: [for (final p in points) p.label],
                        value: (i) => points[i].wealth,
                        format: CntFormat.brlWords,
                        masked: masked,
                      ),
                      describe: (i) => [
                        if (points[i].date case final date?) journeyMonth(date),
                        switch (points[i].wealth) {
                          null => 'sem saldo',
                          _ when masked => maskedValueLabel,
                          final v => CntFormat.moneySpoken(v),
                        },
                        if (_distance(i, today: i == today) case final text
                            when text.isNotEmpty)
                          text,
                      ].join(', '),
                    ),
                    if (!brief) ...[
                      const CntDivider(),
                      _MonthMarks(
                        month: selected == null ? null : points[selected].date,
                        marks: months[selected] ?? const [],
                        inset: inset,
                        voice: voice,
                      ),
                    ],
                  ],
                ),
              ),
            }),
          ),
        ),
        if (!brief)
          JourneyInertSliver(
            sliver: CntJourneyTimeline(_timeline(shown, voice)),
          ),
      ],
    );
  }

  static List<CntJourneyYearGroup> _timeline(
    List<JourneyMarkView> marks,
    CntVoiceCopy voice,
  ) {
    final years = <int, List<CntJourneyEntry>>{};
    for (final mark in marks) {
      (years[mark.date.year] ??= []).add(
        CntJourneyEntry(
          group: mark.group,
          title: mark.title(voice),
          date: CntFormat.dateShort(mark.date),
          amount: mark.amountBrl,
          detail: mark.detail,
        ),
      );
    }
    return [
      for (final MapEntry(:key, :value) in years.entries)
        (year: key, title: null, entries: value),
    ];
  }
}

/// A leitura do alto. Só ela escuta o ponteiro.
class _Head extends StatelessWidget {
  const _Head({
    required this.reading,
    required this.points,
    required this.today,
    required this.distance,
  });

  final ValueListenable<int?> reading;
  final List<WealthPoint> points;
  final int today;
  final String Function(int i, {required bool today}) distance;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: reading,
    builder: (context, at, _) {
      final t = context.cntText;
      final read = at != null && at < points.length ? at : null;
      final i = read ?? today;
      final date = read == null ? null : points[read].date;
      return MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: CntSpace.x1,
          children: [
            Text(
              date == null
                  ? '${CntTerm.patrimonio.label} no último fechamento'
                  : journeyMonth(date),
              style: t.label,
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: CntAmount(
                i < 0 ? null : points[i].wealth,
                size: CntAmountSize.posterSm,
              ),
            ),
            Text(i < 0 ? '' : distance(i, today: read == null), style: t.label),
          ],
        ),
      );
    },
  );
}

/// O glifo do grupo no filtro. Sem grupo, a própria linha.
class _Glyph extends StatelessWidget {
  const _Glyph(this.group);
  final CntJourneyGroup? group;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.square(CntSpace.x3),
    painter: _GlyphPainter(
      group,
      group?.color(context.cnt) ?? context.cnt.textSecondary,
    ),
  );
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.group, this.color);
  final CntJourneyGroup? group;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (group case final group?) {
      canvas.drawPath(group.glyph(size.width), Paint()..color = color);
    } else {
      canvas.drawLine(
        size.centerLeft(Offset.zero),
        size.centerRight(Offset.zero),
        Paint()
          ..color = color
          ..strokeWidth = CntStroke.focus,
      );
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.group != group || old.color != color;
}

/// Os marcos do mês escolhido, na base do bloco.
class _MonthMarks extends StatelessWidget {
  const _MonthMarks({
    required this.month,
    required this.marks,
    required this.inset,
    required this.voice,
  });

  final DateTime? month;
  final List<JourneyMarkView> marks;
  final double inset;
  final CntVoiceCopy voice;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final quiet = t.label;
    return ColoredBox(
      color: c.elevated,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: inset, vertical: CntSpace.x5),
        child: Semantics(
          container: true,
          liveRegion: true,
          child: Wrap(
            spacing: CntSpace.x8,
            runSpacing: CntSpace.x2,
            children: [
              Text(
                month == null
                    ? 'Nenhum marco neste filtro'
                    : journeyMonth(month!),
                style: t.pageTitle,
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CntSpace.x1_5,
                children: [
                  for (final mark in marks)
                    Wrap(
                      spacing: CntSpace.x3,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(mark.title(voice), style: t.bodyStrong),
                        if (mark.amountBrl != null || mark.detail != null)
                          Wrap(
                            spacing: CntSpace.x1,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (mark.amountBrl case final amount?)
                                CntAmount(amount, size: CntAmountSize.caption),
                              if (mark.detail case final detail?)
                                Text(detail, style: quiet),
                            ],
                          ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
