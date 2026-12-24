import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show HapticFeedback, LogicalKeyboardKey;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Centralized Haptic Touch Engine (Safe no-op on Web; native Taptic Engine / Vibration on iOS & Android).
enum CntHapticLevel { none, selection, light, medium, heavy }

class CntHaptics {
  const CntHaptics._();

  static void trigger(CntHapticLevel level) {
    if (kIsWeb || level == CntHapticLevel.none) return;
    switch (level) {
      case CntHapticLevel.selection:
        HapticFeedback.selectionClick();
      case CntHapticLevel.light:
        HapticFeedback.lightImpact();
      case CntHapticLevel.medium:
        HapticFeedback.mediumImpact();
      case CntHapticLevel.heavy:
        HapticFeedback.heavyImpact();
      case CntHapticLevel.none:
        break;
    }
  }

  static void selection() => trigger(CntHapticLevel.selection);
  static void light() => trigger(CntHapticLevel.light);
  static void medium() => trigger(CntHapticLevel.medium);
  static void heavy() => trigger(CntHapticLevel.heavy);
}

/// 100% Isolated Tactile Pressable Button/Surface Wrapper.
/// Eliminates neighbor press/ripple bleed in Row/Wrap button bars:
/// - Owns private `_pressed` state per widget instance
/// - Wraps its `InkWell` inside its own `ClipRRect` + `Material(type: MaterialType.transparency)`
/// - Applies subtle spring scale (`0.985`, `140ms`, `Curves.easeOutCubic`) + Haptic Touch
class CntPressable extends StatefulWidget {
  const CntPressable({
    super.key,
    required this.child,
    required this.onTap,
    this.borderRadius = const BorderRadius.all(Radius.circular(10)),
    this.haptic = CntHapticLevel.light,
    this.focusNode,
    this.focusColor,
    this.pressedScale = 0.985,
    this.enabled = true,
    this.cursor = SystemMouseCursors.click,
    this.selected,
  });

  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;
  final CntHapticLevel haptic;
  final FocusNode? focusNode;
  final Color? focusColor;
  final double pressedScale;
  final bool enabled;
  final MouseCursor cursor;
  final bool? selected;

  @override
  State<CntPressable> createState() => _CntPressableState();
}

class _CntPressableState extends State<CntPressable> {
  bool _pressed = false;
  bool _focused = false;

