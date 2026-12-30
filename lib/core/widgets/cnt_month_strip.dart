import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_parts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_items.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:flutter/foundation.dart' show setEquals;
import 'package:material_ui/material_ui.dart';

/// Em que meses do ano algo acontece. Meses de 1 a 12. Não mostra valor, então
/// não muda com os valores ocultos.
class CntMonthStrip extends StatelessWidget {
  const CntMonthStrip({
    super.key,
    required this.paid,
    this.expected = const {},
    this.color,
    this.inline = false,
    this.loading = false,
  });

  /// Meses com pagamento: célula cheia.
  final Set<int> paid;

  /// Meses previstos: célula hachurada.
  final Set<int> expected;

  /// A cor do item. Padrão: `primary`.
  final Color? color;

  /// Dentro de uma linha que já é um controle: só as células e as iniciais, com
  /// a frase no tooltip.
  final bool inline;

  /// Primeira carga.
  final bool loading;

  static const cellHeight = 14.0;

  @override
  Widget build(BuildContext context) => CntPending(
    loading: loading,
    label: 'Carregando meses de pagamento',
    placeholder: CntShapedSkeleton.grid(rows: 1, height: cellHeight),
    child: _MonthStrip(this),
  );
}

class _MonthStrip extends StatefulWidget {
  const _MonthStrip(this.strip);
  final CntMonthStrip strip;

  @override
  State<_MonthStrip> createState() => _MonthStripState();
}

class _MonthStripState extends State<_MonthStrip> {
  int? _active;

  void _activate(int? i) {
    if (i != _active) setState(() => _active = i);
  }

  String _status(int month) => widget.strip.paid.contains(month)
      ? 'pago'
      : widget.strip.expected.contains(month)
      ? 'a receber'
      : 'sem pagamento';

  String _month(int i) =>
      '${monthNames[i][0].toUpperCase()}${monthNames[i].substring(1)}';

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final strip = widget.strip;
    final sentence = monthsSentence(strip.paid, strip.expected);
    final initials = t.axis.copyWith(color: c.textSecondary);
    final scaler = MediaQuery.textScalerOf(context);
    final cells = RepaintBoundary(
      child: CustomPaint(
        size: Size(
          double.infinity,
          CntMonthStrip.cellHeight +
              CntSpace.x1 +
              (scaler.scale(initials.fontSize!) * initials.height!)
                  .ceilToDouble(),
        ),
        painter: _MonthPainter(
          paid: strip.paid,
          expected: strip.expected,
          active: _active,
          color: strip.color ?? c.primary,
          empty: c.elevated,
          outline: c.highContrast ? c.borderStrong : null,
          focus: c.textPrimary,
          initials: initials,
          scaler: scaler,
        ),
      ),
    );
    if (strip.inline) {
      return Semantics(
        label: sentence,
        excludeSemantics: true,
        child: CntTooltip(
          message: sentence,
          excludeFromSemantics: true,
          child: cells,
        ),
      );
    }
    final caption = t.caption.copyWith(color: c.textSecondary);
    return CntChartData(
      columns: const ['Mês', 'Situação'],
      rows: [
        for (var i = 0; i < 12; i++)
          (
            _month(i),
            [
              _status(i + 1)
                  .replaceFirstMapped(RegExp('^.'), (m) => m[0]!.toUpperCase()),
            ],
          ),
      ],
      child: CntChartItems(
        summary: '$sentence.',
        count: 12,
        describe: (i) => '${_month(i)}, ${_status(i + 1)}',
        active: _active,
        onActive: _activate,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x2,
          children: [
            // A frase continua ocupando o lugar dela: o desenho não se move.
            Stack(
              children: [
                Visibility.maintain(
                  visible: _active == null,
                  child: Text(sentence, style: caption),
                ),
                if (_active case final i?)
                  Text('${_month(i)}: ${_status(i + 1)}', style: caption),
              ],
            ),
            LayoutBuilder(
              builder: (context, box) {
                int month(Offset at) =>
                    (at.dx / box.maxWidth * 12).floor().clamp(0, 11);
                return MouseRegion(
                  onHover: (event) => _activate(month(event.localPosition)),
                  onExit: (_) => _activate(null),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    excludeFromSemantics: true,
                    onTapUp: (event) => _activate(month(event.localPosition)),
                    child: cells,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthPainter extends CustomPainter {
  const _MonthPainter({
    required this.paid,
    required this.expected,
    required this.active,
    required this.color,
    required this.empty,
    required this.outline,
    required this.focus,
    required this.initials,
    required this.scaler,
  });

  final Set<int> paid, expected;
  final int? active;
  final Color color, empty, focus;

  /// Só no alto contraste, onde o tom da célula vazia não basta.
  final Color? outline;
  final TextStyle initials;
  final TextScaler scaler;

  static const _gap = CntSpace.x0_5, _radius = 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    final slot = (size.width + _gap) / 12, width = slot - _gap;
    if (width <= 0) return;
    final labels = [
      for (final name in monthNames)
        TextPainter(
          text: TextSpan(text: name[0].toUpperCase(), style: initials),
          textDirection: TextDirection.ltr,
          textScaler: scaler,
        )..layout(),
    ];
    final widest = labels.fold(0.0, (w, p) => p.width > w ? p.width : w);
    final step = monthStep(slot, widest + 1);
    for (var i = 0; i < 12; i++) {
      final box = RRect.fromRectXY(
        Rect.fromLTWH(slot * i, 0, width, CntMonthStrip.cellHeight),
        _radius,
        _radius,
      );
      final full = paid.contains(i + 1);
      if (!full && expected.contains(i + 1)) {
        paintHatch(canvas, box, color, step: CntSpace.x1);
      } else {
        canvas.drawRRect(box, Paint()..color = full ? color : empty);
      }
      final border = i == active ? focus : outline;
      if (border != null) {
        final stroke = i == active ? CntStroke.focus : CntStroke.hairline;
        canvas.drawRRect(
          box.deflate(stroke / 2),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke
            ..color = border,
        );
      }
      final label = labels[i];
      if (i % step == 0) {
        label.paint(
          canvas,
          Offset(
            slot * i + (width - label.width) / 2,
            CntMonthStrip.cellHeight + CntSpace.x1,
          ),
        );
      }
      label.dispose();
    }
  }

  @override
  bool shouldRepaint(_MonthPainter old) =>
      !setEquals(old.paid, paid) ||
      !setEquals(old.expected, expected) ||
      old.active != active ||
      old.color != color ||
      old.empty != empty ||
      old.outline != outline ||
      old.focus != focus ||
      old.initials != initials ||
      old.scaler != scaler;
}
