import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

/// Velas de exemplo, desenhadas pelo app. O gráfico de Mercado é o do
/// TradingView, em WebView, e antes do acesso ele não é carregado.
class SampleCandles extends StatelessWidget {
  const SampleCandles({
    super.key,
    required this.bars,
    required this.height,
    this.interactive = false,
  });

  final List<CandleBarEntity> bars;
  final double height;

  /// Mostra o fechamento do dia sob o ponteiro.
  final bool interactive;

  /// Parte da largura de cada dia que o corpo da vela ocupa.
  static const _body = .62;

  static DateTime _day(CandleBarEntity bar) =>
      DateTime.fromMillisecondsSinceEpoch(bar.time * 1000, isUtc: true);

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final theme = context.cntChart;
    final up = theme.indicators['up']!, down = theme.indicators['down']!;
    var low = bars.first.low, high = bars.first.high;
    for (final bar in bars) {
      if (bar.low < low) low = bar.low;
      if (bar.high > high) high = bar.high;
    }
    final margin = (high - low) * CntChartTheme.scaleMargin;
    final first = _day(bars.first), last = _day(bars.last);
    final axis = t.caption.copyWith(color: c.textSecondary);
    return Semantics(
      image: true,
      label:
          'Velas diárias de ${CntFormat.dateShort(first)} a '
          '${CntFormat.dateShort(last)}. Fechamento em '
          '${CntFormat.brl(bars.last.close)}, entre '
          '${CntFormat.brl(low)} e ${CntFormat.brl(high)} no período.',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x1,
        children: [
          SizedBox(
            height: height,
            child: LayoutBuilder(
              builder: (context, box) => RepaintBoundary(
                child: CandlestickChart(
                  duration: Duration.zero,
                  CandlestickChartData(
                    minX: -.5,
                    maxX: bars.length - .5,
                    minY: low - margin,
                    maxY: high + margin,
                    candlestickSpots: [
                      for (final (i, bar) in bars.indexed)
                        CandlestickSpot(
                          x: i.toDouble(),
                          open: bar.open,
                          high: bar.high,
                          low: bar.low,
                          close: bar.close,
                        ),
                    ],
                    candlestickPainter: DefaultCandlestickPainter(
                      candlestickStyleProvider: (spot, _) {
                        final color = spot.close >= spot.open ? up : down;
                        return CandlestickStyle(
                          lineColor: color,
                          lineWidth: CntStroke.hairline,
                          bodyStrokeColor: color,
                          bodyStrokeWidth: 0,
                          bodyFillColor: color,
                          bodyWidth: box.maxWidth / bars.length * _body,
                          bodyRadius: 0,
                        );
                      },
                    ),
                    titlesData: const FlTitlesData(show: false),
                    borderData: FlBorderData(show: false),
                    gridData: FlGridData(
                      drawVerticalLine: false,
                      horizontalInterval: (high - low) / 3,
                      getDrawingHorizontalLine: (_) => FlLine(
                        color: theme.grid,
                        strokeWidth: CntStroke.hairline,
                      ),
                    ),
                    candlestickTouchData: CandlestickTouchData(
                      enabled: interactive,
                      touchTooltipData: CandlestickTouchTooltipData(
                        fitInsideHorizontally: true,
                        fitInsideVertically: true,
                        tooltipBorderRadius: CntRadius.controls,
                        tooltipBorder: BorderSide(color: c.borderStrong),
                        getTooltipColor: (_) => c.elevated,
                        getTooltipItems: (_, spot, i) => CandlestickTooltipItem(
                          '${CntFormat.dateShort(_day(bars[i]))}\n'
                          '${CntFormat.brl(spot.close)}',
                          textStyle: t.labelStrong,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(CntFormat.dateShort(first), style: axis),
              Text(CntFormat.dateShort(last), style: axis),
            ],
          ),
        ],
      ),
    );
  }
}
