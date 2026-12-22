import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show HapticFeedback;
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
    this.pressedScale = 0.985,
    this.enabled = true,
    this.cursor = SystemMouseCursors.click,
  });

  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;
  final CntHapticLevel haptic;
  final double pressedScale;
  final bool enabled;
  final MouseCursor cursor;

  @override
  State<CntPressable> createState() => _CntPressableState();
}

class _CntPressableState extends State<CntPressable> {
  bool _pressed = false;

  void _setPressed(bool next) {
    if (_pressed == next || !mounted) return;
    setState(() => _pressed = next);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final active = widget.enabled && widget.onTap != null;
    final c = context.cnt;

    return AnimatedScale(
      scale: (_pressed && active && !reduceMotion) ? widget.pressedScale : 1.0,
      duration:
          reduceMotion ? Duration.zero : const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      child: ClipRRect(
        borderRadius: widget.borderRadius,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: active
                ? () {
                    CntHaptics.trigger(widget.haptic);
                    widget.onTap?.call();
                  }
                : null,
            onHighlightChanged: _setPressed,
            borderRadius: widget.borderRadius,
            splashFactory: NoSplash.splashFactory,
            splashColor: Colors.transparent,
            hoverColor: c.primary.withValues(alpha: 0.05),
            highlightColor: c.primary.withValues(alpha: 0.06),
            mouseCursor: active ? widget.cursor : SystemMouseCursors.basic,
            child: widget.child,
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
        : (_hasFocus ? c.primaryButtonBg : c.borderSubtle);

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
            if (widget.hint != null) Text(widget.hint!, style: t.micro),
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
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: borderColor,
                width: _hasFocus ? 1.5 : 1.0,
              ),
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
          Text(widget.errorText!, style: t.micro.copyWith(color: c.negative)),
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
    final hasValidPhoto = trimmedUrl != null &&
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
        border: Border.all(
          color: c.primary.withValues(alpha: 0.35),
          width: 1,
        ),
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
  });

  final String? title;
  final String? subtitle;
  final Widget? action;
  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final width = MediaQuery.sizeOf(context).width;
    final isCompactPadding = width < 640;

    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Text(
            title!,
            style: t.sectionTitle,
          ),
        if (subtitle != null) ...[
          const SizedBox(height: 3),
          Text(
            subtitle!,
            style: t.label.copyWith(height: 1.4),
          ),
        ],
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final stackHeader =
            (width < 768 || constraints.maxWidth < 560) && action != null;

        return Container(
          padding: padding ?? EdgeInsets.all(isCompactPadding ? 16 : 24),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(18),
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
                        action!,
                      ],
                    ],
                  ),
                SizedBox(height: isCompactPadding ? 16 : 20),
              ],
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
        borderRadius: BorderRadius.circular(7),
        haptic: CntHapticLevel.selection,
        onTap: () => onChanged(item.id),
        child: AnimatedContainer(
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          constraints: const BoxConstraints(minHeight: 34),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: item.id == selected ? c.card : Colors.transparent,
            borderRadius: BorderRadius.circular(7),
          ),
          child: Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.labelSemiBold.copyWith(
              color: item.id == selected ? c.textPrimary : c.textSecondary,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.elevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.borderSubtle),
      ),
      child: expand
          ? Row(
              children: [
                for (final item in items) Expanded(child: buildItem(item)),
              ],
            )
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [for (final item in items) buildItem(item)],
              ),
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
      maxLines: maxLines,
      overflow: overflow,
      style: isMasked
          ? baseStyle.copyWith(
              letterSpacing: 1.2,
              color: (baseStyle.color ?? context.cnt.textPrimary)
                  .withValues(alpha: 0.75),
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
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: color,
      ),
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
    final c = context.cnt;

    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.borderSubtle, width: 1)),
      ),
      child: wrap
          ? Wrap(
              children: [
                for (final item in items)
                  _UnderlineTabButton(
                    label: item.label,
                    count: item.count,
                    isActive: item.id == selected,
                    onTap: () => onChanged(item.id),
                  ),
              ],
            )
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final item in items)
                    _UnderlineTabButton(
                      label: item.label,
                      count: item.count,
                      isActive: item.id == selected,
                      onTap: () => onChanged(item.id),
                    ),
                ],
              ),
            ),
    );
  }
}

