import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:material_ui/material_ui.dart';

enum SkeletonArea {
  overview('Visão Geral'),
  explore('Explorar Ativos'),
  assets('Meus Ativos'),
  ledger('Proventos e Extrato'),
  news('Notícias'),
  calendar('Calendário');

  const SkeletonArea(this.title);
  final String title;
}

/// First load only. The short pulse stops even on a slow connection.
class CntAreaSkeleton extends StatelessWidget {
  const CntAreaSkeleton({
    super.key,
    required this.area,
    this.paused = false,
    this.rows = 6,
    this.ledgerList = false,
    this.metrics = 0,
    this.label,
  });
  const CntAreaSkeleton.compact({
    super.key,
    this.rows = 6,
    this.metrics = 0,
    required this.label,
    this.paused = false,
  }) : area = null,
       ledgerList = false;
  final SkeletonArea? area;
  final bool paused;
  final int metrics;
  final int rows;
  final bool ledgerList;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final animate = !paused && !MediaQuery.disableAnimationsOf(context);
    final content = LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 800 * scale;
        if (area == SkeletonArea.overview) {
          return const OverviewLoadingLayout(key: Key('cnt-list-skeleton'));
        }
        if (area == SkeletonArea.ledger) {
          return LedgerLoadingLayout(
            key: const Key('cnt-list-skeleton'),
            ledgerList: ledgerList,
            rows: rows,
          );
        }
        if (metrics > 0) {
          final columns = wide
              ? metrics
              : metrics == 3
              ? 1
              : 2;
          return Column(
            key: const Key('cnt-list-skeleton'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (int i = 0; i < metrics; i++)
                    Container(
                      width: (box.maxWidth - 12 * (columns - 1)) / columns,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        border: Border.all(color: c.borderSubtle),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Bone(.6, 10),
                          SizedBox(height: 14),
                          _Bone(.8, 19),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 22),
              const _Bone(.4, 14),
              const SizedBox(height: 16),
              SizedBox(
                height: 142,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final height in <double>[
                      74,
                      100,
                      86,
                      128,
                      104,
                      122,
                      96,
                      132,
                    ])
                      Expanded(child: _Bone(.68, height)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const _Bone(1, 2),
            ],
          );
        }
        if (area == null) {
          return Column(
            key: const Key('cnt-list-skeleton'),
            children: [
              for (int i = 0; i < rows; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _Bone(i.isEven ? .56 : .72, 12),
                            const SizedBox(height: 6),
                            const _Bone(.38, 9),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Flexible(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: _Bone(.58, 14),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        }
        return Column(
          key: const Key('cnt-list-skeleton'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (int i = 0; i < rows; i++) ...[
              _PlaceholderRow(area: area!, wide: wide, index: i),
              Divider(height: 1, color: c.borderSubtle),
            ],
          ],
        );
      },
    );
    return Semantics(
      label: label ?? 'Carregando ${area!.title}',
      liveRegion: true,
      excludeSemantics: true,
      child: !animate
          ? content
          : TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 4),
              duration: const Duration(milliseconds: 4800),
              child: RepaintBoundary(child: content),
              builder: (context, value, child) => Opacity(
                opacity:
                    1 -
                    .46 *
                        Curves.easeInOut.transform(1 - ((value % 2) - 1).abs()),
                child: child,
              ),
            ),
    );
  }
}

