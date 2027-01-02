import 'package:comprei_no_topo_app/core/copy/cnt_landing.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

const String _googleMarkSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
  <path fill="#4285F4" d="M23.49 12.27c0-.79-.07-1.54-.2-2.27H12v4.3h6.45a5.52 5.52 0 0 1-2.39 3.62v3h3.87c2.26-2.08 3.56-5.15 3.56-8.65z"/>
  <path fill="#34A853" d="M12 24c3.24 0 5.95-1.07 7.93-2.91l-3.87-3c-1.07.72-2.45 1.15-4.06 1.15-3.12 0-5.77-2.11-6.72-4.95H1.28v3.1A12 12 0 0 0 12 24z"/>
  <path fill="#FBBC05" d="M5.28 14.29A7.2 7.2 0 0 1 4.9 12c0-.79.14-1.57.38-2.29v-3.1H1.28A12 12 0 0 0 0 12c0 1.94.46 3.77 1.28 5.39l4-3.1z"/>
  <path fill="#EA4335" d="M12 4.75c1.76 0 3.34.61 4.59 1.8l3.44-3.44C17.95 1.19 15.24 0 12 0A12 12 0 0 0 1.28 6.61l4 3.1c.95-2.84 3.6-4.96 6.72-4.96z"/>
</svg>
''';

/// O acesso com a marca oficial do Google: "Entrar com Google" no cartão e no
/// rodapé, e só "Entrar" no cabeçalho.
class LandingGoogleButton extends StatelessWidget {
  const LandingGoogleButton({
    super.key,
    required this.busy,
    required this.onPressed,
    this.expand = false,
    this.focusNode,
  }) : compact = false;

  const LandingGoogleButton.compact({
    super.key,
    required this.busy,
    required this.onPressed,
  }) : compact = true,
       expand = false,
       focusNode = null;

  final bool busy, compact, expand;
  final VoidCallback onPressed;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) => CntButton.secondary(
    label: compact ? CntLanding.enter : CntLanding.enterWithGoogle,
    loadingLabel: compact ? null : CntLanding.entering,
    size: compact ? CntControlSize.md : CntControlSize.lg,
    expand: expand,
    loading: busy,
    focusNode: focusNode,
    // A marca do Google mantém as cores dela nos dois temas.
    leading: SvgPicture.string(
      _googleMarkSvg,
      width: CntSize.iconMd,
      height: CntSize.iconMd,
      excludeFromSemantics: true,
    ),
    onPressed: onPressed,
  );
}
