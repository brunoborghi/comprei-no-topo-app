import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_tip_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_board.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_hidden.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_scope.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// O modo Organizar de uma tela: guarda o rascunho, mostra a barra e pergunta
/// antes de descartar. `CntPageScaffold` já o traz; uma tela com andaime próprio
/// o põe em volta do conteúdo, com [CntArrangeBlocks] dentro.
class CntArrangeHost extends StatefulWidget {
  const CntArrangeHost({
    super.key,
    required this.surface,
    required this.child,
    this.panel = false,
  });

  final CntArrangeSurface surface;

  /// Num painel aberto ao lado ou por cima de outra tela. O cabeçalho e a busca
  /// continuam a organizar a de trás, e o painel traz a própria entrada, que
  /// chama `ArrangeHubState.panel`.
  final bool panel;

  /// Ocupa a altura que sobra da barra.
  final Widget child;

  @override
  State<CntArrangeHost> createState() => _CntArrangeHostState();
}

class _CntArrangeHostState extends State<CntArrangeHost>
    implements ArrangeHost {
  final _cubit = ArrangeCubit();
  ArrangeHub? _hub;
  bool _seen = false, _asking = false, _crossed = false;

  /// Quem mostra a dica do toque longo: uma tela pode ter mais de uma grade.
  Object? _tip;

  @override
  CntArrangeSurface get surface => widget.surface;

  @override
  bool get panel => widget.panel;

  @override
  bool get arranging => _cubit.state.active;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onEscape);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _hub = context.read<ArrangeHub?>();
    final seen = TickerMode.valuesOf(context).enabled;
    if (seen != _seen) {
      _seen = seen;
      if (!seen) _cubit.forget();
      _later(_tell);
    }
    final form = CntLayoutForm.forWidth(MediaQuery.sizeOf(context).width);
    final crossed = arranging && form != _cubit.state.form;
    if (crossed && !_crossed) _later(leave);
    _crossed = crossed;
  }

  @override
  void didUpdateWidget(CntArrangeHost old) {
    super.didUpdateWidget(old);
    if (old.surface.id == surface.id) return;
    _cubit.forget();
    _later(_tell);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onEscape);
    final hub = _hub;
    WidgetsBinding.instance.addPostFrameCallback((_) => hub?.hide(this));
    _cubit.close();
    super.dispose();
  }

  void _later(VoidCallback act) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) act();
      });

  void _tell() => _seen ? _hub?.show(this) : _hub?.hide(this);

  bool _onEscape(KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape ||
        !arranging ||
        !_seen ||
        _cubit.holding ||
        ModalRoute.isCurrentOf(context) == false) {
      return false;
    }
    leave();
    return true;
  }

  /// Um modo por vez: se outro estiver aberto, ele sai antes, e pergunta se
  /// houver o que descartar.
  @override
  Future<void> start() async {
    final hub = _hub;
    if (hub != null && hub.state.active && !arranging) {
      if (!await hub.leave() || !mounted) return;
    }
    _cubit.start(CntLayoutForm.forWidth(MediaQuery.sizeOf(context).width));
    context.read<ArrangeTipCubit?>()?.dismiss();
    _hub?.refresh();
  }

  @override
  void cancel() {
    _cubit.cancel();
    _hub?.refresh();
  }

  @override
  Future<bool> leave() async {
    if (_asking) return false;
    if (_cubit.changed) {
      _asking = true;
      final discard = await showCntDialog<bool>(
        context: context,
        builder: (_) => const CntActionDialog(
          title: 'Descartar organização?',
          icon: CntIcons.warning,
          destructive: true,
          content: Text('O que você mudou nesta tela não será salvo.'),
          action: 'Descartar',
          cancelLabel: 'Continuar organizando',
        ),
      );
      _asking = false;
      if (discard != true || !mounted) return false;
    }
    cancel();
    return true;
  }

  @override
  void reveal(String block) => _cubit.reveal(block);

  void _conclude() {
    final form = _cubit.state.form;
    final changes = _cubit.conclude();
    _hub?.refresh();
    context.read<LayoutCubit?>()?.save(form, changes);
  }

  Map<String, ArrangeOrigin> get _origins => {
    for (final part in [surface, ...surface.parts])
      ...context.arrangeOrigin(part, _cubit.state.form),
  };

  Widget _bar(BuildContext context) {
    final state = _cubit.state, origins = _origins;
    final lens = context.arrangeLens;
    return CntArrangeBar(
      screen: surface.title,
      form: state.form,
      lens: [surface, ...surface.parts].any((part) => part.byLens)
          ? lens
          : null,
      onUndo: state.canUndo ? _cubit.undo : null,
      onRestore:
          origins.entries.every(
            (origin) =>
                (state.drafts[origin.key] ?? origin.value.base) ==
                origin.value.standard,
          )
          ? null
          : () => _cubit.restore(origins),
      onCancel: leave,
      onConclude: _conclude,
    );
  }

  @override
  Widget build(BuildContext context) => BlocProvider<ArrangeCubit>.value(
    value: _cubit,
    child: BlocBuilder<ArrangeCubit, ArrangeState>(
      builder: (context, state) => PopScope<Object?>(
        canPop: !state.active,
        onPopInvokedWithResult: (popped, _) {
          if (!popped) leave();
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // O foco vem para a barra: o botão que abriu o modo saiu da tela.
            if (state.active)
              Focus(
                autofocus: true,
                skipTraversal: true,
                child: Builder(builder: _bar),
              ),
            Expanded(key: const ValueKey('page'), child: widget.child),
            if (state.active &&
                CntLayoutForm.forWidth(MediaQuery.sizeOf(context).width) ==
                    CntLayoutForm.phone)
              CntArrangeActions(onCancel: leave, onConclude: _conclude),
          ],
        ),
      ),
    ),
  );
}

