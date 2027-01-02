import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_google_button.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_layout.dart';
import 'package:material_ui/material_ui.dart';

/// A marca e o "Entrar", presentes em toda a travessia.
class LandingHeader extends StatelessWidget {
  const LandingHeader({super.key, required this.busy, required this.onSignIn});

  final bool busy;
  final VoidCallback onSignIn;

  static const _mark = 34.0;

  @override
  Widget build(BuildContext context) {
    final layout = LandingLayout.of(context);
    return LandingGraphite(
      child: SizedBox(
        height: layout.header,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: layout.gutter),
          child: Row(
            spacing: CntSpace.x3,
            children: [
              const Expanded(child: _Signature(mark: _mark)),
              LandingGoogleButton.compact(busy: busy, onPressed: onSignIn),
            ],
          ),
        ),
      ),
    );
  }
}

/// A assinatura horizontal: o símbolo e o nome.
class _Signature extends StatelessWidget {
  const _Signature({required this.mark});

  final double mark;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt.graphite;
    return Row(
      spacing: CntSpace.x3,
      children: [
        CntBrandMark(size: mark, colors: c),
        Flexible(
          child: Text(
            'Comprei no Topo',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.cntText.sectionTitle.copyWith(color: c.chromeText),
          ),
        ),
      ],
    );
  }
}