  void _setPressed(bool next) {
    if (_pressed == next || !mounted) return;
    setState(() => _pressed = next);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final active = widget.enabled && widget.onTap != null;
    final c = context.cnt;

    return Semantics(
      selected: widget.selected,
      child: AnimatedScale(
        scale: (_pressed && active && !reduceMotion)
            ? widget.pressedScale
            : 1.0,
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: ClipRRect(
          borderRadius: widget.borderRadius,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              focusNode: widget.focusNode,
              onTap: active
                  ? () {
                      CntHaptics.trigger(widget.haptic);
                      widget.onTap?.call();
                    }
                  : null,
              onHighlightChanged: _setPressed,
              onFocusChange: (focused) {
                if (mounted && _focused != focused) {
                  setState(() => _focused = focused);
                }
              },
              borderRadius: widget.borderRadius,
              splashFactory: NoSplash.splashFactory,
              splashColor: Colors.transparent,
              hoverColor: c.primary.withValues(alpha: 0.05),
              highlightColor: c.primary.withValues(alpha: 0.06),
              mouseCursor: active ? widget.cursor : SystemMouseCursors.basic,
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: widget.borderRadius,
                  border: Border.all(
                    color: _focused && active
                        ? (widget.focusColor ?? c.focus)
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Editorial Fintech Recessed Form Field Well (cavity `#100C1D` dark / `#F3F1F9` light,
/// clean label above, `R$`/`US$` prefix, violet `#7C3AED` focus border).
class CntFieldWell extends StatefulWidget {
  const CntFieldWell({
    super.key,
    required this.label,
    required this.child,
    this.hint,
    this.prefixText,
    this.suffixText,
    this.errorText,
  });

  final String label;
  final Widget child;
  final String? hint;
  final String? prefixText;
  final String? suffixText;
  final String? errorText;

  /// Borderless `InputDecoration` helper for `TextField` / `TextFormField` nested inside [CntFieldWell].
  static InputDecoration innerDecoration(
    BuildContext context, {
    String? hintText,
    Widget? suffixIcon,
  }) {
    final c = context.cnt;
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(fontSize: 13, color: c.textSecondary),
      suffixIcon: suffixIcon,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      errorBorder: InputBorder.none,
      focusedErrorBorder: InputBorder.none,
      filled: false,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(vertical: 11),
    );
  }

  @override
  State<CntFieldWell> createState() => _CntFieldWellState();
}

class _CntFieldWellState extends State<CntFieldWell> {
  bool _hasFocus = false;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final borderColor = widget.errorText != null
        ? c.negative
        : (_hasFocus ? c.focus : c.textSecondary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.label,
                style: t.label.copyWith(
                  color: _hasFocus ? c.textPrimary : c.textSecondary,
                ),
              ),
            ),
            if (widget.hint != null) ...[
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  widget.hint!,
                  style: t.micro,
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        Focus(
          onFocusChange: (focused) {
            if (_hasFocus != focused && mounted) {
              setState(() => _hasFocus = focused);
            }
          },
          child: AnimatedContainer(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 150),
            curve: Curves.easeOutCubic,
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: c.fieldWell,
              border: _hasFocus || widget.errorText != null
                  ? Border.all(color: borderColor, width: 2)
                  : Border(bottom: BorderSide(color: borderColor)),
            ),
            child: Row(
              children: [
                if (widget.prefixText != null) ...[
                  Text(
                    widget.prefixText!,
                    style: t.labelSemiBold.copyWith(color: c.textSecondary),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(child: widget.child),
                if (widget.suffixText != null) ...[
                  const SizedBox(width: 8),
                  Text(widget.suffixText!, style: t.micro),
                ],
              ],
            ),
          ),
        ),
        if (widget.errorText != null) ...[
          const SizedBox(height: 4),
          Semantics(
            liveRegion: true,
            child: Text(
              widget.errorText!,
              style: t.micro.copyWith(color: c.negative),
            ),
          ),
        ],
      ],
    );
  }
}

/// Exact Mountain-Peak BrandMark matching `BrandMark` SVG in `DesignSystem.tsx`.
class CntBrandMark extends StatelessWidget {
  const CntBrandMark({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _CntBrandMarkPainter()),
      ),
    );
  }
}

/// Circular authenticated user avatar displaying the Google profile photo
/// when available, with graceful fallback to user initials.
class CntUserAvatar extends StatelessWidget {
  const CntUserAvatar({
    super.key,
    required this.initials,
    this.photoUrl,
    this.size = 36,
    this.fontSize,
  });

  final String initials;
  final String? photoUrl;
  final double size;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final trimmedUrl = photoUrl?.trim();
    final hasValidPhoto =
        trimmedUrl != null &&
        (trimmedUrl.startsWith('https://') || trimmedUrl.startsWith('http://'));

    final fallback = Center(
      child: Text(
        initials,
        style: t.bodySemiBold.copyWith(
          fontSize: fontSize ?? (size * 0.36).clamp(11.0, 18.0),
          color: c.accent,
        ),
      ),
    );

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: c.primarySoft,
        border: Border.all(color: c.primary.withValues(alpha: 0.35), width: 1),
      ),
      child: ClipOval(
        child: hasValidPhoto
            ? Image.network(
                trimmedUrl,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => fallback,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return fallback;
                },
              )
            : fallback,
      ),
    );
  }
}

