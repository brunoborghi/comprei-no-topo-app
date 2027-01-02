import 'package:comprei_no_topo_app/core/copy/cnt_landing.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_google_button.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_layout.dart';
import 'package:material_ui/material_ui.dart';

/// O acesso, na Chegada. Segue o tema ativo, ao contrário da cena.
class LandingAccessCard extends StatelessWidget {
  const LandingAccessCard({
    super.key,
    required this.greeting,
    required this.busy,
    required this.onSignIn,
    required this.onTour,
    this.errorMessage,
    this.signInFocus,
  });

  final String greeting;
  final bool busy;
  final VoidCallback onSignIn;

  /// Leva à Partida.
  final VoidCallback onTour;
  final String? errorMessage;

  /// O foco do botão do Google, para quem pula a história.
  final FocusNode? signInFocus;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final layout = LandingLayout.of(context);
    final tight = layout.phone || layout.short;

    return CntCardSurface(
      padding: EdgeInsets.all(tight ? CntSpace.x5 : CntSpace.x6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(greeting, style: t.overline.copyWith(color: c.primary)),
          const SizedBox(height: CntSpace.x1),
          Semantics(
            header: true,
            child: Text(CntLanding.enter, style: t.pageTitle),
          ),
          const SizedBox(height: CntSpace.x1),
          Text(
            CntLanding.access,
            style: t.body.copyWith(color: c.textSecondary),
          ),
          if (errorMessage case final message? when message.isNotEmpty) ...[
            const SizedBox(height: CntSpace.x3),
            CntNotice(type: CntNoticeType.error, message: message),
          ],
          SizedBox(height: tight ? CntSpace.x4 : CntSpace.x6),
          LandingGoogleButton(
            busy: busy,
            expand: true,
            focusNode: signInFocus,
            onPressed: onSignIn,
          ),
          const SizedBox(height: CntSpace.x1),
          CntButton.ghost(
            label: CntLanding.tour,
            expand: true,
            onPressed: onTour,
          ),
        ],
      ),
    );
  }
}
