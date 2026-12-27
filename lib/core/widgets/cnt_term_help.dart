import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Explains a term without leaving the screen: a sheet on phones, the side
/// panel elsewhere.
Future<void> showCntTermHelp(
  BuildContext context,
  CntTerm term, {
  String? detail,
}) => showCntRightDrawer<void>(
  context: context,
  title: term.label,
  closeLabel: 'Fechar explicação',
  body: Builder(
    builder: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (detail != null) ...[
          Text(detail, style: context.cntText.bodySemiBold),
          const SizedBox(height: 12),
        ],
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

/// Explains the indicators of a list together, where a help icon on each value
/// would repeat on every row.
Future<void> showCntTermsHelp(
  BuildContext context,
  String title,
  List<CntTerm> terms,
) => showCntRightDrawer<void>(
  context: context,
  title: title,
  closeLabel: 'Fechar explicação',
  body: Builder(
    builder: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, term) in terms.indexed) ...[
          if (i > 0) const SizedBox(height: 20),
          Text(
            term.shortLabel == term.technical
                ? '${term.label} (${term.technical})'
                : term.label,
            style: context.cntText.bodySemiBold,
          ),
          const SizedBox(height: 4),
          Text(term.help, style: context.cntText.body),
        ],
      ],
    ),
  ),
);

/// Help target for a table header. The label beside it keeps its own action.
class CntTermHelpButton extends StatelessWidget {
  const CntTermHelpButton(this.term, {super.key});

  final CntTerm term;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: 'Entenda ${term.label}',
    child: Semantics(
      button: true,
      child: CntPressable(
        borderRadius: CntRadius.controls,
        onTap: () => showCntTermHelp(context, term),
        child: SizedBox(
          width: 26,
          height: 48,
          child: Icon(
            LucideIcons.circleQuestionMark,
            size: 14,
            color: context.cnt.textSecondary,
          ),
        ),
      ),
    ),
  );
}

/// The whole metric opens the help, so the target stays large without making
/// the label row taller.
class CntTermHelp extends StatelessWidget {
  const CntTermHelp({
    super.key,
    required this.term,
    required this.child,
    this.detail,
  });

  final CntTerm term;

  /// The number behind a reading in words.
  final String? detail;
  final Widget child;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      hint: 'Abre a explicação',
      child: CntPressable(
        onTap: () => showCntTermHelp(context, term, detail: detail),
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
