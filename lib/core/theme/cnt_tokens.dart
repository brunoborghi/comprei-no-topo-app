import 'dart:ui' as ui;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Espaço, em base 4.
abstract final class CntSpace {
  static const x0_5 = 2.0;
  static const x1 = 4.0;
  static const x1_5 = 6.0;
  static const x2 = 8.0;
  static const x3 = 12.0;
  static const x4 = 16.0;
  static const x5 = 20.0;
  static const x6 = 24.0;
  static const x8 = 32.0;
  static const x10 = 40.0;
  static const x12 = 48.0;
  static const x16 = 64.0;
}

/// Raio interno = raio externo menos o preenchimento, com piso em [tag].
abstract final class CntRadius {
  /// Selo, barra de gráfico, tecla e célula de mapa.
  static const tag = 4.0;

  /// Botão, campo, aba, chip, item de menu e logo de ativo.
  static const control = 10.0;

  /// Card interno, menu e aviso.
  static const panel = 12.0;
  static const card = 16.0;

  /// Diálogo, folha inferior, painel lateral e barra de comandos.
  static const overlay = 24.0;

  /// Barra de progresso, avatar e ponto.
  static const pill = 999.0;

  static const tags = BorderRadius.all(Radius.circular(tag));
  static const controls = BorderRadius.all(Radius.circular(control));
  static const panels = BorderRadius.all(Radius.circular(panel));
  static const cards = BorderRadius.all(Radius.circular(card));
  static const dialogs = BorderRadius.all(Radius.circular(overlay));
  static const sheets = BorderRadius.vertical(top: Radius.circular(overlay));

  /// Painel lateral, preso à borda direita.
  static const sidePanel = BorderRadius.horizontal(
    left: Radius.circular(overlay),
  );

  /// Aba sublinhada, presa à linha de baixo.
  static const tabs = BorderRadius.vertical(top: Radius.circular(control));
  static const pills = BorderRadius.all(Radius.circular(pill));

  /// O mesmo raio nos quatro cantos, quando a medida só se sabe na hora.
  static BorderRadius all(double value) => BorderRadius.circular(value);
}

/// Canto superelíptico de controle, card e camada. Selo, barra e pílula ficam
/// circulares: no raio pequeno a diferença não se vê, e a pílula perderia a
/// ponta redonda.
abstract final class CntShape {
  static bool isSmooth(BorderRadius radius) {
    final top = radius.topLeft.x > radius.topRight.x
        ? radius.topLeft.x
        : radius.topRight.x;
    return top >= CntRadius.control && top <= CntRadius.overlay;
  }

  static OutlinedBorder border(
    BorderRadius radius, {
    BorderSide side = BorderSide.none,
  }) => isSmooth(radius)
      ? RoundedSuperellipseBorder(borderRadius: radius, side: side)
      : RoundedRectangleBorder(borderRadius: radius, side: side);

  /// A superfície inteira: cor, canto, borda e sombra.
  static ShapeDecoration box({
    Color? color,
    required BorderRadius radius,
    BorderSide side = BorderSide.none,
    List<BoxShadow>? shadows,
  }) => ShapeDecoration(
    color: color,
    shape: border(radius, side: side),
    shadows: shadows,
  );
}

/// Espessura de traço.
abstract final class CntStroke {
  static const hairline = 1.0;

  /// Borda de erro e linha secundária de gráfico.
  static const emphasis = 1.5;

  /// Anel de foco, barra do item ativo e linha principal.
  static const focus = 2.0;
  static const icon = 1.75;
  static const iconActive = 2.0;

  /// Vão entre o controle e o anel de foco.
  static const focusOffset = 2.0;
}

abstract final class CntSize {
  /// Alvo mínimo de toque.
  static const touch = 44.0;
  static const controlSm = 32.0;
  static const controlMd = 40.0;
  static const controlLg = 48.0;
  static const iconXs = 14.0;
  static const iconSm = 16.0;
  static const iconMd = 18.0;
  static const iconLg = 20.0;
  static const iconXl = 24.0;
  static const logoXs = 20.0;
  static const logoSm = 24.0;
  static const logoMd = 32.0;
  static const logoLg = 44.0;
  static const avatarSm = 28.0;
  static const avatarMd = 36.0;
  static const dot = 8.0;

  /// Diâmetros do alfinete, do halo e do ponto de chegada.
  static const pin = 10.0;
  static const pinHalo = 22.0;
  static const endDot = 9.0;
  static const progress = 6.0;
  static const sidebar = 252.0;
  static const sidebarRail = 76.0;
  static const header = 64.0;
  static const headerMobile = 56.0;
  static const bottomBar = 64.0;
  static const drawerMin = 560.0;
  static const drawerMax = 960.0;
  static const dialog = 440.0;
  static const dialogWide = 580.0;

  /// Bancada: altura da linha e painel ao lado da tabela.
  static const benchRow = 32.0;
  static const benchPanel = 480.0;
  static const readingMax = 680.0;
}

