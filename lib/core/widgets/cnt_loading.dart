import 'dart:async';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_art.dart';
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:material_ui/material_ui.dart';

/// Placeholder block used while the first response of a surface is pending.
/// On its own it breathes with every other placeholder on screen; inside a
/// [CntBonePulse] it follows that scope instead.
class CntSkeleton extends StatelessWidget {
  const CntSkeleton({
    super.key,
    this.height = 16,
    this.width,
    this.radius = CntRadius.tag,
  });

  final double height;
  final double? width;
  final double radius;

  static final pulsePeriod = CntMotion.regular.skeleton;

  /// Um degrau visível acima do fundo: `elevated` sobre card e camada, `overlay`
  /// sobre a página e sobre `inset`. Quem diz o fundo é [CntGround].
  static Color fill(BuildContext context, {double opacity = 1}) {
    final c = context.cnt;
    if (c.highContrast) {
      return fadedInk(c.textSecondary, CntOpacity.boneContrast * opacity);
    }
    return fadedInk(switch (CntGround.of(context)) {
      CntGroundTone.surface => c.elevated,
      CntGroundTone.stage => c.borderSubtle,
      _ => c.overlay,
    }, opacity);
  }

  /// Opacity of a placeholder at [phase] (0 to 1) of [pulsePeriod].
  static double pulse(double phase) =>
      1 - .45 * Curves.easeInOut.transform(1 - (phase * 2 - 1).abs());

  @override
  Widget build(BuildContext context) {
    Widget box(double opacity) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: fill(context, opacity: opacity),
        borderRadius: CntRadius.all(radius),
      ),
    );
    final scoped = CntBonePulse.maybeOf(context);
    if (scoped != null) return box(scoped);
    return CntSkeletonDelay(
      builder: (context, shown) {
        if (!shown) return box(0);
        if (MediaQuery.disableAnimationsOf(context) ||
            !TickerMode.valuesOf(context).enabled) {
          return box(1);
        }
        return CntLoadingLoop(
          period: pulsePeriod,
          builder: (context, phase, _) => box(pulse(phase)),
        );
      },
    );
  }
}

/// Espera [CntMotion.skeletonDelay] antes de mostrar um esqueleto. O espaço dele
/// já fica reservado. Quando outro esqueleto está à vista, aparece junto: uma
/// carga em etapas não apaga a tela entre elas.
class CntSkeletonDelay extends StatefulWidget {
  const CntSkeletonDelay({super.key, required this.builder});
  final Widget Function(BuildContext context, bool shown) builder;

  static int _onScreen = 0;
  static bool get anyShown => _onScreen > 0;

  @override
  State<CntSkeletonDelay> createState() => _CntSkeletonDelayState();
}

class _CntSkeletonDelayState extends State<CntSkeletonDelay> {
  Timer? _timer;
  bool _shown = CntSkeletonDelay.anyShown;

  @override
  void initState() {
    super.initState();
    if (_shown) {
      CntSkeletonDelay._onScreen++;
    } else {
      _timer = Timer(CntMotion.skeletonDelay, () {
        CntSkeletonDelay._onScreen++;
        setState(() => _shown = true);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (_shown) CntSkeletonDelay._onScreen--;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _shown);
}

enum CntGroundTone {
  /// O gradiente da Travessia.
  stage,

  /// A página.
  canvas,

  /// Card, painel, folha e diálogo.
  surface,

  /// `elevated`: card dentro de card.
  inset,
}

/// Diz sobre que fundo o conteúdo está, para o esqueleto e os trilhos não
/// sumirem nele. Cards e camadas já o declaram.
class CntGround extends InheritedWidget {
  const CntGround(this.tone, {super.key, required super.child});

  final CntGroundTone tone;

  static CntGroundTone of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CntGround>()?.tone ??
      CntGroundTone.canvas;

  @override
  bool updateShouldNotify(CntGround old) => tone != old.tone;
}

/// Shares one pulse with every placeholder below it. An opacity of 1 holds
/// them still, for a parent that is paused or already fades as a whole.
class CntBonePulse extends InheritedWidget {
  const CntBonePulse({super.key, required this.opacity, required super.child});
  final double opacity;

  static double? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CntBonePulse>()?.opacity;

  @override
  bool updateShouldNotify(CntBonePulse oldWidget) =>
      opacity != oldWidget.opacity;
}

/// Drives a loading cue for as long as it is mounted, so a slow response never
/// leaves a frozen placeholder on screen. Every loop reads the same clock:
/// cues that appear at different moments still move together.
class CntLoadingLoop extends StatefulWidget {
  const CntLoadingLoop({
    super.key,
    required this.period,
    required this.builder,
    this.child,
  });

  final Duration period;

  /// [phase] runs from 0 to 1 once per [period].
  final Widget Function(BuildContext context, double phase, Widget? child)
  builder;
  final Widget? child;

  @override
  State<CntLoadingLoop> createState() => _CntLoadingLoopState();
}

class _CntLoadingLoopState extends State<CntLoadingLoop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: widget.period,
  );

  @override
  void initState() {
    super.initState();
    final period = widget.period.inMicroseconds;
    // The frame clock is the same for every loop, and steady under test. The
    // raw stamp is zero before the first frame, where the adjusted one throws:
    // the startup loader mounts exactly then.
    final now =
        SchedulerBinding.instance.currentSystemFrameTimeStamp.inMicroseconds;
    _loop
      ..value = (now % period) / period
      ..repeat();
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _loop,
    child: widget.child,
    builder: (context, child) => widget.builder(context, _loop.value, child),
  );
}

/// A single flat rail at the leading edge of a page or panel. While the work
/// is pending the segment keeps crossing the rail at a steady pace; it only
/// rests when motion is reduced, paused, or a real fraction is known.
class CntTopProgress extends StatelessWidget {
  const CntTopProgress({
    super.key,
    this.value,
    this.label = 'Atualizando',
    this.paused = false,
  });