/// Os blocos de [surface] no arranjo da pessoa, com a linha de ocultos no fim.
/// Precisa de um [CntArrangeHost] acima.
class CntArrangeBlocks extends StatefulWidget {
  const CntArrangeBlocks({
    super.key,
    required this.surface,
    required this.blocks,
  });

  final CntArrangeSurface surface;

  /// Os que a tela tem agora, por id. Um ausente não aparece nem em "Ocultos".
  final Map<String, Widget> blocks;

  @override
  State<CntArrangeBlocks> createState() => _CntArrangeBlocksState();
}

class _CntArrangeBlocksState extends State<CntArrangeBlocks> {
  /// O bloco mostrado por um caminho ganha a faixa sem ser montado de novo.
  final _keys = <String, GlobalKey>{};
  Set<String> _shown = const {};

  _CntArrangeHostState? get _host =>
      context.findAncestorStateOfType<_CntArrangeHostState>();

  void _start() => _host?.start();

  void _save(ScreenLayout? Function(ArrangeOrigin origin) next) {
    final form = CntLayoutForm.forWidth(MediaQuery.sizeOf(context).width);
    final origin = context.arrangeOrigin(widget.surface, form).entries.single;
    context.read<LayoutCubit?>()?.save(form, {origin.key: next(origin.value)});
  }

  void _keep(String id) {
    _save((origin) => storedLayout(origin.base.show(id), origin.standard));
  }

  /// Um bloco longe da tela ainda não foi montado: é alcançado uma tela por vez.
  Future<void> _goTo(Iterable<String> ids) async {
    final key = _keys[ids.firstOrNull], frames = WidgetsBinding.instance;
    await frames.endOfFrame;
    if (!mounted) return;
    while (key != null && key.currentContext == null) {
      final at = Scrollable.maybeOf(context)?.position;
      if (at == null || at.pixels >= at.maxScrollExtent) return;
      at.jumpTo(math.min(at.pixels + at.viewportDimension, at.maxScrollExtent));
      await frames.endOfFrame;
      if (!mounted) return;
    }
    final block = key?.currentContext;
    if (block == null || !block.mounted) return;
    await Scrollable.ensureVisible(block, duration: CntMotion.of(block).base);
  }

