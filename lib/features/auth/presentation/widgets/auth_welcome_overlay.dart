import 'dart:async';
import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_chart.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Greeting for the hour of the day.
String authGreeting(DateTime now) => switch (now.hour) {
  >= 5 && < 12 => 'Bom dia',
  >= 12 && < 18 => 'Boa tarde',
  _ => 'Boa noite',
};

/// One step of an entrance timeline: the child rises into place between
/// [from] and [to] of [animation]. With [mask] it slides out from under its
/// own baseline instead of fading, the way a headline line is set.
class AuthRise extends StatelessWidget {
  const AuthRise({
    super.key,
    required this.animation,
    required this.from,
    required this.to,
    required this.child,
    this.offset = 18,
    this.mask = false,
  });

  final Animation<double> animation;
  final double from, to, offset;
  final bool mask;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    child: child,
    builder: (context, child) {
      final t = CntMotion.expressive.transform(
        ((animation.value - from) / (to - from)).clamp(0.0, 1.0),
      );
      if (mask) {
        return ClipRect(
          child: FractionalTranslation(
            translation: Offset(0, 1 - t),
            child: child,
          ),
        );
      }
      return Transform.translate(
        offset: Offset(0, (1 - t) * offset),
        child: Opacity(opacity: t, child: child),
      );
    },
  );
}

/// Shown once after an interactive sign-in. The workspace keeps loading
/// underneath; the screen then opens onto it from the last point of the line,
/// the present. A tap, Esc, Enter or Space skips the wait. With reduced motion
/// the greeting is ready from the first frame and closes without the opening.
class AuthWelcomeOverlay extends StatefulWidget {
  const AuthWelcomeOverlay({
    super.key,
    required this.firstName,
    required this.onDone,
    this.onSkip,
  });

  final String? firstName;
  final VoidCallback onDone;

  /// Antes de [onDone], quando a pessoa dispensa a saudação.
  final VoidCallback? onSkip;

  @override
  State<AuthWelcomeOverlay> createState() => _AuthWelcomeOverlayState();
}

