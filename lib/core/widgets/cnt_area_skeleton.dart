import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Replaces only the unresolved part of a component. The owning layout,
/// controls, labels and independently resolved siblings stay mounted.
class CntPending extends StatelessWidget {
  const CntPending({
    super.key,
    required this.loading,
    required this.child,
    required this.placeholder,
    this.label = 'Carregando',
  });
  final bool loading;
  final Widget child, placeholder;
  final String label;

  @override
  Widget build(BuildContext context) => loading
      ? CntAreaSkeleton.custom(label: label, child: placeholder)
      : child;
}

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
    required SkeletonArea this.area,
    this.paused = false,
    this.rows = 6,
    this.label,
  }) : child = null;
  const CntAreaSkeleton.custom({
    super.key,
    required String this.label,
    required Widget this.child,
    this.paused = false,
    this.area,
  }) : rows = 0;

  final Widget? child;
  final SkeletonArea? area;
  final bool paused;
  final int rows;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final animate =
        !paused &&
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled;
    final description = label ?? 'Carregando ${area!.title}';
    final content = child != null
        ? KeyedSubtree(key: const Key('cnt-list-skeleton'), child: child!)
        : LayoutBuilder(
            builder: (context, box) {
              final wide = box.maxWidth >= 800 * scale;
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
    return CntRefreshMark(
      label: description,
      child: Semantics(
        container: true,
        label: description,
        liveRegion: true,
        excludeSemantics: true,
        child: !animate
            ? content
            : TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 4),
                duration: const Duration(milliseconds: 4800),
                child: RepaintBoundary(child: content),
                builder: (context, value, frame) {
                  final opacity =
                      1 -
                      (c.highContrast ? .15 : .34) *
                          Curves.easeInOut.transform(
                            1 - ((value % 2) - 1).abs(),
                          );
                  // Structural skeletons also contain titles, tabs and card
                  // surfaces. Keep them still while only the values pulse.
                  return child == null
                      ? Opacity(opacity: opacity, child: frame)
                      : _BonePulse(opacity: opacity, child: frame!);
                },
              ),
      ),
    );
  }
}

class _BonePulse extends InheritedWidget {
  const _BonePulse({required this.opacity, required super.child});
  final double opacity;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_BonePulse>()?.opacity ?? 1;

  @override
  bool updateShouldNotify(_BonePulse oldWidget) => opacity != oldWidget.opacity;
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
    // Vary the line lengths without changing the final row height or
    // alignment. This pattern stays stable when the widget rebuilds.
    final rhythm = const [1.0, .78, .92, .68, .86][index % 5];
    final color = CntSkeleton.fill(context.cnt);
    Widget shape(double width, double height, {bool secondary = false}) =>
        Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: secondary ? color.withValues(alpha: color.a * .74) : color,
            borderRadius: CntRadius.smallCorners,
          ),
        );
    Widget bar(double width, {bool small = false, bool end = false}) =>
        SizedBox(
          height: (small ? 18 : 22) * scale,
          child: Align(
            alignment: end ? Alignment.centerRight : Alignment.centerLeft,
            child: shape(width, (small ? 9 : 13) * scale, secondary: small),
          ),
        );
    return Padding(
      padding: EdgeInsets.symmetric(vertical: news ? 18 : 14),
      child: Column(
        children: [
          Row(
            children: [
              if (!news) ...[
                CntSkeleton(
                  width: 40 * scale,
                  height: 40 * scale,
                  radius: area == SkeletonArea.calendar
                      ? CntRadius.compact
                      : CntRadius.panel,
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    bar(news ? 620 : 72 * rhythm),
                    if (news) bar((wide ? 310 : 190) * rhythm),
                    bar((news ? 180 : 118) * rhythm, small: true),
                  ],
                ),
              ),
              if (!stacked)
                for (int i = 0; i < (compact ? 1 : count); i++)
                  Expanded(
                    flex: compact ? 2 : 1,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: bar(74 * rhythm, end: true),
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

class CntBone extends StatelessWidget {
  const CntBone(this.fraction, this.height, {super.key});
  final double fraction, height;
  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    widthFactor: fraction,
    alignment: Alignment.centerLeft,
    child: Container(
      height: height,
      decoration: BoxDecoration(
        color: CntSkeleton.fill(context.cnt, opacity: _BonePulse.of(context)),
        borderRadius: CntRadius.smallCorners,
      ),
    ),
  );
}
