import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_allocation_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_drift_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_flow_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_waterfall.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/insight_number.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/questions_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/insight_skeleton.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Um número da resposta. Só os reais somem com os valores ocultos.
class AnswerFigureText extends StatelessWidget {
  const AnswerFigureText(this.figure, {super.key});

  final AnswerFigure figure;

  @override
  Widget build(BuildContext context) => switch (figure) {
    AnswerPercent(:final value, signed: true) => Text(insightSignedPct(value)),
    AnswerPercent(:final value) => Text(insightPct(value)),
    AnswerPoints(:final value) => Text(
      '${value > 0 ? '+' : ''}${insightPoints(value)}',
    ),
    AnswerMoney(:final value) => CntAmount(value, compact: true),
  };
}

/// O desenho de uma resposta, com os gráficos do sistema.
class AnswerChartView extends StatelessWidget {
  const AnswerChartView(this.chart, {super.key});

  final AnswerChart chart;

  @override
  Widget build(BuildContext context) => switch (chart) {
    final AnswerShares chart => _Shares(chart),
    AnswerGoals(:final classes) => CntDriftChart(
      items: [
        for (final item in classes)
          CntDriftItem(
            label: item.name,
            current: item.actualPct,
            target: item.targetPct,
          ),
      ],
    ),
    AnswerMovers(:final month, :final movers) => CntChartFrame(
      title: 'Altas e baixas de $month',
      kind: CntPlotKind.columns,
      labels: [for (final item in movers) item.name],
      series: [
        CntSeries('Variação', context.cnt.primary, (i) => movers[i].pct),
      ],
      axisSuffix: '%',
      format: (value) => CntFormat.percent(value, showPlusSign: true),
    ),
    AnswerIndexes(:final points) => CntBenchmarkReturnChart(
      data: points,
      activeBenchmarks: const {
        BenchmarkSeriesKey.cdi,
        BenchmarkSeriesKey.ipca,
        BenchmarkSeriesKey.ibov,
      },
    ),
    AnswerDrop(:final todayBrl, :final losses) => CntWaterfall(
      title: 'Patrimônio depois da queda',
      masked: context.select<PrivacyCubit, bool>((cubit) => cubit.state),
      steps: [
        CntWaterfallStep('Hoje', todayBrl),
        for (final loss in losses) CntWaterfallStep(loss.name, loss.brl),
        const CntWaterfallStep.total('Depois'),
      ],
    ),
  };
}

/// A divisão por classe ao lado dos maiores nomes.
class _Shares extends StatelessWidget {
  const _Shares(this.chart);

  final AnswerShares chart;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return CntFlowGrid(
      minItemWidth: CntPageScaffold.asideMin,
      maxColumns: 2,
      fillLastRow: true,
      children: [
        insightStack([
          Text('Por classe', style: t.label),
          // A parte entra como percentual: a barra não tem reais a mostrar.
          CntAllocationBar(
            title: 'Divisão por classe',
            compact: true,
            parts: [
              for (final part in chart.byClass)
                CntAllocationPart(label: part.name, value: part.pct),
            ],
          ),
        ]),
        insightStack([
          Text(chart.topTitle, style: t.label),
          for (final item in chart.top)
            MergeSemantics(
              child: insightStack(spacing: CntSpace.x1, [
                Row(
                  spacing: CntSpace.x3,
                  children: [
                    Expanded(child: Text(item.name, style: t.bodyStrong)),
                    ExcludeSemantics(
                      child: Text(insightPct(item.pct), style: t.bodyStrong),
                    ),
                  ],
                ),
                CntProgress.weight(
                  item.pct,
                  max: chart.top.first.pct,
                  text: '${insightPct(item.pct)} ${chart.of}',
                ),
              ]),
            ),
        ]),
      ],
    );
  }
}
