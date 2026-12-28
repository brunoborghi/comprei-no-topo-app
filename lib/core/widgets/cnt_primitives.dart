import 'dart:ui' show PointerDeviceKind;

import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_disclosure.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_menu.dart';
import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show HapticFeedback, LogicalKeyboardKey;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

part 'cnt_tabs.dart';
part 'cnt_fields.dart';
part 'cnt_slider.dart';
part 'cnt_chips.dart';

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
    this.borderRadius = CntRadius.panels,
    this.haptic = CntHapticLevel.light,
    this.focusNode,
    this.focusColor,
    this.focusInset,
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

  /// Anel de foco por dentro, para alvos que encostam na borda de um recorte.
  /// Sem valor, vale para alvos de cantos retos.
  final bool? focusInset;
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
  bool _hovered = false;

  void _setPressed(bool next) {
    if (_pressed == next || !mounted) return;
    setState(() => _pressed = next);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final active = widget.enabled && widget.onTap != null;
    final c = context.cnt;
    // Opaque children (chips, tiles and table rows) would mask an InkWell
    // highlight. Paint it once, above the child, within the same clipped area.
    final tint = !active || (!_pressed && !_hovered)
        ? null
        : _pressed
        ? c.pressed
        : c.hover;

    return Semantics(
      enabled: active,
      selected: widget.selected,
      child: AnimatedScale(
        scale: (_pressed && active && !reduceMotion)
            ? widget.pressedScale
            : 1.0,
        duration: CntMotion.of(context).fast,
        curve: CntMotion.standard,
        child: CntFocusRing(
          focused: _focused && active,
          color: widget.focusColor,
          borderRadius: widget.borderRadius,
          inset: widget.focusInset ?? widget.borderRadius == BorderRadius.zero,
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
                onHover: (hovered) {
                  if (mounted && _hovered != hovered) {
                    setState(() => _hovered = hovered);
                  }
                },
                onFocusChange: (focused) {
                  if (mounted && _focused != focused) {
                    setState(() => _focused = focused);
                  }
                },
                borderRadius: widget.borderRadius,
                splashFactory: NoSplash.splashFactory,
                splashColor: Colors.transparent,
                hoverColor: Colors.transparent,
                highlightColor: Colors.transparent,
                focusColor: Colors.transparent,
                mouseCursor: active ? widget.cursor : SystemMouseCursors.basic,
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    color: tint,
                    borderRadius: widget.borderRadius,
                    border: _hovered && active && c.highContrast
                        ? Border.all(color: widget.focusColor ?? c.focus)
                        : null,
                  ),
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Alvo de 44 px para um controle de desenho menor. [builder] recebe os estados
/// e desenha o próprio véu e o próprio anel de foco.
class CntTapTarget extends StatefulWidget {
  const CntTapTarget({
    super.key,
    required this.onTap,
    required this.builder,
    this.focusNode,
    this.haptic = CntHapticLevel.selection,
    this.alignment = Alignment.center,
  });

  /// Nulo desabilita e tira da ordem de foco.
  final VoidCallback? onTap;
  final Widget Function(BuildContext context, Set<WidgetState> states) builder;
  final FocusNode? focusNode;
  final CntHapticLevel haptic;
  final Alignment alignment;

  @override
  State<CntTapTarget> createState() => _CntTapTargetState();
}

class _CntTapTargetState extends State<CntTapTarget> {
  final _states = <WidgetState>{};

  void _set(WidgetState state, bool on) {
    if (mounted && _states.contains(state) != on) {
      setState(() => on ? _states.add(state) : _states.remove(state));
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        focusNode: widget.focusNode,
        canRequestFocus: enabled,
        onTap: !enabled
            ? null
            : () {
                CntHaptics.trigger(widget.haptic);
                widget.onTap!();
              },
        onHover: (on) => _set(WidgetState.hovered, on),
        onHighlightChanged: (on) => _set(WidgetState.pressed, on),
        onFocusChange: (on) => _set(WidgetState.focused, on),
        splashFactory: NoSplash.splashFactory,
        hoverColor: Colors.transparent,
        focusColor: Colors.transparent,
        highlightColor: Colors.transparent,
        mouseCursor: enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: CntSize.touch,
            minHeight: CntSize.touch,
          ),
          child: Align(
            alignment: widget.alignment,
            widthFactor: 1,
            heightFactor: 1,
            child: enabled
                ? widget.builder(context, _states)
                : Opacity(
                    opacity: CntOpacity.disabled,
                    child: widget.builder(context, const {}),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Startup plays once. The shell loops the same artwork only while busy.
class CntBrandMark extends StatelessWidget {
  const CntBrandMark({
    super.key,
    this.size = 28,
    this.animate = false,
    this.loop = false,
  });

  final double size;
  final bool animate;
  final bool loop;

  @override
  Widget build(BuildContext context) {
    final play =
        (animate || loop) &&
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled;
    return RepaintBoundary(
      child: SizedBox.square(
        dimension: size,
        child: play
            ? _BrandMotion(key: ValueKey(loop), loop: loop)
            : const CustomPaint(painter: _CntBrandMarkPainter()),
      ),
    );
  }
}

class _BrandMotion extends StatefulWidget {
  const _BrandMotion({super.key, required this.loop});
  final bool loop;

  @override
  State<_BrandMotion> createState() => _BrandMotionState();
}

class _BrandMotionState extends State<_BrandMotion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
      upperBound: 36,
    );
    if (widget.loop) {
      _controller.repeat();
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _CntBrandMarkPainter(animation: _controller, loop: widget.loop),
  );
}

/// Circular authenticated user avatar displaying the Google profile photo
/// when available, with graceful fallback to user initials.
/// Foto da conta, iniciais ou ícone, em círculo.
class CntUserAvatar extends StatelessWidget {
  const CntUserAvatar({
    super.key,
    required this.initials,
    this.photoUrl,
    this.size = CntSize.avatarMd,
  });

  final String initials;
  final String? photoUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final uri = Uri.tryParse(photoUrl?.trim() ?? '');
    final hasValidPhoto =
        uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
    final letters = initials.trim();

    final fallback = Padding(
      padding: EdgeInsets.all(size * .13),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: letters.isEmpty
            ? Icon(LucideIcons.userRound, size: size * .5, color: c.accent)
            : Text(
                letters,
                maxLines: 1,
                style: t.labelStrong.copyWith(color: c.accent),
              ),
      ),
    );

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        // Keep initials legible on both the graphite rail and the account card.
        color: Color.alphaBlend(c.primarySoft, c.card),
        border: Border.all(color: c.highContrast ? c.focus : c.borderFaint),
      ),
      child: ClipOval(
        child: hasValidPhoto
            ? Image.network(
                uri.toString(),
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => fallback,
                frameBuilder: (context, child, frame, _) =>
                    frame == null ? fallback : child,
              )
            : fallback,
      ),
    );
  }
}

class _CntBrandMarkPainter extends CustomPainter {
  const _CntBrandMarkPainter({this.animation, this.loop = false})
    : super(repaint: animation);

  // abertura.json, 30 fps. Match the SVG timeline in web/index.html.
  final Animation<double>? animation;
  final bool loop;
  double get frame => animation?.value ?? 36;
  static const _ease = Cubic(.32, 0, .35, 1);

  double _progress(double start, double end) =>
      _ease.transform(((frame - start) / (end - start)).clamp(0.0, 1.0));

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

    final mountain = Path()
      ..moveTo(7 * sx, 22.5 * sy)
      ..lineTo(13.8 * sx, 11.5 * sy)
      ..lineTo(18.4 * sx, 18 * sy)
      ..lineTo(21.5 * sx, 13.5 * sy)
      ..lineTo(25 * sx, 22.5 * sy);

    // Fade just the artwork over the last five frames to soften the restart.
    final opacity = loop ? 1 - _progress(31, 36) : 1.0;
    // Fill implicitly closes the path. Keep the baseline out of the stroke.
    if (frame > 13) {
      canvas.drawPath(
        mountain,
        Paint()
          ..color = Colors.white.withValues(
            alpha: .2 * opacity * _progress(13, 24),
          ),
      );
    }
    if (frame <= 0 || size.isEmpty) return;
    var line = mountain;
    if (frame < 22) {
      final metric = mountain.computeMetrics().first;
      line = metric.extractPath(0, metric.length * _progress(0, 22));
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = Colors.white.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.1 * sx
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    if (frame > 17) {
      final radius = frame < 23
          ? 2.45 * _progress(17, 23)
          : 2.45 - .35 * _progress(23, 28);
      canvas.drawCircle(
        Offset(13.8 * sx, 11.5 * sy),
        radius * sx,
        Paint()..color = CntColors.brandPeakDot.withValues(alpha: opacity),
      );
    }
  }

  @override
  bool shouldRepaint(_CntBrandMarkPainter oldDelegate) =>
      animation != oldDelegate.animation || loop != oldDelegate.loop;
}

/// Seção de uma tela: título, apoio, ações, conteúdo e rodapé.
class CntSectionCard extends StatelessWidget {
  const CntSectionCard({
    super.key,
    this.title,
    this.subtitle,
    this.count,
    this.action,
    required this.child,
    this.footer,
    this.padding,
    this.loadingPlaceholder,
    this.embedded = false,
    this.collapsible = false,
    this.initiallyExpanded = true,
    this.rememberAs,
  }) : assert(!collapsible || title != null);

  /// Só o cabeçalho e o conteúdo, sobre uma superfície que já existe.
  final bool embedded;
  final String? title;
  final String? subtitle;

  /// Quantos itens a seção tem, junto do título.
  final int? count;

  /// No máximo duas ações à vista. As demais ficam em `CntActionMenu`.
  final Widget? action;
  final Widget child;

  /// "Ver todos" ou o total, depois de um divisor.
  final Widget? footer;
  final Widget? loadingPlaceholder;
  final EdgeInsetsGeometry? padding;

  /// O cabeçalho abre e fecha o conteúdo.
  final bool collapsible, initiallyExpanded;

  /// Nome com que o estado de [collapsible] fica guardado na página.
  final String? rememberAs;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final width = MediaQuery.sizeOf(context).width;
    final density = context.cntDensity;
    Widget body = child;
    if (loadingPlaceholder case final placeholder?) {
      body = CntAreaSkeleton.custom(
        label: title == null ? 'Carregando' : 'Carregando $title',
        child: placeholder,
      );
    }
    if (footer case final footer?) {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          body,
          SizedBox(height: density.titleGap),
          const CntDivider(),
          const SizedBox(height: CntSpace.x3),
          footer,
        ],
      );
    }
    Widget surface(Widget content) => embedded
        ? content
        : CntCardSurface(
            padding:
                padding ??
                EdgeInsets.all(width < 640 ? CntSpace.x4 : density.cardPadding),
            child: content,
          );
    if (collapsible) {
      return surface(
        CntDisclosure(
          title: title!,
          subtitle: subtitle,
          count: count,
          action: action,
          heading: true,
          initiallyExpanded: initiallyExpanded,
          rememberAs: rememberAs,
          child: body,
        ),
      );
    }

    final heading = title == null
        ? null
        : Semantics(header: true, child: Text(title!, style: t.sectionTitle));
    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CntSpace.x1,
      children: [
        if (heading != null)
          count == null
              ? heading
              : Wrap(
                  spacing: CntSpace.x2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [heading, CntCount(count!)],
                ),
        if (subtitle != null) Text(subtitle!, style: t.caption),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final stackHeader =
            (width < 768 ||
                constraints.maxWidth < 840 ||
                MediaQuery.textScalerOf(context).scale(14) > 18) &&
            action != null;

        return surface(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (title != null || subtitle != null || action != null) ...[
                if (stackHeader) ...[
                  if (title != null || subtitle != null) ...[
                    titleBlock,
                    const SizedBox(height: CntSpace.x3),
                  ],
                  action!,
                ] else
                  Row(
                    spacing: CntSpace.x3,
                    children: [
                      Expanded(child: titleBlock),
                      if (action != null)
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: constraints.maxWidth * .56,
                          ),
                          child: action!,
                        ),
                    ],
                  ),
                SizedBox(height: density.titleGap),
              ],
              body,
            ],
          ),
        );
      },
    );
  }
}

