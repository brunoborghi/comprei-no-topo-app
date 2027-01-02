import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_trek.dart';
import 'package:material_ui/material_ui.dart';

/// Medidas do palco da entrada para a janela atual (`design.md` D1).
final class LandingLayout {
  LandingLayout._(this.window, this.safe)
    : phone = window.width < CntBreakpoint.tablet.min,
      desktop = window.width >= CntBreakpoint.desktop.min,
      short = window.height < _tall;

  factory LandingLayout.of(BuildContext context) => LandingLayout._(
    MediaQuery.sizeOf(context),
    MediaQuery.paddingOf(context),
  );

  final Size window;
  final EdgeInsets safe;
  final bool phone, desktop;

  /// Janela baixa: o título desce um papel.
  final bool short;
  static const _tall = 760.0;

  double get header => phone ? CntSize.headerMobile : CntSize.header;
  static const strip = 52.0;

  /// A área dos painéis, do cabeçalho até pouco acima da linha.
  double get panelsTop => safe.top + header;
  double get panelsBottom => window.height * (phone ? .60 : .54);

  /// Acima do texto e da miniatura, dentro do painel.
  double get panelPadding => short ? CntSpace.x2 : CntSpace.x5;

  /// A altura que sobra para a miniatura.
  double get miniatureRoom => panelsBottom - panelsTop - panelPadding;

  double get gutter => phone
      ? CntSpace.x5
      : desktop
      ? CntSpace.x12
      : CntSpace.x6;

  /// Coluna da miniatura e do cartão de acesso.
  double get aside => desktop ? 440 : 336;

  double get segment => CntTrek.segment(window.height);

  /// Quanto se rola da Partida à Chegada.
  double get travel => segment * CntTrek.last;
}

/// A cena é grafite nos dois temas, e o que fica direto sobre ela também.
class LandingGraphite extends StatelessWidget {
  const LandingGraphite({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    if (c.isDarkPalette) return child;
    return Theme(
      data: CntTheme.withDensity(
        CntTheme.dark(highContrast: c.highContrast),
        compact: context.cntDensity.compact,
        motion: CntMotion.of(context),
      ),
      child: child,
    );
  }
}