class _CntBrandMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 32.0;
    final sy = size.height / 32.0;

    final rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(9 * sx),
    );
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [CntColors.brandGradStart, CntColors.brandGradEnd],
      ).createShader(Offset.zero & size);
    canvas.drawRRect(rect, bgPaint);

    final fillPath = Path()
      ..moveTo(7 * sx, 22.5 * sy)
      ..lineTo(13.8 * sx, 11.5 * sy)
      ..lineTo(18.4 * sx, 18 * sy)
      ..lineTo(21.5 * sx, 13.5 * sy)
      ..lineTo(25 * sx, 22.5 * sy)
      ..close();
    canvas.drawPath(
      fillPath,
      Paint()..color = Colors.white.withValues(alpha: 0.18),
    );

    final strokePath = Path()
      ..moveTo(7 * sx, 22.5 * sy)
      ..lineTo(13.8 * sx, 11.5 * sy)
      ..lineTo(18.4 * sx, 18 * sy)
      ..lineTo(21.5 * sx, 13.5 * sy)
      ..lineTo(25 * sx, 22.5 * sy);
    canvas.drawPath(
      strokePath,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * sx
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    canvas.drawCircle(
      Offset(13.8 * sx, 11.5 * sy),
      2 * sx,
      Paint()..color = CntColors.brandPeakDot,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Calm Premium Flat Bordered Surface Card (1:1 with `CntSectionCard` in `DesignSystem.tsx`).
class CntSectionCard extends StatelessWidget {
  const CntSectionCard({
    super.key,
    this.title,
    this.subtitle,
    this.action,
    required this.child,
    this.padding,
    this.loadingPlaceholder,
  });

  final String? title;
  final String? subtitle;
  final Widget? action;
  final Widget child;
  final Widget? loadingPlaceholder;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final width = MediaQuery.sizeOf(context).width;
    final density = context.cntDensity;
    final isCompactPadding = width < 640 || density.compact;

    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) Text(title!, style: t.sectionTitle),
        if (subtitle != null) ...[
          const SizedBox(height: 3),
          Text(subtitle!, style: t.label.copyWith(height: 1.4)),
        ],
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final stackHeader =
            (width < 768 ||
                constraints.maxWidth < 840 ||
                MediaQuery.textScalerOf(context).scale(14) > 18) &&
            action != null;

        return Container(
          padding:
              padding ??
              EdgeInsets.all(
                isCompactPadding ? density.cardPadding : density.sectionPadding,
              ),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: CntRadius.cards,
            border: Border.all(color: c.borderSubtle, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (title != null || action != null) ...[
                if (stackHeader) ...[
                  if (title != null || subtitle != null) ...[
                    titleBlock,
                    const SizedBox(height: 12),
                  ],
                  action!,
                ] else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(child: titleBlock),
                      if (action != null) ...[
                        const SizedBox(width: 12),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: constraints.maxWidth * .56,
                          ),
                          child: action!,
                        ),
                      ],
                    ],
                  ),
                SizedBox(height: isCompactPadding ? 16 : 20),
              ],
              if (loadingPlaceholder case final placeholder?)
                CntAreaSkeleton.custom(
                  label: title == null ? 'Carregando' : 'Carregando $title',
                  child: placeholder,
                )
              else
                child,
            ],
          ),
        );
      },
    );
  }
}

/// Segmented Control matching `CntTabs(variant: 'segmented')` in `DesignSystem.tsx`.
/// Uses isolated [CntPressable] per item + smooth `AnimatedContainer` (`180ms`, `easeOutCubic`)
/// + [CntHapticLevel.selection].
class CntSegmentedTabs<T> extends StatelessWidget {
  const CntSegmentedTabs({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.expand = false,
  });

  final List<({T id, String label})> items;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    Widget buildItem(({T id, String label}) item) {
      return CntPressable(
        borderRadius: CntRadius.panels,
        haptic: CntHapticLevel.selection,
        onTap: () => onChanged(item.id),
        selected: item.id == selected,
        child: AnimatedContainer(
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: item.id == selected ? c.primarySoft : c.card,
            borderRadius: CntRadius.controls,
            border: Border(
              bottom: BorderSide(
                color: item.id == selected ? c.primary : c.borderStrong,
                width: 2,
              ),
            ),
          ),
          child: Align(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              item.label,
              textAlign: TextAlign.center,
              style: t.labelSemiBold.copyWith(
                color: item.id == selected ? c.textPrimary : c.textSecondary,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.zero,
      decoration: BoxDecoration(color: c.card),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Keep labels complete and preserve touch targets when segments do
          // not fit. Use the same controls at every density and text scale.
          final canExpand =
              expand &&
              constraints.hasBoundedWidth &&
              items.isNotEmpty &&
              constraints.maxWidth / items.length >= 44 &&
              (MediaQuery.textScalerOf(context).scale(14) <= 14 ||
                  items.every((item) {
                    final painter = TextPainter(
                      text: TextSpan(text: item.label, style: t.labelSemiBold),
                      textDirection: Directionality.of(context),
                      textScaler: MediaQuery.textScalerOf(context),
                      maxLines: 1,
                    )..layout();
                    final fits =
                        constraints.maxWidth / items.length >=
                        (painter.width + 28).clamp(44.0, double.infinity);
                    painter.dispose();
                    return fits;
                  }));
          if (canExpand) {
            return Row(
              children: [
                for (final item in items) Expanded(child: buildItem(item)),
              ],
            );
          }
          return Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [for (final item in items) buildItem(item)],
          );
        },
      ),
    );
  }
}

