import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:material_ui/material_ui.dart';

/// Sanfona: um cabeçalho que abre e fecha [child]. Com [expanded], quem usa
/// guarda o estado e recebe o pedido em [onChanged].
class CntDisclosure extends StatefulWidget {
  const CntDisclosure({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.count,
    this.summary,
    this.leading,
    this.action,
    this.expanded,
    this.initiallyExpanded = false,
    this.onChanged,
    this.rememberAs,
    this.heading = false,
  }) : assert(expanded == null || onChanged != null);

  final String title;
  final String? subtitle;

  /// Quantos itens há dentro, ao lado do título.
  final int? count;

  /// Total ou situação, à direita. Continua à vista com a sanfona fechada.
  final Widget? summary;

  /// Antes do botão que abre e no meio da altura dele, com o próprio toque. Tem
  /// a largura de um alvo, e o conteúdo começa depois dela.
  final Widget? leading;

  /// Fora do botão que abre, para ter o próprio toque.
  final Widget? action;
  final Widget child;
  final bool? expanded;
  final bool initiallyExpanded;
  final ValueChanged<bool>? onChanged;

  /// Nome com que o estado fica guardado enquanto a página existir.
  final String? rememberAs;

  /// Título de seção, no lugar do título de linha.
  final bool heading;

  @override
  State<CntDisclosure> createState() => _CntDisclosureState();
}

class _CntDisclosureState extends State<CntDisclosure> {
  bool? _own;
  ValueNotifier<Object?>? _group;

  bool get _open => widget.expanded ?? _own!;

  Object? get _bucketId =>
      widget.rememberAs == null ? null : 'cnt-disclosure-${widget.rememberAs}';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_own == null) {
      final saved = _bucketId == null
          ? null
          : PageStorage.maybeOf(context)
                ?.readState(context, identifier: _bucketId);
      _own = saved is bool ? saved : widget.initiallyExpanded;
    }
    final group = _DisclosureScope.of(context);
    if (group == _group) return;
    _group?.removeListener(_yield);
    _group = group?..addListener(_yield);
    if (_open && group?.value == null) group?.value = this;
  }

  @override
  void didUpdateWidget(CntDisclosure oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.expanded == null && oldWidget.expanded != null) {
      _own = oldWidget.expanded;
    }
  }

  @override
  void dispose() {
    _group?.removeListener(_yield);
    super.dispose();
  }

  /// Outra sanfona do grupo abriu.
  void _yield() {
    if (_open && _group!.value != null && _group!.value != this) _set(false);
  }

  void _set(bool open) {
    if (widget.expanded == null) setState(() => _own = open);
    if (_bucketId case final id?) {
      PageStorage.maybeOf(context)?.writeState(context, open, identifier: id);
    }
    widget.onChanged?.call(open);
    if (open) _group?.value = this;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final title = Text(
      widget.title,
      style: widget.heading ? t.sectionTitle : t.bodyStrong,
    );
    final header = MergeSemantics(
      child: Semantics(
        button: true,
        header: widget.heading ? true : null,
        expanded: _open,
        child: CntPressable(
          onTap: () => _set(!_open),
          haptic: CntHapticLevel.selection,
          borderRadius: CntRadius.controls,
          bleed: EdgeInsets.only(
            left: CntSpace.x3,
            // A ação ao lado fica a `x3`: o realce para antes dela.
            right: widget.action == null ? CntSpace.x3 : CntSpace.x2,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: CntSize.touch),
            // Uma linha cabe no alvo de toque. Com duas, o espaço separa o
            // resumo da divisória.
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: CntSpace.x2),
              child: Row(
                spacing: CntSpace.x2,
                children: [
                  CntDisclosureArrow(_open),
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: CntSpace.x3,
                      runSpacing: CntSpace.x0_5,
                      children: [
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (widget.count == null)
                              title
                            else
                              Wrap(
                                spacing: CntSpace.x2,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [title, CntCount(widget.count!)],
                              ),
                            if (widget.subtitle != null)
                              Text(widget.subtitle!, style: t.caption),
                          ],
                        ),
                        if (widget.summary != null)
                          DefaultTextStyle.merge(
                            style: t.label,
                            child: widget.summary!,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.action == null && widget.leading == null)
          header
        else
          Row(
            children: [
              if (widget.leading case final leading?)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: CntSpace.x1),
                  child: SizedBox(width: CntSize.touch, child: leading),
                ),
              Expanded(child: header),
              if (widget.action case final action?) ...[
                const SizedBox(width: CntSpace.x3),
                action,
              ],
            ],
          ),
        CntDisclosureBody(
          expanded: _open,
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: widget.leading == null ? 0 : CntSize.touch + CntSpace.x1,
              top: widget.heading ? context.cntDensity.labelGap : 0,
              bottom: widget.heading ? 0 : CntSpace.x3,
            ),
            child: widget.child,
          ),
        ),
      ],
    );
  }
}

