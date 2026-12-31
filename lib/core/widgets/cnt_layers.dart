part of 'cnt_primitives.dart';

/// Largura mínima do painel lateral. Acima dela, ele ocupa metade da janela,
/// até 960 px.
enum CntPanelSize {
  sm(CntSize.drawerMin),
  md(640),
  lg(720);

  const CntPanelSize(this.width);
  final double width;
}

enum CntDialogSize {
  standard(CntSize.dialog),
  wide(CntSize.dialogWide);

  const CntDialogSize(this.width);
  final double width;
}

/// Fim de uma folha acima da barra do sistema e do teclado.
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
        ? keyboardBottom + CntSpace.x3
        : (systemBottom > 0
              ? systemBottom + minBottomPadding
              : minBottomPadding);

    return Padding(
      padding: EdgeInsets.only(bottom: extraBottom),
      child: child,
    );
  }
}

/// Rota de painel, folha e diálogo. Sai mais depressa do que entra e mantém o
/// Tab dentro da camada. O véu esmaece com a curva da camada. Ao fechar, o foco
/// volta a quem o tinha.
class _LayerRoute<T> extends RawDialogRoute<T> {
  _LayerRoute({
    required super.pageBuilder,
    required super.transitionBuilder,
    required super.barrierLabel,
    required super.barrierColor,
    super.barrierDismissible,
    required Duration open,
    required this.close,
  }) : super(
         transitionDuration: open,
         traversalEdgeBehavior: TraversalEdgeBehavior.closedLoop,
       );

  final Duration close;

  @override
  Duration get reverseTransitionDuration => close;

  @override
  Curve get barrierCurve => CntMotion.enter;
}

/// Entra com `enter` e sai com `exit`.
class _LayerMotion extends StatefulWidget {
  const _LayerMotion({required this.animation, required this.builder});

  final Animation<double> animation;
  final Widget Function(BuildContext context, Animation<double> curved) builder;

  @override
  State<_LayerMotion> createState() => _LayerMotionState();
}

class _LayerMotionState extends State<_LayerMotion> {
  late final _curved = CurvedAnimation(
    parent: widget.animation,
    curve: CntMotion.enter,
    reverseCurve: CntMotion.exit.flipped,
  );

  @override
  void dispose() {
    _curved.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _curved);
}

/// Largura do painel aberto em volta. O painel de cima cobre o de baixo.
class _PanelScope extends InheritedWidget {
  const _PanelScope({required this.width, required super.child});

  final double width;

  @override
  bool updateShouldNotify(_PanelScope old) => width != old.width;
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
}) => _showPanel<T>(
  context: context,
  builder: builder,
  closeLabel: closeLabel,
  width: width,
  maxWidth: maxWidth,
  useRootNavigator: useRootNavigator,
);

bool _narrow(BuildContext context) =>
    MediaQuery.sizeOf(context).width < AppLayoutTokens.tabletMinWidth;

