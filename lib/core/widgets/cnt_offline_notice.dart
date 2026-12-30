
import 'dart:async';
import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/contracts/connection_signal.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Leva o [ConnectionSignal] às telas. Só quem lê [offlineOf] se refaz.
class ConnectionScope extends StatefulWidget {
  const ConnectionScope({super.key, required this.signal, required this.child});

  final ConnectionSignal signal;
  final Widget child;

  /// Sem escopo, vale como conectado.
  static bool offlineOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ConnectionState>()?.offline ??
      false;

  @override
  State<ConnectionScope> createState() => _ConnectionScopeState();
}

class _ConnectionScopeState extends State<ConnectionScope> {
  StreamSubscription<bool>? _changes;

  void _listen() {
    _changes = widget.signal.changes.listen((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void didUpdateWidget(ConnectionScope old) {
    super.didUpdateWidget(old);
    if (old.signal == widget.signal) return;
    _changes?.cancel();
    _listen();
  }

  @override
  void dispose() {
    _changes?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _ConnectionState(offline: widget.signal.offline, child: widget.child);
}

class _ConnectionState extends InheritedWidget {
  const _ConnectionState({required this.offline, required super.child});
  final bool offline;

  @override
  bool updateShouldNotify(_ConnectionState old) => offline != old.offline;
}

/// O aviso de falta de conexão, igual em toda tela. Aparece e some sozinho, pelo
/// [ConnectionScope]. Vai em `CntPageScaffold.notice` ou, na tela que não usa o
/// andaime, num [CntNoticeSliver] antes do conteúdo.
class CntOfflineNotice extends StatelessWidget {
  const CntOfflineNotice({super.key, this.stillValid, this.onRetry});

  /// A data e a hora de uma leitura, na forma que o aviso usa em [stillValid].
  /// Fica aqui para quem monta o aviso fora de `lib/core` não depender do
  /// formatador.
  static String stamp(DateTime at) => CntFormat.dateTimeBr(at);

  /// O que continua valendo, numa frase. Padrão: os dados já carregados.
  final String? stillValid;

  /// Repete a consulta da tela.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (!ConnectionScope.offlineOf(context)) return const SizedBox.shrink();
    return CntNotice(
      type: CntNoticeType.warning,
      title: 'Você está sem conexão',
      message: stillValid ?? 'Os dados já carregados continuam na tela e podem estar desatualizados.',
      action: onRetry == null
          ? null
          : CntButton.ghost(
              label: 'Tentar de novo',
              size: CntControlSize.sm,
              onPressed: onRetry,
            ),
    );
  }
}

/// Aviso no topo de uma rolagem. Vazio, não ocupa espaço nem deixa margem.
/// Quando entra ou sai com a tela rolada, o conteúdo à vista não se move.
class CntNoticeSliver extends StatelessWidget {
  const CntNoticeSliver({
    super.key,
    this.padding = EdgeInsets.zero,
    required this.child,
  });

  /// Margem em volta, só quando há aviso.
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => _SteadySliver(
    child: _PaddingWhenFilled(padding: padding, child: child),
  );
}

class _PaddingWhenFilled extends SingleChildRenderObjectWidget {
  const _PaddingWhenFilled({required this.padding, required super.child});
  final EdgeInsets padding;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPaddingWhenFilled(padding);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderPaddingWhenFilled renderObject,
  ) => renderObject.padding = padding;
}

class _RenderPaddingWhenFilled extends RenderShiftedBox {
  _RenderPaddingWhenFilled(this._padding) : super(null);

  EdgeInsets _padding;
  set padding(EdgeInsets value) {
    if (_padding == value) return;
    _padding = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final child = this.child!;
    child.layout(constraints.deflate(_padding), parentUsesSize: true);
    final empty = child.size.height == 0;
    (child.parentData! as BoxParentData).offset = _padding.topLeft;
    size = constraints.constrain(
      Size(
        constraints.maxWidth,
        empty ? 0 : child.size.height + _padding.vertical,
      ),
    );
  }
}

class _SteadySliver extends SingleChildRenderObjectWidget {
  const _SteadySliver({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSteadySliver();
}

/// Como [RenderSliverToBoxAdapter], e corrige a rolagem quando a altura muda
/// acima do que está à vista.
class _RenderSteadySliver extends RenderSliverToBoxAdapter {
  double? _extent;

  @override
  void performLayout() {
    super.performLayout();
    final next = geometry!.scrollExtent, before = _extent;
    _extent = next;
    if (before == null || before == next) return;
    // Sob um cabeçalho preso, o que já rolou está em `overlap`.
    final scrolled =
        constraints.scrollOffset + math.max(0, constraints.overlap);
    final correction = math.max(next - before, -scrolled);
    if (scrolled <= 0 || correction == 0) return;
    geometry = SliverGeometry(scrollOffsetCorrection: correction);
  }
}
