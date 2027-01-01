import 'dart:async';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_tone.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:material_ui/material_ui.dart';

enum CntNoticeType {
  info('Informação', CntIcons.info, CntTone.info),
  success('Sucesso', CntIcons.success, CntTone.positive),
  warning('Atenção', CntIcons.warning, CntTone.warning),
  error('Erro', CntIcons.error, CntTone.negative);

  const CntNoticeType(this.label, this.icon, this.tone);

  /// Lido no lugar do ícone.
  final String label;
  final IconData icon;
  final CntTone tone;

  Color ink(CntColors c) => tone.ink(c);
}

enum CntNoticeSize {
  md,

  /// Uma linha, sem título, para dentro de um card.
  sm,
}

/// Condição da tela que continua valendo: o que aconteceu e o que fazer. A cor
/// fica na faixa e no ícone, para a mensagem longa continuar legível.
class CntNotice extends StatelessWidget {
  const CntNotice({
    super.key,
    required this.type,
    required this.message,
    this.title,
    this.action,
    this.onClose,
    this.size = CntNoticeSize.md,
  }) : assert(size == CntNoticeSize.md || title == null);

  static const stripe = 3.0;

  /// Anuncia [child] como este aviso é anunciado.
  static Widget announce(CntNoticeType type, {required Widget child}) =>
      _Announced(type, child: child);

  final CntNoticeType type;
  final String? title;
  final String message;

