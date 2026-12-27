import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_catalog_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';

import 'package:material_ui/material_ui.dart';

extension ExploreCriteria on ExploreState {
  bool get hasCriteria =>
      selectedClass != null ||
      minDy > 0 ||
      minRoe > 0 ||
      maxPvp < 50 ||
      maxPl < 50;
  String get criteriaKey => '$selectedClass|$minDy|$maxPvp|$maxPl|$minRoe';
}

class ExploreFilters extends StatelessWidget {
  const ExploreFilters({
    super.key,
    required this.controller,
    required this.applied,
    required this.onSearch,
    required this.onApply,
    this.initiallyOpen = false,
  });
  final TextEditingController controller;
  final ExploreState applied;
  final ValueChanged<String> onSearch;
  final ValueChanged<ExploreState> onApply;
  final bool initiallyOpen;
  String pct(double v) =>
      CntFormat.percent(v, decimals: 1, showPlusSign: false);
  @override
  Widget build(BuildContext context) {
    final a = applied;

    final tags = <String, ExploreState>{
      if (a.selectedClass != null)
        a.selectedClass!.label: a.copyWith(clearClass: true),
      if (a.minDy > 0) 'Rendimento ≥ ${pct(a.minDy)}': a.copyWith(minDy: 0),
      if (a.maxPvp < 50)
        'P/VP ≤ ${CntFormat.multiple(a.maxPvp, decimals: 1)}': a.copyWith(
          maxPvp: 50,
        ),
      if (a.maxPl < 50)
        'P/L ≤ ${CntFormat.multiple(a.maxPl, decimals: 1)}': a.copyWith(
          maxPl: 50,
        ),
      if (a.minRoe > 0) 'ROE ≥ ${pct(a.minRoe)}': a.copyWith(minRoe: 0),
    };

    return CntFilterBar<ExploreState>(
      controller: controller,
      placeholder: 'Ativo, empresa ou setor',
      applied: applied,
      empty: const ExploreState(),
      query: applied.query,
      tags: tags,
      onSearch: onSearch,
      onApply: (next, q) => onApply(next.copyWith(query: q)),
      initiallyOpen: initiallyOpen,
      builder: panel,
    );
  }

  Widget panel(
    BuildContext context,
    ExploreState state,
    ValueChanged<ExploreState> edit,
    bool wide,
  ) {
    final t = context.cntText;
    final metrics = <Widget>[
      _ExploreMetricSlider(
        label: 'Rendimento mínimo em 12 meses',
        displayValue: CntFormat.percent(
          state.minDy,
          decimals: 1,
          showPlusSign: false,
        ),
        value: state.minDy.clamp(0, 14),
        min: 0,
        max: 14,
        divisions: 28,
        onChanged: (v) => edit(state.copyWith(minDy: v)),
      ),
      _ExploreMetricSlider(
        label: 'P/VP máximo',
        displayValue: state.maxPvp >= 50
            ? 'Sem limite'
            : CntFormat.multiple(state.maxPvp, decimals: 1),
        value: state.maxPvp.clamp(0.5, 10),
        min: 0.5,
        max: 10,
        divisions: 19,
        onChanged: (v) => edit(state.copyWith(maxPvp: v >= 9.9 ? 50 : v)),
      ),
      _ExploreMetricSlider(
        label: 'P/L máximo',
        displayValue: state.maxPl >= 50
            ? 'Sem limite'
            : CntFormat.multiple(state.maxPl, decimals: 1),
        value: state.maxPl.clamp(1, 40),
        min: 1,
        max: 40,
        divisions: 39,
        onChanged: (v) => edit(state.copyWith(maxPl: v >= 39.5 ? 50 : v)),
      ),
      _ExploreMetricSlider(
        label: 'ROE mínimo',
        displayValue: CntFormat.percent(
          state.minRoe,
          decimals: 1,
          showPlusSign: false,
        ),
        value: state.minRoe.clamp(0, 40),
        min: 0,
        max: 40,
        divisions: 40,
        onChanged: (v) => edit(state.copyWith(minRoe: v)),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Classe de ativo', style: t.labelSemiBold),
        const SizedBox(height: 5),
        Wrap(
          spacing: 8,
          runSpacing: 2,
          children: [
            for (final cls in const [
              null,
              AssetClass.acoesBr,
              AssetClass.fiis,
              AssetClass.stocksEua,
            ])
              CntFilterChip(
                label: cls?.label ?? 'Todas',
                selected: state.selectedClass == cls,
                onTap: () => edit(
                  state.copyWith(selectedClass: cls, clearClass: cls == null),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        if (wide)
          for (var i = 0; i < 4; i += 2)
            Row(
              children: [
                Expanded(child: metrics[i]),
                const SizedBox(width: 32),
                Expanded(child: metrics[i + 1]),
              ],
            )
        else
          ...metrics,
      ],
    );
  }
}

class _ExploreMetricSlider extends StatelessWidget {
  const _ExploreMetricSlider({
    required this.label,
    required this.displayValue,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.divisions,
  });

  final String label, displayValue;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              children: [
                Text(label, style: context.cntText.label),
                Text(
                  displayValue,
                  style: context.cntText.labelSemiBold.copyWith(
                    color: context.cnt.accent,
                    fontFeatures: CntTheme.tabular,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          CntSlider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
