import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_disclosure.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_menu.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_sliding_mark.dart';
import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:flutter/foundation.dart'
    show ValueListenable, kIsWeb, precisionErrorTolerance;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart'
    show HapticFeedback, KeyEvent, KeyUpEvent, LogicalKeyboardKey;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

part 'cnt_tabs.dart';
part 'cnt_fields.dart';
part 'cnt_slider.dart';
part 'cnt_chips.dart';
part 'cnt_layers.dart';

/// Centralized Haptic Touch Engine (Safe no-op on Web; native Taptic Engine / Vibration on iOS & Android).
enum CntHapticLevel { none, selection, light, medium, heavy }

/// Vibração do aparelho, sem efeito na Web:
/// - `selection`: trocar de aba, chip, ponto ou passo, e abrir linha ou card.
/// - `light`: tocar um botão.
/// - `medium`: uma ação foi concluída. O aviso de sucesso já vibra.
/// - `heavy`: erro que bloqueia ou confirmação destrutiva. O aviso de erro, o
///   campo recusado e o botão de perigo já vibram.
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
    this.haptic = CntHapticLevel.selection,
    this.focusNode,
    this.focusColor,
    this.focusInset,
    this.pressedScale = 0.985,
    this.enabled = true,
    this.cursor = SystemMouseCursors.click,
    this.selected,
  });

  final Widget child;

  /// Nulo, a área não responde e mantém a aparência: é só conteúdo.
  final VoidCallback? onTap;
  final BorderRadius borderRadius;
  final CntHapticLevel haptic;
  final FocusNode? focusNode;
  final Color? focusColor;

  /// Anel de foco por dentro, para alvos que encostam na borda de um recorte.
  /// Sem valor, vale para alvos de cantos retos.
  final bool? focusInset;
  final double pressedScale;

  /// Falso, o controle existe e não pode ser usado agora: esmaece e sai da
  /// ordem de foco.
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
                  decoration: CntShape.box(
                    color: tint,
                    radius: widget.borderRadius,
                    side: _hovered && active && c.highContrast
                        ? BorderSide(color: widget.focusColor ?? c.focus)
                        : BorderSide.none,
                  ),
                  child: Opacity(
                    opacity: widget.enabled ? 1 : CntOpacity.disabled,
                    child: widget.child,
                  ),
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

/// A marca: a linha sobe, o alfinete marca a compra no topo, a linha cai e
/// termina acima do topo antigo. Sem moldura, direto sobre o fundo.
///
/// Startup plays once. The shell loops the same artwork only while busy.
class CntBrandMark extends StatelessWidget {
  const CntBrandMark({
    super.key,
    this.size = 28,
    this.animate = false,
    this.loop = false,
    this.colors,
  });

  final double size;
  final bool animate;
  final bool loop;

  /// Sobre o painel grafite, passe `context.cnt.graphite`. Sem valor, o tema.
  final CntColors? colors;

  @override
  Widget build(BuildContext context) {
    final c = colors ?? context.cnt;
    final play =
        (animate || loop) &&
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled;
    return RepaintBoundary(
      child: SizedBox.square(
        dimension: size,
        child: play
            ? _BrandMotion(key: ValueKey(loop), loop: loop, colors: c)
            : CustomPaint(painter: _CntBrandMarkPainter(colors: c)),
      ),
    );
  }
}

