import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Explica um termo num painel, sem sair da tela. Junto de um rótulo, use
/// [CntTermHelp], que abre um balão no computador.
Future<void> showCntTermHelp(
  BuildContext context,
  CntTerm term, {
  String? detail,
}) => showCntRightDrawer<void>(
  context: context,
  title: term.label,
  closeLabel: 'Fechar explicação',
  body: CntTermText(term, detail: detail),
);

/// O texto da explicação, dentro de um balão ou de uma folha.
class CntTermText extends StatelessWidget {
  const CntTermText(this.term, {super.key, this.detail, this.title = false});
  final CntTerm term;
  final String? detail;
  final bool title;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CntSpace.x2,
      children: [
        if (title)
          Semantics(header: true, child: Text(term.label, style: t.bodyStrong)),
        if (detail != null) Text(detail!, style: t.bodyStrong),
        Text(term.help, style: t.body),
        if (term.calculation case final calculation?) ...[
          Semantics(
            header: true,
            child: Text('Como calculamos', style: t.bodyStrong),
          ),
          Text(calculation, style: t.body),
        ],
        Text(
          'Também chamado de: ${term.technical}',
          style: t.caption.copyWith(color: context.cnt.textSecondary),
        ),
      ],
    );
  }
}

/// Gatilho da explicação: folha no celular e [CntPopover] nas outras telas.
class _TermTrigger extends StatelessWidget {
  const _TermTrigger({required this.term, this.detail, required this.builder});

  final CntTerm term;
  final String? detail;
  final Widget Function(FocusNode node, VoidCallback onTap) builder;

  @override
  Widget build(BuildContext context) => CntPopover(
    announce: true,
    anchorOf: CntTermHelp.labelOf,
    content: (_) => CntTermText(term, detail: detail, title: true),
    builder: (context, node, toggle, _) => builder(node, () {
      if (MediaQuery.sizeOf(context).width < CntBreakpoint.tablet.min) {
        showCntTermHelp(context, term, detail: detail);
      } else {
        toggle();
      }
    }),
  );
}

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
          if (i > 0) const SizedBox(height: CntSpace.x5),
          Text(
            term.label.contains(term.shortLabel)
                ? term.label
                : '${term.label} (${term.shortLabel})',
            style: context.cntText.bodyStrong,
          ),
          const SizedBox(height: CntSpace.x1),
          Text(term.help, style: context.cntText.body),
        ],
      ],
    ),
  ),
);

/// Ajuda depois de um rótulo, que continua com a própria ação.
class CntTermHelpButton extends StatelessWidget {
  const CntTermHelpButton(this.term, {super.key, this.beside = true});

  final CntTerm term;

  /// Afasta o realce do rótulo à esquerda. No cabeçalho de coluna, que tem
  /// largura fixa, e longe de um rótulo, é falso.
  final bool beside;

  @override
  Widget build(BuildContext context) => beside
      ? Padding(
          padding: const EdgeInsets.only(left: CntSpace.x2),
          child: _button(context),
        )
      : _button(context);

  Widget _button(BuildContext context) => CntTooltip(
    message: 'Entenda ${term.label}',
    child: _TermTrigger(
      term: term,
      builder: (node, onTap) => Semantics(
        button: true,
        child: CntPressable(
          haptic: CntHapticLevel.light,
          focusNode: node,
          borderRadius: CntRadius.controls,
          onTap: onTap,
          child: SizedBox(
            width: CntSize.controlSm,
            height: MediaQuery.sizeOf(context).width < CntBreakpoint.tablet.min
                ? CntSize.touch
                : CntSize.controlSm,
            child: Icon(
              LucideIcons.circleQuestionMark,
              size: CntSize.iconXs,
              color: context.cnt.textSecondary,
            ),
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

  /// O balão aponta para o termo, mesmo quando o alvo é o indicador inteiro.
  static BuildContext? labelOf(BuildContext trigger) {
    BuildContext? found;
    void visit(Element element) {
      if (found != null) return;
      element.widget is CntTermLabel
          ? found = element
          : element.visitChildren(visit);
    }

    trigger.visitChildElements(visit);
    return found;
  }

  @override
  Widget build(BuildContext context) => _TermTrigger(
    term: term,
    detail: detail,
    builder: (node, onTap) => MergeSemantics(
      child: Semantics(
        button: true,
        hint: 'Abre a explicação',
        child: CntPressable(
          haptic: CntHapticLevel.light,
          focusNode: node,
          borderRadius: CntRadius.tags,
          bleed: const EdgeInsets.all(CntSpace.x2),
          onTap: onTap,
          child: child,
        ),
      ),
    ),
  );
}

/// O sublinhado pontilhado diz que há explicação. Quem abre é o alvo em volta,
/// o [CntTermHelp].
class CntTermLabel extends StatelessWidget {
  const CntTermLabel(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: style.copyWith(
      decoration: TextDecoration.underline,
      decorationStyle: TextDecorationStyle.dotted,
      decorationColor: context.cnt.borderControl,
      decorationThickness: CntStroke.focus,
    ),
  );
}
