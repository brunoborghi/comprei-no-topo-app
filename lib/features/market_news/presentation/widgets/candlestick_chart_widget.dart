import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/app_semantic_colors.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:material_ui/material_ui.dart';

/// Lightweight Candlestick + Volume + SMA/EMA overlay renderer using [CustomPainter]
/// without capturing vertical scroll gestures on Mobile/Web.
class CandlestickChartWidget extends StatelessWidget {
  const CandlestickChartWidget({
    super.key,
    required this.bars,
    this.sma20 = const [],
    this.ema9 = const [],
    this.showSma20 = true,
    this.showEma9 = false,
    this.showVolume = true,
    this.height = 280,
  });

  final List<CandleBarEntity> bars;
  final List<double?> sma20;
  final List<double?> ema9;
  final bool showSma20;
  final bool showEma9;
  final bool showVolume;
  final double height;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;

    if (bars.isEmpty) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text(
            'Sem velas disponíveis para o período.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      );
    }

    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _CandlestickPainter(
          bars: bars,
          sma20: sma20,
          ema9: ema9,
          showSma20: showSma20,
          showEma9: showEma9,
          showVolume: showVolume,
          bullColor: semantic.positive,
          bearColor: semantic.negative,
          gridColor: semantic.borderSubtle,
          smaColor: semantic.info,
          emaColor: semantic.warning,
          volumeColor: semantic.primarySoft,
        ),
      ),
    );
  }
}

class _CandlestickPainter extends CustomPainter {
  _CandlestickPainter({
    required this.bars,
    required this.sma20,
    required this.ema9,
    required this.showSma20,
    required this.showEma9,
    required this.showVolume,
    required this.bullColor,
    required this.bearColor,
    required this.gridColor,
    required this.smaColor,
    required this.emaColor,
    required this.volumeColor,
  });

  final List<CandleBarEntity> bars;
  final List<double?> sma20;
  final List<double?> ema9;
  final bool showSma20;
  final bool showEma9;
  final bool showVolume;
  final Color bullColor;
  final Color bearColor;
  final Color gridColor;
  final Color smaColor;
  final Color emaColor;
  final Color volumeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final priceHeight = showVolume ? size.height * 0.78 : size.height;
    final volumeTop = priceHeight + 6;
    final volumeHeight = size.height - volumeTop;

    var minPrice = double.infinity;
    var maxPrice = double.negativeInfinity;
    var maxVolume = 1.0;

    for (final b in bars) {
      if (b.low < minPrice) minPrice = b.low;
      if (b.high > maxPrice) maxPrice = b.high;
      if (b.volume > maxVolume) maxVolume = b.volume;
    }
    if (maxPrice <= minPrice) maxPrice = minPrice + 1.0;
    final priceSpan = maxPrice - minPrice;

    // Horizontal grid lines
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 1; i <= 4; i++) {
      final y = priceHeight * (i / 5);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    double yForPrice(double p) =>
        priceHeight - ((p - minPrice) / priceSpan) * (priceHeight - 12) - 6;

    final slotWidth = size.width / bars.length;
    final bodyWidth = math.max(2.0, slotWidth * 0.62);

    final volPaint = Paint()..color = volumeColor;

    for (var i = 0; i < bars.length; i++) {
      final bar = bars[i];
      final x = (i + 0.5) * slotWidth;
      final isBull = bar.close >= bar.open;
      final paint = Paint()
        ..color = isBull ? bullColor : bearColor
        ..strokeWidth = 1.2;

      // Wick
      canvas.drawLine(
        Offset(x, yForPrice(bar.high)),
        Offset(x, yForPrice(bar.low)),
        paint,
      );

      // Body
      final top = yForPrice(math.max(bar.open, bar.close));
      final bottom = yForPrice(math.min(bar.open, bar.close));
      final rect = Rect.fromLTWH(
        x - bodyWidth / 2,
        top,
        bodyWidth,
        math.max(1.5, bottom - top),
      );
      canvas.drawRect(rect, paint);

      // Volume bar
      if (showVolume && volumeHeight > 4) {
        final vH = (bar.volume / maxVolume) * volumeHeight;
        canvas.drawRect(
          Rect.fromLTWH(
            x - bodyWidth / 2,
            size.height - vH,
            bodyWidth,
            vH,
          ),
          volPaint,
        );
      }
    }

    if (showSma20 && sma20.length == bars.length) {
      _drawLineOverlay(canvas, sma20, slotWidth, yForPrice, smaColor);
    }
    if (showEma9 && ema9.length == bars.length) {
      _drawLineOverlay(canvas, ema9, slotWidth, yForPrice, emaColor);
    }
  }

  void _drawLineOverlay(
    Canvas canvas,
    List<double?> values,
    double slotWidth,
    double Function(double) yForPrice,
    Color color,
  ) {
    final path = Path();
    var started = false;
    for (var i = 0; i < values.length; i++) {
      final v = values[i];
      if (v == null) continue;
      final x = (i + 0.5) * slotWidth;
      final y = yForPrice(v);
      if (!started) {
        path.moveTo(x, y);
        started = true;
      } else {
        path.lineTo(x, y);
      }
    }
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CandlestickPainter oldDelegate) =>
      oldDelegate.bars != bars ||
      oldDelegate.showSma20 != showSma20 ||
      oldDelegate.showEma9 != showEma9 ||
      oldDelegate.showVolume != showVolume;
}