/// Medidas do modo Organizar.
abstract final class CntArrange {
  /// Altura do conteúdo de um bloco no modo: tela larga e celular.
  static const preview = 200.0;
  static const previewPhone = 120.0;

  /// Esmaecimento na base do conteúdo recortado.
  static const fade = 48.0;

  /// Distância do topo ou da base em que a tela rola sozinha, e a velocidade
  /// junto da borda, em px por segundo.
  static const edge = 80.0;
  static const edgeSpeed = 900.0;

  /// Traço da alça de largura, dentro do alvo de toque.
  static const gripWidth = 4.0;
  static const gripLength = 40.0;

  /// Tracejado do marcador de destino, o mesmo do nível do topo.
  static const dash = [4, 5];
}

/// Faixa de largura da janela. [min] é a primeira largura da faixa.
enum CntBreakpoint {
  compact(0),
  medium(600),
  tablet(768),
  desktop(1200),
  wide(1441);

  const CntBreakpoint(this.min);

  final double min;

  static CntBreakpoint of(BuildContext context) =>
      forWidth(MediaQuery.sizeOf(context).width);

  static CntBreakpoint forWidth(double width) =>
      values.lastWhere((item) => width >= item.min, orElse: () => compact);
}

/// Ordem das camadas.
abstract final class CntLayer {
  static const content = 0;
  static const stickyHeader = 10;
  static const chrome = 20;
  static const menu = 30;
  static const drawer = 40;
  static const dialog = 50;
  static const toast = 60;
  static const topProgress = 70;
}

abstract final class CntOpacity {
  static const disabled = .4;

  /// Barras não escolhidas.
  static const dimmed = .35;
  static const hatch = .5;
  static const areaTop = .20;
  static const areaTopLight = .14;
  static const glow = .18;

  /// Fundo do ícone de card e do monograma, na cor da classe.
  static const iconFill = .09;
  static const monogramFill = .14;

  /// Esqueleto em alto contraste, sobre o texto secundário.
  static const boneContrast = .36;
}

/// A cor com a opacidade multiplicada por [opacity].
Color fadedInk(Color color, double opacity) =>
    color.withValues(alpha: color.a * opacity);

/// Durações do movimento. Leia por [CntMotion.of], que as zera com o movimento
/// reduzido. [regular] serve ao tema, que não tem contexto.
@immutable
class CntMotion {
  const CntMotion._({
    required this.instant,
    required this.fast,
    required this.base,
    required this.slow,
    required this.deliberate,
    required this.ripple,
    required this.story,
    required this.skeleton,
  });

  static const regular = CntMotion._(
    instant: Duration(milliseconds: 90),
    fast: Duration(milliseconds: 140),
    base: Duration(milliseconds: 220),
    slow: Duration(milliseconds: 320),
    deliberate: Duration(milliseconds: 480),
    ripple: Duration(milliseconds: 600),
    story: Duration(milliseconds: 2600),
    skeleton: Duration(milliseconds: 1600),
  );

  static const reduced = CntMotion._(
    instant: Duration.zero,
    fast: Duration.zero,
    base: Duration.zero,
    slow: Duration.zero,
    deliberate: Duration.zero,
    ripple: Duration.zero,
    story: Duration.zero,
    skeleton: Duration.zero,
  );

  static CntMotion of(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ? reduced : regular;

  /// Hover e troca de cor.
  final Duration instant;

  /// Pressão, chip, foco e interruptor.
  final Duration fast;

  /// Indicador de aba, menu, tooltip, diálogo, sanfona e cada algarismo que
  /// rola.
  final Duration base;

  /// Painel lateral, folha inferior e largura da barra lateral.
  final Duration slow;

  /// Entrada de gráfico.
  final Duration deliberate;

  /// Onda única do ponto de chegada num novo topo.
  final Duration ripple;

  /// Revelação completa de `CntPinChart`.
  final Duration story;
  final Duration skeleton;

  /// Esperas. Não são movimento e valem também com o movimento reduzido.
  static const debounce = Duration(milliseconds: 300);
  static const tooltipWait = Duration(milliseconds: 380);

  /// Toque longo que entra no modo Organizar com o bloco erguido.
  static const hold = Duration(milliseconds: 400);

  /// Carga mais rápida que isto não mostra esqueleto. Depois de aparecer, ele
  /// fica ao menos [skeletonHold], para não piscar.
  static const skeletonDelay = Duration(milliseconds: 300);
  static const skeletonHold = Duration(milliseconds: 400);

  /// Atraso entre um algarismo e o seguinte, da direita para a esquerda.
  static const digitStep = Duration(milliseconds: 20);

  /// Uma passada da barra do topo e o desenho da marca.
  static const topProgress = Duration(milliseconds: 1500);
  static const brandMark = Duration(milliseconds: 1200);

  /// Uma volta de `CntSpinner`.
  static const spinner = Duration(milliseconds: 800);

  /// Movimento dentro da tela.
  static const Curve standard = Cubic(.2, 0, .38, .9);
  static const Curve enter = Cubic(0, 0, .38, .9);
  static const Curve exit = Cubic(.2, 0, 1, .9);

  /// Momentos de destaque e número rolando.
  static const Curve expressive = Cubic(.4, .14, .3, 1);
}

/// Profundidade. Só o que flutua tem sombra. `BackdropFilter` é proibido.
enum CntElevation {
  /// Card, seção, tabela e moldura.
  flat,

