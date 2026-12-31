import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:material_ui/material_ui.dart';

enum CntButtonKind {
  /// No máximo um por região visível.
  primary(CntActionKind.primary),
  secondary(CntActionKind.secondary),
  ghost(CntActionKind.text),
  quiet(CntActionKind.quiet),
  danger(CntActionKind.danger),
  dangerGhost(CntActionKind.dangerGhost);

  const CntButtonKind(this.action);
  final CntActionKind action;
}

/// Botão com rótulo. O alvo tem ao menos 44 px, com margem invisível quando o
/// desenho é menor.
class CntButton extends StatelessWidget {
  const CntButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = CntButtonKind.primary,
    this.size = CntControlSize.md,
    this.icon,
    this.leading,
    this.trailingIcon,
    this.trailing,
    this.loading = false,
    this.loadingLabel,
    this.expand = false,
    this.selected = false,
    this.focusNode,
    this.autofocus = false,
  });

  const CntButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = CntControlSize.md,
    this.icon,
    this.leading,
    this.trailingIcon,
    this.trailing,
    this.loading = false,
    this.loadingLabel,
    this.expand = false,
    this.selected = false,
    this.focusNode,
    this.autofocus = false,
  }) : kind = CntButtonKind.secondary;

  const CntButton.ghost({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = CntControlSize.md,
    this.icon,
    this.leading,
    this.trailingIcon,
    this.trailing,
    this.loading = false,
    this.loadingLabel,
    this.expand = false,
    this.selected = false,
    this.focusNode,
    this.autofocus = false,
  }) : kind = CntButtonKind.ghost;

  const CntButton.quiet({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = CntControlSize.md,
    this.icon,
    this.leading,
    this.trailingIcon,
    this.trailing,
    this.loading = false,
    this.loadingLabel,
    this.expand = false,
    this.selected = false,
    this.focusNode,
    this.autofocus = false,
  }) : kind = CntButtonKind.quiet;

  const CntButton.danger({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = CntControlSize.md,
    this.icon,
    this.leading,
    this.trailingIcon,
    this.trailing,
    this.loading = false,
    this.loadingLabel,
    this.expand = false,
    this.selected = false,
    this.focusNode,
    this.autofocus = false,
  }) : kind = CntButtonKind.danger;

  final String label;
  final VoidCallback? onPressed;
  final CntButtonKind kind;
  final CntControlSize size;
  final IconData? icon, trailingIcon;

  /// No lugar de [icon], para um desenho com cor própria, como a marca de um
  /// serviço de entrada.
  final Widget? leading;

  /// Depois do rótulo, como uma contagem.
  final Widget? trailing;

  /// Em espera, o ícone dá lugar ao [CntSpinner] e o botão não aceita toque.
  final bool loading;

  /// Rótulo de espera ("Salvando…"). Com ele, a largura é sempre a maior entre
  /// os dois rótulos.
  final String? loadingLabel;
  final bool expand;

  /// Filtro ligado ou painel aberto. Não vale para os botões cheios.
  final bool selected;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    Widget content({required bool waiting}) => Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: CntSpace.x2,
      children: [
        if (waiting)
          const CntSpinner()
        else if (leading != null)
          leading!
        else if (icon != null)
          Icon(icon),
        Flexible(
          child: Text(
            waiting ? loadingLabel ?? label : label,
            textAlign: TextAlign.center,
          ),
        ),
        ?trailing,
        if (trailingIcon != null) Icon(trailingIcon),
      ],
    );
    // Fora da vista, o arco de espera não gira.
    Widget reserve(Widget child) => TickerMode(
      enabled: false,
      child: Visibility(
        visible: false,
        maintainSize: true,
        maintainAnimation: true,
        maintainState: true,
        child: child,
      ),
    );

    final button = IgnorePointer(
      ignoring: loading,
      child: TextButton(
        style: CntActionStyles.of(
          context,
          kind.action,
          size: size,
          selected: selected,
        ),
        focusNode: focusNode,
        autofocus: autofocus,
        // Em espera o botão continua focável, para o foco não se perder.
        onPressed: onPressed == null
            ? null
            : () {
                if (loading) return;
                kind == CntButtonKind.danger
                    ? CntHaptics.heavy()
                    : CntHaptics.light();
                onPressed!();
              },
        child: !loading && loadingLabel == null
            ? content(waiting: false)
            : Stack(
                alignment: Alignment.center,
                children: [
                  if (loading) ...[
                    reserve(content(waiting: false)),
                    Semantics(liveRegion: true, child: content(waiting: true)),
                  ] else ...[
                    reserve(content(waiting: true)),
                    content(waiting: false),
                  ],
                ],
              ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

enum CntIconButtonKind {
  ghost(CntActionKind.icon),
  outlined(CntActionKind.iconOutlined),

  /// Fundo `elevated`.
  filled(CntActionKind.iconFilled),

  /// A ação principal da tela onde o rótulo não cabe, como no cabeçalho do
  /// celular.
  primary(CntActionKind.iconPrimary);

  const CntIconButtonKind(this.action);
  final CntActionKind action;
}

/// Botão só com ícone. [tooltip] também é o nome lido pelo leitor de tela.
class CntIconButton extends StatelessWidget {
  const CntIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.kind = CntIconButtonKind.ghost,
    this.size = CntControlSize.md,
    this.selected = false,
    this.tight = false,
    this.badge,
    this.focusNode,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final CntIconButtonKind kind;

  /// 32 com ícone de 16, 40 com 18 e 44 com 20.
  final CntControlSize size;
  final bool selected;

  /// Sem a margem invisível de toque. Só dentro de um campo.
  final bool tight;

  /// Contagem no canto, ou só o ponto. O que ela conta precisa estar em
  /// [tooltip].
  final CntCount? badge;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    Widget button = IconButton(
      style: CntActionStyles.of(
        context,
        kind.action,
        size: size,
        selected: selected,
        tight: tight,
      ),
      focusNode: focusNode,
      onPressed: onPressed == null
          ? null
          : () {
              CntHaptics.light();
              onPressed!();
            },
      icon: Icon(icon),
    );
    // Junta o texto de ajuda e o botão num controle só para o leitor de tela.
    button = MergeSemantics(
      child: CntTooltip(message: tooltip, child: button),
    );
    final badge = this.badge;
    if (badge == null) return button;
    // O ponto encosta no ícone; o número, no canto.
    final inset = badge.count == null ? CntSpace.x2 : 0.0;
    return Stack(
      children: [
        button,
        Positioned(
          top: inset,
          right: inset,
          child: IgnorePointer(child: ExcludeSemantics(child: badge)),
        ),
      ],
    );
  }
}

/// Arco de espera. Só dentro de um botão ou do campo de busca: a carga de
/// conteúdo usa esqueleto.
class CntSpinner extends StatefulWidget {
  const CntSpinner({super.key, this.size = CntSize.iconXs, this.color});

  /// 14, 16 ou 20.
  final double size;

  /// Padrão: a cor dos ícones em volta.
  final Color? color;

  @override
  State<CntSpinner> createState() => _CntSpinnerState();
}

class _CntSpinnerState extends State<CntSpinner>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(
    vsync: this,
    duration: CntMotion.spinner,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _turn.reset();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: RotationTransition(
        turns: _turn,
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _ArcPainter(
            widget.color ?? IconTheme.of(context).color ?? context.cnt.primary,
          ),
        ),
      ),
    ),
  );
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawArc(
    (Offset.zero & size).deflate(CntStroke.focus / 2),
    -math.pi / 2,
    math.pi * 1.5,
    false,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = CntStroke.focus
      ..strokeCap = StrokeCap.round
      ..color = color,
  );

  @override
  bool shouldRepaint(_ArcPainter old) => old.color != color;
}

