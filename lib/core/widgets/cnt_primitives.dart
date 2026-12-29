import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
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
import 'package:flutter/foundation.dart' show ValueListenable, kIsWeb;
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

/// O logotipo Travessia: a linha sobe, o alfinete marca a compra, o preço cai
/// e termina acima do topo antigo. Fica direto sobre a superfície, nas cores
/// de [colors] ou do tema, e o peso do traço acompanha [size].
///
/// A abertura toca uma vez. A moldura repete o desenho só enquanto espera.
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

  /// Cores da superfície em que a marca está. Sem elas, valem as do tema.
  final CntColors? colors;

  @override
  Widget build(BuildContext context) {
    final play =
        (animate || loop) &&
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled;
    final ink = _brandInk(colors ?? context.cnt);
    return RepaintBoundary(
      child: SizedBox.square(
        dimension: size,
        child: play
            ? _BrandMotion(key: ValueKey(loop), loop: loop, ink: ink)
            : CustomPaint(painter: _CntBrandMarkPainter(ink: ink)),
      ),
    );
  }
}

/// Linha, alfinete e nível do topo da marca sobre uma superfície.
typedef _BrandInk = ({Color line, Color pin, Color level});

/// A linha é a cor de dado do tema. O alfinete é o do gráfico no escuro e um
/// rosa próprio no claro. O nível do topo é o texto principal esmaecido.
_BrandInk _brandInk(CntColors c) => c.isDarkPalette
    ? (line: c.primary, pin: c.pin, level: fadedInk(c.textPrimary, .42))
    : (
        line: c.primary,
        pin: CntColors.brandPinOnLight,
        level: fadedInk(c.textPrimary, .38),
      );

class _BrandMotion extends StatefulWidget {
  const _BrandMotion({super.key, required this.loop, required this.ink});
  final bool loop;
  final _BrandInk ink;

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
      ink: widget.ink,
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

/// Peso óptico da marca na grade de 64: traço da linha e raio do alfinete.
/// O nível do topo aparece a partir de 30 px e a hachura do vale, de 120.
enum _BrandWeight {
  micro(5.2, 6.4),
  small(4.5, 5.6),
  standard(4, 5.2),
  showcase(3, 4.7);

  const _BrandWeight(this.stroke, this.pin);
  final double stroke;
  final double pin;

  static _BrandWeight of(double size) => switch (size) {
    >= 120 => showcase,
    >= 30 => standard,
    >= 22 => small,
    _ => micro,
  };
}

class _CntBrandMarkPainter extends CustomPainter {
  const _CntBrandMarkPainter({
    required this.ink,
    this.animation,
    this.loop = false,
  }) : super(repaint: animation);

  final _BrandInk ink;

  // Linha do tempo de 36 quadros a 30 fps, a mesma do SVG de web/index.html.
  // A linha sobe até a compra (0 a 8), para, cai no vale (12 a 18), para de
  // novo e passa do topo antigo (20 a 31). Em repetição, o desenho some nos
  // cinco últimos quadros.
  final Animation<double>? animation;
  final bool loop;
  double get frame => animation?.value ?? 36;
  static const _ease = Cubic(.32, 0, .35, 1);
  static const _grid = 64.0;
  static const _start = Offset(8.17, 51);
  static const _buy = Offset(22.5, 29.5);
  static const _valley = Offset(33.5, 46);
  static const _end = Offset(55.5, 13);

  double _progress(double start, double end) =>
      _ease.transform(((frame - start) / (end - start)).clamp(0.0, 1.0));

  @override
  void paint(Canvas canvas, Size size) {
    if (frame <= 0 || size.isEmpty) return;
    final weight = _BrandWeight.of(size.shortestSide);
    // Só o desenho esmaece, para a repetição recomeçar sem salto.
    final opacity = loop ? 1 - _progress(31, 36) : 1.0;
    canvas.save();
    canvas.scale(size.width / _grid, size.height / _grid);

    if (weight == _BrandWeight.showcase && frame > 18) {
      _paintValley(canvas, opacity * _progress(18, 26));
    }
    if (weight.index >= _BrandWeight.standard.index && frame > 10) {
      _paintLevel(canvas, weight, opacity * _progress(10, 16));
    }

    final rise = (_buy - _start).distance;
    final fall = (_valley - _buy).distance;
    final climb = (_end - _valley).distance;
    final drawn =
        rise * _progress(0, 8) +
        fall * _progress(12, 18) +
        climb * _progress(20, 31);
    final line = Path()
      ..moveTo(_start.dx, _start.dy)
      ..lineTo(_buy.dx, _buy.dy)
      ..lineTo(_valley.dx, _valley.dy)
      ..lineTo(_end.dx, _end.dy);
    canvas.drawPath(
      frame < 31 ? line.computeMetrics().first.extractPath(0, drawn) : line,
      Paint()
        ..color = fadedInk(ink.line, opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = weight.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Só o alfinete passa do ponto: cresce a 118% e assenta.
    if (frame > 7) {
      final scale = frame < 11
          ? 1.18 * _progress(7, 11)
          : 1 + .18 * (1 - _progress(11, 14));
      canvas.drawCircle(
        _buy,
        weight.pin * scale,
        Paint()..color = fadedInk(ink.pin, opacity),
      );
    }
    canvas.restore();
  }

  /// O topo antigo, tracejado, com a abertura por onde a linha passa.
  void _paintLevel(Canvas canvas, _BrandWeight weight, double opacity) {
    final showcase = weight == _BrandWeight.showcase;
    final length = showcase ? 2.3 : 3.2;
    final paint = Paint()
      ..color = fadedInk(ink.level, opacity)
      ..strokeWidth = showcase ? 1.15 : 1.6;
    for (final x
        in showcase
            ? const [29.6, 34.4, 39.2, 47.5, 52.3]
            : const [31.1, 37.7, 48.1, 54.7]) {
      canvas.drawLine(Offset(x, _buy.dy), Offset(x + length, _buy.dy), paint);
    }
  }

  /// O vale atravessado, com a hachura a 45° dos gráficos.
  void _paintValley(Canvas canvas, double opacity) {
    final paint = Paint()
      ..color = fadedInk(ink.pin, .62 * opacity)
      ..strokeWidth = .62;
    canvas.save();
    canvas.clipPath(
      Path()
        ..moveTo(23.5, 31)
        ..lineTo(_valley.dx, _valley.dy)
        ..lineTo(43.5, 31)
        ..close(),
    );
    for (var x = -7.75; x < 26; x += 2.15) {
      canvas.drawLine(Offset(x, _grid), Offset(x + 40, 24), paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CntBrandMarkPainter oldDelegate) =>
      animation != oldDelegate.animation ||
      loop != oldDelegate.loop ||
      ink != oldDelegate.ink;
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