  /// Um [CntButton.ghost] pequeno.
  final Widget? action;
  final VoidCallback? onClose;
  final CntNoticeSize size;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final small = size == CntNoticeSize.sm;
    final padding = small
        ? CntSpace.x2
        : context.cntDensity.compact
        ? CntSpace.x3
        : CntSpace.x4;
    // O alvo de 44 px do botão não aumenta o aviso de uma linha.
    final edge = action == null && onClose == null ? padding : CntSpace.x1;
    final copy = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: small ? CntSpace.x2 : CntSpace.x3,
      children: [
        _TypeIcon(type, style: t.body),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CntSpace.x0_5,
            children: [
              if (title != null) Text(title!, style: t.bodyStrong),
              // Com a fonte ampliada, a frase para na largura de leitura.
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: CntSize.readingMax),
                child: Text(message, style: t.body),
              ),
            ],
          ),
        ),
      ],
    );
    return _Announced(
      type,
      child: Container(
        foregroundDecoration: c.highContrast
            ? CntShape.box(
                radius: CntRadius.panels,
                side: BorderSide(color: c.borderStrong),
              )
            : null,
        child: ClipRSuperellipse(
          borderRadius: CntRadius.panels,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: type.tone.soft(c),
              border: Border(
                left: BorderSide(color: type.ink(c), width: stripe),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                padding + stripe,
                edge,
                padding,
                edge,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CntSpace.x2,
                children: [
                  Expanded(
                    child: _WithAction(
                      copy: Padding(
                        padding: EdgeInsets.symmetric(vertical: padding - edge),
                        child: copy,
                      ),
                      action: action,
                      from: 500,
                    ),
                  ),
                  if (onClose != null)
                    CntIconButton(
                      icon: CntIcons.close,
                      tooltip: 'Fechar',
                      size: CntControlSize.sm,
                      onPressed: onClose,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Condição que pede uma ação, na largura da região. Um por tela: os outros
/// motivos viram a contagem [others].
class CntBanner extends StatelessWidget {
  const CntBanner({
    super.key,
    required this.message,
    required this.onAction,
    this.type = CntNoticeType.warning,
    this.actionLabel = 'Conferir',
    this.others = 0,
  });

  final CntNoticeType type;
  final String message, actionLabel;
  final VoidCallback? onAction;
  final int others;

  /// Abaixo desta largura a faixa vira uma linha que se toca inteira.
  static const _compactBelow = 480.0;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final text = switch (others) {
      0 => message,
      1 => '$message, e mais 1 pendência',
      _ => '$message, e mais $others pendências',
    };
    final shape = CntShape.box(
      color: type.tone.soft(c),
      radius: CntRadius.panels,
      side: c.highContrast
          ? BorderSide(color: c.borderStrong)
          : BorderSide.none,
    );
    return _Announced(
      type,
      child: LayoutBuilder(
        builder: (context, box) {
          final scaler = MediaQuery.textScalerOf(context);
          if (box.maxWidth >= scaler.scale(_compactBelow)) {
            return Container(
              padding: const EdgeInsets.symmetric(
                horizontal: CntSpace.x4,
                vertical: CntSpace.x2,
              ),
              decoration: shape,
              child: _WithAction(
                copy: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: CntSpace.x3,
                  children: [
                    _TypeIcon(type, style: t.body),
                    Expanded(child: Text(text, style: t.body)),
                  ],
                ),
                action: CntButton.ghost(
                  label: actionLabel,
                  size: CntControlSize.sm,
                  onPressed: onAction,
                ),
                from: _compactBelow,
              ),
            );
          }
          // No celular a faixa não disputa com o valor principal: uma linha
          // em texto de rótulo, com a seta no lugar do botão.
          return Semantics(
            button: true,
            label: '${type.label}: $text. $actionLabel',
            excludeSemantics: true,
            child: CntPressable(
              onTap: onAction,
              child: Container(
                constraints: const BoxConstraints(minHeight: CntSize.touch),
                padding: const EdgeInsets.symmetric(
                  horizontal: CntSpace.x3,
                  vertical: CntSpace.x2,
                ),
                decoration: shape,
                child: Row(
                  spacing: CntSpace.x2,
                  children: [
                    CntIcon(type.icon, size: CntIconSize.sm, tone: type.tone),
                    Expanded(child: Text(text, style: t.label)),
                    const CntIcon(CntIcons.expand, size: CntIconSize.sm),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Região viva. Na Web, aviso e erro interrompem a leitura. O Android e o iOS só
/// têm a região viva comum, que espera a vez.
class _Announced extends StatelessWidget {
  const _Announced(this.type, {required this.child});
  final CntNoticeType type;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final alert =
        kIsWeb &&
        (type == CntNoticeType.warning || type == CntNoticeType.error);
    return Semantics(
      container: true,
      liveRegion: !alert,
      role: alert ? SemanticsRole.alert : null,
      child: child,
    );
  }
}

/// Ícone do tipo, na altura da primeira linha do texto.
class _TypeIcon extends StatelessWidget {
  const _TypeIcon(this.type, {required this.style});
  final CntNoticeType type;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => SizedBox(
    height:
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!,
    child: CntIcon(type.icon, tone: type.tone, label: type.label),
  );
}

/// Texto com a ação à direita, ou embaixo quando a largura é menor que [from].
class _WithAction extends StatelessWidget {
  const _WithAction({
    required this.copy,
    required this.action,
    required this.from,
  });
  final Widget copy;
  final Widget? action;
  final double from;

  @override
  Widget build(BuildContext context) {
    final action = this.action;
    if (action == null) return copy;
    return LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        if (box.maxWidth < from * scale) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              copy,
              // Alinha a ação com o texto, depois do ícone.
              Padding(
                padding: const EdgeInsets.only(left: CntSpace.x5),
                child: action,
              ),
            ],
          );
        }
        return Row(
          spacing: CntSpace.x3,
          children: [
            Expanded(child: copy),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: box.maxWidth * .4),
              child: action,
            ),
          ],
        );
      },
    );
  }
}

/// Resultado de uma ação que a pessoa acabou de fazer. Dura 5 s, ou 8 s com ação
/// ou erro, e o seguinte toma o lugar.
SnackBar cntSnackBar(
  String message, {
  CntNoticeType type = CntNoticeType.info,
  SnackBarAction? action,
}) => CntToast(
  duration: Duration(
    seconds: action != null || type == CntNoticeType.error ? 8 : 5,
  ),
  hasAction: action != null,
  haptic: switch (type) {
    CntNoticeType.success => CntHapticLevel.medium,
    CntNoticeType.error => CntHapticLevel.heavy,
    _ => CntHapticLevel.none,
  },
  content: _ToastMessage(message: message, type: type, action: action),
);

/// Camada do aviso flutuante. O [SnackBar] dá a fila e o lugar na tela. A
/// superfície, a entrada e o tempo são daqui, porque o Material não pausa o
/// tempo nem troca o aviso à vista pelo novo.
class CntToast extends SnackBar {
  const CntToast({
    super.key,
    required super.content,
    required super.duration,
    this.hasAction = false,
    this.haptic = CntHapticLevel.none,
    super.animation,
  }) : super(
         behavior: SnackBarBehavior.floating,
         backgroundColor: Colors.transparent,
         elevation: 0,
         padding: EdgeInsets.zero,
         shape: const RoundedRectangleBorder(),
         clipBehavior: Clip.none,
         showCloseIcon: false,
         persist: true,
       );

  final bool hasAction;

  /// Ao entrar na fila, uma vez.
  final CntHapticLevel haptic;

  /// Número do último aviso de cada mensageiro, que é reconhecido pela animação.
  /// Os anteriores saem.
  static final _latest = Expando<ValueNotifier<int>>();
  static int _count = 0;

  @override
  SnackBar withAnimation(Animation<double> newAnimation, {Key? fallbackKey}) {
    CntHaptics.trigger(haptic);
    const motion = CntMotion.regular;
    if (newAnimation is AnimationController) {
      newAnimation
        ..duration = motion.base
        ..reverseDuration = motion.fast;
      if (newAnimation.status == AnimationStatus.forward) {
        newAnimation.forward();
      }
    }
    final order = ++_count;
    // O mensageiro ainda não pôs este aviso na fila.
    final latest = _latest[newAnimation] ??= ValueNotifier(0);
    scheduleMicrotask(() => latest.value = order);
    return CntToast(
      key: key ?? fallbackKey,
      duration: duration,
      hasAction: hasAction,
      // O Material mostraria a própria entrada, com outra curva.
      animation: kAlwaysCompleteAnimation,
      content: _ToastFrame(
        animation: newAnimation,
        duration: duration,
        hasAction: hasAction,
        order: order,
        child: content,
      ),
    );
  }
}

class _ToastFrame extends StatefulWidget {
  const _ToastFrame({
    required this.animation,
    required this.duration,
    required this.hasAction,
    required this.order,
    required this.child,
  });
  final Animation<double> animation;
  final Duration duration;
  final bool hasAction;
  final int order;
  final Widget child;

  @override
  State<_ToastFrame> createState() => _ToastFrameState();
}

class _ToastFrameState extends State<_ToastFrame> {
  late final _latest = CntToast._latest[widget.animation]!;
  Timer? _timer;
  bool _hovered = false, _focused = false;

  /// Já está saindo: o que vier depois não é mais com este aviso.
  bool _leaving = false;
  late final _curve = CurvedAnimation(
    parent: widget.animation,
    curve: CntMotion.enter,
    reverseCurve: CntMotion.exit.flipped,
  );

  @override
  void initState() {
    super.initState();
    _latest.addListener(_yield);
    widget.animation.addStatusListener(_watch);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _run();
      _yield();
    });
  }

  @override
  void dispose() {
    _latest.removeListener(_yield);
    widget.animation.removeStatusListener(_watch);
    _timer?.cancel();
    _curve.dispose();
    super.dispose();
  }

  void _watch(AnimationStatus status) {
    if (!status.isForwardOrCompleted) _leaving = true;
  }

  void _yield() {
    if (!_leaving && _latest.value > widget.order) {
      _hide(SnackBarClosedReason.remove);
    }
  }

  void _hide(SnackBarClosedReason reason) =>
      ScaffoldMessenger.of(context).hideCurrentSnackBar(reason: reason);

  /// Conta o tempo do começo depois de uma pausa.
  void _run() {
    _timer?.cancel();
    // Quem navega por leitor de tela precisa de tempo para chegar à ação.
    final waits =
        widget.hasAction && MediaQuery.accessibleNavigationOf(context);
    if (_hovered || _focused || waits) return;
    _timer = Timer(widget.duration, () => _hide(SnackBarClosedReason.timeout));
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final surface = MouseRegion(
      onEnter: (_) {
        _hovered = true;
        _run();
      },
      onExit: (_) {
        _hovered = false;
        _run();
      },
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (focused) {
          _focused = focused;
          _run();
        },
        child: Align(
          alignment: Alignment.bottomLeft,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: CntElevation.raised.decoration(
              context.cnt,
              CntRadius.panels,
            ),
            child: widget.child,
          ),
        ),
      ),
    );
    if (still) return surface;
    return AnimatedBuilder(
      animation: _curve,
      child: surface,
      builder: (_, child) => Opacity(
        opacity: _curve.value,
        child: Transform.translate(
          offset: Offset(0, CntSpace.x2 * (1 - _curve.value)),
          child: child,
        ),
      ),
    );
  }
}

class _ToastMessage extends StatelessWidget {
  const _ToastMessage({
    required this.message,
    required this.type,
    required this.action,
  });
  final String message;
  final CntNoticeType type;
  final SnackBarAction? action;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    void close(SnackBarClosedReason reason) =>
        ScaffoldMessenger.of(context).hideCurrentSnackBar(reason: reason);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        CntSpace.x4,
        CntSpace.x2,
        CntSpace.x2,
        CntSpace.x2,
      ),
      child: Row(
        spacing: CntSpace.x2,
        children: [
          Expanded(
            child: _WithAction(
              copy: Row(
                spacing: CntSpace.x3,
                children: [
                  CntIcon(type.icon, tone: type.tone, label: type.label),
                  Expanded(child: Text(message, style: t.body)),
                ],
              ),
              action: switch (action) {
                final action? => CntButton.ghost(
                  label: action.label,
                  size: CntControlSize.sm,
                  onPressed: () {
                    action.onPressed();
                    close(SnackBarClosedReason.action);
                  },
                ),
                null => null,
              },
              from: 270,
            ),
          ),
          if (action == null)
            CntIconButton(
              icon: CntIcons.close,
              tooltip: 'Fechar',
              size: CntControlSize.sm,
              onPressed: () => close(SnackBarClosedReason.dismiss),
            ),
        ],
      ),
    );
  }
}
