import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Linha clicável de caixa e opção: controle de 18 px, rótulo e alvo na linha
/// inteira. O anel de foco fica em volta do controle.
class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.label,
    required this.labelVisible,
    required this.radius,
    required this.control,
    required this.onTap,
    this.focusNode,
  });

  final String label;
  final bool labelVisible;
  final BorderRadius radius;
  final Widget Function(Set<WidgetState> states) control;
  final VoidCallback? onTap;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) => CntTapTarget(
    onTap: onTap,
    focusNode: focusNode,
    alignment: labelVisible ? Alignment.centerLeft : Alignment.center,
    builder: (context, states) {
      final box = CntFocusRing(
        focused: states.contains(WidgetState.focused),
        borderRadius: radius,
        child: SizedBox.square(
          dimension: CntSize.iconMd,
          child: control(states),
        ),
      );
      if (!labelVisible) return box;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: CntSpace.x2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: CntSpace.x2,
          children: [
            box,
            Flexible(child: Text(label, style: context.cntText.body)),
          ],
        ),
      );
    },
  );
}

/// Leva [on] até 0 ou 1 e a borda até [edge], cada um no seu tempo, e repinta só
/// o desenho.
class _Progress extends StatelessWidget {
  const _Progress({
    required this.on,
    required this.edge,
    required this.builder,
  });
  final bool on;
  final Color edge;
  final Widget Function(double value, Color edge) builder;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: on ? 1 : 0),
    duration: CntMotion.of(context).fast,
    curve: CntMotion.standard,
    builder: (context, value, _) => TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: edge),
      duration: CntMotion.of(context).instant,
      builder: (_, edge, _) => builder(value, edge!),
    ),
  );
}

/// Liga e desliga um item de uma lista, com efeito ao gravar. Para efeito
/// imediato, use [CntSwitch].
class CntCheckbox extends StatelessWidget {
  const CntCheckbox({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.labelVisible = true,
    this.error = false,
  });

  final String label;

  /// Nulo é o estado indeterminado: parte dos itens abaixo está marcada.
  final bool? value;
  final ValueChanged<bool>? onChanged;