class _BrandMotion extends StatefulWidget {
  const _BrandMotion({super.key, required this.loop, required this.colors});
  final bool loop;
  final CntColors colors;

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
      duration: CntMotion.brandMark,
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
    painter: _CntBrandMarkPainter(
      colors: widget.colors,
      animation: _controller,
      loop: widget.loop,
    ),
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
            ? Icon(LucideIcons.userRound, size: size * .5, color: c.focus)
            : Text(
                letters,
                maxLines: 1,
                style: t.labelStrong.copyWith(color: c.focus),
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
  const _CntBrandMarkPainter({
    required this.colors,
    this.animation,
    this.loop = false,
  }) : super(repaint: animation);

  final CntColors colors;

  // 36 quadros a 30 fps. Match the SVG timeline in web/index.html.
  final Animation<double>? animation;
  final bool loop;
  double get frame => animation?.value ?? 36;
  static const _ease = Cubic(.32, 0, .35, 1);

  // Grade de 64. Inclinação 3:2. A linha termina acima do topo antigo o mesmo
  // tanto que o vale tem de fundo.
  static const _start = Offset(8.17, 51);
  static const _top = Offset(22.5, 29.5);
  static const _valley = Offset(33.5, 46);
  static const _end = Offset(55.5, 13);

  /// Onde a linha cruza de novo o nível do topo antigo.
  static const _crossX = 44.5;

  /// Fração do comprimento em cada trecho: subida, queda e retomada.
  static const _climb = .303, _fall = .232, _recover = .465;

  double _progress(double start, double end) =>
      _ease.transform(((frame - start) / (end - start)).clamp(0.0, 1.0));

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final s = size.width / 64;
    // Quatro pesos ópticos do mesmo desenho: vitrine, padrão, pequeno e micro.
    final showcase = size.width >= 96;
    final small = size.width < 28;
    final micro = size.width < 22;
    final stroke = showcase
        ? 3.0
        : micro
        ? 5.2
        : small
        ? 4.5
        : 4.0;
    final pin = showcase
        ? 4.7
        : micro
        ? 6.4
        : small
        ? 5.6
        : 5.2;

    // Fade the artwork over the last five frames to soften the restart.
    final opacity = loop ? 1 - _progress(31, 36) : 1.0;

    // O vale atravessado, com a hachura do app. Só na vitrine.
    final crossed = _progress(18, 26);
    if (showcase && crossed > 0) {
      final inset = _top.dy + 1.5;
      paintHatchLines(
        canvas,
        Path()
          ..moveTo((_top.dx + 1) * s, inset * s)
          ..lineTo(_valley.dx * s, _valley.dy * s)
          ..lineTo((_crossX - 1) * s, inset * s)
          ..close(),
        fadedInk(colors.pin, CntOpacity.hatch * opacity * crossed),
      );
    }

    // O nível do topo antigo, tracejado, com um vão onde a linha o cruza.
    final marked = _progress(10, 16);
    if (!small && marked > 0) {
      final dash = showcase ? 2.3 : 3.2, gap = showcase ? 2.5 : 3.4;
      final paint = Paint()
        ..color = fadedInk(colors.textTertiary, opacity * marked)
        ..strokeWidth = (showcase ? 1.15 : 1.6) * s;
      final clear = stroke * .6 + 1.2;
      void run(double from, double to, {required bool packRight}) {
        final count = ((to - from + gap) / (dash + gap)).floor();
        if (count < 1) return;
        var x = packRight ? to - count * dash - (count - 1) * gap : from;
        for (var i = 0; i < count; i++, x += dash + gap) {
          canvas.drawLine(
            Offset(x * s, _top.dy * s),
            Offset((x + dash) * s, _top.dy * s),
            paint,
          );
        }
      }

      run(_top.dx + pin + 1.8, _crossX - clear, packRight: true);
      run(_crossX + clear, 58.6, packRight: false);
    }

    // Sobe até o topo, espera a compra, cai, espera no vale e passa do topo.
    final drawn =
        _climb * _progress(0, 8) +
        _fall * _progress(12, 18) +
        _recover * _progress(20, 31);
    if (drawn > 0) {
      var line = Path()
        ..moveTo(_start.dx * s, _start.dy * s)
        ..lineTo(_top.dx * s, _top.dy * s)
        ..lineTo(_valley.dx * s, _valley.dy * s)
        ..lineTo(_end.dx * s, _end.dy * s);
      if (drawn < 1) {
        final metric = line.computeMetrics().first;
        line = metric.extractPath(0, metric.length * drawn);
      }
      canvas.drawPath(
        line,
        Paint()
          ..color = fadedInk(colors.primary, opacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke * s
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // O alfinete é o único que passa do ponto antes de assentar.
    if (frame > 7) {
      final radius = frame < 11
          ? pin * 1.18 * _progress(7, 11)
          : pin * (1 + .18 * (1 - _progress(11, 14)));
      canvas.drawCircle(
        Offset(_top.dx * s, _top.dy * s),
        radius * s,
        Paint()..color = fadedInk(colors.pin, opacity),
      );
    }
  }

  @override
  bool shouldRepaint(_CntBrandMarkPainter oldDelegate) =>
      animation != oldDelegate.animation ||
      loop != oldDelegate.loop ||
      colors != oldDelegate.colors;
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
    this.tone = CntCardTone.standard,
    this.minInlineWidth,
  }) : assert(!collapsible || title != null),
       assert(!embedded || tone == CntCardTone.standard);

  /// Destaque ou recuo da superfície. Um só destaque por grupo.
  final CntCardTone tone;

  /// Largura do card em que o título e a ação ainda cabem na mesma linha. Abaixo
  /// dela a ação desce. Cresce com o tamanho do texto. Sem valor, o limite é 840.
  final double? minInlineWidth;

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
    Widget body = CntPending(
      loading: loadingPlaceholder != null,
      label: title == null ? 'Carregando' : 'Carregando $title',
      placeholder: loadingPlaceholder,
      child: child,
    );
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
            tone: tone,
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
        final scaler = MediaQuery.textScalerOf(context);
        final stackHeader =
            action != null &&
            (minInlineWidth == null
                ? width < 768 ||
                      constraints.maxWidth < 840 ||
                      scaler.scale(14) > 18
                : constraints.maxWidth < scaler.scale(minInlineWidth!));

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
    // The hair of slack keeps the height from being tight. A tight child is a
    // relayout boundary: if it grew later, it would overflow and the row would
    // never measure it again. The upper bound stays, so centered content and
    // fills still see the row height.
    final stretched = math.min(
      maxHeight + precisionErrorTolerance,
      constraints.maxHeight,
    );
    double dx = 0;
    child = firstChild;
    index = 0;
    while (child != null) {
      final w = widths[index];
      if ((child.size.height - maxHeight).abs() > 0.5) {
        child.layout(
          BoxConstraints(
            minWidth: w,
            maxWidth: w,
            minHeight: maxHeight,
            maxHeight: stretched,
          ),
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
