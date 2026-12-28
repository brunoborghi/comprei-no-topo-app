/// Conta e regras de `tool/design/palette_check.dart` (`padroes.md` 9 da mudança
/// `ds-cume`). É Dart puro, com cores em ARGB de 32 bits: o tema depende do
/// motor do Flutter, então quem o lê e aplica as regras é o teste.
///
///     flutter test test/tool/palette_check_test.dart
library;

import 'dart:math' as math;

typedef Vec3 = (double, double, double);

enum Vision { normal, protanopia, deuteranopia }

/// Falha de um par. [id] é estável, para o inventário de exceções.
typedef PaletteIssue = ({String id, double value, double minimum});

const textContrast = 4.5;
const markContrast = 3.0;
const dataDistance = 0.09;
const dataDistanceColorBlind = 0.06;

/// Machado, Oliveira e Fernandes (2009), severidade 1, em RGB linear.
const _simulation = {
  Vision.protanopia: [
    (0.152286, 1.052583, -0.204868),
    (0.114503, 0.786281, 0.099216),
    (-0.003882, -0.048116, 1.051998),
  ],
  Vision.deuteranopia: [
    (0.367322, 0.860646, -0.227968),
    (0.280085, 0.672501, 0.047413),
    (-0.011820, 0.042940, 0.968881),
  ],
};

double _dot(Vec3 a, Vec3 b) => a.$1 * b.$1 + a.$2 * b.$2 + a.$3 * b.$3;

double _linear(int channel) {
  final v = channel / 255;
  return v <= .04045 ? v / 12.92 : math.pow((v + .055) / 1.055, 2.4).toDouble();
}

/// RGB linear de uma cor opaca.
Vec3 linearRgb(int argb) => (
  _linear(argb >> 16 & 0xFF),
  _linear(argb >> 8 & 0xFF),
  _linear(argb & 0xFF),
);

double luminance(int argb) =>
    _dot(linearRgb(argb), const (0.2126, 0.7152, 0.0722));

/// Contraste da WCAG 2.2 entre duas cores opacas.
double contrast(int a, int b) {
  final x = luminance(a) + .05, y = luminance(b) + .05;
  return x > y ? x / y : y / x;
}

/// Cor opaca resultante de [top], com transparência, sobre [base].
int blend(int top, int base) {
  final alpha = (top >> 24 & 0xFF) / 255;
  int channel(int shift) {
    final a = top >> shift & 0xFF, b = base >> shift & 0xFF;
    return (a * alpha + b * (1 - alpha)).round() << shift;
  }

  return 0xFF000000 | channel(16) | channel(8) | channel(0);
}

Vec3 simulate(Vec3 linear, Vision vision) {
  final rows = _simulation[vision];
  if (rows == null) return linear;
  double row(int i) => _dot(rows[i], linear).clamp(0.0, 1.0);
  return (row(0), row(1), row(2));
}

/// Como a cor aparece para quem tem a visão indicada.
int simulated(int argb, Vision vision) {
  final rgb = simulate(linearRgb(argb), vision);
  int channel(double v) {
    final s = v <= .0031308 ? v * 12.92 : 1.055 * math.pow(v, 1 / 2.4) - .055;
    return (s * 255).round();
  }

  return 0xFF000000 |
      channel(rgb.$1) << 16 |
      channel(rgb.$2) << 8 |
      channel(rgb.$3);
}

double _cbrt(double v) =>
    v < 0 ? -math.pow(-v, 1 / 3).toDouble() : math.pow(v, 1 / 3).toDouble();

/// OKLab a partir do RGB linear.
Vec3 oklab(Vec3 rgb) {
  final lms = (
    _cbrt(_dot(rgb, const (0.4122214708, 0.5363325363, 0.0514459929))),
    _cbrt(_dot(rgb, const (0.2119034982, 0.6806995451, 0.1073969566))),
    _cbrt(_dot(rgb, const (0.0883024619, 0.2817188376, 0.6299787005))),
  );
  return (
    _dot(lms, const (0.2104542553, 0.7936177850, -0.0040720468)),
    _dot(lms, const (1.9779984951, -2.4285922050, 0.4505937099)),
    _dot(lms, const (0.0259040371, 0.7827717662, -0.8086757660)),
  );
}

/// Distância em OKLab, na visão indicada.
double distance(int a, int b, [Vision vision = Vision.normal]) {
  final x = oklab(simulate(linearRgb(a), vision));
  final y = oklab(simulate(linearRgb(b), vision));
  final d = (x.$1 - y.$1, x.$2 - y.$2, x.$3 - y.$3);
  return math.sqrt(_dot(d, d));
}

/// Contraste de cada frente sobre cada fundo. Frente e fundo podem ter
/// transparência: o fundo é composto sobre [base] e a frente sobre o fundo.
List<PaletteIssue> checkContrast(
  String scope,
  Map<String, int> foregrounds,
  Map<String, int> backgrounds, {
  required double minimum,
  int? base,
}) => [
  for (final MapEntry(key: ground, value: fill) in backgrounds.entries)
    for (final MapEntry(key: name, value: color) in foregrounds.entries)
      if (_contrastOver(color, fill, base) case final value
          when value < minimum)
        (id: '$scope: $name / $ground', value: value, minimum: minimum),
];

double _contrastOver(int color, int fill, int? base) {
  final ground = base == null ? fill : blend(fill, base);
  return contrast(blend(color, ground), ground);
}

/// Distância entre quaisquer duas cores de dado, nas três visões.
List<PaletteIssue> checkDistances(String scope, Map<String, int> colors) {
  final entries = colors.entries.toList();
  return [
    for (final (i, a) in entries.indexed)
      for (final b in entries.skip(i + 1))
        for (final vision in Vision.values)
          if ((
                distance(a.value, b.value, vision),
                vision == Vision.normal ? dataDistance : dataDistanceColorBlind,
              )
              case (final value, final minimum) when value < minimum)
            (
              id: '$scope: ${a.key} × ${b.key} (${vision.name})',
              value: value,
              minimum: minimum,
            ),
  ];
}
