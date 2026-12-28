import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/widgets/cnt_term_help.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_tone.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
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
    return BoxDecoration(
      color: selected
          ? Color.alphaBlend(c.primarySoft, c.card)
          : inset
          ? c.elevated
          : c.card,
      borderRadius: inset ? CntRadius.panels : CntRadius.cards,
      // Card dentro de card não repete a borda. Em alto contraste, sim.
      border: inset && !selected && !c.highContrast
          ? null
          : Border.all(
              color: selected
                  ? c.primary
                  : tone == CntCardTone.featured
                  ? (c.highContrast ? c.primary : c.primaryBorder)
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
          padding ?? EdgeInsets.all(inset ? CntSpace.x3 : density.cardPadding),
      decoration: decoration(c, tone: tone),
      clipBehavior: clipBehavior,
      child: child,
    );
  }
}

/// Um número com nome, variação e apoio, solto ou dentro de um card. Um só
/// destaque por grupo e um só [CntMetric.hero] por tela.
///
/// Valor nulo significa carregando. Sem dado, use um travessão e diga o motivo
/// na legenda.
class CntMetric extends StatelessWidget {
  const CntMetric({
    super.key,
    this._label,
    this.term,
    required this.value,
    this.change,
    this.caption,
    this.icon,
    this.loadingArea,
    this.tone = CntCardTone.standard,
    this.valueTone,
    this.valueColor,
    this.helpDetail,
    this.onTap,
  }) : _hero = false,
       _linked = false,
       assert(_label != null || term != null);

  /// Valor principal da tela, sem superfície. Só [CntAmount] ou percentual.
  const CntMetric.hero({
    super.key,
    this._label,
    this.term,
    required this.value,
    this.change,
    this.caption,
    this.loadingArea,
    this.valueTone,
    this.helpDetail,
    this.onTap,
  }) : _hero = true,
       _linked = false,
       icon = null,
       valueColor = null,
       tone = CntCardTone.standard,
       assert(_label != null || term != null);

  /// Dentro de [CntKpiCard], que já é o alvo do toque.
  const CntMetric._inCard({
    required this._label,
    required this.value,
    required this.change,
    required this.caption,
    required this.icon,
    required this.loadingArea,
    required this.tone,
    required this.valueTone,
    required this.valueColor,
    required this._linked,
  }) : _hero = false,
       term = null,
       helpDetail = null,
       onTap = null;

  final bool _hero, _linked;
  final String? _label;

  /// Names the metric and opens its explanation.
  final CntTerm? term;

  /// The number behind a reading in words, shown in the explanation.
  final String? helpDetail;
  String get label => _label ?? term!.label;

  /// Só aparece no tom `featured`.
  final IconData? icon;
  final SkeletonArea? loadingArea;
  final Widget? value;

  /// Um [CntDelta], abaixo do valor.
  final Widget? change;
  final Widget? caption;
  final CntTone? valueTone;

  /// Cor livre, só até a migração das telas. Use [valueTone].
  final Color? valueColor;
  final CntCardTone tone;

  /// Leva a uma tela. Tem precedência sobre a explicação do termo.
  final VoidCallback? onTap;