/// Tecla de atalho. O único texto em IBM Plex Mono.
class CntKbd extends StatelessWidget {
  const CntKbd(this.keys, {super.key}) : _command = false;

  /// "⌘K" no macOS e "Ctrl K" nos demais.
  const CntKbd.command(this.keys, {super.key}) : _command = true;

  final String keys;
  final bool _command;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final mac = Theme.of(context).platform == TargetPlatform.macOS;
    return Container(
      constraints: const BoxConstraints(minHeight: CntSpace.x5),
      padding: const EdgeInsets.symmetric(horizontal: CntSpace.x1_5),
      decoration: BoxDecoration(
        color: c.elevated,
        borderRadius: CntRadius.tags,
        border: Border.all(color: c.borderSubtle),
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          _command ? (mac ? '⌘$keys' : 'Ctrl $keys') : keys,
          style: context.cntText.kbd,
        ),
      ),
    );
  }
}

/// O que uma tecla faz, no pé de uma camada ou de uma tabela.
class CntKbdHint extends StatelessWidget {
  const CntKbdHint(this.keys, this.label, {super.key});
  final List<String> keys;
  final String label;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: CntSpace.x1,
      children: [
        for (final key in keys) CntKbd(key),
        Text(label, style: context.cntText.caption),
      ],
    ),
  );
}