/// A seta que gira 90° ao abrir.
class CntDisclosureArrow extends StatelessWidget {
  const CntDisclosureArrow(
    this.expanded, {
    super.key,
    this.size = CntIconSize.sm,
  });

  final bool expanded;
  final CntIconSize size;

  @override
  Widget build(BuildContext context) => AnimatedRotation(
    turns: expanded ? .25 : 0,
    duration: CntMotion.of(context).base,
    curve: CntMotion.standard,
    child: CntIcon(CntIcons.expand, size: size, tone: CntTone.neutral),
  );
}

/// Abre e fecha [child] em altura e opacidade. Fechado, ele não é montado. Serve
/// a linhas de tabela e filtros, que têm o próprio botão.
class CntDisclosureBody extends StatefulWidget {
  const CntDisclosureBody({
    super.key,
    required this.expanded,
    required this.child,
  });

  final bool expanded;

  /// Pode ser nulo quando fechado: o último conteúdo é usado para fechar.
  final Widget? child;

  @override
  State<CntDisclosureBody> createState() => _CntDisclosureBodyState();
}

class _CntDisclosureBodyState extends State<CntDisclosureBody>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    value: widget.expanded ? 1 : 0,
  )..addStatusListener((_) => setState(() {}));
  late final _curve = CurvedAnimation(
    parent: _controller,
    curve: CntMotion.standard,
    reverseCurve: CntMotion.standard.flipped,
  );
  late Widget? _last = widget.child;

  @override
  void didUpdateWidget(CntDisclosureBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.child != null) _last = widget.child;
    if (widget.expanded == oldWidget.expanded) return;
    _controller.duration = CntMotion.of(context).base;
    widget.expanded ? _controller.forward() : _controller.reverse();
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller.isDismissed && !widget.expanded) {
      return const SizedBox(width: double.infinity);
    }
    final closing = !widget.expanded;
    return AnimatedBuilder(
      animation: _curve,
      // Fechando, o conteúdo já não responde nem é lido.
      child: IgnorePointer(
        ignoring: closing,
        child: ExcludeFocus(
          excluding: closing,
          child: ExcludeSemantics(
            excluding: closing,
            child: FadeTransition(
              opacity: _curve,
              child: SizedBox(width: double.infinity, child: _last),
            ),
          ),
        ),
      ),
      builder: (_, child) => ClipRect(
        // Aberto, o recorte cortaria o anel de foco.
        clipBehavior: _controller.isCompleted ? Clip.none : Clip.hardEdge,
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: _curve.value,
          child: child,
        ),
      ),
    );
  }
}

/// Sanfonas em lista, separadas por divisor. Com [single], abrir uma fecha as
/// outras.
class CntDisclosureGroup extends StatefulWidget {
  const CntDisclosureGroup({
    super.key,
    required this.children,
    this.single = false,
  });

  final List<Widget> children;
  final bool single;

  @override
  State<CntDisclosureGroup> createState() => _CntDisclosureGroupState();
}

class _CntDisclosureGroupState extends State<CntDisclosureGroup> {
  final _open = ValueNotifier<Object?>(null);

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _DisclosureScope(
    open: widget.single ? _open : null,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in widget.children.indexed) ...[
          if (i > 0) const CntDivider(),
          child,
        ],
      ],
    ),
  );
}

class _DisclosureScope extends InheritedWidget {
  const _DisclosureScope({required this.open, required super.child});

  /// Nulo quando o grupo deixa várias abertas.
  final ValueNotifier<Object?>? open;

  static ValueNotifier<Object?>? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_DisclosureScope>()?.open;

  @override
  bool updateShouldNotify(_DisclosureScope old) => open != old.open;
}