  static TextStyle captionStyle(BuildContext context) =>
      context.cntText.caption.copyWith(color: context.cnt.textSecondary);

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final featured = tone == CntCardTone.featured;
    final inset = tone == CntCardTone.inset;
    final linked = _linked || onTap != null;
    final scale = MediaQuery.textScalerOf(context);
    final size = _hero
        ? CntAmountSize.hero
        : inset
        ? CntAmountSize.kpiSm
        : CntAmountSize.kpi;
    final valueStyle = size.style(context);
    final valueHeight =
        size.scaler(context).scale(valueStyle.fontSize!) * valueStyle.height!;
    return LayoutBuilder(
      builder: (context, box) {
        final narrow = box.maxWidth < scale.scale(215);
        final text = _label ?? (narrow ? term!.shortLabel : term!.label);
        final labelHeight = scale.scale(t.label.fontSize!) * t.label.height!;
        final title = term == null || linked
            ? Text(text, style: t.label)
            : CntTermLabel(text, style: t.label);
        const iconSize = CntCardIcon.small;
        // O mesmo recuo com e sem ícone, para os rótulos vizinhos se alinharem.
        final nudge = inset || _hero
            ? 0.0
            : ((iconSize - labelHeight) / 2).clamp(0.0, iconSize);
        final showIcon =
            featured && icon != null && box.maxWidth >= scale.scale(112);
        final heading = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showIcon) ...[
              CntCardIcon(icon!, featured: true, small: true),
              const SizedBox(width: CntSpace.x2),
            ],
            Flexible(
              child: Padding(
                padding: EdgeInsets.only(top: nudge),
                child: title,
              ),
            ),
            if (linked) ...[
              const SizedBox(width: CntSpace.x1),
              Container(
                height: labelHeight + nudge,
                padding: EdgeInsets.only(top: nudge),
                child: Icon(
                  LucideIcons.chevronRight,
                  size: CntSize.iconXs,
                  color: inset ? c.textSecondary : c.textTertiary,
                ),
              ),
            ],
          ],
        );
        final shown = switch (value) {
          final CntAmount amount => amount.sized(size),
          final value => value,
        };
        final metric = Semantics(
          container: term == null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cards vizinhos alinham o valor com títulos de uma ou duas
              // linhas e com ou sem ícone.
              ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: inset || _hero
                      ? 0
                      : narrow
                      ? math.max(iconSize, labelHeight * 2 + nudge)
                      : iconSize,
                ),
                child: heading,
              ),
              SizedBox(height: context.cntDensity.labelGap),
              if (shown == null)
                CntAreaSkeleton.custom(
                  area: loadingArea,
                  label: 'Carregando $label',
                  // A largura de um valor com sete algarismos.
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth:
                          size.scaler(context).scale(valueStyle.fontSize!) * 6,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CntBone(_hero ? .5 : .72, valueHeight),
                        const SizedBox(height: CntSpace.x1),
                        const CntBone(.58, CntSpace.x4),
                      ],
                    ),
                  ),
                )
              else ...[
                SizedBox(
                  height: valueHeight,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: DefaultTextStyle(
                      style: valueStyle.copyWith(
                        color: valueTone?.ink(c) ?? valueColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.visible,
                      child: shown is CntAmount
                          ? shown
                          : FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: !_hero
                                  ? shown
                                  : MediaQuery.withClampedTextScaling(
                                      maxScaleFactor: 1.3,
                                      child: shown,
                                    ),
                            ),
                    ),
                  ),
                ),
                if (change != null) ...[
                  const SizedBox(height: CntSpace.x1),
                  change!,
                ],
                if (caption != null) ...[
                  const SizedBox(height: CntSpace.x1),
                  DefaultTextStyle(
                    style: captionStyle(context),
                    child: caption!,
                  ),
                ],
              ],
            ],
          ),
        );
        if (onTap != null) {
          return MergeSemantics(
            child: Semantics(
              button: true,
              child: CntPressable(onTap: onTap, child: metric),
            ),
          );
        }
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
    this._small = false,
    this.color,
  });

  /// Lado do quadro pequeno.
  static const small = 22.0;
  final IconData icon;
  final bool featured;
  final bool _small;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final ink = color ?? c.primary;
    return Container(
      width: _small ? small : 26,
      height: _small ? small : 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: _small ? CntRadius.smallCorners : CntRadius.controls,
        color: featured ? c.primaryButtonBg : ink.withValues(alpha: .09),
      ),
      child: Icon(
        icon,
        size: _small ? CntSize.iconXs : CntSize.iconSm,
        color: featured ? c.primaryButtonFg : ink,
      ),
    );
  }
}

/// Cor da variação num texto já formatado, que traz o próprio sinal. Em código
/// novo, use [CntDelta].
class CntMetricChange extends StatelessWidget {
  const CntMetricChange({super.key, required this.change, required this.child});
  final double? change;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      CntDelta.wrap(change: change, child: child);
}

/// [CntMetric] no próprio card, para a fileira de indicadores.
class CntKpiCard extends StatelessWidget {
  const CntKpiCard({
    super.key,
    required this.label,
    required this.value,
    this.change,
    this.caption,
    this.icon,
    this.loadingArea,
    this.valueTone,
    this.valueColor,
    this.tone = CntCardTone.standard,
    this.onTap,
  });
  final String label;
  final Widget? value;
  final Widget? change;
  final Widget? caption;
  final IconData? icon;
  final SkeletonArea? loadingArea;
  final CntTone? valueTone;

  /// Cor livre, só até a migração das telas. Use [valueTone].
  final Color? valueColor;
  final CntCardTone tone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final compact =
        MediaQuery.sizeOf(context).width < 680 || context.cntDensity.compact;
    final card = CntCardSurface(
      tone: tone,
      padding: tone == CntCardTone.inset
          ? null
          : EdgeInsets.all(compact ? CntSpace.x3 : CntSpace.x4),
      child: CntMetric._inCard(
        loadingArea: loadingArea,
        label: label,
        icon: icon,
        value: value,
        change: change,
        caption: caption,
        tone: tone,
        valueTone: valueTone,
        valueColor: valueColor,
        linked: onTap != null,
      ),
    );
    if (onTap == null) return card;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: CntPressable(
          onTap: onTap,
          haptic: CntHapticLevel.selection,
          borderRadius: tone == CntCardTone.inset
              ? CntRadius.panels
              : CntRadius.cards,
          child: card,
        ),
      ),
    );
  }
}
