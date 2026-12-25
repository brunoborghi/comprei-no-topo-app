import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Safely opens an external news/article URL in the system browser (mobile) or
/// a new browser tab (`_blank` on Web).
///
/// - Validates `http://` or `https://` scheme before launching.
/// - Triggers [CntHaptics.light].
/// - Falls back to copying the URL to the clipboard with a clean toast if
///   launching fails or is blocked by the platform.
Future<void> openExternalArticle(BuildContext context, String rawUrl) async {
  final trimmed = rawUrl.trim();
  final uri = Uri.tryParse(trimmed);
  final validScheme =
      uri != null && (uri.scheme == 'https' || uri.scheme == 'http');

  if (!validScheme) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        cntSnackBar(
          'Link da matéria indisponível no momento.',
          type: CntNoticeType.warning,
        ),
      );
    }
    return;
  }

  CntHaptics.light();
  var launched = false;
  try {
    launched = await launchUrl(
      uri,
      mode: kIsWeb
          ? LaunchMode.platformDefault
          : LaunchMode.externalApplication,
      webOnlyWindowName: '_blank',
    );
  } catch (_) {
    launched = false;
  }

  if (!launched) {
    await Clipboard.setData(ClipboardData(text: trimmed));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        cntSnackBar(
          'Não foi possível abrir o navegador. Link copiado!',
          type: CntNoticeType.warning,
        ),
      );
    }
  }
}
