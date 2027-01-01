import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/preferences/layout_rows.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_handle.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_hidden.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_menu.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/shell_overlay_scope.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

part 'cnt_arrange_render.dart';
part 'cnt_arrange_frame.dart';

/// Os blocos de uma tela em linhas de 12 colunas, na ordem de [layout].
///
/// Com [arranging], cada bloco ganha alça, menu e largura, e mostra só o começo
/// do conteúdo. Fora dele, e com [lazy], um bloco só é montado quando a rolagem
/// chega perto, e continua montado depois. Mover muda a posição e não o lugar na árvore: o bloco guarda o
/// estado, e um quadro embutido não recarrega.
class CntArrangeBoard extends StatefulWidget {
  const CntArrangeBoard({
    super.key,
    required this.specs,
    required this.layout,
    required this.blocks,
    required this.onChanged,
    this.arranging = false,
    this.beside,
    this.grid,
    this.lazy = false,
    this.onHold,
    this.onHolding,
    this.lifted,
    this.resizing,
  });

  final List<BlockSpec> specs;

  /// Já resolvido, com todos os ids de [specs].
  final ScreenLayout layout;

  /// Os blocos que a tela tem agora. Um id ausente não aparece nem em "Ocultos".
  final Map<String, Widget> blocks;

  /// O arranjo depois de soltar, escolher no menu ou usar o teclado.
  final ValueChanged<ScreenLayout> onChanged;
  final bool arranging;

  /// Ver [CntArrangeSurface.beside].
  final int? beside;

  /// Ver [CntArrangeSurface.grid].
  final CntArrangeGrid? grid;

  /// Ver [CntArrangeSurface.lazy].
  final bool lazy;

  /// Toque longo no título de um bloco, fora do modo. Quem recebe liga
  /// [arranging], e o bloco continua erguido sob o dedo.
  final VoidCallback? onHold;

  /// Um bloco foi erguido, ou mudou de largura, e depois foi solto. Enquanto
  /// dura, Esc devolve o bloco.
  final ValueChanged<bool>? onHolding;

  /// Bloco que abre erguido ou com as guias de largura. Só para o catálogo.
  final String? lifted, resizing;

  @override
  State<CntArrangeBoard> createState() => _CntArrangeBoardState();
}

enum _Do { up, down, first, toSide, toMain, hide, span }

typedef _Choice = (_Do, CntSpan?);

