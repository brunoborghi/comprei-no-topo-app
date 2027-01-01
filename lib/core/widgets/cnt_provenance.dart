import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_term_help.dart';
import 'package:material_ui/material_ui.dart';

/// O quanto se pode confiar num indicador.
enum CntOriginStatus {
  current('Dado atual'),
  stale('Dado defasado'),

  /// Estimado ou de referência.
  estimated('Estimativa ou referência'),

  /// Sem número. O indicador mostra um travessão, nunca zero.
  unavailable('Indisponível');

  const CntOriginStatus(this.label);
  final String label;

  Color _ink(CntColors c) => switch (this) {
    current => c.positive,
    stale => c.warning,
    estimated || unavailable => c.textTertiary,
  };
}

/// De onde vem um número. O que falta não aparece.
@immutable
class CntOrigin {
  const CntOrigin({
    required this.status,
    this.source,
    this.period,
    this.published,
    this.collected,
    this.formula,
    this.reason,
    this.onOpenDocument,
    this.documentLabel = 'Abrir documento da CVM',
  }) : assert(
         status != CntOriginStatus.unavailable || reason != null,
         'Indisponível precisa do motivo',
       );

  final CntOriginStatus status;

  /// "CVM, demonstrações do 3º trimestre".
  final String? source;

  /// Período de referência, já escrito: "Até 30/09/2026".
  final String? period;
  final DateTime? published;
  final DateTime? collected;

  /// "Lucro líquido ÷ patrimônio líquido".
  final String? formula;

  /// Por que está defasado, estimado ou indisponível.
  final String? reason;

  /// Abre o documento de onde o número saiu.
  final VoidCallback? onOpenDocument;
  final String documentLabel;

  /// A mesma origem, quando o número não veio. Se ela já era indisponível, fica
  /// o motivo que trazia.
  CntOrigin missing(String reason) => CntOrigin(
    status: CntOriginStatus.unavailable,
    source: source,
    period: period,
    published: published,
    collected: collected,
    formula: formula,
    reason: status == CntOriginStatus.unavailable ? this.reason : reason,
    onOpenDocument: onOpenDocument,
    documentLabel: documentLabel,
  );
}

/// Origem de um número: um ponto pela situação do dado e, ao tocar, a fonte, o
/// período, a publicação e a fórmula. Folha no celular e balão nas outras telas.
class CntProvenance extends StatelessWidget {
  /// Só o ponto, com área de toque, ao lado de um rótulo de tabela ou de faixa.
  const CntProvenance(this.origin, {super.key, required this.label})
    : term = null,
      termDetail = null,
      child = null;

  /// O indicador inteiro é o alvo. [child] desenha o ponto com [dot].
  const CntProvenance.around({
    super.key,
    required this.origin,
    required this.label,
    this.term,
    this.termDetail,
    required Widget this.child,
  });

  final CntOrigin origin;

  /// O nome do indicador.
  final String label;

  /// A explicação do termo vem antes da origem.
  final CntTerm? term;
  final String? termDetail;
  final Widget? child;

  static const _dot = 6.0;

  /// Vazado quando não há número: a situação não depende só da cor.
  static Widget dot(BuildContext context, CntOriginStatus status) {
    final ink = status._ink(context.cnt);
    return Semantics(
      label: status.label,
      child: Container(
        width: _dot,
        height: _dot,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: status == CntOriginStatus.unavailable ? null : ink,
          border: Border.all(color: ink, width: CntStroke.hairline),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, {bool title = false}) {
    final c = context.cnt, t = context.cntText;
    final rows = [
      if (origin.source case final v?) ('Fonte', v),
      if (origin.period case final v?) ('Período', v),
      if (origin.published case final v?) ('Publicação', CntFormat.dateBr(v)),
      if (origin.collected case final v?) ('Coleta', CntFormat.dateBr(v)),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x2,
      children: [
        if (term case final term?)
          CntTermText(term, detail: termDetail, title: title)
        else if (title)
          Semantics(header: true, child: Text(label, style: t.bodyStrong)),
        Row(
          spacing: CntSpace.x2,
          children: [
            ExcludeSemantics(child: dot(context, origin.status)),
            Expanded(child: Text(origin.status.label, style: t.bodyStrong)),
          ],
        ),
        if (origin.reason case final reason?) Text(reason, style: t.body),
        for (final (name, value) in rows)
          CntKeyValue(label: name, value: Text(value)),
        if (origin.formula case final formula?) ...[
          Text('Fórmula', style: t.label),
          Text(formula, style: t.body.copyWith(color: c.textPrimary)),
        ],
        if (origin.onOpenDocument case final open?)
          Align(
            alignment: Alignment.centerLeft,
            child: CntButton.secondary(
              label: origin.documentLabel,
              size: CntControlSize.sm,
              onPressed: open,
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < CntBreakpoint.tablet.min;
    return CntPopover(
      announce: true,
      content: (context) => _content(context, title: true),
      anchorOf: child == null ? null : CntTermHelp.labelOf,
      builder: (context, node, toggle, _) {
        void open() => compact
            ? showCntRightDrawer<void>(
                context: context,
                title: label,
                closeLabel: 'Fechar origem',
                body: Builder(builder: _content),
              )
            : toggle();
        final around = child;
        return MergeSemantics(
          child: Semantics(
            button: true,
            label: around == null ? 'Origem de $label' : null,
            hint: 'Abre a origem do dado',
            child: CntPressable(
              haptic: CntHapticLevel.light,
              focusNode: node,
              borderRadius: around == null
                  ? CntRadius.controls
                  : CntRadius.tags,
              bleed: around == null
                  ? EdgeInsets.zero
                  : const EdgeInsets.all(CntSpace.x2),
              onTap: open,
              child:
                  around ??
                  SizedBox(
                    width: compact ? CntSize.touch : CntSpace.x6,
                    height: compact ? CntSize.touch : CntSize.controlSm,
                    child: Center(child: dot(context, origin.status)),
                  ),
            ),
          ),
        );
      },
    );
  }
}
