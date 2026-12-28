import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_text.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_marks.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

enum CntSparklineSize {
  /// Linha de tabela.
  table(56, 20),

  /// Cartão.
  card(96, 32),

  /// Cabeçalho do Raio-X.
  header(160, 44);

  const CntSparklineSize(this.width, this.height);
  final double width, height;
}

/// Tendência num espaço mínimo. Não tem eixo nem tooltip: o número ao lado é a
/// leitura.
class CntSparkline extends StatelessWidget {
  const CntSparkline({
    super.key,
    required this.values,
    this.size = CntSparklineSize.table,
    this.width,
    this.neutral = false,
    this.showReference = false,
    this.period,
  });

  /// Menos de três pontos, ou um valor inválido, conta como sem dado.
  final List<double> values;
  final CntSparklineSize size;

  /// Só onde a largura do tamanho não cabe.
  final double? width;

  /// A direção não é ganho nem perda.
  final bool neutral;

  /// Tracejado no valor inicial, para ver o que ficou acima e abaixo.
  final bool showReference;

  /// Completa a frase do leitor de tela: "em 30 dias".
  final String? period;

  static bool hasData(List<double> values) =>
      values.length >= 3 && values.every((v) => v.isFinite);

  /// "Alta de 4,2% em 30 dias".
  String get _spoken {
    if (!hasData(values)) return 'Histórico insuficiente';
    final change = chartChange(values.first, values.last)!;
    final when = period == null ? '' : ' $period';
    final percent = change.percent;
    final text = CntFormat.decimal((percent ?? 0).abs(), decimals: 1);
    if (change.amount == 0 ||
        percent != null && !text.contains(RegExp('[1-9]'))) {
      return 'Estável$when';
    }
    final way = change.amount > 0 ? 'Alta' : 'Queda';
    return percent == null ? '$way$when' : '$way de $text%$when';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final known = hasData(values);
    return Semantics(
      label: _spoken,
      image: true,
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size(width ?? size.width, size.height),
          painter: CntSparklinePainter(
            values: known ? values : const [],
            color: !known
                ? c.borderSubtle
                : neutral || values.last == values.first
                ? c.textSecondary
                : values.last > values.first
                ? c.positive
                : c.negative,
            reference: showReference ? c.borderStrong : null,
          ),
        ),
      ),
    );
  }
}

class CntSparklinePainter extends CustomPainter {
  const CntSparklinePainter({
    required this.values,
    required this.color,
    this.reference,
  });

  /// Vazio desenha o traço reto de "sem dado".
  final List<double> values;
  final Color color;
  final Color? reference;

  static const _dot = 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = CntChartTheme.sparkStroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (values.isEmpty) {
      canvas.drawLine(
        Offset(_dot, size.height / 2),
        Offset(size.width - _dot, size.height / 2),
        line,
      );
      return;
    }
    // O ponto do fim e a espessura do traço cabem inteiros.
    final area = (Offset.zero & size).deflate(_dot);
    final low = values.reduce(math.min), high = values.reduce(math.max);
    double y(double value) => high == low
        ? area.center.dy
        : area.bottom - (value - low) / (high - low) * area.height;
    Offset at(int i) =>
        Offset(area.left + area.width * i / (values.length - 1), y(values[i]));
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    canvas.drawPath(
      Path.from(path)
        ..lineTo(area.right, size.height)
        ..lineTo(area.left, size.height)
        ..close(),
      Paint()..color = CntChartTheme.fade(color, CntOpacity.areaTopLight),
    );
    if (reference case final color?) {
      final paint = Paint()
        ..color = color
        ..strokeWidth = CntStroke.hairline;
      final level = y(values.first);
      for (final (from, to) in dashSpans(
        area.width,
        CntChartTheme.averageDash,
      )) {
        canvas.drawLine(
          Offset(area.left + from, level),
          Offset(area.left + to, level),
          paint,
        );
      }
    }
    canvas
      ..drawPath(path, line)
      ..drawCircle(at(values.length - 1), _dot, Paint()..color = color);
  }

  @override
  bool shouldRepaint(CntSparklinePainter old) =>
      !listEquals(old.values, values) ||
      old.color != color ||
      old.reference != reference;
}
