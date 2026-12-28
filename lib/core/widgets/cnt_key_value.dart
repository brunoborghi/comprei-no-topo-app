import 'dart:async';

import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_term_help.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum CntKeyValueKind {
  /// Lado a lado.
  row,

  /// Valor abaixo do rótulo.
  stacked,

  /// Linha de total.
  emphasis,
}

/// Um rótulo e o seu valor. Para várias linhas, use [CntKeyValueList].
class CntKeyValue extends StatelessWidget {
  const CntKeyValue({
    super.key,
    required this.label,
    required this.value,
    this.kind = CntKeyValueKind.row,
    this.leader = false,
    this.term,
    this.copyText,
  });

  final String label;

  /// Texto, [CntAmount] ou [CntDelta].
  final Widget value;
  final CntKeyValueKind kind;

  /// Pontilhado entre o rótulo e o valor. Só lado a lado.
  final bool leader;

  /// Explicação ao lado do rótulo.
  final CntTerm? term;

  /// Mostra o botão de copiar. Só para o que não é valor da carteira.
  final String? copyText;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final total = kind == CntKeyValueKind.emphasis;
    final size = total ? CntAmountSize.kpiSm : CntAmountSize.body;
    final shown = switch (value) {
      final CntAmount amount => amount.sized(size),
      final value => value,
    };
    return LayoutBuilder(
      builder: (context, box) {
        // Com o texto ampliado, os dois não dividem mais a linha.
        final stacked =
            kind == CntKeyValueKind.stacked ||
            box.maxWidth < MediaQuery.textScalerOf(context).scale(200);
        final name = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: Text(label, style: total ? t.bodyStrong : t.label)),
            if (term case final term?) CntTermHelpButton(term),
          ],
        );
        final amount = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: DefaultTextStyle(
                style: total ? t.kpiSm : t.bodyStrong,
                textAlign: stacked ? TextAlign.start : TextAlign.end,
                child: shown,
              ),
            ),
            if (copyText case final text?) _CopyButton(label, text),
          ],
        );
        final content = stacked
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CntSpace.x1,
                children: [name, amount],
              )
            : Row(
                children: [
                  if (leader) ...[
                    Flexible(child: name),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: CntSpace.x2,
                        ),
                        child: CustomPaint(
                          size: const Size.fromHeight(CntStroke.hairline),
                          painter: _LeaderPainter(c.borderControl),
                        ),
                      ),
                    ),
                  ] else ...[
                    Expanded(child: name),
                    const SizedBox(width: CntSpace.x4),
                  ],
                  // O valor usa a largura que precisa, até 60% da linha.
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: box.maxWidth * .6),
                    child: amount,
                  ),
                ],
              );
        return MergeSemantics(
          child: Container(
            constraints: const BoxConstraints(minHeight: CntSpace.x8),
            padding: EdgeInsets.symmetric(
              vertical: total ? CntSpace.x3 : CntSpace.x1_5,
            ),
            alignment: Alignment.centerLeft,
            decoration: total
                ? BoxDecoration(
                    border: Border(top: BorderSide(color: c.borderSubtle)),
                  )
                : null,
            child: content,
          ),
        );
      },
    );
  }
}

/// Linhas de [CntKeyValue] com divisor entre elas.
class CntKeyValueList extends StatelessWidget {
  const CntKeyValueList({super.key, required this.children});

  final List<CntKeyValue> children;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, row) in children.indexed)
        // O total já traz o próprio divisor.
        i == 0 || row.kind == CntKeyValueKind.emphasis
            ? row
            : DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: context.cnt.borderFaint),
                  ),
                ),
                child: row,
              ),
    ],
  );
}

class _CopyButton extends StatefulWidget {
  const _CopyButton(this.label, this.text);
  final String label, text;

  @override
  State<_CopyButton> createState() => _CopyButtonState();
}

class _CopyButtonState extends State<_CopyButton> {
  Timer? _done;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.text));
    if (!mounted) return;
    setState(() {
      _done?.cancel();
      _done = Timer(const Duration(seconds: 2), () {
        if (mounted) setState(() => _done = null);
      });
    });
  }

  @override
  void dispose() {
    _done?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: _done != null,
    child: CntIconButton(
      icon: _done == null ? LucideIcons.copy : LucideIcons.check,
      tooltip: _done == null ? 'Copiar ${widget.label}' : 'Copiado',
      size: CntControlSize.sm,
      onPressed: _copy,
    ),
  );
}

class _LeaderPainter extends CustomPainter {
  const _LeaderPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var x = 1.0; x < size.width; x += CntSpace.x1) {
      canvas.drawCircle(Offset(x, size.height / 2), .75, paint);
    }
  }

  @override
  bool shouldRepaint(_LeaderPainter old) => old.color != color;
}
