import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Explains a term without leaving the screen: a sheet on phones, the side
/// panel elsewhere.
Future<void> showCntTermHelp(BuildContext context, CntTerm term) =>
    showCntRightDrawer<void>(
      context: context,
      title: term.label,
      closeLabel: 'Fechar explicação',
      body: Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(term.help, style: context.cntText.body),
            const SizedBox(height: 16),
            Text(
              'Também chamado de: ${term.technical}',
              style: context.cntText.label,
            ),
          ],
        ),
      ),
    );

/// The whole metric opens the help, so the target stays large without making
/// the label row taller.
class CntTermHelp extends StatelessWidget {
  const CntTermHelp({super.key, required this.term, required this.child});

  final CntTerm term;
  final Widget child;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      hint: 'Abre a explicação',
      child: CntPressable(
        onTap: () => showCntTermHelp(context, term),
        child: child,
      ),
    ),
  );
}

class CntTermLabel extends StatelessWidget {
  const CntTermLabel(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Flexible(child: Text(text, style: style)),
      const SizedBox(width: 4),
      ExcludeSemantics(
        child: Icon(
          LucideIcons.circleQuestionMark,
          size: 13,
          color: context.cnt.textSecondary,
        ),
      ),
    ],
  );
}
