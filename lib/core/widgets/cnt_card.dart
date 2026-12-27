import 'package:comprei_no_topo_app/core/widgets/cnt_term_help.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:material_ui/material_ui.dart';

/// Use a single featured metric per group. Inset metrics live inside a section.
enum CntCardTone { standard, featured, inset }

class CntCardSurface extends StatelessWidget {
  const CntCardSurface({
    super.key,
    required this.child,
    this.padding,
    this.tone = CntCardTone.standard,
    this.clipBehavior = Clip.none,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final CntCardTone tone;
  final Clip clipBehavior;

  static BoxDecoration decoration(
    CntColors c, {
    CntCardTone tone = CntCardTone.standard,
    bool selected = false,
  }) {
    final inset = tone == CntCardTone.inset;
    final featured = tone == CntCardTone.featured;
    return BoxDecoration(
      color: selected
          ? Color.alphaBlend(c.primarySoft, c.card)
          : switch (tone) {
              CntCardTone.featured when !c.highContrast => Color.alphaBlend(
                c.primary.withValues(alpha: .065),
                c.card,
              ),
              CntCardTone.inset => c.elevated,
              _ => c.card,
            },
      borderRadius: inset ? CntRadius.panels : CntRadius.cards,
      border: Border.all(
        color: selected
            ? c.primary
            : featured
            ? c.primary.withValues(alpha: c.highContrast ? 1 : .32)
            : c.borderSubtle,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final density = context.cntDensity;
    final inset = tone == CntCardTone.inset;
    return Container(
      padding:
          padding ??
          EdgeInsets.all(
            inset ? (density.compact ? 10 : 12) : density.cardPadding,
          ),
      decoration: decoration(c, tone: tone),
      clipBehavior: clipBehavior,
      child: child,
    );
  }
}

/// Shared typography for free-standing KPIs and metrics grouped in one card.
/// A null value reserves space for loading. Use an explicit dash for missing data.
class CntMetric extends StatelessWidget {
  const CntMetric({
    super.key,
    String? label,
    this.term,
    required this.value,
    this.caption,
    this.icon,
    this.loadingArea,
    this.tone = CntCardTone.standard,
    this.valueColor,
    this.helpDetail,
  }) : assert(label != null || term != null),
       _label = label;

  final String? _label;

  /// Names the metric and opens its explanation.
  final CntTerm? term;

  /// The number behind a reading in words, shown in the explanation.
  final String? helpDetail;
  String get label => _label ?? term!.label;
  final IconData? icon;
  final SkeletonArea? loadingArea;
  final Widget? value;
  final Widget? caption;
  final Color? valueColor;
  final CntCardTone tone;

  static TextStyle captionStyle(BuildContext context) => context.cntText.label
      .copyWith(fontSize: 12.5, height: 1.4, fontFeatures: CntTheme.tabular);

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final featured = tone == CntCardTone.featured;
    final inset = tone == CntCardTone.inset;
    final dense = context.cntDensity.compact;
    final scale = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        final narrow = box.maxWidth < scale.scale(215);
        final titleSize = inset || narrow ? 12.5 : 13.5;
        final valueSize = inset
            ? 18.0
            : narrow || dense
            ? 22.0
            : 26.0;
        final titleStyle = t.labelSemiBold.copyWith(
          color: featured ? c.primary : c.textSecondary,
          fontSize: titleSize,
          fontWeight: featured ? FontWeight.w600 : FontWeight.w500,
          height: 1.25,
        );
        final text = _label ?? (narrow ? term!.shortLabel : term!.label);
        final title = term == null
            ? Text(text, style: titleStyle)
            : CntTermLabel(text, style: titleStyle);
        final showIcon = icon != null && box.maxWidth >= scale.scale(112);
        final titleHeight = scale.scale(titleSize) * 1.25;
        final iconSize = narrow ? 22.0 : 26.0;
        final height = scale.scale(valueSize) * 1.18;
        final titleInset = showIcon
            ? ((iconSize - titleHeight) / 2).clamp(0.0, iconSize)
            : 0.0;
        final metric = Semantics(
          container: term == null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: narrow && !inset
                      ? titleHeight * 2 + titleInset + 1
                      : inset
                      ? 0
                      : iconSize,
                ),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: showIcon
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CntCardIcon(
                              icon!,
                              featured: featured,
                              small: narrow,
                            ),
                            SizedBox(width: narrow ? 6 : 9),
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(top: titleInset),
                                child: title,
                              ),
                            ),
                          ],
                        )
                      : title,
                ),
              ),
              SizedBox(
                height: inset
                    ? 5
                    : dense || narrow
                    ? 8
                    : 12,
              ),
              if (value == null)
                CntAreaSkeleton.custom(
                  area: loadingArea,
                  label: 'Carregando $label',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CntBone(.72, height),
                      const SizedBox(height: 6),
                      const CntBone(.58, 16),
                    ],
                  ),
                )
              else ...[
                SizedBox(
                  height: height,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: DefaultTextStyle(
                        style: t.kpiValue.copyWith(
                          fontSize: featured ? valueSize + 2 : valueSize,
                          height: 1.08,
                          color: valueColor ?? c.textPrimary,
                          letterSpacing: inset ? -.25 : -.55,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.visible,
                        child: value!,
                      ),
                    ),
                  ),
                ),
                if (caption != null) ...[
                  SizedBox(height: inset ? 3 : 6),
                  DefaultTextStyle(
                    style: captionStyle(context),
                    child: caption!,
                  ),
                ],
              ],
            ],
          ),
        );
        final metricTerm = term;
        return metricTerm == null || value == null
            ? metric
            : CntTermHelp(term: metricTerm, detail: helpDetail, child: metric);
      },
    );
  }
}

