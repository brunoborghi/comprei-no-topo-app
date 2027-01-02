import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:comprei_no_topo_app/core/widgets/cnt_pin_story.dart';

/// A conta da travessia pela rolagem. O progresso vai de 0, na Partida, a
/// [last], na Chegada. Nada aqui depende do relógio.
abstract final class CntTrek {
  static const stops = CntPinStory.stops;
  static final int last = stops.length - 1;

  /// Parte do trecho, em cada ponta, em que o caminhante fica parado.
  static const pause = .18;

  /// Quanto o painel se desloca por trecho rolado.
  static const panelShift = 26.0;
  static const _panelFade = 2.6;

  /// Onde o caminhante está na série, de 0 a 1.
  static double position(double progress) {
    final t = progress.clamp(0.0, last.toDouble());
    final i = math.min(t.floor(), last - 1);
    final g = ((t - i - pause) / (1 - 2 * pause)).clamp(0.0, 1.0);
    return lerpDouble(stops[i], stops[i + 1], g * g * (3 - 2 * g))!;
  }

  static int activeStop(double progress) => progress.round().clamp(0, last);

  static double panelOpacity(double progress, int stop) =>
      (1 - (progress - stop).abs() * _panelFade).clamp(0.0, 1.0);

  static double panelOffset(double progress, int stop) =>
      (stop - progress) * panelShift;

  /// Quanto se rola de uma parada à seguinte, numa janela de [height].
  static double segment(double height) => (height * .9).clamp(560.0, 900.0);
}

/// Onde cada ponto da série fica numa janela. O mundo é mais largo que ela, e a
/// câmera segue o caminhante.
final class CntTrekView {
  const CntTrekView({
    required this.width,
    required this.height,
    required this.phone,
  });

  final double width, height;
  final bool phone;

  double get worldWidth => math.max(width * 2.4, phone ? 1400 : 1900);

  /// Margem antes do primeiro ponto e depois do último.
  double get margin => width * .14;

  /// Faixa vertical da linha.
  double get bandTop => height * (phone ? .63 : .57) + 24;
  double get bandHeight => height * (phone ? .22 : .28);

  /// A posição [x] da série no mundo.
  double worldX(double x) => margin + x * (worldWidth - 2 * margin);

  /// A borda esquerda da janela no mundo, com o caminhante em [x].
  double camera(double x) => (worldX(x) - width * (phone ? .42 : .36)).clamp(
    0.0,
    math.max(0.0, worldWidth - width),
  );

  double y(double value) =>
      bandTop +
      (1 - (value - CntPinStory.low) / (CntPinStory.high - CntPinStory.low)) *
          bandHeight;
}