class _CntArrangeBoardState extends State<CntArrangeBoard>
    with TickerProviderStateMixin {
  final _grid = GlobalKey();
  final _hiddenPanel = GlobalKey();

  /// Canto do bloco erguido, nas coordenadas da grade. Muda a cada movimento do
  /// ponteiro e só repinta.
  final _float = ValueNotifier<Offset?>(null);
  final _overHidden = ValueNotifier(false);
  late final _settle = AnimationController(vsync: this, value: 1);
  late final Ticker _scroller = createTicker(_scrollStep);

  /// O arranjo enquanto um bloco está erguido ou muda de largura.
  ScreenLayout? _draft;
  String? _held, _sizing;
  bool _byKeyboard = false;

  Offset _pointer = Offset.zero, _grab = Offset.zero;

  /// Onde o toque longo ergueu o bloco. Até o dedo se mover, nada troca de
  /// lugar, mesmo que a rolagem não alcance o bloco.
  Offset? _heldAt;
  double _sizeFrom = 0;
  Duration _lastStep = Duration.zero;
  ScrollPosition? _scroll;

  ScreenLayout get _layout => _draft ?? widget.layout;
  Set<String> get _present => widget.blocks.keys.toSet();
  _RenderBoard get _board =>
      _grid.currentContext!.findRenderObject()! as _RenderBoard;
  BlockSpec _spec(String id) => widget.specs.firstWhere((s) => s.id == id);
  CntSpan _span(String id) => _layout.spans[id] ?? _spec(id).span;

  bool _allowsSizes(BlockSpec spec) =>
      spec.spans.length > 1 ||
      (spec.spans.isNotEmpty && !spec.spans.contains(spec.span));

  @override
  void initState() {
    super.initState();
    _held = widget.lifted;
    _sizing = widget.resizing;
    if (_held != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _held == null) return;
        _float.value =
            _board.slotOf(_held!).topLeft +
            const Offset(CntSpace.x6, CntSpace.x6);
      });
    }
  }

  @override
  void didUpdateWidget(CntArrangeBoard old) {
    super.didUpdateWidget(old);
    if (old.arranging && !widget.arranging) _release();
    if (widget.arranging && old.arranging && old.layout != widget.layout) {
      // Desfazer, restaurar e mostrar: o bloco desliza até o lugar novo.
      if (_draft == null) _slide();
    }
  }

  @override
  void dispose() {
    _unlisten();
    _scroller.dispose();
    _settle.dispose();
    _float.dispose();
    _overHidden.dispose();
    super.dispose();
  }

  void _listen() {
    widget.onHolding?.call(true);
    _scroll = Scrollable.maybeOf(context)?.position?..addListener(_follow);
    HardwareKeyboard.instance.addHandler(_onEscape);
  }

  void _unlisten() {
    _scroll?.removeListener(_follow);
    _scroll = null;
    HardwareKeyboard.instance.removeHandler(_onEscape);
  }

  /// A tela em volta também ouve Esc, e pode ouvir depois deste bloco.
  void _holdingEnds() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && _held == null && _sizing == null) {
      widget.onHolding?.call(false);
    }
  });

  /// Larga tudo sem gravar.
  void _release() {
    _unlisten();
    _holdingEnds();
    _scroller.stop();
    _draft = null;
    _held = _sizing = null;
    _byKeyboard = false;
    _heldAt = null;
    _float.value = null;
    _overHidden.value = false;
  }

  /// Os blocos partem de onde estão à vista e vão ao lugar novo.
  void _slide() {
    _board.hold();
    _settle
      ..duration = CntMotion.of(context).fast
      ..forward(from: 0);
  }

  bool _onEscape(KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return false;
    }
    _cancel();
    return true;
  }

  // Erguer, levar e soltar.

  void _lift(String id, Offset global) {
    if (_held != null || _sizing != null) return;
    CntHaptics.medium();
    _pointer = global;
    _grab = _board.globalToLocal(global) - _board.slotOf(id).topLeft;
    _float.value = _board.slotOf(id).topLeft;
    _listen();
    setState(() {
      _held = id;
      _draft = widget.layout;
    });
  }

  /// Entra no modo com o bloco já erguido. Os blocos encolhem, e a rolagem
  /// acompanha para o marcador ficar sob o dedo.
  void _hold(String id, Offset global) {
    _lift(id, global);
    _heldAt = global;
    widget.onHold?.call();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _held != id) return;
      _grab = Offset(
        math.min(_grab.dx, _board.slotOf(id).width),
        CntSize.touch / 2,
      );
      if (_scroll case final scroll?) {
        final at = _board.localToGlobal(_board.slotOf(id).topLeft).dy;
        scroll.jumpTo(
          (scroll.pixels + at - _pointer.dy + _grab.dy).clamp(
            scroll.minScrollExtent,
            scroll.maxScrollExtent,
          ),
        );
      }
      _follow();
    });
  }

  void _drag(Offset global) {
    if (_held == null || _byKeyboard) return;
    _pointer = global;
    if (_heldAt case final at? when (global - at).distance > kTouchSlop) {
      _heldAt = null;
    }
    _follow();
    if (_heldAt == null && _edgeSpeed() != 0 && !_scroller.isActive) {
      _lastStep = Duration.zero;
      _scroller.start();
    }
  }

  void _follow() {
    if (_held == null || _byKeyboard) return;
    final local = _board.globalToLocal(_pointer);
    _float.value = local - _grab;
    if (_heldAt == null) _aim(local);
  }

  /// Velocidade da rolagem, com sinal. Zero longe das bordas.
  double _edgeSpeed() {
    final view = Scrollable.maybeOf(context)?.context.findRenderObject();
    if (view is! RenderBox || !view.hasSize) return 0;
    final y = view.globalToLocal(_pointer).dy;
    double near(double distance) =>
        (1 - distance / CntArrange.edge).clamp(0, 1) * CntArrange.edgeSpeed;
    return near(view.size.height - y) - near(y);
  }

  void _scrollStep(Duration elapsed) {
    final seconds =
        (elapsed - _lastStep).inMicroseconds / Duration.microsecondsPerSecond;
    _lastStep = elapsed;
    final speed = _edgeSpeed();
    final scroll = _scroll;
    if (_held == null || scroll == null || speed == 0) return _scroller.stop();
    final to = (scroll.pixels + speed * seconds).clamp(
      scroll.minScrollExtent,
      scroll.maxScrollExtent,
    );
    // No fim da rolagem não há o que animar. O próximo movimento retoma.
    if (to == scroll.pixels) {
      if (seconds > 0) _scroller.stop();
      return;
    }
    scroll.jumpTo(to);
  }

  void _aim(Offset local) {
    final id = _held!, spec = _spec(id);
    final panel = _hiddenPanel.currentContext?.findRenderObject();
    _overHidden.value =
        spec.hideable &&
        panel is RenderBox &&
        (Offset.zero & panel.size).contains(panel.globalToLocal(_pointer));
    if (_overHidden.value || _board.slotOf(id).contains(local)) return;

    var next = _layout;
    final inSide = _board.sideArea?.contains(local) ?? false;
    if (_board.sideArea != null && inSide != next.inSide(id)) {
      if (!spec.sideable) return;
      next = next.toRegion(id, inSide ? BlockRegion.side : BlockRegion.main);
    }
    final target = _board.nearest(
      local,
      among: {
        for (final other in next.visible(_present))
          if (other != id &&
              (_board.sideArea == null || next.inSide(other) == inSide))
            other,
      },
    );
    if (target != null) {
      final rect = _board.slotOf(target);
      // À direita de um bloco que não fecha a linha, o lugar é depois dele.
      final before = _board.sharesRow(target) || local.dx > rect.right
          ? local.dx < rect.center.dx
          : local.dy < rect.center.dy;
      next = before
          ? next.moveBefore(id, target, _present)
          : next.moveAfter(id, target);
    }
    if (_sameView(next, _layout)) return;
    CntHaptics.selection();
    _slide();
    setState(() => _draft = next);
  }

  /// O que se vê é igual, mesmo que um bloco oculto tenha trocado de posição.
  bool _sameView(ScreenLayout a, ScreenLayout b) =>
      listEquals(a.visible(_present), b.visible(_present)) &&
      setEquals(a.side, b.side);

  void _drop() {
    final id = _held;
    if (id == null) return;
    CntHaptics.light();
    _slide();
    final next = _overHidden.value ? widget.layout.hide(id) : _layout;
    _finish(id, next, hidden: _overHidden.value);
  }

  void _cancel() {
    if (_held == null && _sizing == null) return;
    _slide();
    setState(_release);
  }

  void _finish(String id, ScreenLayout next, {bool hidden = false}) {
    setState(_release);
    if (next != widget.layout) widget.onChanged(next);
    _announce(id, next, hidden: hidden);
  }

  // Largura.

  void _sizeStart(String id, Offset global) {
    if (_held != null || _sizing != null) return;
    CntHaptics.selection();
    _sizeFrom = _board.slotOf(id).left;
    _listen();
    setState(() {
      _sizing = id;
      _draft = widget.layout;
    });
  }

  void _sizeMove(Offset global) {
    final id = _sizing;
    if (id == null) return;
    final spec = _spec(id);
    final wanted = _board.globalToLocal(global).dx - _sizeFrom;
    double off(CntSpan span) => (_board.spanWidth(id, span) - wanted).abs();
    final span = CntSpan.values
        .where(spec.allows)
        .reduce((a, b) => off(b) < off(a) ? b : a);
    // A largura padrão que cresceu para fechar a linha não é a que se vê:
    // arrastar até ela é uma escolha.
    final grown =
        _layout.spans[id] == null &&
        _board.slotOf(id).width > _board.spanWidth(id, span) + CntSize.touch;
    if (span == _span(id) && !grown) return;
    CntHaptics.selection();
    _slide();
    setState(() => _draft = _layout.withSpan(spec, span));
  }

  void _sizeEnd() {
    final id = _sizing;
    if (id == null) return;
    CntHaptics.light();
    _finish(id, _layout);
  }

  KeyEventResult _sizeKey(String id, KeyEvent event) {
    final step = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowLeft => -1,
      LogicalKeyboardKey.arrowRight => 1,
      _ => 0,
    };
    if (event is KeyUpEvent || step == 0) return KeyEventResult.ignored;
    final allowed = CntSpan.values.where(_spec(id).allows).toList();
    final to = allowed.indexOf(_span(id)) + step;
    if (to >= 0 && to < allowed.length) {
      _slide();
      _finish(id, _layout.withSpan(_spec(id), allowed[to]));
    }
    return KeyEventResult.handled;
  }

  // Teclado.

  KeyEventResult _handleKey(String id, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final lifted = _held == id && _byKeyboard;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.space || LogicalKeyboardKey.enter:
        if (event is KeyRepeatEvent) break;
        if (lifted) {
          _drop();
        } else if (_held == null) {
          CntHaptics.medium();
          _listen();
          setState(() {
            _held = id;
            _byKeyboard = true;
            _draft = widget.layout;
          });
          _say('${_spec(id).title}, erguido. Use as setas para mover.');
        }
      case LogicalKeyboardKey.arrowUp || LogicalKeyboardKey.arrowLeft
          when lifted:
        _step(id, -1);
      case LogicalKeyboardKey.arrowDown || LogicalKeyboardKey.arrowRight
          when lifted:
        _step(id, 1);
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _step(String id, int step) {
    final next = _layout.moveBy(id, step, _present, sided: _sided);
    if (next == _layout) return;
    CntHaptics.selection();
    _slide();
    setState(() => _draft = next);
    _announce(id, next);
    _reveal(id);
  }

  /// A alça que perde o foco com o bloco erguido solta onde ele está.
  void _handleFocus(String id, bool focused) {
    if (!focused && _held == id && _byKeyboard) _drop();
  }

  void _reveal(String id) => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    _board.showOnScreen(
      rect: _board.slotOf(id),
      duration: CntMotion.of(context).fast,
    );
  });

  // Menu.

  void _choose(String id, _Choice choice) {
    final spec = _spec(id);
    final next = switch (choice) {
      (_Do.up, _) => _layout.moveBy(id, -1, _present, sided: _sided),
      (_Do.down, _) => _layout.moveBy(id, 1, _present, sided: _sided),
      (_Do.first, _) => _layout.moveBefore(
        id,
        _peers(id, sided: _sided).first,
        _present,
      ),
      (_Do.toSide, _) => _layout.toRegion(id, BlockRegion.side),
      (_Do.toMain, _) => _layout.toRegion(id, BlockRegion.main),
      (_Do.hide, _) => _layout.hide(id),
      (_Do.span, final span) => _layout.withSpan(spec, span!),
    };
    if (next == _layout) return;
    CntHaptics.light();
    _slide();
    _finish(id, next, hidden: choice.$1 == _Do.hide);
    if (choice.$1 != _Do.hide) _reveal(id);
  }

  /// Com uma coluna só, os blocos da lateral seguem a mesma ordem dos outros.
  bool get _sided => _board.sideArea != null;

  List<String> _peers(String id, {required bool sided}) => [
    for (final other in _layout.visible(_present))
      if (!sided || _layout.inSide(other) == _layout.inSide(id)) other,
  ];

  List<CntMenuEntry<_Choice>> _menu(String id, {required bool sided}) {
    final spec = _spec(id), peers = _peers(id, sided: sided);
    final first = peers.first == id, last = peers.last == id;
    final inSide = sided && _layout.inSide(id);
    CntMenuItem<_Choice> item(
      _Do act,
      String label,
      IconData icon, {
      bool enabled = true,
    }) => CntMenuItem(
      value: (act, null),
      label: label,
      icon: icon,
      enabled: enabled,
    );
    return [
      item(_Do.up, 'Mover para cima', LucideIcons.arrowUp, enabled: !first),
      item(_Do.down, 'Mover para baixo', LucideIcons.arrowDown, enabled: !last),
      item(
        _Do.first,
        'Mover para o início',
        LucideIcons.arrowUpToLine,
        enabled: !first,
      ),
      if (sided && spec.sideable)
        inSide
            ? item(
                _Do.toMain,
                'Mover para a área principal',
                LucideIcons.panelLeft,
              )
            : item(
                _Do.toSide,
                'Mover para a coluna lateral',
                LucideIcons.panelRight,
              ),
      if (_large && !inSide && _allowsSizes(spec)) ...[
        const CntMenuGroup('Largura'),
        for (final span in CntSpan.values.where(spec.allows))
          CntMenuItem(
            value: (_Do.span, span),
            label: span.label,
            checked: span == _span(id),
          ),
      ],
      if (spec.hideable) ...[
        const CntMenuDivider(),
        item(_Do.hide, 'Ocultar', LucideIcons.eyeOff),
      ],
    ];
  }

  // Leitor de tela.

  String _place(String id, ScreenLayout layout) {
    final visible = layout.visible(_present);
    final span = shownSpan(layout.spans[id] ?? _spec(id).span, _columns);
    return [
      _spec(id).title,
      'posição ${visible.indexOf(id) + 1} de ${visible.length}',
      if (_large) 'largura ${span.label.toLowerCase()}',
    ].join(', ');
  }

  /// O último bloco movido. Onde o sistema não aceita anúncio, o leitor lê a
  /// posição nova por ele.
  String? _moved;

  void _announce(String id, ScreenLayout layout, {bool hidden = false}) {
    _moved = id;
    _say(hidden ? '${_spec(id).title}, oculto' : _place(id, layout));
  }

  void _say(String message) {
    if (!MediaQuery.supportsAnnounceOf(context)) return;
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      Directionality.of(context),
    );
  }

  bool get _large =>
      CntLayoutForm.forWidth(MediaQuery.sizeOf(context).width) ==
      CntLayoutForm.large;

  int get _columns =>
      widget.grid?.columns ??
      layoutColumns(
        MediaQuery.sizeOf(context).width,
        MediaQuery.textScalerOf(context).scale(1),
      );

  @override
  Widget build(BuildContext context) {
    final arranging = widget.arranging;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final grid = widget.grid, sectionGap = context.cntDensity.sectionGap;
    final columns = _columns;
    final sideWidth = grid?.side;
    final sided =
        (sideWidth == null ? columns == CntSpan.full.columns : sideWidth > 0) &&
        widget.specs.any(
          (spec) => spec.sideable || spec.region == BlockRegion.side,
        );
    final layout = _layout;
    final visible = layout.visible(_present);
    PackItem item(String id) =>
        (id: id, span: _span(id), minWidth: _spec(id).minWidth);
    final held = _held;
    final openSide = sided && held != null && _spec(held).sideable;
    // Sem bloco na área principal, os da coluna ocupam a largura toda. Erguido,
    // um deles encontra as duas áreas.
    final alone = sided && !openSide && visible.every(layout.inSide);
    final split = sided && !alone;
    final c = context.cnt;
    final scroll = widget.lazy && !arranging
        ? Scrollable.maybeOf(context)?.position
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _Board(
          key: _grid,
          plan: _Plan(
            main: [
              for (final id in visible)
                if (alone)
                  (id: id, span: CntSpan.full, minWidth: 0)
                else if (!split || !layout.inSide(id))
                  item(id),
            ],
            side: [
              if (split)
                for (final id in visible)
                  if (layout.inSide(id)) item(id),
            ],
            exact: {...layout.spans.keys},
            // Vazia, a coluna só abre enquanto um bloco pode cair nela.
            openSide: openSide,
            beside: widget.beside,
            columns: columns,
            gap: grid?.gap ?? sectionGap,
            rowGap: grid?.rowGap ?? sectionGap,
            sideWidth: sideWidth,
            scale: scale,
          ),
          held: held,
          sizing: _sizing,
          sizingSpan: _sizing == null ? null : _span(_sizing!),
          float: _float,
          settle: _settle,
          colors: c,
          view: scroll == null || scroll.axis != Axis.vertical
              ? null
              : (scroll: scroll, height: MediaQuery.heightOf(context)),
          children: [
            // A ordem da árvore é fixa: só a posição muda.
            for (final spec in widget.specs)
              if (widget.blocks[spec.id] case final block?
                  when !layout.hidden.contains(spec.id))
                _Slot(
                  key: ValueKey(spec.id),
                  id: spec.id,
                  child: _Cell(
                    child: _frame(spec, block, layout, sided, arranging),
                  ),
                ),
          ],
        ),
        if (arranging)
          Padding(
            padding: EdgeInsets.only(top: context.cntDensity.sectionGap),
            child: ValueListenableBuilder(
              valueListenable: _overHidden,
              builder: (_, over, _) => CntArrangeHidden(
                key: _hiddenPanel,
                highlighted: over,
                hidden: {
                  for (final id in layout.hiddenIn(_present))
                    id: _spec(id).title,
                },
                onShow: (id) {
                  _slide();
                  _finish(id, _layout.show(id));
                },
              ),
            ),
          ),
      ],
    );
  }

  Widget _frame(
    BlockSpec spec,
    Widget block,
    ScreenLayout layout,
    bool sided,
    bool arranging,
  ) {
    final id = spec.id;
    final inSide = sided && layout.inSide(id);
    final sizes = _large && !inSide && _allowsSizes(spec);
    return _HoldZone(
      onHold: widget.onHold == null || (arranging && _held == null)
          ? null
          : (global) => _hold(id, global),
      onMove: _drag,
      onEnd: _drop,
      onCancel: _cancel,
      child: _Frame(
        preview: !arranging
            ? null
            : _large
            ? CntArrange.preview
            : CntArrange.previewPhone,
        fade: context.cnt.canvas,
        header: arranging
            ? _BlockHeader(
                spec: spec,
                label: _place(id, layout),
                live: _moved == id && !MediaQuery.supportsAnnounceOf(context),
                span: _large && !inSide ? shownSpan(_span(id), _columns) : null,
                lifted: _held == id,
                menu: _menu(id, sided: sided),
                onChoose: (choice) => _choose(id, choice),
                onLift: (at) => _lift(id, at),
                onMove: _drag,
                onDrop: _drop,
                onCancel: _cancel,
                onKey: (event) => _handleKey(id, event),
                onFocus: (focused) => _handleFocus(id, focused),
              )
            : null,
        grip: arranging && sizes
            ? _WidthGrip(
                label: 'Largura de ${spec.title}',
                value: _span(id).label,
                active: _sizing == id,
                onStart: (at) => _sizeStart(id, at),
                onMove: _sizeMove,
                onEnd: _sizeEnd,
                onCancel: _cancel,
                onKey: (event) => _sizeKey(id, event),
              )
            : null,
        body: _Inert(
          key: const ValueKey('body'),
          inert: arranging,
          child: block,
        ),
      ),
    );
  }
}

/// Dentro do modo, o conteúdo não recebe toque, foco nem leitura. A estrutura é
/// a mesma fora dele, para o bloco não ser montado de novo.
class _Inert extends StatelessWidget {
  const _Inert({super.key, required this.inert, required this.child});
  final bool inert;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: inert,
    child: ExcludeFocus(
      excluding: inert,
      child: ExcludeSemantics(
        excluding: inert,
        child: ShellOverlayScope(
          covered: inert || ShellOverlayScope.coveredOf(context),
          child: child,
        ),
      ),
    ),
  );
}
