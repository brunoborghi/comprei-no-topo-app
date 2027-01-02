import 'package:material_ui/material_ui.dart';

/// O fundo da entrada: o céu, o sol e o clarão da euforia. A cena é a mesma nos
/// dois temas, e por isso as cores não ficam em `CntColors`.
abstract final class CntAurora {
  /// O céu pela posição do caminhante na série, de 0 a 1. Entre dois pontos, as
  /// cores são interpoladas.
  static const sky = <({double at, Color top, Color horizon})>[
    (at: 0, top: Color(0xFF140C2A), horizon: Color(0xFF53308A)),
    (at: .34, top: Color(0xFF1D0F33), horizon: Color(0xFFA04474)),
    (at: .56, top: Color(0xFF040406), horizon: Color(0xFF0F0F1B)),
    (at: .73, top: Color(0xFF0B0B20), horizon: Color(0xFF2A2F6A)),
    (at: 1, top: Color(0xFF221851), horizon: Color(0xFFE07C5C)),
  ];

  static const sunDisc = Color(0xFFFFECC8);

  /// Clarão do sol: o centro e o anel a um quarto do raio. Na borda ele some.
  static const sunGlow = Color.from(
    alpha: .75,
    red: 1,
    green: 0xD6 / 255,
    blue: 0x96 / 255,
  );
  static const sunRim = Color.from(
    alpha: .4,
    red: 0xF7 / 255,
    green: 0x8C / 255,
    blue: 0x6E / 255,
  );

  static const euphoriaGlow = Color.from(
    alpha: .28,
    red: 1,
    green: 0x76 / 255,
    blue: 0xB4 / 255,
  );
}