/// Inline value masking matching `CntMaskedValue` in `DesignSystem.tsx`.
class CntMaskedValue extends StatelessWidget {
  const CntMaskedValue(
    this.value, {
    super.key,
    this.placeholder = 'R\$ •••••',
    this.style,
    this.maxLines = 1,
    this.overflow = TextOverflow.ellipsis,
  });

  final String value;
  final String placeholder;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    final isMasked = context.select<PrivacyCubit, bool>((c) => c.state);
    final baseStyle = (style ?? const TextStyle()).copyWith(
      fontFeatures: CntTheme.tabular,
    );

    return Text(
      isMasked ? placeholder : value,
      semanticsLabel: isMasked ? 'Valor protegido' : null,
      maxLines: maxLines,
      overflow: overflow,
      style: isMasked
          ? baseStyle.copyWith(
              letterSpacing: 1.2,
              color: context.cnt.textSecondary,
            )
          : baseStyle,
    );
  }
}

/// Quiet inline status label — zero pill boxes (`CntStatusText` in `DesignSystem.tsx`).
class CntStatusText extends StatelessWidget {
  const CntStatusText(this.status, {super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final color = switch (status) {
      'Confirmado' || 'Recebido' || 'Novo' => c.positive,
      'Anunciado' => c.info,
      'Estimado' || 'Parcial' || 'Conflito' => c.warning,
      'Referência' => c.accent,
      _ => c.textSecondary,
    };

    return Text(
      status,
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: color),
    );
  }
}

/// Underline Tabs matching `CntTabs(variant: 'underline')` in `DesignSystem.tsx`.
class CntUnderlineTabs<T> extends StatelessWidget {
  const CntUnderlineTabs({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.wrap = false,
  });

  final List<({T id, String label, int? count})> items;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool wrap;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final buttons = [
      for (final item in items)
        _UnderlineTabButton(
          label: item.label,
          count: item.count,
          isActive: item.id == selected,
          onTap: () => onChanged(item.id),
        ),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        if (!box.hasBoundedWidth) {
          return Row(mainAxisSize: MainAxisSize.min, children: buttons);
        }
        // Reserve enough room for the selected weight before distributing
        // space. Changing the selection must not move a tab to another row.
        double measure(String text, TextStyle style) {
          final painter = TextPainter(
            text: TextSpan(
              text: text,
              style: DefaultTextStyle.of(context).style.merge(style),
            ),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout();
          final width = painter.width.ceilToDouble();
          painter.dispose();
          return width;
        }

        final widths = [
          for (final item in items)
            (28 +
                    measure(item.label, _UnderlineTabButton.labelStyle) +
                    (item.count == null
                        ? 0
                        : 18 +
                              measure(
                                '${item.count}',
                                _UnderlineTabButton.countStyle,
                              )))
                .clamp(44.0, double.infinity)
                .toDouble(),
        ];
        final rows = <Widget>[];
        var start = 0;
        while (start < items.length) {
          var end = start + 1;
          var used = widths[start];
          while (end < items.length && used + widths[end] <= box.maxWidth) {
            used += widths[end++];
          }
          if (!wrap && end < items.length) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: buttons),
            );
          }
          final share = box.maxWidth / (end - start);
          final equal = widths.getRange(start, end).every((w) => w <= share);
          final extra = (box.maxWidth - used) / (end - start);
          rows.add(
            Row(
              children: [
                for (var i = start; i < end; i++)
                  SizedBox(
                    width: equal ? share : widths[i] + extra,
                    child: buttons[i],
                  ),
              ],
            ),
          );
          start = end;
        }
        return Column(mainAxisSize: MainAxisSize.min, children: rows);
      },
    );
  }
}

