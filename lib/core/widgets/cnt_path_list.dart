import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/presentation/settings_context.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Os caminhos de uma tela, um por linha, com texto e seta. As funções de
/// `cnt_paths.dart` escrevem cada um. Só aparece o que tem como abrir.
class CntPathList extends StatelessWidget {
  const CntPathList(this.paths, {super.key, this.title = 'Caminhos'});

  static const maxPaths = 3;

  /// A lista, ou nulo quando nenhum caminho aparece. Na lista de seções, um item
  /// vazio ainda deixaria o intervalo dele: escreva
  /// `?CntPathList.optional(context, caminhos)`.
  static CntPathList? optional(
    BuildContext context,
    List<CntPath> paths, {
    String title = 'Caminhos',
  }) =>
      paths.any((path) => CntPathOpener.actionOf(context, path.target) != null)
      ? CntPathList(paths, title: title)
      : null;

  final String title;

  /// Do mais ao menos importante. Valem os [maxPaths] primeiros.
  final List<CntPath> paths;

  @override
  Widget build(BuildContext context) {
    // `actionOf` só lê: quem acompanha a tela desligada é esta lista.
    context.settings;
    final links = [
      for (final (:text, :target) in paths)
        if (CntPathOpener.actionOf(context, target) case final onTap?)
          (text: text, onTap: onTap),
    ].take(maxPaths);
    if (links.isEmpty) return const SizedBox.shrink();
    final c = context.cnt, t = context.cntText;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: CntSpace.x2),
          child: Semantics(header: true, child: Text(title, style: t.label)),
        ),
        for (final (:text, :onTap) in links) ...[
          const CntDivider(),
          MergeSemantics(
            child: Semantics(
              button: true,
              child: CntPressable(
                onTap: onTap,
                borderRadius: BorderRadius.zero,
                pressedScale: CntPressable.pressScale,
                bleed: const EdgeInsets.symmetric(horizontal: CntSpace.x3),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: CntSize.touch),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: CntSpace.x3),
                    child: Row(
                      spacing: CntSpace.x3,
                      children: [
                        Expanded(child: Text(text, style: t.bodyStrong)),
                        Icon(
                          LucideIcons.arrowRight,
                          size: CntSize.iconMd,
                          color: c.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
