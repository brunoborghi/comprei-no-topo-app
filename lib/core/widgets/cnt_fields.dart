part of 'cnt_primitives.dart';

/// Reveal the label and recovery hint after the validation frame is laid out.
/// This also works on a second attempt with the same field still focused.
void focusInvalidField(FocusNode node) {
  CntHaptics.heavy();
  node.requestFocus();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final context = node.context;
    if (context == null || !context.mounted || !node.hasFocus) return;
    Scrollable.ensureVisible(
      context,
      alignment: .35,
      duration: CntMotion.of(context).base,
      curve: CntMotion.standard,
    );
  });
}

/// Rótulo sempre visível, poço e linha de ajuda ou de erro. Um ouvinte passivo
/// de foco deixa o teclado com o editor, o calendário ou o menu de dentro.
class CntFieldWell extends StatefulWidget {
  const CntFieldWell({
    super.key,
    required this.label,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: CntSpace.x3),
    this.hint,
    this.prefixText,
    this.suffixText,
    this.helperText,
    this.errorText,
    this.readOnly = false,
    this.enabled = true,
    this.onBlur,
    this.labelVisible = true,
    this.optional = false,
    this.reserveMessage = false,
    this.leading,
    this.trailing,
    this.wrapWell,
  });

  final String label;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final String? hint;
  final String? prefixText;
  final String? suffixText;
  final String? helperText;

  /// Ocupa a linha da ajuda. Diz o que fazer.
  final String? errorText;
  final bool readOnly;
  final bool enabled;
  final VoidCallback? onBlur;

  /// Sem o texto acima, o rótulo continua no leitor de tela. Só para busca e
  /// para o valor que já tem rótulo ao lado.
  final bool labelVisible;

  /// Acrescenta "(opcional)" ao rótulo.
  final bool optional;

  /// Guarda uma linha para a mensagem, para o erro não empurrar o formulário.
  final bool reserveMessage;

  /// Dentro do poço, antes e depois do controle.
  final Widget? leading, trailing;

  /// Envolve só o poço, sem rótulo nem mensagem: a âncora de uma lista.
  final Widget Function(Widget well)? wrapWell;

  static bool _isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < CntBreakpoint.tablet.min;

  /// Altura do poço: 48 no celular, 40 no computador e 36 na compacta.
  static double heightOf(BuildContext context) =>
      _isMobile(context) ? CntSize.controlLg : context.cntDensity.controlHeight;

  /// Folga do texto acima e abaixo, dentro de [heightOf].
  static double _inset(BuildContext context) => _isMobile(context)
      ? CntSpace.x3
      : context.cntDensity.compact
      ? CntSpace.x1_5
      : CntSpace.x2;

  static InputDecoration innerDecoration(
    BuildContext context, {
    String? hintText,
    Widget? suffixIcon,
  }) => InputDecoration(
    hintText: hintText,
    hintStyle: context.cntText.body.copyWith(color: context.cnt.textTertiary),
    suffixIcon: suffixIcon,
    border: InputBorder.none,
    enabledBorder: InputBorder.none,
    disabledBorder: InputBorder.none,
    focusedBorder: InputBorder.none,
    errorBorder: InputBorder.none,
    focusedErrorBorder: InputBorder.none,
    filled: false,
    isDense: true,
    contentPadding: EdgeInsets.symmetric(vertical: _inset(context)),
  );

  @override
  State<CntFieldWell> createState() => _CntFieldWellState();
}