class _UnderlineTabButton extends StatelessWidget {
  static const labelStyle = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
  );
  static final countStyle = CntTheme.monoNum(
    color: Colors.transparent,
    fontSize: 10,
  );
  const _UnderlineTabButton({
    required this.label,
    required this.count,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final int? count;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;

    return CntPressable(
      onTap: onTap,
      haptic: CntHapticLevel.selection,
      selected: isActive,
      borderRadius: BorderRadius.zero,
      child: AnimatedContainer(
        constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isActive ? c.primary : c.borderStrong,
              width: 2,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: labelStyle.copyWith(
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                  color: isActive ? c.textPrimary : c.textSecondary,
                ),
              ),
            ),
            if (count != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: isActive ? c.primarySoft : c.elevated,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$count',
                  style: countStyle.copyWith(
                    color: isActive ? c.primary : c.textSecondary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Selectable filter chip matching the Obsidian / Editorial surfaces.
class CntFilterChip extends StatelessWidget {
  const CntFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return CntPressable(
      borderRadius: CntRadius.controls,
      haptic: CntHapticLevel.selection,
      onTap: onTap,
      selected: selected,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? c.primarySoft : c.elevated.withValues(alpha: 0.55),
          borderRadius: CntRadius.controls,
          border: Border.all(color: selected ? c.primary : c.borderSubtle),
        ),
        child: Align(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: context.cntText.micro.copyWith(
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? c.primary : c.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Safe-area wrapper for modal bottom sheets on Android (3-button & edge-to-edge)
/// and iOS, ensuring the bottom-most controls are never obscured by OS bars or keyboard.
class CntBottomSheetContainer extends StatelessWidget {
  const CntBottomSheetContainer({
    super.key,
    required this.child,
    this.minBottomPadding = 16,
  });

  final Widget child;
  final double minBottomPadding;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final systemBottom = mq.viewPadding.bottom > mq.padding.bottom
        ? mq.viewPadding.bottom
        : mq.padding.bottom;
    final keyboardBottom = mq.viewInsets.bottom;
    final extraBottom = keyboardBottom > 0
        ? keyboardBottom + 12
        : (systemBottom > 0
              ? systemBottom + minBottomPadding
              : minBottomPadding);

    return Padding(
      padding: EdgeInsets.only(bottom: extraBottom),
      child: child,
    );
  }
}

/// Editorial slim slider control (`2dp` track, compact thumb, no cluttered tick dots,
/// and subtle haptic selection feedback on mobile).
class CntSlider extends StatelessWidget {
  const CntSlider({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.onChangeEnd,
    this.divisions,
    this.activeColor,
  });

  final double value;
  final double min;
  final double max;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;
  final int? divisions;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final accent = activeColor ?? c.primary;

    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        activeTrackColor: accent,
        thumbColor: accent,
        overlayColor: accent.withValues(alpha: 0.14),
      ),
      child: Slider(
        value: value.clamp(min, max),
        min: min,
        max: max,
        divisions: divisions,
        onChanged: onChanged == null
            ? null
            : (next) {
                if ((next - value).abs() > 1e-6) {
                  CntHaptics.selection();
                }
                onChanged!(next);
              },
        onChangeEnd: onChangeEnd,
      ),
    );
  }
}

/// Horizontal row of sibling cards that ALWAYS stretches every card to match
/// the tallest sibling in the row.
///
/// Uses a custom 2-pass [RenderBox] instead of [IntrinsicHeight], so it works
/// seamlessly even when children contain [LayoutBuilder], Syncfusion charts,
/// or [fl_chart] widgets.
class CntEqualHeightRow extends MultiChildRenderObjectWidget {
  const CntEqualHeightRow({
    super.key,
    required super.children,
    this.flexes,
    this.gap = 16,
  });

  final List<int>? flexes;
  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderCntEqualHeightRow(flexes, gap);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) {
    (renderObject as _RenderCntEqualHeightRow)
      ..flexes = flexes
      ..gap = gap;
  }
}

class _CntEqualHeightParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderCntEqualHeightRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _CntEqualHeightParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _CntEqualHeightParentData> {
  _RenderCntEqualHeightRow(this._flexes, this._gap);

  List<int>? _flexes;
  List<int>? get flexes => _flexes;
  set flexes(List<int>? value) {
    if (_flexes == value) return;
    _flexes = value;
    markNeedsLayout();
  }

  double _gap;
  double get gap => _gap;
  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _CntEqualHeightParentData) {
      child.parentData = _CntEqualHeightParentData();
    }
  }

  @override
  void performLayout() {
    final count = childCount;
    if (count == 0) {
      size = constraints.smallest;
      return;
    }

    final totalWidth = constraints.maxWidth.isFinite
        ? constraints.maxWidth
        : constraints.minWidth;
    final totalGap = _gap * (count - 1);
    final availableWidth = (totalWidth - totalGap).clamp(0.0, double.infinity);

    final weights = <int>[
      for (var i = 0; i < count; i++)
        (_flexes != null && i < _flexes!.length && _flexes![i] > 0)
            ? _flexes![i]
            : 1,
    ];
    final totalWeight = weights.fold<int>(0, (a, b) => a + b);

    // Pass 1: layout each child at its allocated width to measure natural height.
    final widths = <double>[];
    double maxHeight = 0;
    var child = firstChild;
    var index = 0;
    while (child != null) {
      final w = totalWeight > 0
          ? availableWidth * (weights[index] / totalWeight)
          : availableWidth / count;
      widths.add(w);
      child.layout(
        BoxConstraints(
          minWidth: w,
          maxWidth: w,
          minHeight: 0,
          maxHeight: constraints.maxHeight,
        ),
        parentUsesSize: true,
      );
      if (child.size.height > maxHeight) {
        maxHeight = child.size.height;
      }
      child = childAfter(child);
      index++;
    }

    // Pass 2: stretch shorter siblings to match maxHeight and position all children.
    double dx = 0;
    child = firstChild;
    index = 0;
    while (child != null) {
      final w = widths[index];
      if ((child.size.height - maxHeight).abs() > 0.5) {
        child.layout(
          BoxConstraints.tightFor(width: w, height: maxHeight),
          parentUsesSize: true,
        );
      }
      final parentData = child.parentData! as _CntEqualHeightParentData;
      parentData.offset = Offset(dx, 0);
      dx += w + _gap;
      child = childAfter(child);
      index++;
    }

    size = constraints.constrain(Size(totalWidth, maxHeight));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    defaultPaint(context, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return defaultHitTestChildren(result, position: position);
  }
}

/// A single route keeps the draft and scroll position when the window changes
/// size. Compact windows get a draggable sheet, larger windows a right panel.
Future<T?> showCntAdaptivePanel<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String closeLabel = 'Fechar painel',
  double width = AppLayoutTokens.drawerMinWidth,
  bool useRootNavigator = true,
}) {
  final contentKey = GlobalKey();
  return showGeneralDialog<T>(
    context: context,
    useRootNavigator: useRootNavigator,
    barrierDismissible: true,
    barrierLabel: closeLabel,
    barrierColor: Colors.black.withValues(alpha: .55),
    transitionDuration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220),
    pageBuilder: (ctx, _, _) {
      final mq = MediaQuery.of(ctx);
      final mobile = mq.size.width < AppLayoutTokens.tabletMinWidth;
      final content = Material(
        key: contentKey,
        color: Colors.transparent,
        child: CntLoadingHost(child: Builder(builder: builder)),
      );
      return SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
          child: Align(
            alignment: mobile ? Alignment.bottomCenter : Alignment.centerRight,
            child: mobile
                ? FractionallySizedBox(
                    heightFactor: .90,
                    widthFactor: 1,
                    child: _CntMobilePanel(child: content),
                  )
                : SizedBox(
                    key: const ValueKey('cnt-detail-drawer'),
                    width: AppLayoutTokens.drawerWidth(
                      mq.size.width,
                      minimum: width,
                    ),
                    height: double.infinity,
                    child: content,
                  ),
          ),
        ),
      );
    },
    transitionBuilder: (ctx, animation, _, child) {
      final mobile =
          MediaQuery.sizeOf(ctx).width < AppLayoutTokens.tabletMinWidth;
      return SlideTransition(
        position: Tween<Offset>(
          begin: mobile ? const Offset(0, 1) : const Offset(1, 0),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeOutCubic)).animate(animation),
        child: child,
      );
    },
  );
}

