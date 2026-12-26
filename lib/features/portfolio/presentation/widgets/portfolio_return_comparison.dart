import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/benchmark_history.dart';
import '../../domain/entities/management_report.dart';
import '../../domain/entities/portfolio_snapshot.dart';
import '../bloc/benchmark_cubit.dart';
import 'overview_history.dart';

class PortfolioReturnComparison extends StatelessWidget {
  const PortfolioReturnComparison({
    super.key,
    required this.snapshot,
    required this.limit,
    required this.height,
    required this.indices,
    required this.toggle,
    required this.load,
  });

  final PortfolioSnapshot snapshot;
  final int? limit;
  final double height;
  final Set<BenchmarkSeriesKey> indices;
  final ValueChanged<BenchmarkSeriesKey> toggle;
  final Future<BenchmarkHistory> Function()? load;

  @override
  Widget build(BuildContext context) {
    final loader = load;
    final series = snapshot.managementReturns.primary;
    if (loader == null || series?.daily != true) {
      return _chart(context, series, const {}, null);
    }
    return BlocProvider<BenchmarkCubit>(
      create: (_) {
        final cubit = getIt.isRegistered<BenchmarkCubit>()
            ? getIt<BenchmarkCubit>(param1: loader)
            : BenchmarkCubit(loader);
        return cubit..refresh();
      },
      child: BlocBuilder<BenchmarkCubit, BenchmarkHistory?>(
        builder: (context, history) => _chart(
          context,
          series,
          history,
          context.read<BenchmarkCubit>().refresh,
        ),
      ),
    );
  }

  Widget _chart(
    BuildContext context,
    ManagementWindow? series,
    BenchmarkHistory? history,
    VoidCallback? refresh,
  ) {
    final report = snapshot.returnReport;
    final legacy =
        report?['primaryManagement'] == null &&
        report?['dailyTwr'] == null &&
        report?['managementScope'] == null;
    // Do not spend one of the requested 6/12/24/60 slots on the open month.
    var window = series?.select(limit);
    if (limit != null &&
        series != null &&
        series.months.lastOrNull?.provisional == true) {
      final extended = series.select(limit! + 1);
      if (indices.any((key) {
        final index = history?[key.symbol];
        return index != null &&
            index.currency == key.currency &&
            extended.months.any(
              (m) =>
                  !m.provisional &&
                  m.available &&
                  index.returnsPct.containsKey(m.month),
            );
      })) {
        window = extended;
      }
    }
    final comparison = window == null
        ? null
        : OverviewHistory.compare(
            window,
            report,
            indices,
            history: history ?? const {},
          );
    final points =
        comparison?.points ??
        (legacy
            ? OverviewHistory.select(
                [],
                snapshot.monthlyProfitability,
                limit: limit,
              ).returns
            : <BenchmarkReturnPoint>[]);
    final available = comparison?.available ?? <BenchmarkSeriesKey>{};
    final selected = available.intersection(indices);
    final missing = [
      for (final key in BenchmarkSeriesKey.values)
        if (key.symbol != null && !available.contains(key)) key.label,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (points.isEmpty)
          const Text('Sem dados em comum neste período.')
        else ...[
          CntBenchmarkReturnChart(
            key: ValueKey((limit, selected.join(), window?.revision)),
            data: points,
            activeBenchmarks: selected,
            height: height,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              '${window?.label ?? "Série de referência"} · ${points.first.label} – ${points.last.label}${selected.isEmpty ? "" : " · Período comum"}',
              style: context.cntText.label,
            ),
          ),
        ],
        if (available.isNotEmpty)
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Comparar com', style: context.cntText.label),
              for (final b in available)
                CntChartReference(
                  label: b.displayLabel,
                  color: b.colorFor(context.cnt),
                  selected: selected.contains(b),
                  value: points.isNotEmpty && b.extract(points.last).isFinite
                      ? AppFormatters.percent(b.extract(points.last))
                      : null,
                  onTap: () => toggle(b),
                ),
            ],
          ),

        if (history == null)
          Text('Carregando índices de bolsa…', style: context.cntText.label)
        else if (refresh != null) ...[
          if (available.any((key) => key.symbol != null))
            Text(
              'Carteira em BRL · Índices em moeda local, sem conversão cambial. A comparação com a bolsa usa meses fechados em comum.',
              style: context.cntText.label,
            ),
          if (missing.isNotEmpty)
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Text(
                  'Sem dados no período · ${missing.join(", ")}',
                  style: context.cntText.label,
                ),
                TextButton(
                  onPressed: refresh,
                  child: const Text('Recarregar índices'),
                ),
              ],
            ),
        ],
      ],
    );
  }
}
