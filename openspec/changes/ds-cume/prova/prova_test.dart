import 'dart:io';

import 'package:cume_proof/cume_painters.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const fontsDir = String.fromEnvironment('FONTS');

Future<void> loadFonts() async {
  final sans = FontLoader('IBM Plex Sans');
  for (final f in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    sans.addFont(File('$fontsDir/IBMPlexSans-$f.ttf').readAsBytes().then((b) => ByteData.view(b.buffer)));
  }
  await sans.load();
}

TextStyle ts(double size, {Color color = C.t1, FontWeight w = FontWeight.w500}) =>
    TextStyle(fontFamily: 'IBM Plex Sans', fontSize: size, color: color, fontWeight: w, fontFeatures: tabular, height: 1.3);

Widget section(String title, String proves, Widget child, {double? height, bool highlight = false}) => CumeCard(
      highlight: highlight,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text(title, style: ts(17, w: FontWeight.w600)),
        Text(proves, style: ts(12, color: C.t3)),
        const SizedBox(height: 16),
        SizedBox(height: height, width: double.infinity, child: child),
      ]),
    );

/// Ponto de chegada como marcador do fl_chart: só no fim da série principal.
class PeakDotPainter extends FlDotPainter {
  @override
  void draw(Canvas canvas, FlSpot spot, Offset offsetInCanvas) => endDot(canvas, offsetInCanvas, C.primary);
  @override
  Size getSize(FlSpot spot) => const Size(18, 18);
  @override
  Color get mainColor => C.primary;
  @override
  FlDotPainter lerp(FlDotPainter a, FlDotPainter b, double t) => b;
  @override
  List<Object?> get props => [];
}

LineChartBarData series(List<double> v, Color c, {List<int>? dash, double width = 1.5, bool peak = false, bool show = true}) => LineChartBarData(
      spots: [for (var i = 0; i < v.length; i++) FlSpot(i.toDouble(), v[i])],
      color: show ? c : Colors.transparent,
      barWidth: width,
      dashArray: dash,
      isCurved: false,
      isStrokeCapRound: true,
      dotData: FlDotData(show: peak, checkToShowDot: (s, bar) => s.x == v.length - 1, getDotPainter: (a, b, c, d) => PeakDotPainter()),
    );