class _AuthWelcomeOverlayState extends State<AuthWelcomeOverlay>
    with SingleTickerProviderStateMixin {
  static const _opens = .6;

  /// Tudo já entrou e nada começou a sair.
  static const _ready = .5;
  static const _chartAlign = Alignment(0, -.62);
  static const _chartHeight = .34;

  /// The last point of the line, where the screen opens from.
  static Offset _origin(Size size) {
    final chart = Size(size.width, size.height * _chartHeight);
    final top = (size.height - chart.height) * (_chartAlign.y + 1) / 2;
    return CntPinChart.endPoint(chart).translate(0, top);
  }

  late final AnimationController _timeline =
      AnimationController(vsync: this, duration: CntMotion.regular.story)
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) widget.onDone();
        });
  late final String _greeting = authGreeting(DateTime.now());

  /// Com movimento reduzido, o tempo de leitura da saudação.
  Timer? _hold;

  @override
  void initState() {
    super.initState();
    // Antes do foco: a tela que carrega por baixo também o disputa.
    FocusManager.instance.addEarlyKeyEventHandler(_onKey);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_timeline.value >= _opens) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _timeline.value = _ready;
      _hold ??= Timer(CntMotion.regular.story * _opens, widget.onDone);
    } else if (!_timeline.isAnimating) {
      _hold?.cancel();
      _hold = null;
      _timeline.forward();
    }
  }

  @override
  void dispose() {
    FocusManager.instance.removeEarlyKeyEventHandler(_onKey);
    _hold?.cancel();
    _timeline.dispose();
    super.dispose();
  }

  static final _skipKeys = {
    LogicalKeyboardKey.escape,
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
    LogicalKeyboardKey.space,
  };

  KeyEventResult _onKey(KeyEvent event) {
    if (!_skipKeys.contains(event.logicalKey)) return KeyEventResult.ignored;
    if (event is KeyDownEvent) _skip();
    return KeyEventResult.handled;
  }

  void _skip() {
    if (_timeline.value >= _opens) return;
    widget.onSkip?.call();
    if (_hold case final hold?) {
      hold.cancel();
      widget.onDone();
    } else {
      _timeline.forward(from: _opens);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt.graphite;
    final t = context.cntText;
    final name = widget.firstName;
    final title = name == null ? '$_greeting.' : '$_greeting, $name.';
    final compact = MediaQuery.sizeOf(context).width < CntBreakpoint.tablet.min;

    final scene = GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: _skip,
      child: Material(
        color: c.chrome,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Align(
              alignment: _chartAlign,
              child: FractionallySizedBox(
                heightFactor: _chartHeight,
                widthFactor: 1,
                child: CntPinChart(
                  interactive: false,
                  // The fall is behind them: only the recovery plays here.
                  reveal: _timeline.drive(
                    Tween<double>(
                      begin: .58,
                      end: 1,
                    ).chain(CurveTween(curve: const Interval(.04, .5))),
                  ),
                ),
              ),
            ),
            Semantics(
              container: true,
              button: true,
              label: 'Pular boas-vindas',
              onTap: _skip,
              child: const SizedBox.expand(),
            ),
            SafeArea(
              child: Align(
                alignment: const Alignment(0, .34),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: CntSpace.x6),
                  child: FadeTransition(
                    opacity: _timeline.drive(
                      Tween<double>(
                        begin: 1,
                        end: 0,
                      ).chain(CurveTween(curve: const Interval(.52, .64))),
                    ),
                    child: Semantics(
                      liveRegion: true,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AuthRise(
                            animation: _timeline,
                            from: .06,
                            to: .3,
                            mask: true,
                            child: Text(
                              title,
                              textAlign: TextAlign.center,
                              textScaler: CntTextStyles.displayScaler(context),
                              style: t.display
                                  .atSize(compact ? 30 : 42)
                                  .copyWith(color: c.chromeText),
                            ),
                          ),
                          const SizedBox(height: CntSpace.x3),
                          AuthRise(
                            animation: _timeline,
                            from: .14,
                            to: .38,
                            child: Text(
                              'Abrindo sua carteira.',
                              textAlign: TextAlign.center,
                              style: t.body.copyWith(color: c.chromeMuted),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return AnimatedBuilder(
      animation: _timeline,
      child: scene,
      builder: (context, child) {
        final v = _timeline.value;
        final open = CntMotion.expressive.transform(
          ((v - _opens) / (1 - _opens)).clamp(0.0, 1.0),
        );
        return BlockSemantics(
          blocking: v < _opens,
          child: IgnorePointer(
            ignoring: v >= _opens,
            child: Opacity(
              opacity: (v / .07).clamp(0.0, 1.0),
              child: CustomPaint(
                foregroundPainter: _HoleRim(
                  open: open,
                  origin: _origin,
                  color: c.primaryHover,
                ),
                child: ClipPath(
                  clipper: _Opening(open: open, origin: _origin),
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

double _holeRadius(Size size, Offset center, double open) {
  final far = math.max(
    math.max(center.distance, (center - size.topRight(Offset.zero)).distance),
    math.max(
      (center - size.bottomLeft(Offset.zero)).distance,
      (center - size.bottomRight(Offset.zero)).distance,
    ),
  );
  return far * open;
}

class _Opening extends CustomClipper<Path> {
  const _Opening({required this.open, required this.origin});

  final double open;
  final Offset Function(Size size) origin;

  @override
  Path getClip(Size size) {
    final path = Path()..addRect(Offset.zero & size);
    if (open <= 0) return path;
    final center = origin(size);
    return path
      ..fillType = PathFillType.evenOdd
      ..addOval(
        Rect.fromCircle(
          center: center,
          radius: _holeRadius(size, center, open),
        ),
      );
  }

  @override
  bool shouldReclip(_Opening old) => open != old.open;
}

class _HoleRim extends CustomPainter {
  const _HoleRim({
    required this.open,
    required this.origin,
    required this.color,
  });

  final double open;
  final Offset Function(Size size) origin;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (open <= 0 || open >= 1) return;
    final center = origin(size);
    canvas.drawCircle(
      center,
      _holeRadius(size, center, open),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = CntStroke.emphasis
        ..color = fadedInk(color, .6 * (1 - open)),
    );
  }

  @override
  bool shouldRepaint(_HoleRim old) => open != old.open || color != old.color;
}
