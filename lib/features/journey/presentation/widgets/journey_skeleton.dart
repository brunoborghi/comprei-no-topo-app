import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_crossing_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_journey_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_year_rings.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_flow_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress_ring.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stage.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_habits_tab.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_tops_tab.dart';
import 'package:material_ui/material_ui.dart';

/// A primeira carga, com a forma da aba que vai abrir.
class JourneySkeleton extends StatelessWidget {
  const JourneySkeleton({
    super.key,
    this.tab = JourneyTab.line,
    this.label = 'Carregando a Travessia',
  });

  final JourneyTab tab;
  final String label;

  @override
  Widget build(BuildContext context) => CntAreaSkeleton.custom(
    label: label,
    child: switch (tab) {
      JourneyTab.line => const _Line(),
      JourneyTab.tops => const _Tops(),
      JourneyTab.income => const _Income(),
      JourneyTab.habits => const _Habits(),
      JourneyTab.retrospective => const _Retrospective(),
    },
  );
}

Widget _stack(List<Widget> children, {double spacing = CntSpace.x4}) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: spacing,
  children: children,
);

bool _wide(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= CntBreakpoint.tablet.min;

/// A leitura, a curva de margem a margem e a lista de marcos.
class _Line extends StatelessWidget {
  const _Line();

  @override
  Widget build(BuildContext context) {
    final inset = _wide(context) ? CntSpace.x8 : CntSpace.x5;
    return _stack(spacing: context.cntDensity.sectionGap, [
      CntStage(
        padding: EdgeInsets.zero,
        builder: (_) => _stack([
          Padding(
            padding: EdgeInsets.fromLTRB(inset, inset, inset, 0),
            child: _stack(spacing: CntSpace.x2, const [
              CntBone(.15, CntSpace.x3),
              CntBone(.3, CntSpace.x12),
              CntBone(.2, CntSpace.x3),
            ]),
          ),
          CntShapedSkeleton.curve(height: CntJourneyChart.heightFor(context)),
        ]),
      ),
      const CntShapedSkeleton.lines(count: 4),
    ]);
  }
}

/// A frase e uma linha de peças do museu, nas colunas da aba.
class _Tops extends StatelessWidget {
  const _Tops();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const frame = CntCardSurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x3,
          children: [
            CntBone(.3, CntSpace.x3),
            CntBone(.5, CntSpace.x8),
            CntShapedSkeleton.curve(height: CntCrossingFrame.plotHeight),
            CntBone(.6, CntSpace.x8),
            CntBone(.8, CntSpace.x3),
          ],
        ),
      );
      return _stack(spacing: context.cntDensity.sectionGap, [
        CntStage(
          padding: EdgeInsets.all(_wide(context) ? CntSpace.x8 : CntSpace.x5),
          builder: (_) => const CntBone(.4, CntSpace.x12),
        ),
        CntEqualHeightRow(
          gap: CntSpace.x4,
          children: List.filled(
            JourneyTopsTab.columnsFor(
              box.maxWidth,
              longest: 0,
              scale: MediaQuery.textScalerOf(context).scale(1),
            ),
            frame,
          ),
        ),
      ]);
    },
  );
}

/// A renda em cartaz, a escada e os anéis.
class _Income extends StatelessWidget {
  const _Income();

  static const _ring = CntProgressRingSize.lg;

  @override
  Widget build(BuildContext context) => _stack(
    spacing: context.cntDensity.sectionGap,
    [
      _stack(spacing: CntSpace.x2, const [
        CntBone(.25, CntSpace.x3),
        CntBone(.4, CntSpace.x16),
      ]),
      CntStage(
        builder: (_) =>
            const CntShapedSkeleton.columns(height: CntChartTheme.heightMedium),
      ),
      CntFlowGrid(
        minItemWidth: _ring.diameter + CntSpace.x6,
        maxColumns: 4,
        gap: CntSpace.x4,
        rowGap: CntSpace.x4,
        children: [
          for (var i = 0; i < 4; i++)
            CntCardSurface(
              child: _stack(spacing: CntSpace.x3, [
                CntShapedSkeleton.ring(height: _ring.diameter),
                const CntBone(.8, CntSpace.x3),
              ]),
            ),
        ],
      ),
    ],
  );
}

/// Os anéis, o fechamento do mês e as três sequências.
class _Habits extends StatelessWidget {
  const _Habits();

  @override
  Widget build(BuildContext context) => JourneyHabitsLayout(
    main: [
      CntStage(
        builder: (_) => _stack(spacing: CntSpace.x6, const [
          CntBone(.4, CntSpace.x12),
          CntShapedSkeleton.ring(height: CntYearRings.maxSize),
        ]),
      ),
      CntCardSurface(
        child: _stack(const [
          CntBone(.4, CntSpace.x8),
          CntBone(.9, CntSpace.x3),
        ]),
      ),
    ],
    side: CntFlowGrid(
      minItemWidth: CntSpace.x16 * 3,
      gap: CntSpace.x4,
      rowGap: CntSpace.x3,
      children: [
        for (var i = 0; i < 3; i++)
          CntCardSurface(
            child: _stack(spacing: CntSpace.x3, const [
              CntBone(.6, CntSpace.x3),
              CntBone(.3, CntSpace.x12),
              CntBone(1, CntSpace.x1),
              CntBone(.8, CntSpace.x3),
            ]),
          ),
      ],
    ),
  );
}

/// O ano em cartaz, o palco e o índice.
class _Retrospective extends StatelessWidget {
  const _Retrospective();

  @override
  Widget build(BuildContext context) {
    final wide = _wide(context);
    return _stack([
      const Align(
        alignment: Alignment.centerLeft,
        child: CntSkeleton(width: CntSpace.x16 * 2, height: CntSpace.x12),
      ),
      CntStage(
        padding: EdgeInsets.all(wide ? CntSpace.x10 : CntSpace.x5),
        builder: (_) => _stack(spacing: CntSpace.x5, const [
          CntBone(1, CntSpace.x1),
          CntBone(.2, CntSpace.x3),
          CntBone(.5, CntSpace.x16),
          CntBone(.4, CntSpace.x5),
          CntBone(.7, CntSpace.x12),
        ]),
      ),
      CntEqualHeightRow(
        gap: CntSpace.x3,
        children: List.filled(
          !wide
              ? 2
              : MediaQuery.sizeOf(context).width < CntBreakpoint.desktop.min
              ? 4
              : 7,
          CntCardSurface(
            padding: const EdgeInsets.all(CntSpace.x4),
            child: _stack(spacing: CntSpace.x2, const [
              CntBone(.6, CntSpace.x6),
              CntBone(.8, CntSpace.x3),
            ]),
          ),
        ),
      ),
    ]);
  }
}
