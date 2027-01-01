import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_board.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/shell_overlay_scope.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_chart.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// Protótipo do modo Organizar (D0.1): seis blocos de alturas diferentes, um com
/// `fl_chart` e outro com o gráfico de velas. Mostra o tempo de quadro de cada
/// arraste, para conferir em aparelho de verdade.
class ArrangePrototype extends StatefulWidget {
  const ArrangePrototype({super.key, this.candles = true});

  /// Falso onde não há WebView, como nos testes.
  final bool candles;

  @override
  State<ArrangePrototype> createState() => _ArrangePrototypeState();
}

class _ArrangePrototypeState extends State<ArrangePrototype> {
  static const _all = {
    CntSpan.third,
    CntSpan.half,
    CntSpan.twoThirds,
    CntSpan.full,
  };
  static const _specs = [
    BlockSpec(id: 'velas', title: 'Velas'),
    BlockSpec(
      id: 'rentabilidade',
      title: 'Rentabilidade',
      span: CntSpan.half,
      spans: _all,
      minWidth: 320,
    ),
    BlockSpec(
      id: 'alocacao',
      title: 'Alocação',
      span: CntSpan.half,
      spans: _all,
      minWidth: 320,
    ),
    BlockSpec(id: 'posicoes', title: 'Posições', spans: _all, minWidth: 480),
    BlockSpec(
      id: 'proventos',
      title: 'Proventos',
      span: CntSpan.third,
      spans: _all,
    ),
    BlockSpec(
      id: 'notas',
      title: 'Notas',
      span: CntSpan.twoThirds,
      spans: _all,
    ),
  ];

  late ScreenLayout _layout = _standard;
  bool _arranging = false;
  final _timings = ValueNotifier('');
  final _frames = <FrameTiming>[];

  static ScreenLayout get _standard =>
      resolveLayout(_specs, [for (final spec in _specs) spec.id], null);

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addTimingsCallback(_collect);
  }

  @override
  void dispose() {
    SchedulerBinding.instance.removeTimingsCallback(_collect);
    _timings.dispose();
    super.dispose();
  }

  void _collect(List<FrameTiming> frames) {
    if (_arranging) _frames.addAll(frames);
  }

  void _measure() {
    if (_frames.isEmpty) return;
    final total = [
      for (final frame in _frames)
        (frame.buildDuration + frame.rasterDuration).inMicroseconds / 1000,
    ]..sort();
    _timings.value =
        '${total.length} quadros, maior ${total.last.toStringAsFixed(1)} ms, '
        'p95 ${total[(total.length * .95).floor()].toStringAsFixed(1)} ms, '
        '${total.where((ms) => ms > 16).length} acima de 16 ms';
    debugPrint('arrange: ${_timings.value}');
    _frames.clear();
  }

  late final _candles = [
    for (var i = 0; i <= 120; i++)
      CandleBarEntity(
        time: 1767225600 - (120 - i) * 86400,
        open: _price(i) * .996,
        high: _price(i) * 1.012,
        low: _price(i) * .985,
        close: _price(i),
        volume: 18400000,
      ),
  ];
  static double _price(int i) => 60 + math.sin(i / 7) * 4 + i * .05;

  late final Map<String, Widget> _blocks = {
    'velas': CntCardSurface(
      child: SizedBox(
        height: CntArrange.preview * 2,
        child: widget.candles
            ? Builder(
                builder: (context) => CntTradingViewChart(
                  bars: _candles,
                  chartStyle: CntTvChartStyle.candlestick,
                  indicators: const CntTvIndicatorFlags(),
                  isIntraday: false,
                  seriesKey: 'prototipo',
                  disablePointerEvents: ShellOverlayScope.coveredOf(context),
                ),
              )
            : null,
      ),
    ),
    'rentabilidade': CntCardSurface(
      child: CntBenchmarkReturnChart(
        height: 300,
        activeBenchmarks: const {BenchmarkSeriesKey.cdi},
        data: [
          for (var i = 0; i < 24; i++)
            BenchmarkReturnPoint(
              label: '${i % 12 + 1}/${24 + i ~/ 12}',
              personalPct: i * 1.1 + math.sin(i) * 3,
              cdiPct: i * .9,
              ibovPct: 0,
              ifixPct: 0,
              ipcaPct: 0,
              sp500Pct: 0,
            ),
        ],
      ),
    ),
    'alocacao': const _Lines(title: 'Alocação', lines: 5),
    'posicoes': const _Lines(title: 'Posições', lines: 18),
    'proventos': const _Lines(title: 'Proventos', lines: 3),
    'notas': const _Lines(title: 'Notas', lines: 8),
  };

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(CntSpace.x6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x6,
      children: [
        Wrap(
          spacing: CntSpace.x2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            CntButton(
              label: _arranging ? 'Concluir' : 'Organizar',
              onPressed: () {
                if (_arranging) _measure();
                setState(() => _arranging = !_arranging);
              },
            ),
            CntButton.secondary(
              label: 'Restaurar padrão',
              onPressed: () => setState(() => _layout = _standard),
            ),
            ValueListenableBuilder(
              valueListenable: _timings,
              builder: (context, text, _) =>
                  Text(text, style: context.cntText.caption),
            ),
          ],
        ),
        CntArrangeBoard(
          specs: _specs,
          layout: _layout,
          arranging: _arranging,
          onHold: () => setState(() => _arranging = true),
          onChanged: (next) => setState(() => _layout = next),
          blocks: _blocks,
        ),
      ],
    ),
  );
}

class _Lines extends StatelessWidget {
  const _Lines({required this.title, required this.lines});
  final String title;
  final int lines;

  @override
  Widget build(BuildContext context) => CntCardSurface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x3,
      children: [
        Text(title, style: context.cntText.sectionTitle),
        for (var i = 1; i <= lines; i++)
          Row(
            children: [
              Expanded(child: Text('Linha $i', style: context.cntText.body)),
              Text('R\$ ${i * 137},00', style: context.cntText.bodyStrong),
            ],
          ),
      ],
    ),
  );
}