class CntCardIcon extends StatelessWidget {
  const CntCardIcon(
    this.icon, {
    super.key,
    this.featured = false,
    this.small = false,
    this.color,
  });
  final IconData icon;
  final bool featured;
  final bool small;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final ink = color ?? c.primary;
    return Container(
      width: small ? 22 : 26,
      height: small ? 22 : 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: small ? CntRadius.smallCorners : CntRadius.controls,
        color: featured ? c.primaryButtonBg : ink.withValues(alpha: .09),
      ),
      child: Icon(
        icon,
        size: small ? 14 : 16,
        color: featured ? c.primaryButtonFg : ink,
      ),
    );
  }
}

/// The sign remains part of the text, including in high contrast.
class CntMetricChange extends StatelessWidget {
  const CntMetricChange({super.key, required this.change, required this.child});
  final double? change;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final color = switch (change ?? 0.0) {
      > 0 => c.positive,
      < 0 => c.negative,
      _ => c.textSecondary,
    };
    // Keep small text legible when the change sits on a second tinted surface.
    final ink = Color.alphaBlend(c.textPrimary.withValues(alpha: .12), color);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: c.highContrast ? 0 : .085),
        borderRadius: CntRadius.smallCorners,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: DefaultTextStyle(
          style: CntMetric.captionStyle(context)
              .copyWith(color: ink, fontWeight: FontWeight.w600),
          child: child,
        ),
      ),
    );
  }
}

class CntKpiCard extends StatelessWidget {
  const CntKpiCard({
    super.key,
    required this.label,
    required this.value,
    this.caption,
    this.icon,
    this.loadingArea,
    this.valueColor,
    this.tone = CntCardTone.standard,
  });
  final String label;
  final Widget? value;
  final Widget? caption;
  final IconData? icon;
  final SkeletonArea? loadingArea;
  final Color? valueColor;
  final CntCardTone tone;

  @override
  Widget build(BuildContext context) {
    final compact =
        MediaQuery.sizeOf(context).width < 680 || context.cntDensity.compact;
    return CntCardSurface(
      tone: tone,
      padding: tone == CntCardTone.inset
          ? null
          : EdgeInsets.all(compact ? 12 : 17),
      child: CntMetric(
        loadingArea: loadingArea,
        label: label,
        icon: icon,
        value: value,
        caption: caption,
        tone: tone,
        valueColor: valueColor,
      ),
    );
  }
}