  /// Sem o texto, o rótulo continua no leitor de tela. Para tabela.
  final bool labelVisible;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final on = value ?? true;
    return MergeSemantics(
      child: Semantics(
        label: labelVisible ? null : label,
        checked: value ?? false,
        mixed: value == null,
        enabled: onChanged != null,
        child: _ChoiceRow(
          label: label,
          labelVisible: labelVisible,
          radius: CntRadius.tags,
          onTap: onChanged == null ? null : () => onChanged!(!(value ?? false)),
          control: (states) => _Progress(
            on: on,
            edge: error
                ? c.negative
                : states.contains(WidgetState.hovered)
                ? c.textSecondary
                : c.borderControl,
            builder: (progress, edge) => CustomPaint(
              painter: _CheckPainter(
                progress: progress,
                dash: value == null,
                fill: c.primaryButtonBg,
                mark: c.textOnPrimary,
                edge: edge,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  const _CheckPainter({
    required this.progress,
    required this.dash,
    required this.fill,
    required this.mark,
    required this.edge,
  });

  final double progress;
  final bool dash;
  final Color fill, mark, edge;

  @override
  void paint(Canvas canvas, Size size) {
    final box = CntRadius.tags.toRRect(Offset.zero & size);
    if (progress < 1) {
      canvas.drawRRect(
        box.deflate(CntStroke.emphasis / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = CntStroke.emphasis
          ..color = edge,
      );
    }
    if (progress == 0) return;
    canvas.drawRRect(
      box,
      Paint()..color = Color.lerp(fill.withAlpha(0), fill, progress)!,
    );
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = CntStroke.focus
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = mark;
    Offset at(double x, double y) => Offset(size.width * x, size.height * y);
    final path = Path();
    if (dash) {
      final half = .22 * progress;
      path
        ..moveTo(at(.5 - half, .5).dx, at(0, .5).dy)
        ..lineTo(at(.5 + half, .5).dx, at(0, .5).dy);
    } else {
      // O tique se desenha: primeiro a perna curta, depois a longa.
      final start = at(.26, .52), corner = at(.43, .69), end = at(.75, .33);
      const bend = .35;
      final short = (progress / bend).clamp(0.0, 1.0);
      final tip = Offset.lerp(start, corner, short)!;
      path
        ..moveTo(start.dx, start.dy)
        ..lineTo(tip.dx, tip.dy);
      if (progress > bend) {
        final long = Offset.lerp(corner, end, (progress - bend) / (1 - bend))!;
        path.lineTo(long.dx, long.dy);
      }
    }
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(_CheckPainter old) =>
      old.progress != progress ||
      old.dash != dash ||
      old.fill != fill ||
      old.mark != mark ||
      old.edge != edge;
}

/// Uma parada de Tab para o grupo inteiro. As setas movem e escolhem.
class _RovingGroup<T> extends StatefulWidget {
  const _RovingGroup({
    required this.label,
    required this.values,
    required this.value,
    required this.onChanged,
    required this.builder,
  });

  final String label;
  final List<T> values;
  final T? value;
  final ValueChanged<T>? onChanged;
  final Widget Function(List<FocusNode> nodes) builder;

  @override
  State<_RovingGroup<T>> createState() => _RovingGroupState<T>();
}

class _RovingGroupState<T> extends State<_RovingGroup<T>> {
  final _nodes = <FocusNode>[];

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent || widget.onChanged == null) {
      return KeyEventResult.ignored;
    }
    final count = widget.values.length;
    final at = _nodes.indexWhere((node) => node.hasFocus);
    if (at < 0) return KeyEventResult.ignored;
    final next = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowDown ||
      LogicalKeyboardKey.arrowRight => (at + 1) % count,
      LogicalKeyboardKey.arrowUp ||
      LogicalKeyboardKey.arrowLeft => (at - 1) % count,
      LogicalKeyboardKey.home => 0,
      LogicalKeyboardKey.end => count - 1,
      _ => null,
    };
    if (next == null) return KeyEventResult.ignored;
    _nodes[next].requestFocus();
    if (widget.values[next] != widget.value) {
      CntHaptics.selection();
      widget.onChanged!(widget.values[next]);
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.values.length;
    while (_nodes.length < count) {
      _nodes.add(FocusNode());
    }
    while (_nodes.length > count) {
      _nodes.removeLast().dispose();
    }
    final chosen = widget.values.indexWhere((v) => v == widget.value);
    for (final (i, node) in _nodes.indexed) {
      node.skipTraversal = i != (chosen < 0 ? 0 : chosen);
    }
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.radioGroup,
      label: widget.label,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onKeyEvent: _onKey,
        child: widget.builder(_nodes),
      ),
    );
  }
}

/// Uma opção de [CntRadioGroup]. Fora do grupo não há navegação por setas.
class CntRadio extends StatelessWidget {
  const CntRadio({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.focusNode,
  });

  final String label;
  final bool selected;
  final VoidCallback? onSelected;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return MergeSemantics(
      child: Semantics(
        checked: selected,
        inMutuallyExclusiveGroup: true,
        enabled: onSelected != null,
        child: _ChoiceRow(
          label: label,
          labelVisible: true,
          radius: CntRadius.pills,
          focusNode: focusNode,
          onTap: onSelected,
          control: (states) => _Progress(
            on: selected,
            edge: states.contains(WidgetState.hovered)
                ? c.textSecondary
                : c.borderControl,
            builder: (progress, edge) => CustomPaint(
              painter: _RadioPainter(
                progress: progress,
                color: c.primary,
                edge: edge,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RadioPainter extends CustomPainter {
  const _RadioPainter({
    required this.progress,
    required this.color,
    required this.edge,
  });

  final double progress;
  final Color color, edge;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final width =
        CntStroke.emphasis + (CntStroke.focus - CntStroke.emphasis) * progress;
    canvas.drawCircle(
      center,
      (size.width - width) / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = Color.lerp(edge, color, progress)!,
    );
    if (progress > 0) {
      canvas.drawCircle(
        center,
        CntSize.dot / 2 * progress,
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RadioPainter old) =>
      old.progress != progress || old.color != color || old.edge != edge;
}

/// Escolha única com as opções à vista. Para muitas opções, use
/// `CntSelectField`.
class CntRadioGroup<T extends Object> extends StatelessWidget {
  const CntRadioGroup({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.labelVisible = true,
  });

  final String label;
  final Map<T, String> options;
  final T? value;
  final ValueChanged<T>? onChanged;
  final bool labelVisible;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      if (labelVisible)
        ExcludeSemantics(child: Text(label, style: context.cntText.label)),
      _RovingGroup<T>(
        label: label,
        values: options.keys.toList(),
        value: value,
        onChanged: onChanged,
        builder: (nodes) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, MapEntry(:key, value: text))
                in options.entries.indexed)
              CntRadio(
                label: text,
                selected: key == value,
                focusNode: nodes[i],
                onSelected: onChanged == null ? null : () => onChanged!(key),
              ),
          ],
        ),
      ),
    ],
  );
}

/// Escolha única entre poucos valores curtos. Para trocar a visão da tela, use
/// `CntSegmentedTabs`.
class CntChoiceChips<T extends Object> extends StatelessWidget {
  const CntChoiceChips({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.leading,
  });

  /// Nome do grupo no leitor de tela.
  final String label;
  final Map<T, String> options;
  final T? value;
  final ValueChanged<T>? onChanged;

  /// Marca antes do rótulo de cada opção.
  final Widget Function(T option)? leading;

  @override
  Widget build(BuildContext context) => _RovingGroup<T>(
    label: label,
    values: options.keys.toList(),
    value: value,
    onChanged: onChanged,
    builder: (nodes) => Wrap(
      spacing: CntSpace.x2,
      children: [
        for (final (i, MapEntry(:key, value: text)) in options.entries.indexed)
          CntFilterChip(
            label: text,
            leading: leading?.call(key),
            selected: key == value,
            radio: true,
            focusNode: nodes[i],
            onTap: onChanged == null ? null : () => onChanged!(key),
          ),
      ],
    ),
  );
}

/// Trilho de 36 por 20 e polegar de 16, que desliza.
class _SwitchArt extends StatefulWidget {
  const _SwitchArt({required this.value, required this.states});

  final bool value;
  final Set<WidgetState> states;

  static const _track = Size(CntSize.avatarMd, CntSize.iconLg);

  @override
  State<_SwitchArt> createState() => _SwitchArtState();
}

class _SwitchArtState extends State<_SwitchArt> {
  /// Ligou ou desligou: a cor acompanha o polegar. Sem isso, é o ponteiro.
  bool _turned = false;

  @override
  void didUpdateWidget(_SwitchArt oldWidget) {
    super.didUpdateWidget(oldWidget);
    _turned = oldWidget.value != widget.value;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final motion = CntMotion.of(context);
    final _SwitchArt(:value, :states) = widget;
    final hovered = states.contains(WidgetState.hovered);
    return CntFocusRing(
      focused: states.contains(WidgetState.focused),
      borderRadius: CntRadius.pills,
      child: AnimatedContainer(
        duration: _turned ? motion.fast : motion.instant,
        curve: CntMotion.standard,
        width: _SwitchArt._track.width,
        height: _SwitchArt._track.height,
        padding: const EdgeInsets.all(CntSpace.x0_5),
        decoration: BoxDecoration(
          color: value
              ? hovered
                    ? c.primaryButtonHover
                    : c.primaryButtonBg
              : c.fieldWell,
          borderRadius: CntRadius.pills,
        ),
        // O contorno fica por cima, sem tirar espaço do polegar.
        foregroundDecoration: value
            ? null
            : BoxDecoration(
                borderRadius: CntRadius.pills,
                border: Border.all(
                  color: hovered ? c.textSecondary : c.borderControl,
                ),
              ),
        child: AnimatedAlign(
          duration: motion.fast,
          curve: CntMotion.standard,
          alignment: value
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: value ? c.textOnPrimary : c.textSecondary,
            ),
            child: const SizedBox.square(dimension: CntSize.iconSm),
          ),
        ),
      ),
    );
  }
}

/// Liga e desliga com efeito imediato.
class CntSwitch extends StatelessWidget {
  const CntSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  /// Só para o leitor de tela. Com texto à vista, use [CntPreferenceSwitch].
  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      label: label,
      toggled: value,
      enabled: onChanged != null,
      child: CntTapTarget(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        builder: (context, states) => _SwitchArt(value: value, states: states),
      ),
    ),
  );
}

/// Preferência com título, apoio e ícone. A linha inteira é um alvo só, com um
/// foco e um anúncio.
class CntPreferenceSwitch extends StatelessWidget {
  const CntPreferenceSwitch({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return MergeSemantics(
      child: Semantics(
        toggled: value,
        enabled: onChanged != null,
        child: CntTapTarget(
          onTap: onChanged == null ? null : () => onChanged!(!value),
          alignment: Alignment.centerLeft,
          builder: (context, states) => Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: CntSpace.x2,
              vertical: CntSpace.x2,
            ),
            child: Row(
              spacing: CntSpace.x3,
              children: [
                if (icon != null)
                  Icon(
                    icon,
                    size: CntSize.iconMd,
                    color: context.cnt.textSecondary,
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: t.bodyStrong),
                      if (subtitle != null) Text(subtitle!, style: t.label),
                    ],
                  ),
                ),
                _SwitchArt(value: value, states: states),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
