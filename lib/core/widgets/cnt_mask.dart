import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Lido no lugar de um valor escondido.
const maskedValueLabel = 'valor oculto';

final _dots = RegExp('•+');

/// Troca cada grupo de pontos de [placeholder] por cinco, cada um na largura de
/// um algarismo de [style]. A largura depende só do estilo, então a máscara não
/// revela a ordem de grandeza nem muda de tamanho entre valores.
TextSpan maskedSpan(String placeholder, TextStyle style) {
  // O ponto é mais estreito que o algarismo tabular nas duas fontes.
  final gap = style.fontFamily == CntTheme.displayFontFamily ? .29 : .19;
  final dots = TextSpan(
    text: '•' * 5,
    style: TextStyle(
      letterSpacing:
          (style.letterSpacing ?? 0) +
          gap * (style.fontSize ?? kDefaultFontSize),
    ),
  );
  final parts = placeholder.split(_dots);
  return TextSpan(
    style: style,
    children: [
      for (final (i, part) in parts.indexed) ...[
        if (i > 0) dots,
        if (part.isNotEmpty) TextSpan(text: part),
      ],
    ],
  );
}

/// Ao revelar um valor, ele aparece com esmaecimento. A primeira exibição e a
/// volta da máscara são diretas.
class MaskReveal extends StatefulWidget {
  const MaskReveal({super.key, required this.masked, required this.child});

  final bool masked;
  final Widget child;

  @override
  State<MaskReveal> createState() => _MaskRevealState();
}

class _MaskRevealState extends State<MaskReveal>
    with SingleTickerProviderStateMixin {
  AnimationController? _fade;

  @override
  void didUpdateWidget(MaskReveal old) {
    super.didUpdateWidget(old);
    if (widget.masked == old.masked) return;
    final duration = CntMotion.of(context).fast;
    if (widget.masked || duration == Duration.zero) {
      _fade?.value = 1;
      return;
    }
    (_fade ??= AnimationController(vsync: this))
      ..duration = duration
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _fade?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity:
        _fade?.drive(CurveTween(curve: CntMotion.enter)) ??
        kAlwaysCompleteAnimation,
    // O primeiro quadro é transparente, mas o valor já é lido.
    alwaysIncludeSemantics: true,
    child: widget.child,
  );
}