class _UnderlineTabButton extends StatelessWidget {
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
      borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isActive ? c.primary : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive ? c.textPrimary : c.textSecondary,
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
                  style: CntTheme.monoNum(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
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
      borderRadius: BorderRadius.circular(8),
      haptic: CntHapticLevel.selection,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? c.primarySoft : c.elevated.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? c.primary : c.borderSubtle,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? c.primary : c.textSecondary,
          ),
        ),
      ),
    );
  }
}

/// Active filter chip descriptor for [CntFilterBar].
class CntActiveFilterChip {
  const CntActiveFilterChip({
    required this.id,
    required this.label,
    required this.onRemove,
  });

  final String id;
  final String label;
  final VoidCallback onRemove;
}

/// Filter bar matching `CntFilterBar` in `DesignSystem.tsx`:
/// search input + collapsible filter panel + removable active chips.
class CntFilterBar extends StatefulWidget {
  const CntFilterBar({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
    this.searchPlaceholder = 'Buscar...',
    this.chips = const [],
    this.onClearAll,
    this.panelTitle,
    this.panelContent,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final String searchPlaceholder;
  final List<CntActiveFilterChip> chips;
  final VoidCallback? onClearAll;
  final String? panelTitle;
  final Widget? panelContent;

  @override
  State<CntFilterBar> createState() => _CntFilterBarState();
}

class _CntFilterBarState extends State<CntFilterBar> {
  bool _panelOpen = false;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final hasPanel = widget.panelContent != null;
    final hasActiveFilters =
        widget.chips.isNotEmpty || widget.searchController.text.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: widget.searchController,
                onChanged: widget.onSearchChanged,
                style: TextStyle(fontSize: 13, color: c.textPrimary),
                decoration: InputDecoration(
                  hintText: widget.searchPlaceholder,
                  hintStyle: TextStyle(fontSize: 12, color: c.textSecondary),
                  prefixIcon: Icon(
                    LucideIcons.search,
                    size: 16,
                    color: c.textSecondary,
                  ),
                  suffixIcon: widget.searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            LucideIcons.x,
                            size: 14,
                            color: c.textSecondary,
                          ),
                          onPressed: () {
                            widget.searchController.clear();
                            widget.onSearchChanged('');
                          },
                        )
                      : null,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  filled: true,
                  fillColor: c.elevated.withValues(alpha: 0.65),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: c.borderSubtle),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: c.borderSubtle),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: c.primary),
                  ),
                ),
              ),
            ),
            if (hasPanel) ...[
              const SizedBox(width: 8),
              CntPressable(
                borderRadius: BorderRadius.circular(10),
                haptic: CntHapticLevel.selection,
                onTap: () => setState(() => _panelOpen = !_panelOpen),
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 11),
                  decoration: BoxDecoration(
                    color: _panelOpen || widget.chips.isNotEmpty
                        ? c.primarySoft
                        : c.elevated.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _panelOpen || widget.chips.isNotEmpty
                          ? c.primary.withValues(alpha: 0.45)
                          : c.borderSubtle,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        LucideIcons.slidersHorizontal,
                        size: 15,
                        color: _panelOpen || widget.chips.isNotEmpty
                            ? c.primary
                            : c.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Filtros',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _panelOpen || widget.chips.isNotEmpty
                              ? c.primary
                              : c.textPrimary,
                        ),
                      ),
                      if (widget.chips.isNotEmpty) ...[
                        const SizedBox(width: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: c.primary,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${widget.chips.length}',
                            style: CntTheme.monoNum(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        if (_panelOpen && hasPanel) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.elevated.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.borderStrong),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.panelTitle != null) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.panelTitle!,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                      CntPressable(
                        borderRadius: BorderRadius.circular(6),
                        haptic: CntHapticLevel.light,
                        onTap: () => setState(() => _panelOpen = false),
                        child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: Icon(
                            LucideIcons.x,
                            size: 15,
                            color: c.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
                widget.panelContent!,
              ],
            ),
          ),
        ],
        if (widget.chips.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final chip in widget.chips)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: c.primarySoft,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: c.primary.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        chip.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: c.primary,
                        ),
                      ),
                      const SizedBox(width: 5),
                      CntPressable(
                        borderRadius: BorderRadius.circular(4),
                        haptic: CntHapticLevel.selection,
                        onTap: chip.onRemove,
                        child: Icon(
                          LucideIcons.x,
                          size: 12,
                          color: c.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              if (hasActiveFilters && widget.onClearAll != null)
                CntPressable(
                  borderRadius: BorderRadius.circular(6),
                  haptic: CntHapticLevel.selection,
                  onTap: widget.onClearAll,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    child: Text(
                      'Limpar',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: c.textSecondary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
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
        : (systemBottom > 0 ? systemBottom + minBottomPadding : minBottomPadding);

    return Padding(
      padding: EdgeInsets.only(bottom: extraBottom),
      child: child,
    );
  }
}

/// Editorial slim slider control (`3px` track, compact thumb, no cluttered tick dots,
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
        trackHeight: 3,
        activeTrackColor: accent,
        inactiveTrackColor: c.borderStrong.withValues(alpha: 0.65),
        thumbColor: accent,
        overlayColor: accent.withValues(alpha: 0.14),
        thumbShape: const RoundSliderThumbShape(
          enabledThumbRadius: 7,
          elevation: 1,
          pressedElevation: 2,
        ),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
        tickMarkShape: SliderTickMarkShape.noTickMark,
        trackShape: const RoundedRectSliderTrackShape(),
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

/// Unified Right-Side Drawer (`460px` on Desktop/Tablet, `24px` BottomSheet on Mobile)
/// matching `CntDetailOverlay` & `ControlSheet` in `DesignSystem.tsx` and
/// `openspec/antigravity/reference/cnt_design_system.dart`.
Future<T?> showCntRightDrawer<T>({
  required BuildContext context,
  required String title,
  String? subtitle,
  required Widget body,
  Widget? footer,
  double width = 460,
  bool scrollBody = true,
}) {
  final isMobile = MediaQuery.sizeOf(context).width < 768;

  Widget buildContent(BuildContext sheetCtx) {
    final c = sheetCtx.cnt;
    final t = sheetCtx.cntText;
    final mq = MediaQuery.of(sheetCtx);
    final bottomInset = isMobile
        ? (mq.viewPadding.bottom > mq.padding.bottom
            ? mq.viewPadding.bottom
            : mq.padding.bottom)
        : 0.0;

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: isMobile
            ? const BorderRadius.vertical(top: Radius.circular(24))
            : const BorderRadius.horizontal(left: Radius.circular(20)),
        border: Border.all(color: c.borderSubtle, width: 1),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 12, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: t.pageTitle),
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
                IconButton(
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

  if (isMobile) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => FractionallySizedBox(
        heightFactor: 0.90,
        child: buildContent(sheetCtx),
      ),
    );
  }

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Fechar painel',
    barrierColor: Colors.black.withValues(alpha: 0.55),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (dialogCtx, _, _) => Align(
      alignment: Alignment.centerRight,
      child: Material(
        color: Colors.transparent,
        child: SizedBox(
          width: width,
          height: double.infinity,
          child: buildContent(dialogCtx),
        ),
      ),
    ),
    transitionBuilder: (_, anim, _, child) {
      final offset = Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic));
      return SlideTransition(position: offset, child: child);
    },
  );
}