  /// Tooltip, menu, seletor, aviso flutuante e sugestões de busca.
  raised,

  /// Painel lateral, diálogo, folha inferior, barra de comandos e calendário.
  floating;

  Color surface(CntColors c) => this == flat ? c.card : c.overlay;

  BorderSide side(CntColors c) =>
      BorderSide(color: this == flat ? c.borderSubtle : c.borderStrong);

  List<BoxShadow> shadows(CntColors c) {
    BoxShadow shadow(double y, double blur, double spread, double alpha) =>
        BoxShadow(
          color: (c.isDarkPalette ? Colors.black : c.textPrimary).withValues(
            alpha: alpha,
          ),
          offset: Offset(0, y),
          blurRadius: blur,
          spreadRadius: spread,
        );
    return switch ((this, c.isDarkPalette)) {
      (flat, _) => const [],
      (raised, true) => [shadow(8, 24, -6, .5)],
      (raised, false) => [shadow(6, 20, -4, .14), shadow(1, 3, 0, .06)],
      (floating, true) => [shadow(24, 64, -16, .6)],
      (floating, false) => [shadow(16, 48, -12, .18), shadow(2, 6, 0, .06)],
    };
  }

  ShapeDecoration decoration(CntColors c, BorderRadius radius) =>
      ShapeDecoration(color: surface(c), shape: shape(c, radius));

  /// A mesma borda e sombra, para temas do Material que só aceitam a forma.
  CntLayerBorder shape(CntColors c, BorderRadius radius) => CntLayerBorder(
    borderRadius: radius,
    side: side(c),
    shadows: shadows(c),
    topLight: this != flat && c.isDarkPalette && !c.highContrast,
  );
}

/// Canto superelíptico que desenha a própria sombra, só do lado de fora. A
/// elevação do Material não aceita deslocamento, recuo nem duas sombras.
class CntLayerBorder extends RoundedSuperellipseBorder {
  const CntLayerBorder({
    super.side,
    super.borderRadius,
    this.shadows = const [],
    this.topLight = false,
  });

  final List<BoxShadow> shadows;

  /// Realce de 1 px no topo, do transparente ao branco e de volta ao longo da
  /// largura. O Flutter não tem sombra interna.
  final bool topLight;

  @override
  CntLayerBorder copyWith({
    BorderSide? side,
    BorderRadiusGeometry? borderRadius,
  }) => CntLayerBorder(
    side: side ?? this.side,
    borderRadius: borderRadius ?? this.borderRadius,
    shadows: shadows,
    topLight: topLight,
  );

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (shadows.isNotEmpty) {
      final shape = borderRadius.resolve(textDirection).toRSuperellipse(rect);
      final reach = shadows.fold(
        0.0,
        (max, s) => [
          max,
          s.blurRadius * 2 + s.spreadRadius.abs() + s.offset.distance,
        ].reduce((a, b) => a > b ? a : b),
      );
      canvas
        ..save()
        ..clipPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(rect.inflate(reach))
            ..addRSuperellipse(shape),
        );
      for (final shadow in shadows) {
        canvas.drawRSuperellipse(
          shape.shift(shadow.offset).inflate(shadow.spreadRadius),
          shadow.toPaint(),
        );
      }
      canvas.restore();
    }
    super.paint(canvas, rect, textDirection: textDirection);
    if (topLight) {
      _paintTopLight(canvas, rect, borderRadius.resolve(textDirection));
    }
  }

  static void _paintTopLight(Canvas canvas, Rect rect, BorderRadius radius) {
    final y = rect.top + CntStroke.hairline / 2;
    final clear = Colors.white.withValues(alpha: 0);
    canvas.drawLine(
      Offset(rect.left + radius.topLeft.x, y),
      Offset(rect.right - radius.topRight.x, y),
      Paint()
        ..strokeWidth = CntStroke.hairline
        ..shader = ui.Gradient.linear(
          rect.topLeft,
          rect.topRight,
          [clear, Colors.white.withValues(alpha: .14), clear],
          const [0, .5, 1],
        ),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CntLayerBorder &&
      other.side == side &&
      other.borderRadius == borderRadius &&
      other.topLight == topLight &&
      _sameShadows(other.shadows);

  bool _sameShadows(List<BoxShadow> other) {
    if (other.length != shadows.length) return false;
    for (final (i, shadow) in shadows.indexed) {
      if (other[i] != shadow) return false;
    }
    return true;
  }

  @override
  int get hashCode =>
      Object.hash(side, borderRadius, topLight, Object.hashAll(shadows));
}