/// [sheet] mantém a folha inferior em qualquer largura. Com [hug], a folha tem
/// a altura do conteúdo, até 90% da tela. Sem ele, tem sempre os 90%.
Future<T?> _showPanel<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  required String closeLabel,
  required bool useRootNavigator,
  double width = AppLayoutTokens.drawerMinWidth,
  double? maxWidth,
  bool sheet = false,
  bool hug = false,
}) {
  final contentKey = GlobalKey();
  final motion = CntMotion.of(context);
  final under = context.getInheritedWidgetOfExactType<_PanelScope>();
  final least = math.max(width, under?.width ?? 0);
  return Navigator.of(context, rootNavigator: useRootNavigator).push(
    _LayerRoute<T>(
      barrierLabel: closeLabel,
      // O painel de baixo já escureceu a tela, e o de cima o cobre inteiro.
      barrierColor: under != null && !sheet && !_narrow(context)
          ? null
          : context.cnt.scrim,
      open: motion.slow,
      close: motion.base,
      pageBuilder: (ctx, _, _) {
        final mq = MediaQuery.of(ctx);
        final bottom = sheet || _narrow(ctx);
        final wide = AppLayoutTokens.drawerWidth(
          mq.size.width,
          minimum: least,
        ).clamp(0.0, math.max(maxWidth ?? double.infinity, under?.width ?? 0));
        final content = Material(
          key: contentKey,
          color: Colors.transparent,
          child: _PanelScope(
            width: bottom ? 0 : wide.toDouble(),
            child: CntGround(
              CntGroundTone.surface,
              child: CntModalEscape(
                child: CntLoadingHost(child: Builder(builder: builder)),
              ),
            ),
          ),
        );
        return SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
            child: Align(
              alignment: bottom
                  ? Alignment.bottomCenter
                  : Alignment.centerRight,
              child: bottom
                  ? LayoutBuilder(
                      builder: (_, box) => _Sheet(
                        constraints: BoxConstraints(
                          minWidth: math.min(box.maxWidth, _Sheet.maxWidth),
                          maxWidth: _Sheet.maxWidth,
                          minHeight: hug ? 0 : box.maxHeight * .9,
                          maxHeight: box.maxHeight * .9,
                        ),
                        child: content,
                      ),
                    )
                  : SizedBox(
                      key: const ValueKey('cnt-detail-drawer'),
                      width: wide.toDouble(),
                      height: double.infinity,
                      child: content,
                    ),
            ),
          ),
        );
      },
      transitionBuilder: (_, animation, _, child) => _LayerMotion(
        animation: animation,
        builder: (ctx, curved) => SlideTransition(
          position: Tween(
            begin: sheet || _narrow(ctx)
                ? const Offset(0, 1)
                : const Offset(1, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      ),
    ),
  );
}

/// Folha inferior com alça. Arrastar para baixo pede para fechar.
class _Sheet extends StatefulWidget {
  const _Sheet({required this.constraints, required this.child});

  /// No celular ocupa a largura toda. Numa janela larga, fica no centro.
  static const maxWidth = AppLayoutTokens.tabletMinWidth;

  final BoxConstraints constraints;
  final Widget child;

  @override
  State<_Sheet> createState() => _SheetState();
}

class _SheetState extends State<_Sheet> with SingleTickerProviderStateMixin {
  late final _drag = AnimationController(vsync: this, value: 1);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _drag.duration = CntMotion.of(context).slow;
  }

  /// O resto do caminho de volta, com a duração e a curva de quem sobe.
  void _return() => _drag.animateTo(1, curve: CntMotion.enter);

  void _released(DragEndDetails _, {required bool isClosing}) {
    if (!isClosing) return _return();
    // O Material lança a folha para baixo. Com movimento reduzido ela espera no
    // lugar, e a rota some na hora ou pergunta antes.
    if (MediaQuery.disableAnimationsOf(context)) _drag.value = 1;
  }

  Future<void> _dismiss() async {
    final route = ModalRoute.of(context);
    if (route?.isCurrent != true) return;
    // A PopScope may veto the drag or open a discard confirmation. Keep the
    // sheet in view until the route is actually dismissed.
    await Navigator.of(context).maybePop();
    if (mounted && route!.isActive) _return();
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
      // A sombra e o contorno são do conteúdo.
      shape: const RoundedRectangleBorder(),
      showDragHandle: false,
      constraints: widget.constraints,
      onDragEnd: _released,
      onClosing: _dismiss,
      builder: (context) => Stack(
        fit: StackFit.passthrough,
        children: [
          widget.child,
          Positioned(
            top: CntSpace.x2,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: context.cnt.borderControl,
                    borderRadius: CntRadius.pills,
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

/// Detalhe ou formulário sem sair da tela. No celular, vira folha inferior. O
/// título e o rodapé ficam presos e o conteúdo rola.
///
/// [size] é a largura mínima. [width], à mão, só vale se for maior.
///
/// Enquanto [unsaved] for verdadeiro, fechar por qualquer caminho pergunta
/// antes de descartar. Quem grava fecha com `Navigator.pop`, que não pergunta.
///
/// Aberto de dentro de outro painel, cobre o primeiro e traz "Voltar" no lugar
/// de fechar. Não passe de dois níveis.
Future<T?> showCntRightDrawer<T>({
  required BuildContext context,
  required String title,
  String? subtitle,
  required Widget body,
  Widget? footer,
  CntPanelSize size = CntPanelSize.sm,
  double? width,
  double? maxWidth,
  bool scrollBody = true,
  bool useRootNavigator = true,
  String closeLabel = 'Fechar painel',
  ValueListenable<bool>? unsaved,
}) {
  final nested = context.getInheritedWidgetOfExactType<_PanelScope>() != null;
  return _showPanel<T>(
    context: context,
    builder: (_) => _PanelFrame(
      title: title,
      subtitle: subtitle,
      body: body,
      footer: footer,
      scrollBody: scrollBody,
      closeLabel: closeLabel,
      nested: nested,
      unsaved: unsaved,
    ),
    width: math.max(size.width, width ?? 0),
    maxWidth: maxWidth,
    closeLabel: closeLabel,
    useRootNavigator: useRootNavigator,
    hug: scrollBody,
  );
}

/// Folha inferior em qualquer largura, com a altura do conteúdo, até 90% da
/// tela. Para o que é do celular, como a folha "Mais". Detalhe e formulário
/// usam [showCntRightDrawer], que já vira folha.
Future<T?> showCntSheet<T>({
  required BuildContext context,
  required String title,
  String? subtitle,
  required Widget body,
  Widget? footer,
  bool scrollBody = true,
  bool useRootNavigator = true,
  String closeLabel = 'Fechar',
  ValueListenable<bool>? unsaved,
}) => _showPanel<T>(
  context: context,
  builder: (_) => _PanelFrame(
    title: title,
    subtitle: subtitle,
    body: body,
    footer: footer,
    scrollBody: scrollBody,
    closeLabel: closeLabel,
    unsaved: unsaved,
    sheet: true,
  ),
  closeLabel: closeLabel,
  useRootNavigator: useRootNavigator,
  sheet: true,
  hug: scrollBody,
);

/// Superfície, cabeçalho, corpo e rodapé do painel e da folha.
class _PanelFrame extends StatefulWidget {
  const _PanelFrame({
    required this.title,
    required this.subtitle,
    required this.body,
    required this.footer,
    required this.scrollBody,
    required this.closeLabel,
    required this.unsaved,
    this.nested = false,
    this.sheet = false,
  });

  final String title, closeLabel;
  final String? subtitle;
  final Widget body;
  final Widget? footer;
  final bool scrollBody, nested, sheet;
  final ValueListenable<bool>? unsaved;

  @override
  State<_PanelFrame> createState() => _PanelFrameState();
}

class _PanelFrameState extends State<_PanelFrame> {
  /// Há conteúdo passando por baixo do cabeçalho.
  final _under = ValueNotifier(false);
  bool _asking = false;

  @override
  void dispose() {
    _under.dispose();
    super.dispose();
  }

  bool _track(ScrollMetrics metrics, int depth) {
    if (depth == 0 && metrics.axis == Axis.vertical) {
      _under.value = metrics.extentBefore > 0;
    }
    return false;
  }

  Future<void> _askToDiscard() async {
    if (_asking || widget.unsaved?.value != true) return;
    _asking = true;
    final discard = await showCntDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (_) => const CntActionDialog(
        title: 'Descartar alterações?',
        icon: CntIcons.warning,
        destructive: true,
        content: Text('O que você preencheu não será salvo.'),
        action: 'Descartar',
        cancelLabel: 'Continuar editando',
      ),
    );
    _asking = false;
    if (discard == true &&
        mounted &&
        ModalRoute.of(context)?.isCurrent == true) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final frame = _frame(context);
    final unsaved = widget.unsaved;
    if (unsaved == null) return frame;
    return ValueListenableBuilder(
      valueListenable: unsaved,
      child: frame,
      builder: (_, changed, child) => PopScope<Object?>(
        canPop: !changed,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _askToDiscard();
        },
        child: child!,
      ),
    );
  }

  Widget _frame(BuildContext context) {
    final c = context.cnt;
    final mq = MediaQuery.of(context);
    final sheet = widget.sheet || _narrow(context);
    final footer = widget.footer;
    final bottomInset = mq.viewInsets.bottom == 0 ? mq.viewPadding.bottom : 0.0;
    // Um corpo com rolagem própria já traz parte da margem.
    final inset = !widget.scrollBody
        ? CntSpace.x3
        : sheet
        ? CntSpace.x4
        : CntSpace.x6;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: CntElevation.floating.decoration(
        c,
        sheet ? CntRadius.sheets : CntRadius.sidePanel,
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          // Keep the close action and the form reachable with the keyboard
          // open, even if the title or footer wraps at larger text scales.
          final short = box.maxHeight < 340;
          final compact = short || context.cntDensity.compact;
          final gap = compact ? CntSpace.x2 : CntSpace.x4;
          final padding = EdgeInsets.fromLTRB(
            inset,
            short ? CntSpace.x2 : inset,
            inset,
            inset + (footer == null ? CntSpace.x1 + bottomInset : 0),
          );
          final body = NotificationListener<ScrollMetricsNotification>(
            onNotification: (note) => _track(note.metrics, note.depth),
            child: NotificationListener<ScrollUpdateNotification>(
              onNotification: (note) => _track(note.metrics, note.depth),
              child: Material(
                color: Colors.transparent,
                child: widget.scrollBody
                    ? SingleChildScrollView(
                        padding: padding,
                        child: widget.body,
                      )
                    : Padding(padding: padding, child: widget.body),
              ),
            ),
          );

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  widget.nested ? CntSpace.x2 : inset,
                  sheet ? (short ? CntSpace.x3 : CntSpace.x5) : gap,
                  CntSpace.x3,
                  gap,
                ),
                child: _header(context, box.maxHeight * .3, compact: compact),
              ),
              ValueListenableBuilder(
                valueListenable: _under,
                builder: (context, under, divider) => AnimatedOpacity(
                  opacity: under ? 1 : 0,
                  duration: CntMotion.of(context).instant,
                  curve: under ? CntMotion.enter : CntMotion.exit,
                  child: divider,
                ),
                child: const CntDivider(),
              ),
              // O mesmo widget nas duas formas: trocá-lo apagaria o rascunho.
              Flexible(
                fit: sheet && widget.scrollBody ? FlexFit.loose : FlexFit.tight,
                child: body,
              ),
              if (footer != null) ...[
                const CntDivider(),
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: box.maxHeight * .36),
                  child: SingleChildScrollView(
                    primary: false,
                    padding: EdgeInsets.fromLTRB(
                      inset,
                      compact ? CntSpace.x2 : CntSpace.x3,
                      inset,
                      gap + bottomInset,
                    ),
                    child: footer,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _header(
    BuildContext context,
    double maxHeight, {
    required bool compact,
  }) {
    final t = context.cntText;
    final subtitle = widget.subtitle?.trim() ?? '';
    final leave = CntIconButton(
      icon: widget.nested ? LucideIcons.arrowLeft : CntIcons.close,
      tooltip: widget.nested ? 'Voltar' : widget.closeLabel,
      onPressed: () => Navigator.of(context).maybePop(),
    );
    return Row(
      spacing: widget.nested ? CntSpace.x1 : CntSpace.x3,
      children: [
        if (widget.nested) leave,
        Expanded(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: SingleChildScrollView(
              primary: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CntSpace.x1,
                children: [
                  Semantics(
                    header: true,
                    namesRoute: true,
                    child: Text(
                      widget.title,
                      style: compact ? t.sectionTitle : t.pageTitle,
                    ),
                  ),
                  if (subtitle.isNotEmpty) Text(subtitle, style: t.caption),
                ],
              ),
            ),
          ),
        ),
        if (!widget.nested) leave,
      ],
    );
  }
}

/// Abre um [CntDialog] ou um `CntActionDialog`. Diálogo é para decidir ou
/// confirmar: formulário com mais de três campos vai para o painel lateral.
///
/// Sem [safeArea], a camada vai até a borda da tela e quem usa cuida do recuo.
Future<T?> showCntDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
  bool safeArea = true,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final motion = CntMotion.of(context);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return navigator.push(
    _LayerRoute<T>(
      barrierLabel: 'Fechar',
      barrierColor: context.cnt.scrim,
      barrierDismissible: barrierDismissible,
      open: motion.base,
      close: motion.fast,
      pageBuilder: (_, _, _) => SafeArea(
        left: safeArea,
        top: safeArea,
        right: safeArea,
        bottom: safeArea,
        child: themes.wrap(CntModalEscape(child: Builder(builder: builder))),
      ),
      transitionBuilder: (_, animation, _, child) => _LayerMotion(
        animation: animation,
        builder: (_, curved) => FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween(begin: .96, end: 1.0).animate(curved),
            child: child,
          ),
        ),
      ),
    ),
  );
}