/// Texto da carteira que some com os valores ocultos. A máscara tem sempre
/// cinco pontos e a mesma largura num estilo. Para um valor em dinheiro que é o
/// dado principal, use `CntAmount`.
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

  /// Texto da máscara. Cada grupo de pontos vira cinco.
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
    // Without a line limit an ellipsis would still cut at the first line.
    final cut = maxLines == null && overflow == TextOverflow.ellipsis
        ? null
        : overflow;

    return MaskReveal(
      masked: isMasked,
      child: isMasked
          ? Text.rich(
              maskedSpan(
                placeholder,
                DefaultTextStyle.of(context).style
                    .merge(baseStyle)
                    .copyWith(color: context.cnt.textSecondary),
              ),
              semanticsLabel: maskedValueLabel,
              maxLines: maxLines,
              overflow: cut,
            )
          : Text(value, maxLines: maxLines, overflow: cut, style: baseStyle),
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
  double? maxWidth,
  bool useRootNavigator = true,
}) {
  final contentKey = GlobalKey();
  return showGeneralDialog<T>(
    context: context,
    useRootNavigator: useRootNavigator,
    barrierDismissible: true,
    barrierLabel: closeLabel,
    barrierColor: Colors.black.withValues(
      alpha: context.cnt.isDarkPalette ? .58 : .36,
    ),
    transitionDuration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220),
    pageBuilder: (ctx, _, _) {
      final mq = MediaQuery.of(ctx);
      final mobile = mq.size.width < AppLayoutTokens.tabletMinWidth;
      final content = Material(
        key: contentKey,
        color: Colors.transparent,
        child: CntModalEscape(
          child: CntLoadingHost(child: Builder(builder: builder)),
        ),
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
                    ).clamp(0.0, maxWidth ?? double.infinity).toDouble(),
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

  Future<void> _dismiss() async {
    final route = ModalRoute.of(context);
    if (route?.isCurrent != true) return;
    // A PopScope may veto the drag or open a discard confirmation. Keep the
    // sheet in view until the route is actually dismissed.
    await Navigator.of(context).maybePop();
    if (mounted && route!.isActive) _drag.forward();
  }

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
      showDragHandle: false,
      constraints: const BoxConstraints.expand(),
      onClosing: _dismiss,
      builder: (context) => Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          Positioned(
            top: 7,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: context.cnt.highContrast
                        ? context.cnt.textSecondary
                        : context.cnt.borderStrong,
                    borderRadius: CntRadius.smallCorners,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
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
  double? maxWidth,
  bool scrollBody = true,
  bool useRootNavigator = true,
  String closeLabel = 'Fechar painel',
  bool useCardSurface = false,
}) {
  Widget buildContent(BuildContext sheetCtx) {
    final c = sheetCtx.cnt;
    final t = sheetCtx.cntText;
    final mq = MediaQuery.of(sheetCtx);
    final mobile = mq.size.width < AppLayoutTokens.tabletMinWidth;
    final bottomInset = mq.viewInsets.bottom == 0 ? mq.viewPadding.bottom : 0.0;
    final edge = c.highContrast ? c.borderStrong : c.borderSubtle;
    final surface = useCardSurface ? c.card : c.surface;
    final chrome = useCardSurface ? c.surface : c.card;
    final inset = scrollBody ? (mobile ? 16.0 : 20.0) : 12.0;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: mobile
            ? CntRadius.sheets
            : const BorderRadius.horizontal(
                left: Radius.circular(CntRadius.overlay),
              ),
        border: Border.all(color: edge),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          // Keep the close action and the form reachable with the keyboard
          // open, even if the title or footer wraps at larger text scales.
          final short = box.maxHeight < 340;
          final compact = short || context.cntDensity.compact;
          final gap = compact ? 8.0 : 16.0;
          final bodyPadding = EdgeInsets.fromLTRB(
            inset,
            short ? 8 : inset,
            inset,
            inset + (footer == null ? 4 + bottomInset : 0),
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Material(
                color: chrome,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    inset,
                    mobile ? (short ? 12 : 20) : gap,
                    12,
                    gap,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: box.maxHeight * .30,
                          ),
                          child: SingleChildScrollView(
                            primary: false,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Semantics(
                                  header: true,
                                  namesRoute: true,
                                  child: Text(
                                    title,
                                    style: compact
                                        ? t.sectionTitle
                                        : t.pageTitle,
                                  ),
                                ),
                                if (subtitle != null &&
                                    subtitle.trim().isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    subtitle,
                                    style: t.label.copyWith(
                                      height: 1.4,
                                      fontFeatures: CntTheme.tabular,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      IconButton(
                        tooltip: closeLabel,
                        onPressed: () => Navigator.of(sheetCtx).maybePop(),
                        style: ButtonStyle(
                          backgroundColor: WidgetStatePropertyAll(surface),
                          side: WidgetStateProperty.resolveWith((states) {
                            if (states.contains(WidgetState.focused)) {
                              return BorderSide(color: c.focus, width: 2);
                            }
                            return BorderSide(
                              color: states.contains(WidgetState.hovered)
                                  ? c.primary
                                  : edge,
                            );
                          }),
                        ),
                        icon: const Icon(LucideIcons.x, size: 18),
                      ),
                    ],
                  ),
                ),
              ),
              Divider(height: 1, color: edge),
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: scrollBody
                      ? SingleChildScrollView(padding: bodyPadding, child: body)
                      : Padding(padding: bodyPadding, child: body),
                ),
              ),
              if (footer != null) ...[
                Divider(height: 1, color: edge),
                Material(
                  color: chrome,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: box.maxHeight * .36),
                    child: SingleChildScrollView(
                      primary: false,
                      padding: EdgeInsets.fromLTRB(
                        inset,
                        compact ? 8 : 12,
                        inset,
                        gap + bottomInset,
                      ),
                      child: footer,
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  return showCntAdaptivePanel<T>(
    context: context,
    builder: buildContent,
    width: width,
    maxWidth: maxWidth,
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