  @override
  Widget build(BuildContext context) {
    final CntArrangeBlocks(:surface, :blocks) = widget;
    final arranging = context.arranging;
    final busy =
        !arranging &&
        context.select<ArrangeHub?, bool>((hub) => hub?.state.active ?? false);
    final layout = context.arranged(surface);
    final present = blocks.keys.toSet();
    final hidden = layout.hiddenIn(present);
    final revealed = arranging
        ? const <String>{}
        : context.select<ArrangeCubit, Set<String>>((c) => c.state.revealed);
    if (revealed.difference(_shown) case final fresh when fresh.isNotEmpty) {
      _goTo(fresh);
    }
    _shown = revealed;
    var shown = layout;
    for (final id in revealed) {
      shown = shown.show(id);
    }

    Widget block(String id, Widget child) {
      final keyed = KeyedSubtree(
        key: _keys.putIfAbsent(id, GlobalKey.new),
        child: child,
      );
      if (!revealed.contains(id) || !hidden.contains(id)) return keyed;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x2,
        children: [
          CntNotice(
            type: CntNoticeType.info,
            size: CntNoticeSize.sm,
            message: 'Oculto na sua organização',
            action: CntButton.ghost(
              label: 'Mostrar sempre',
              size: CntControlSize.sm,
              onPressed: () => _keep(id),
            ),
          ),
          keyed,
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!arranging && hidden.isNotEmpty && shown.visible(present).isEmpty)
          CntEmptyState(
            kind: CntEmptyKind.unavailable,
            title: 'Todos os blocos estão ocultos',
            actionLabel: 'Organizar',
            onAction: _start,
            secondaryLabel: 'Restaurar padrão',
            onSecondary: () => _save((_) => null),
          )
        else ...[
          // O lugar fica, com ou sem a dica, para a grade não ser remontada.
          _HoldTip(
            host: _host,
            show:
                !arranging &&
                !busy &&
                context.arrangeForm == CntLayoutForm.phone &&
                _touch &&
                shown.visible(present).isNotEmpty &&
                context.arrangeTip,
          ),
          CntArrangeBoard(
            specs: surface.specsFor(context.arrangeLens, context.arrangeForm),
            layout: shown,
            beside: surface.beside,
            grid: surface.grid,
            lazy: surface.lazy,
            arranging: arranging,
            blocks: {
              for (final MapEntry(:key, :value) in blocks.entries)
                key: block(key, value),
            },
            onChanged: (next) => context.arrange(surface, next),
            onHold: busy || context.read<LayoutCubit?>() == null
                ? null
                : _start,
            onHolding: (holding) =>
                context.read<ArrangeCubit>().holding = holding,
          ),
          if (!arranging && hidden.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: context.cntDensity.sectionGap),
              child: CntArrangeHiddenLine(
                count: hidden.length,
                onArrange: _start,
              ),
            ),
        ],
      ],
    );
  }
}

/// O toque longo existe só na tela de toque.
bool get _touch => switch (defaultTargetPlatform) {
  TargetPlatform.android || TargetPlatform.iOS => true,
  _ => false,
};

/// No celular não há botão "Organizar": a primeira tela diz, uma vez, que o
/// título do bloco abre o modo. Só conta como vista quando chega à tela.
class _HoldTip extends StatefulWidget {
  const _HoldTip({required this.host, required this.show});
  final _CntArrangeHostState? host;
  final bool show;

  @override
  State<_HoldTip> createState() => _HoldTipState();
}

class _HoldTipState extends State<_HoldTip> {
  ArrangeTipCubit? _cubit;
  ScrollPosition? _scroll;
  bool _awake = false;

  bool get _mine => widget.show && (widget.host?._tip ?? this) == this;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cubit = context.read<ArrangeTipCubit?>();
    final scroll = Scrollable.maybeOf(context)?.position;
    if (scroll != _scroll) {
      _scroll?.removeListener(_look);
      _scroll = scroll?..addListener(_look);
    }
    final awake = TickerMode.valuesOf(context).enabled;
    if (_awake && !awake) _leave();
    _awake = awake;
  }

  /// A tela saiu de vista. Quem viu a dica não a encontra na próxima.
  void _leave() {
    final cubit = _cubit;
    if (!_mine) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => cubit?.left());
  }

  void _look() {
    if (!mounted || !_mine || !_awake) return;
    if (ModalRoute.isCurrentOf(context) == false) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    if (top >= 0 &&
        top + box.size.height <= MediaQuery.sizeOf(context).height) {
      _cubit?.seen();
    }
  }

  @override
  void dispose() {
    _scroll?.removeListener(_look);
    _leave();
    if (widget.host?._tip == this) widget.host?._tip = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_mine) return const SizedBox.shrink();
    widget.host?._tip = this;
    WidgetsBinding.instance.addPostFrameCallback((_) => _look());
    return Padding(
      padding: const EdgeInsets.only(bottom: CntSpace.x2),
      child: Text(
        'Segure o título para organizar',
        style: context.cntText.caption,
      ),
    );
  }
}