  final double? value;
  final String label;
  final bool paused;

  static const _segment = .32;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final fraction = value?.isFinite == true ? value!.clamp(0.0, 1.0) : null;
    final still =
        paused ||
        MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled;
    final bar = DecoratedBox(
      decoration: BoxDecoration(color: c.primary, borderRadius: CntRadius.tags),
      child: const SizedBox.expand(),
    );
    Widget segment(double alignment) => Align(
      alignment: AlignmentDirectional(alignment, 0),
      child: FractionallySizedBox(
        widthFactor: fraction ?? _segment,
        child: bar,
      ),
    );
    return IgnorePointer(
      child: Semantics(
        label: label,
        value: fraction == null ? null : '${(fraction * 100).round()}%',
        child: RepaintBoundary(
          child: SizedBox(
            height: CntStroke.focus,
            width: double.infinity,
            child: ClipRect(
              child: ColoredBox(
                color: c.highContrast ? c.card : c.primarySoft,
                child: fraction != null || still
                    ? segment(fraction == null ? 0 : -1)
                    : CntLoadingLoop(
                        period: CntMotion.topProgress,
                        child: bar,
                        // Enters from one edge and leaves by the other: no
                        // turn-around, so it never seems to stall.
                        builder: (context, phase, child) =>
                            FractionalTranslation(
                              translation: Offset(
                                (Directionality.of(context) == TextDirection.rtl
                                        ? -1
                                        : 1) *
                                    (phase * (1 + _segment) - _segment),
                                0,
                              ),
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: FractionallySizedBox(
                                  widthFactor: _segment,
                                  child: child,
                                ),
                              ),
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

/// A surface owns its rail. Nested sections only register their pending work;
/// a mounted but inactive navigator must never drive the foreground page.
class CntLoadingHost extends StatefulWidget {
  const CntLoadingHost({
    super.key,
    required this.child,
    this.sidebar,
    this.loading = false,
    this.paused = false,
    this.label = 'Atualizando',
  });

  final Widget child;

  /// Shares the loading state but stays outside the progress rail.
  final Widget? sidebar;
  final bool loading, paused;
  final String label;

  static bool isLoadingOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_LoadingScope>()?.active ??
      false;

  @override
  State<CntLoadingHost> createState() => _CntLoadingHostState();
}

class _CntLoadingHostState extends State<CntLoadingHost> {
  final _pending = <_CntRefreshMarkState>{};
  bool _scheduled = false;
  bool _visible = false;

  void report(_CntRefreshMarkState source, bool active) {
    final changed = active ? _pending.add(source) : _pending.remove(source);
    if (!changed || _scheduled) return;
    _scheduled = true;
    // Coalesce replacements and disposals from the same frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (mounted && _visible != _pending.isNotEmpty) {
        setState(() => _visible = _pending.isNotEmpty);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final busy = widget.loading || _visible;
    final surface = Stack(
      children: [
        widget.child,
        if (busy)
          PositionedDirectional(
            top: 0,
            start: 0,
            end: 0,
            child: CntTopProgress(label: widget.label, paused: widget.paused),
          ),
      ],
    );
    return _LoadingScope(
      active: busy && !widget.paused,
      child: widget.sidebar == null
          ? surface
          : Row(
              children: [
                widget.sidebar!,
                Expanded(child: surface),
              ],
            ),
    );
  }
}

class _LoadingScope extends InheritedWidget {
  const _LoadingScope({required this.active, required super.child});
  final bool active;

  @override
  bool updateShouldNotify(_LoadingScope oldWidget) =>
      active != oldWidget.active;
}

/// A zero-size signal in the loading branch, or a wrapper around a skeleton.
/// It never draws a second bar inside a list, grid, chart or filter.
class CntRefreshMark extends StatefulWidget {
  const CntRefreshMark({super.key, this.child, this.label = 'Atualizando'});
  final Widget? child;
  final String label;
  @override
  State<CntRefreshMark> createState() => _CntRefreshMarkState();
}

class _CntRefreshMarkState extends State<CntRefreshMark> {
  _CntLoadingHostState? _host;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next =
        TickerMode.valuesOf(context).enabled &&
            (ModalRoute.isCurrentOf(context) ?? true)
        ? context.findAncestorStateOfType<_CntLoadingHostState>()
        : null;
    if (_host == next) return;
    _host?.report(this, false);
    _host = next;
    _host?.report(this, true);
  }

  @override
  void deactivate() {
    _host?.report(this, false);
    _host = null;
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) =>
      widget.child ??
      Semantics(label: widget.label, child: const SizedBox.shrink());
}

/// Falha ao carregar. Com [stale], o conteúdo anterior continua na tela e só um
/// aviso diz de quando ele é.
class CntLoadFailure extends StatelessWidget {
  const CntLoadFailure({
    super.key,
    required this.subject,
    required this.onRetry,
    this.stale = false,
    this.staleSince,
    this.staleNote,
    this.cause,
    this.retrying = false,
    this.size = CntStateSize.section,
    this.title,
    this.secondary,
  });

  /// No lugar de "Não foi possível carregar …", quando a falha não é de leitura.
  final String? title;

  /// Outro caminho, ao lado de "Tentar de novo": "Importar sem IA".
  final Widget? secondary;

  /// Com artigo: "os proventos".
  final String subject;
  final VoidCallback onRetry;
  final bool stale;

  /// Hora do último dado, já escrita: "14:02".
  final String? staleSince;

  /// No lugar de "Exibindo os últimos dados disponíveis.", quando o que falta é só
  /// uma parte: "A comparação com o CDI continua valendo."
  final String? staleNote;

  /// Uma frase, quando conhecida: "Você está sem conexão."
  final String? cause;
  final bool retrying;
  final CntStateSize size;

  @override
  Widget build(BuildContext context) {
    final small = stale || size == CntStateSize.inline;
    final retry = CntButton(
      kind: small ? CntButtonKind.ghost : CntButtonKind.secondary,
      size: small ? CntControlSize.sm : CntControlSize.md,
      label: 'Tentar de novo',
      icon: CntIcons.refresh,
      loading: retrying,
      onPressed: onRetry,
    );
    final content = stale
        ? CntNotice(
            type: CntNoticeType.warning,
            message:
                '${title == null ? 'Falha ao atualizar $subject' : title!}. '
                '${staleNote ?? (staleSince == null ? 'Exibindo os últimos dados disponíveis.' : 'Exibindo os dados de $staleSince.')}',
            action: secondary == null
                ? retry
                : Wrap(spacing: CntSpace.x2, children: [retry, secondary!]),
          )
        : CntNotice.announce(
            CntNoticeType.error,
            child: CntStateLayout(
              size: size,
              title: title ?? 'Não foi possível carregar $subject',
              message: cause,
              icon: CntNoticeType.error.icon,
              tone: CntNoticeType.error.tone,
              scene: CntPinScene.queda,
              actions: [retry, ?secondary],
            ),
          );
    // Full-page failures must leave retry reachable under large text.
    // Inside a feed the surrounding scroll view already owns this gesture.
    return LayoutBuilder(
      builder: (context, box) => box.hasBoundedHeight
          ? SingleChildScrollView(primary: false, child: content)
          : content,
    );
  }
}