void main() {
  testWidgets('prova das técnicas da direção Cume', (tester) async {
    await tester.runAsync(loadFonts);
    tester.view.physicalSize = const Size(1440, 1290);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    const carteira = <double>[0.0, 1.2, 2.9, 2.1, 4.8, 6.9, 8.4, 7.6, 10.2, 12.6, 14.8, 16.1, 18.4, 21.2, 19.9, 22.6, 24.1];
    const cdi = <double>[0.0, 1, 2.1, 3.2, 4.3, 5.4, 6.6, 7.7, 8.9, 10.1, 11.3, 12.5, 13.8, 15, 16.2, 17.3, 18.3];
    const ibov = <double>[0.0, 2.4, -1.2, -3.1, 1.4, 4.2, 2.2, 6.8, 9.1, 5.2, 8.8, 12.4, 10.1, 13.9, 11.2, 12.8, 14.2];
    final otimista = [for (var i = 0; i < 17; i++) carteira[i] * 1.25 + i * 0.3];
    final conservador = [for (var i = 0; i < 17; i++) carteira[i] * 0.7];
    const wealth = <double>[62.0, 66, 71, 69, 76, 83, 88, 86, 94, 101, 96, 91, 99, 112, 119, 127, 124, 133, 142, 151, 158, 167, 189.4, 181, 176, 184.2];
    const retornos = [
      [1.8, -0.4, 2.1, 0.9, -1.6, 2.8, 1.1, 0.3, -2.2, 1.9, 2.4, 0.8],
      [0.6, 1.4, -3.1, 2.2, 1.7, 0.4, 2.9, -0.8, 1.2, 3.4, -1.1, 1.6],
    ];

    final lineChart = LineChart(
      duration: Duration.zero,
      LineChartData(
        minY: -6,
        maxY: 34,
        clipData: const FlClipData.none(),
        lineTouchData: const LineTouchData(enabled: false),
        borderData: FlBorderData(show: false),
        gridData: FlGridData(drawVerticalLine: false, horizontalInterval: 10, getDrawingHorizontalLine: (v) => FlLine(color: v == 0 ? C.borderStrong : C.borderFaint, strokeWidth: 1)),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(),
          topTitles: const AxisTitles(),
          bottomTitles: const AxisTitles(),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40, interval: 10, getTitlesWidget: (v, m) => Text('${v.toInt()}%', style: ts(11, color: C.t3), textAlign: TextAlign.right))),
        ),
        betweenBarsData: [BetweenBarsData(fromIndex: 3, toIndex: 4, color: C.primary.withValues(alpha: 0.12))],
        lineBarsData: [
          series(ibov, C.orange, dash: [10, 4]),
          series(cdi, C.teal, dash: [6, 3]),
          series(carteira, C.primary, width: 2, peak: true),
          series(otimista, C.primary, show: false),
          series(conservador, C.primary, show: false),
        ],
      ),
    );

    final scatter = ScatterChart(
      duration: Duration.zero,
      ScatterChartData(
        minX: 0, maxX: 40, minY: -10, maxY: 30,
        borderData: FlBorderData(show: false),
        scatterTouchData: ScatterTouchData(enabled: false),
        gridData: FlGridData(horizontalInterval: 10, verticalInterval: 10, getDrawingHorizontalLine: (v) => FlLine(color: v == 0 ? C.borderStrong : C.borderFaint, strokeWidth: 1), getDrawingVerticalLine: (v) => const FlLine(color: C.borderFaint, strokeWidth: 1)),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(), leftTitles: const AxisTitles(),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40, interval: 10, getTitlesWidget: (v, m) => Text('${v.toInt()}%', style: ts(11, color: C.t3)))),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 22, interval: 10, getTitlesWidget: (v, m) => Text('${v.toInt()}%', style: ts(11, color: C.t3)))),
        ),
        scatterSpots: [
          for (final (x, y, r, c) in [(14.2, 24.1, 9.0, C.t1), (19.8, 14.2, 5.0, C.orange), (0.4, 18.3, 5.0, C.teal), (22.0, 28.0, 14.0, C.primary), (9.0, 11.0, 10.0, C.teal), (31.0, 21.0, 8.0, Color(0xFF93BEF5)), (38.0, -6.0, 7.0, C.orange)])
            ScatterSpot(x, y, dotPainter: FlDotCirclePainter(radius: r, color: c.withValues(alpha: 0.35), strokeColor: c, strokeWidth: 1.5)),
        ],
      ),
    );

    final table = Table(
      defaultColumnWidth: const FlexColumnWidth(),
      columnWidths: const {0: FixedColumnWidth(48)},
      children: [
        TableRow(children: [const SizedBox(), for (final m in 'JFMAMJJASOND'.split('')) Center(child: Text(m, style: ts(11, color: C.t3)))]),
        for (var y = 0; y < 2; y++)
          TableRow(children: [
            Text('${2025 + y}', style: ts(13, w: FontWeight.w600)),
            for (final v in retornos[y])
              Container(
                height: 30,
                margin: const EdgeInsets.all(1),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: gainLossColor(v), borderRadius: BorderRadius.circular(4)),
                child: Text('${v >= 0 ? '+' : '−'}${v.abs().toStringAsFixed(1).replaceAll('.', ',')}', style: ts(11, color: inkOn(gainLossColor(v)), w: FontWeight.w600)),
              ),
          ]),
      ],
    );

    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      home: RepaintBoundary(
        key: const ValueKey('root'),
        child: ColoredBox(
          color: C.canvas,
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: DefaultTextStyle(
              style: ts(15),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  const Amount('184.213', '56'),
                  const SizedBox(width: 32),
                  const Amount('25.913', '56', size: 26),
                  const SizedBox(width: 32),
                  FocusRing(
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: C.button, borderRadius: BorderRadius.circular(10)),
                      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), child: Text('Registrar', style: ts(15, color: Colors.white, w: FontWeight.w600))),
                    ),
                  ),
                ]),
                const SizedBox(height: 24),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(flex: 3, child: section('Posição e distância do topo', 'CustomPainter: nível do topo, hachura recortada, compras como alfinetes, ponto de chegada', CustomPaint(painter: SummitChartPainter(wealth, buys: const {3: false, 11: false, 22: true}, cursor: ValueNotifier(15))), height: 250, highlight: true)),
                  const SizedBox(width: 24),
                  Expanded(flex: 2, child: section('Proventos por mês', 'CustomPainter: barra cheia, previsto com hachura, média', CustomPaint(painter: DividendBarsPainter(const [410, 520, 480, 690, 610, 820, 760, 905, 640, 880, 720, 0], const [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 160, 560], 'jan fev mar abr mai jun jul ago set out nov dez'.split(' '))), height: 250)),
                ]),
                const SizedBox(height: 24),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(flex: 3, child: section('Rentabilidade contra índices', 'fl_chart 1.3.2: dashArray, betweenBarsData, marcador próprio', lineChart, height: 230)),
                  const SizedBox(width: 24),
                  Expanded(flex: 2, child: section('Risco e retorno', 'fl_chart ScatterChart com tamanho pelo peso', scatter, height: 230)),
                  const SizedBox(width: 24),
                  Expanded(flex: 2, child: section('Medidor', 'drawArc com StrokeCap.round', CustomPaint(painter: MeterPainter(0.68), size: Size.infinite), height: 230)),
                ]),
                const SizedBox(height: 24),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(flex: 3, child: section('Mapa de posições', 'squarify em Dart puro e TextPainter', CustomPaint(painter: TreemapPainter(const ['ITSA4', 'HGLG11', 'AAPL', 'BTC', 'BBAS3', 'IVVB11', 'MXRF11', 'MSFT', 'NVDA', 'KO'], const [17, 12.1, 10.3, 8.9, 8.5, 7.7, 5.9, 5.2, 2.4, 2.0], const [1.8, 0.4, 2.6, -1.7, -0.9, 0.8, -0.2, 1.1, -2.4, 0.1])), height: 220)),
                  const SizedBox(width: 24),
                  Expanded(flex: 4, child: Column(children: [section('Rentabilidade mês a mês', 'Table com escala divergente e tinta escolhida pela luminância', table, height: 100), const SizedBox(height: 24), section('Arte do alfinete', 'Recortes da história de CntPinChart: início, queda, paciência e novo topo', Row(children: [for (final p in [PinArtPainter(0, .30, caption: 'início'), PinArtPainter(.18, .56, broken: true, caption: 'queda'), PinArtPainter(.40, .80, caption: 'paciência'), PinArtPainter(.50, 1, ripple: .45, caption: 'novo topo')]) Expanded(child: Padding(padding: const EdgeInsets.only(right: 20), child: CustomPaint(painter: p, size: Size.infinite)))]), height: 110)])),
                ]),
              ]),
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    await expectLater(find.byKey(const ValueKey('root')), matchesGoldenFile('prova.png'));
  });
}