/// Avisa o controle de dentro que o poço já desenha o foco.
class _WellScope extends InheritedWidget {
  const _WellScope({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_WellScope>() != null;

  @override
  bool updateShouldNotify(_WellScope old) => false;
}

class _CntFieldWellState extends State<CntFieldWell> {
  bool _focused = false;
  bool _hovered = false;

  /// A última mudança veio do ponteiro: a borda responde em `instant`.
  bool _byHover = false;

  void _hover(bool on) => setState(() {
    _hovered = on;
    _byHover = true;
  });

  @override
  void didUpdateWidget(CntFieldWell oldWidget) {
    super.didUpdateWidget(oldWidget);
    _byHover = false;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final error = widget.errorText;
    final focus = _focused && widget.enabled;
    final edge = error != null
        ? BorderSide(
            color: c.negative,
            width: focus ? CntStroke.focus : CntStroke.emphasis,
          )
        : focus
        ? BorderSide(color: c.primary, width: CntStroke.focus)
        : BorderSide(
            color: _hovered && widget.enabled && !widget.readOnly
                ? c.borderControl
                : c.borderStrong,
          );
    // `textTertiary` não alcança 4,5:1 sobre `elevated`.
    final unitStyle = t.label.copyWith(
      color: widget.readOnly ? c.textSecondary : c.textTertiary,
    );
    final message = error ?? widget.helperText;

    final motion = CntMotion.of(context);
    final well = AnimatedContainer(
      duration: _byHover ? motion.instant : motion.fast,
      curve: CntMotion.standard,
      constraints: BoxConstraints(minHeight: CntFieldWell.heightOf(context)),
      padding: widget.padding,
      // O traço fica por cima: mudar a espessura não desloca o conteúdo.
      foregroundDecoration: CntShape.box(
        radius: CntRadius.controls,
        side: edge,
      ),
      decoration: CntShape.box(
        color: widget.readOnly ? c.elevated : c.fieldWell,
        radius: CntRadius.controls,
        shadows: [
          if (focus)
            BoxShadow(
              color: error != null ? c.negativeSoft : c.primarySoft,
              spreadRadius: 3,
            ),
        ],
      ),
      child: Row(
        spacing: CntSpace.x2,
        children: [
          ?widget.leading,
          if (widget.prefixText != null)
            Text(widget.prefixText!, style: unitStyle),
          Expanded(child: _WellScope(child: widget.child)),
          if (widget.suffixText != null)
            Text(widget.suffixText!, style: unitStyle),
          ?widget.trailing,
        ],
      ),
    );

    final field = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.labelVisible) ...[
          ExcludeSemantics(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: CntSpace.x2,
              runSpacing: CntSpace.x0_5,
              children: [
                Text.rich(
                  TextSpan(
                    text: widget.label,
                    children: [
                      if (widget.optional)
                        TextSpan(
                          text: ' (opcional)',
                          style: TextStyle(color: c.textTertiary),
                        ),
                    ],
                  ),
                  style: t.label,
                ),
                if (widget.readOnly)
                  Icon(
                    LucideIcons.lock,
                    size: CntSize.iconXs,
                    color: c.textSecondary,
                  )
                else if (widget.hint != null)
                  Text(widget.hint!, style: t.caption),
              ],
            ),
          ),
          SizedBox(height: context.cntDensity.labelGap),
        ],
        Semantics(
          label: [
            widget.label,
            if (widget.optional) 'opcional',
            if (!widget.readOnly && widget.enabled && widget.hint != null)
              widget.hint!,
          ].join(', '),
          enabled: widget.enabled,
          readOnly: widget.readOnly,
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            includeSemantics: false,
            onFocusChange: (focused) {
              setState(() {
                _focused = focused;
                _byHover = false;
              });
              if (!focused) widget.onBlur?.call();
            },
            child: MouseRegion(
              onEnter: (_) => _hover(true),
              onExit: (_) => _hover(false),
              child: widget.wrapWell?.call(well) ?? well,
            ),
          ),
        ),
        if (message != null || widget.reserveMessage) ...[
          SizedBox(height: context.cntDensity.labelGap),
          if (message == null)
            ExcludeSemantics(child: Text(' ', style: t.caption))
          else
            Semantics(
              liveRegion: error != null,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CntSpace.x1,
                children: [
                  if (error != null)
                    Icon(
                      LucideIcons.circleAlert,
                      size: CntSize.iconXs,
                      color: c.negative,
                    ),
                  Expanded(
                    child: Text(
                      message,
                      style: t.caption.copyWith(
                        color: error == null ? null : c.negative,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
    return widget.enabled
        ? field
        : Opacity(opacity: CntOpacity.disabled, child: field);
  }
}

/// Lista de opções dentro de um [CntFieldWell]. Fora dele, desenha o próprio
/// anel de foco. Com valor obrigatório, use `CntSelectField`.
class CntDropdown<T> extends StatefulWidget {
  const CntDropdown({
    super.key,
    required this.value,
    this.items = const [],
    this.entries,
    required this.onChanged,
    this.hint,
    this.label = 'Opções',
  });

  final T? value;

  /// No lugar do valor, quando nenhuma opção corresponde a ele.
  final Widget? hint;
  final List<DropdownMenuItem<T>> items;

  /// Linhas com grupo e divisor, no lugar de [items]. A marca vem de [value].
  final List<CntMenuEntry<T>>? entries;
  final ValueChanged<T?>? onChanged;

  /// Nome da lista no leitor de tela.
  final String label;

  @override
  State<CntDropdown<T>> createState() => _CntDropdownState<T>();
}

class _CntDropdownState<T> extends State<CntDropdown<T>> {
  final _node = FocusNode();
  bool _focused = false, _hovered = false;

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  static String _textOf(Widget? child) => switch (child) {
    Text(:final data?) => data,
    Padding(:final child) => _textOf(child),
    _ => '',
  };

  late List<CntMenuEntry<T>> _entries;

  List<CntMenuEntry<T>> _read() => [
    if (widget.entries case final entries?)
      for (final entry in entries)
        if (entry is CntMenuItem<T>)
          CntMenuItem(
            value: entry.value,
            label: entry.label,
            child: entry.child,
            icon: entry.icon,
            enabled: entry.enabled,
            checked: entry.value == widget.value,
          )
        else
          entry
    else
      for (final item in widget.items)
        CntMenuItem(
          value: item.value as T,
          label: _textOf(item.child),
          child: item.child,
          enabled: item.enabled,
          checked: item.value == widget.value,
        ),
  ];

  Future<void> _open() async {
    _node.requestFocus();
    final choice = await openCntMenu<T>(
      context,
      entries: _entries,
      label: widget.label,
      choice: true,
      matchWidth: true,
    );
    if (choice != null && mounted) widget.onChanged?.call(choice.$1);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    _entries = _read();
    final enabled = widget.onChanged != null && _entries.isNotEmpty;
    final chosen = _entries
        .whereType<CntMenuItem<T>>()
        .where((item) => item.checked!)
        .firstOrNull;
    final trigger = Semantics(
      button: true,
      enabled: enabled,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          focusNode: _node,
          onTap: enabled ? _open : null,
          onFocusChange: (focused) => setState(() => _focused = focused),
          onHover: (hovered) => setState(() => _hovered = hovered),
          borderRadius: CntRadius.controls,
          splashFactory: NoSplash.splashFactory,
          hoverColor: Colors.transparent,
          focusColor: Colors.transparent,
          highlightColor: Colors.transparent,
          mouseCursor: enabled
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: CntFieldWell.heightOf(context),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: CntSpace.x3),
              child: Row(
                spacing: CntSpace.x2,
                children: [
                  Expanded(
                    child: DefaultTextStyle(
                      style: context.cntText.body.copyWith(
                        color: chosen == null
                            ? c.textTertiary
                            : enabled
                            ? c.textPrimary
                            : c.textSecondary,
                      ),
                      child: chosen == null
                          ? widget.hint ?? const SizedBox.shrink()
                          : chosen.child ?? Text(chosen.label),
                    ),
                  ),
                  if (enabled)
                    TweenAnimationBuilder<Color?>(
                      tween: ColorTween(
                        end: _hovered ? c.textPrimary : c.textSecondary,
                      ),
                      duration: CntMotion.of(context).instant,
                      builder: (_, ink, _) => Icon(
                        LucideIcons.chevronDown,
                        size: CntSize.iconSm,
                        color: ink,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return CntFocusRing(
      focused: _focused && !_WellScope.of(context),
      child: !enabled
          ? trigger
          : CallbackShortcuts(
              bindings: {
                for (final key in [
                  LogicalKeyboardKey.arrowDown,
                  LogicalKeyboardKey.arrowUp,
                ])
                  SingleActivator(key): _open,
              },
              child: trigger,
            ),
    );
  }
}

/// Keep labels and error messages in their own column on wide forms.
class CntFieldPair extends StatelessWidget {
  const CntFieldPair({
    super.key,
    required this.first,
    required this.second,
    this.minFieldWidth = 204,
  });
  final double minFieldWidth;
  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final stack =
          box.maxWidth <
          MediaQuery.textScalerOf(context)
              .scale(minFieldWidth * 2 + CntSpace.x3);
      return Flex(
        direction: stack ? Axis.vertical : Axis.horizontal,
        crossAxisAlignment: stack
            ? CrossAxisAlignment.stretch
            : CrossAxisAlignment.start,
        spacing: CntSpace.x3,
        children: [
          Flexible(flex: stack ? 0 : 1, fit: FlexFit.tight, child: first),
          Flexible(flex: stack ? 0 : 1, fit: FlexFit.tight, child: second),
        ],
      );
    },
  );
}
