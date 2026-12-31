import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Papel de uma cor em selo, barra e valor. A cor nunca é a única diferença:
/// quem usa traz também o texto ou o sinal.
enum CntTone {
  neutral,
  brand,
  positive,
  negative,
  warning,
  info;

  Color ink(CntColors c) => switch (this) {
    neutral => c.textSecondary,
    brand => c.primary,
    positive => c.positive,
    negative => c.negative,
    warning => c.warning,
    info => c.info,
  };

  /// Texto sobre [soft]. O fundo pode cair sobre outra superfície tingida, como
  /// uma linha escolhida: um pouco da tinta do texto mantém os 4,5:1.
  Color onSoft(CntColors c) => this == neutral
      ? c.textSecondary
      : Color.lerp(ink(c), c.textPrimary, .12)!;

  /// Fundo suave da mesma cor, sempre um véu: aparece sobre qualquer superfície.
  Color soft(CntColors c) => switch (this) {
    neutral => c.pressed,
    brand => c.primarySoft,
    positive => c.positiveSoft,
    negative => c.negativeSoft,
    warning => c.warningSoft,
    info => c.infoSoft,
  };
}