class _CntMobilePanel extends StatefulWidget {
  const _CntMobilePanel({required this.child});
  final Widget child;
  @override
  State<_CntMobilePanel> createState() => _CntMobilePanelState();
}

class _CntMobilePanelState extends State<_CntMobilePanel>
    with SingleTickerProviderStateMixin {
  late final _drag = BottomSheet.createAnimationController(this)..value = 1;

  @override
  void dispose() {
    _drag.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SlideTransition(
    position: Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(_drag),
    child: BottomSheet(
      animationController: _drag,
      backgroundColor: Colors.transparent,
      elevation: 0,
      constraints: const BoxConstraints.expand(),
      onClosing: () {
        if (ModalRoute.of(context)?.isCurrent == true) {
          Navigator.of(context).pop();
        }
      },
      builder: (_) => widget.child,
    ),
  );
}

Future<T?> showCntRightDrawer<T>({
  required BuildContext context,
  required String title,
  String? subtitle,
  required Widget body,
  Widget? footer,
  double width = AppLayoutTokens.drawerMinWidth,
  bool scrollBody = true,
  bool useRootNavigator = true,
  String closeLabel = 'Fechar painel',
}) {
  Widget buildContent(BuildContext sheetCtx) {
    final c = sheetCtx.cnt;
    final t = sheetCtx.cntText;
    final mq = MediaQuery.of(sheetCtx);
    final mobile = mq.size.width < AppLayoutTokens.tabletMinWidth;
    final bottomInset = mobile
        ? (mq.viewPadding.bottom > mq.padding.bottom
              ? mq.viewPadding.bottom
              : mq.padding.bottom)
        : 0.0;

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: mobile
            ? const BorderRadius.vertical(
                top: Radius.circular(CntRadius.overlay),
              )
            : const BorderRadius.horizontal(
                left: Radius.circular(CntRadius.overlay),
              ),
        border: Border.all(color: c.borderSubtle, width: 1),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: (mq.size.height - mq.viewInsets.bottom) * .3,
                    ),
                    child: SingleChildScrollView(
                      primary: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(title, style: t.pageTitle),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: 3),
                            Text(
                              subtitle,
                              style: t.label.copyWith(height: 1.35),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: closeLabel,
                  onPressed: () => Navigator.of(sheetCtx).pop(),
                  icon: Icon(LucideIcons.x, size: 18, color: c.textSecondary),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: c.borderSubtle),
          Expanded(
            child: scrollBody
                ? SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      20,
                      20,
                      footer == null ? 24 + bottomInset : 20,
                    ),
                    child: body,
                  )
                : Padding(
                    padding: EdgeInsets.fromLTRB(
                      12,
                      12,
                      12,
                      footer == null ? 16 + bottomInset : 12,
                    ),
                    child: body,
                  ),
          ),
          if (footer != null) ...[
            Divider(height: 1, color: c.borderSubtle),
            Padding(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 16 + bottomInset),
              child: footer,
            ),
          ],
        ],
      ),
    );
  }

  return showCntAdaptivePanel<T>(
    context: context,
    builder: buildContent,
    width: width,
    closeLabel: closeLabel,
    useRootNavigator: useRootNavigator,
  );
}

/// Keyboard equivalent of system back for non-dismissible modal barriers.
/// maybePop preserves PopScope guards during writes and nested confirmations.
class CntModalEscape extends StatelessWidget {
  const CntModalEscape({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      const SingleActivator(LogicalKeyboardKey.escape): () {
        if (ModalRoute.of(context)?.isCurrent == true) {
          Navigator.of(context).maybePop();
        }
      },
    },
    child: child,
  );
}