class _PlaceholderRow extends StatelessWidget {
  const _PlaceholderRow({
    required this.area,
    required this.wide,
    required this.index,
  });
  final SkeletonArea area;
  final bool wide;
  final int index;
  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final news = area == SkeletonArea.news;
    final explore = area == SkeletonArea.explore;
    final count = switch (area) {
      SkeletonArea.news => 0,
      SkeletonArea.explore => 5,
      SkeletonArea.calendar => 1,
      _ => 2,
    };
    final stacked = scale > 1.3;
    final compact = !wide && count > 1;
    final color = context.cnt.textPrimary.withValues(alpha: .16);
    Widget shape(double width, double height, [double radius = 2]) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
    Widget bar(double width, {bool small = false, bool end = false}) =>
        SizedBox(
          height: (small ? 18 : 22) * scale,
          child: Align(
            alignment: end ? Alignment.centerRight : Alignment.centerLeft,
            child: shape(width, (small ? 9 : 13) * scale),
          ),
        );
    return Padding(
      padding: EdgeInsets.symmetric(vertical: news ? 18 : 14),
      child: Column(
        children: [
          Row(
            children: [
              if (!news) ...[
                shape(
                  40 * scale,
                  40 * scale,
                  area == SkeletonArea.calendar ? 6 : 20 * scale,
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    bar(
                      news
                          ? (index.isOdd ? 520 : 620)
                          : (index.isOdd ? 72 : 58),
                    ),
                    if (news) bar(wide ? 310 : 190),
                    bar(
                      news
                          ? 180
                          : index.isOdd
                          ? 118
                          : 86,
                      small: true,
                    ),
                  ],
                ),
              ),
              if (!stacked)
                for (int i = 0; i < (compact ? 1 : count); i++)
                  Expanded(
                    flex: compact ? 2 : 1,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: bar(index.isOdd ? 74 : 62, end: true),
                    ),
                  ),
            ],
          ),
          if (stacked && count > 0) ...[
            const SizedBox(height: 8),
            for (int i = 0; i < count; i++) bar(86, end: true),
          ] else if (compact) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                for (int i = 1; i < count; i++)
                  Expanded(
                    flex: explore && i == count - 1 ? 2 : 1,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: bar(explore ? 56 : 86, small: true, end: true),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Bone extends StatelessWidget {
  const _Bone(this.fraction, this.height);
  final double fraction, height;
  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    widthFactor: fraction,
    alignment: Alignment.centerLeft,
    child: Container(
      height: height,
      decoration: BoxDecoration(
        color: context.cnt.textPrimary.withValues(alpha: .12),
        borderRadius: CntRadius.smallCorners,
      ),
    ),
  );
}

/// Shared geometry for the placeholder and illustrative Widgetbook content.
class OverviewLoadingLayout extends StatelessWidget {
  const OverviewLoadingLayout({
    super.key,
    this.indicators,
    this.chart,
    this.health,
  });
  final List<Widget>? indicators;
  final Widget? chart, health;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final c = context.cnt;
      final wide = box.maxWidth >= 1040;
      final columns = wide
          ? 4
          : box.maxWidth < 360
          ? 1
          : 2;
      Widget panel(Widget child, double height) => Container(
        height: height,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: CntRadius.cards,
          border: Border.all(color: c.borderSubtle),
        ),
        child: child,
      );
      final evolution = panel(
        chart ??
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Bone(.48, 16),
                SizedBox(height: 12),
                _Bone(.79, 10),
                SizedBox(height: 24),
                _Bone(.66, 38),
                SizedBox(height: 16),
                _Bone(.84, 36),
                SizedBox(height: 24),
                _Bone(.38, 16),
                Spacer(),
                _Bone(1, 2),
                Spacer(),
                _Bone(1, 2),
                Spacer(),
                _Bone(1, 2),
                Spacer(),
                _Bone(1, 2),
                SizedBox(height: 20),
                _Bone(.88, 10),
              ],
            ),
        wide ? 560 : 480,
      );
      final risk = panel(
        health ??
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Bone(.64, 16),
                const SizedBox(height: 12),
                const _Bone(.85, 10),
                const SizedBox(height: 26),
                for (int i = 0; i < 2; i++) ...[
                  const Row(
                    children: [
                      Expanded(child: _Bone(1, 88)),
                      SizedBox(width: 12),
                      Expanded(child: _Bone(1, 88)),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                const _Bone(1, 68),
              ],
            ),
        wide ? 560 : 392,
      );
      return Padding(
        padding: EdgeInsets.symmetric(
          horizontal: box.maxWidth >= 680 ? 24 : 16,
          vertical: wide ? 20 : 16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Bone(.35, 18),
            const SizedBox(height: 12),
            for (int i = 0; i < 4; i += columns) ...[
              Row(
                children: [
                  for (int j = 0; j < columns; j++) ...[
                    if (j > 0) const SizedBox(width: 12),
                    Expanded(
                      child: panel(
                        indicators?[i + j] ??
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _Bone(.68, 12),
                                _Bone(.92, 24),
                                _Bone(.78, 10),
                              ],
                            ),
                        wide ? 134 : 150,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
            ],
            if (wide)
              Row(
                children: [
                  Expanded(flex: 2, child: evolution),
                  const SizedBox(width: 16),
                  Expanded(child: risk),
                ],
              )
            else ...[
              evolution,
              const SizedBox(height: 16),
              risk,
            ],
          ],
        ),
      );
    },
  );
}

class LedgerLoadingLayout extends StatelessWidget {
  const LedgerLoadingLayout({
    super.key,
    this.ledgerList = false,
    this.rows = 6,
    this.header,
    this.indicators,
    this.title,
    this.chart,
  });
  final bool ledgerList;
  final int rows;
  final Widget? header, title, chart;
  final List<Widget>? indicators;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final c = context.cnt;
      final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
      final wide = box.maxWidth >= 800 * scale;
      final columns = ledgerList
          ? (box.maxWidth >= 740 ? 4 : 2)
          : (box.maxWidth >= 1212 * scale
                ? 5
                : wide
                ? 3
                : 2);
      final count = ledgerList ? 4 : 5;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header == null
              ? const _Bone(.78, 30)
              : SizedBox(height: 30, child: header),
          const SizedBox(height: 20),
          for (int start = 0; start < count; start += columns)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  for (
                    int i = start;
                    i < count && i < start + columns;
                    i++
                  ) ...[
                    if (i > start) const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: c.card,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: c.borderSubtle),
                        ),
                        child: indicators != null
                            ? SizedBox(
                                height: ledgerList ? 43 : 65,
                                child: indicators![i],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const _Bone(.63, 10),
                                  const SizedBox(height: 14),
                                  const _Bone(.85, 19),
                                  if (!ledgerList) ...[
                                    const SizedBox(height: 12),
                                    const _Bone(.48, 10),
                                  ],
                                ],
                              ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 12),
          title == null
              ? const _Bone(.52, 16)
              : SizedBox(height: 16, child: title),
          const SizedBox(height: 16),
          if (ledgerList) ...[
            const _Bone(1, 40),
            for (int i = 0; i < rows; i++)
              _PlaceholderRow(area: SkeletonArea.ledger, wide: wide, index: i),
          ] else if (chart != null)
            SizedBox(height: 245, child: chart)
          else ...[
            const _Bone(.76, 24),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final h in const <double>[
                  64,
                  95,
                  75,
                  118,
                  86,
                  150,
                  98,
                  122,
                  83,
                  144,
                  101,
                  177,
                ])
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: _Bone(1, h),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            const _Bone(1, 10),
          ],
        ],
      );
    },
  );
}
