import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Placeholder block used while the first response of a surface is pending.
class CntSkeleton extends StatelessWidget {
  const CntSkeleton({
    super.key,
    this.height = 16,
    this.width,
    this.radius = CntRadius.compact,
  });

  final double height;
  final double? width;
  final double radius;

  /// Keep placeholders quiet on both surfaces, including the dark header.
  static Color fill(CntColors c, {double opacity = 1}) =>
      c.textSecondary.withValues(alpha: (c.highContrast ? .36 : .21) * opacity);

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: fill(c),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// A single flat rail at the leading edge of a page or panel. The indeterminate
/// pulse settles, like the skeleton, to respect reduced motion on long reads.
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

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final fraction = value?.isFinite == true ? value!.clamp(0.0, 1.0) : null;
    final reduced = paused || MediaQuery.disableAnimationsOf(context);
    final pulse = fraction == null && !c.highContrast;
    final fill = BoxDecoration(
      color: pulse ? null : c.primary,
      borderRadius: CntRadius.smallCorners,
      gradient: pulse
          ? LinearGradient(
              colors: [
                c.primary.withValues(alpha: .18),
                c.primary,
                c.primary,
                c.primary.withValues(alpha: .18),
              ],
              stops: const [0, .35, .65, 1],
            )
          : null,
    );
    Widget segment(double alignment) => Align(
      alignment: AlignmentDirectional(alignment, 0),
      child: FractionallySizedBox(
        widthFactor: fraction ?? .32,
        child: DecoratedBox(decoration: fill, child: const SizedBox.expand()),
      ),
    );
    return IgnorePointer(
      child: Semantics(
        label: label,
        value: fraction == null ? null : '${(fraction * 100).round()}%',
        child: RepaintBoundary(
          child: SizedBox(
            height: 3,
            width: double.infinity,
            child: ColoredBox(
              color: c.highContrast ? c.card : c.primarySoft,
              child: fraction != null || reduced
                  ? segment(fraction == null ? 0 : -1)
                  : TweenAnimationBuilder<double>(
                      duration: const Duration(milliseconds: 4800),
                      tween: Tween(begin: 0, end: 4.5),
                      builder: (_, v, _) => segment(
                        Curves.easeInOut.transform(1 - ((v % 2) - 1).abs()) *
                                2 -
                            1,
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

class CntLoadFailure extends StatelessWidget {
  const CntLoadFailure({
    super.key,
    required this.subject,
    required this.onRetry,
    this.stale = false,
  });
  final String subject;
  final VoidCallback onRetry;
  final bool stale;
  @override
  Widget build(BuildContext context) {
    final notice = CntNotice(
      type: stale ? CntNoticeType.warning : CntNoticeType.error,
      message: stale
          ? 'Falha ao atualizar $subject. Exibindo os últimos dados disponíveis.'
          : 'Não foi possível carregar $subject.',
      action: OutlinedButton.icon(
        onPressed: onRetry,
        icon: const Icon(LucideIcons.refreshCw),
        label: const Text('Tentar novamente'),
      ),
    );
    // Full-page failures must leave retry reachable under large text.
    // Inside a feed the surrounding scroll view already owns this gesture.
    return LayoutBuilder(
      builder: (context, box) => box.hasBoundedHeight
          ? SingleChildScrollView(primary: false, child: notice)
          : notice,
    );
  }
}