/// Superfície do diálogo, com conteúdo livre. Para uma pergunta com duas
/// respostas, use `CntActionDialog`.
class CntDialog extends StatelessWidget {
  const CntDialog({
    super.key,
    required this.child,
    this.size = CntDialogSize.standard,
    this.width,
    this.padding,
  });

  final Widget child;
  final CntDialogSize size;

  /// No lugar de [size], quando o conteúdo tem largura própria.
  final double? width;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final width = this.width ?? size.width;
    return Dialog(
      insetPadding: const EdgeInsets.all(CntSpace.x6),
      constraints: BoxConstraints(maxWidth: width),
      child: CntGround(
        CntGroundTone.surface,
        child: SizedBox(
          width: width,
          // Recortar a camada inteira apagaria a sombra dela.
          child: ClipRSuperellipse(
            borderRadius: CntRadius.dialogs,
            child: SingleChildScrollView(
              padding:
                  padding ??
                  EdgeInsets.all(_narrow(context) ? CntSpace.x5 : CntSpace.x6),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Keyboard equivalent of system back for non-dismissible modal barriers.
/// maybePop preserves PopScope guards during writes and nested confirmations.
///
/// O escopo próprio segura o foco dentro da camada quando ele é solto, para o
/// Esc continuar valendo.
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
    child: FocusScope(autofocus: true, child: child),
  );
}
