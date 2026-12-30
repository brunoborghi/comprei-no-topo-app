import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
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
    this.height,
    required this.indices,
    required this.toggle,
    required this.load,
    this.lead,
  });

  /// More lines than this can no longer be told apart by color.
  static const maxIndices = 3;

  final PortfolioSnapshot snapshot;
  final int? limit;

  /// Sem ela, vale a da largura da área.
  final double? height;
  final Set<BenchmarkSeriesKey> indices;
  final ValueChanged<BenchmarkSeriesKey> toggle;
  final Future<BenchmarkHistory> Function()? load;

  /// Acima do gráfico. Verdadeiro quando a leitura dele já diz o acumulado: há
  /// dados e o período é o inteiro.
  final Widget Function(bool said)? lead;

  @override
  Widget build(BuildContext context) {
    final loader = load;
    final series = snapshot.managementReturns.primary;
    if (loader == null || series?.daily != true) {
      return _chart(context, series, const {}, null);
    }
    return BlocProvider(
      create: (_) => BenchmarkCubit(loader)..refresh(),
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
    final legacy = report?.legacy ?? true;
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
    // The order of choice decides which index the reading compares with.
    final selected = indices.where(available.contains).take(maxIndices).toSet();
    void pick(BenchmarkSeriesKey key) {
      if (!selected.contains(key) && selected.length >= maxIndices) {
        toggle(selected.last);
      }
      toggle(key);
    }

    final missing = [
      for (final key in BenchmarkSeriesKey.values)
        if (key.symbol != null && !available.contains(key)) key.label,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?lead?.call(limit == null && points.isNotEmpty),
        if (points.isEmpty)
          const CntEmptyState(
            kind: CntEmptyKind.unavailable,
            size: CntStateSize.section,
            title: 'Sem dados em comum neste período.',
          )
        else ...[
          CntBenchmarkReturnChart(
            data: points,
            activeBenchmarks: selected,
            height: height,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: CntSpace.x3),
            child: Text(
              '${window?.label ?? "Série de referência"} · ${points.first.label} – ${points.last.label}${selected.isEmpty ? "" : " · Período comum"}',
              style: context.cntText.label,
            ),
          ),
        ],
        if (available.isNotEmpty)
          Wrap(
            spacing: CntSpace.x2,
            runSpacing: CntSpace.x1,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Comparar com',
                semanticsLabel: 'Comparar com até três índices',
                style: context.cntText.label,
              ),
              for (final b in available)
                CntChartReference(
                  label: b.displayLabel,
                  color: b.colorFor(context.cnt),
                  dash: b.dash,
                  selected: selected.contains(b),
                  value: points.isNotEmpty && b.extract(points.last).isFinite
                      ? CntFormat.percent(
                          b.extract(points.last),
                          showPlusSign: true,
                        )
                      : null,
                  onTap: () => pick(b),
                ),
            ],
          ),

        if (history == null)
          const CntAreaSkeleton.custom(
            label: 'Carregando índices de bolsa',
            child: CntBone(.6, 12),
          )
        else if (refresh != null) ...[
          if (available.any((key) => key.symbol != null))
            Text(
              'Carteira em BRL, índices em moeda local · meses fechados em comum',
              style: context.cntText.label,
            ),
          if (missing.isNotEmpty)
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: CntSpace.x2,
              children: [
                Text(
                  'Sem dados no período · ${missing.join(", ")}',
                  style: context.cntText.label,
                ),
                CntButton.ghost(
                  label: 'Recarregar índices',
                  size: CntControlSize.sm,
                  onPressed: refresh,
                ),
              ],
            ),
        ],
      ],
    );
  }
}
