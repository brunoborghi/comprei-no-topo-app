import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/explore_cubit.dart';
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
      if (a.minDy > 0) 'DY ≥ ${pct(a.minDy)}': a.copyWith(minDy: 0),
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
    final c = context.cnt, t = context.cntText;
    final metrics = <Widget>[
      _ExploreMetricSlider(
        label:
            'DY mínimo: ${CntFormat.percent(state.minDy, decimals: 1, showPlusSign: false)}',
        value: state.minDy.clamp(0, 14),
        min: 0,
        max: 14,
        divisions: 28,
        onChanged: (v) => edit(state.copyWith(minDy: v)),
      ),
      _ExploreMetricSlider(
        label: state.maxPvp >= 50
            ? 'P/VP máximo: Sem limite'
            : 'P/VP máximo: ${CntFormat.multiple(state.maxPvp, decimals: 1)}',
        value: state.maxPvp.clamp(0.5, 10),
        min: 0.5,
        max: 10,
        divisions: 19,
        onChanged: (v) => edit(state.copyWith(maxPvp: v >= 9.9 ? 50 : v)),
      ),
      _ExploreMetricSlider(
        label: state.maxPl >= 50
            ? 'P/L máximo: Sem limite'
            : 'P/L máximo: ${CntFormat.multiple(state.maxPl, decimals: 1)}',
        value: state.maxPl.clamp(1, 40),
        min: 1,
        max: 40,
        divisions: 39,
        onChanged: (v) => edit(state.copyWith(maxPl: v >= 39.5 ? 50 : v)),
      ),
      _ExploreMetricSlider(
        label:
            'ROE mínimo: ${CntFormat.percent(state.minRoe, decimals: 1, showPlusSign: false)}',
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
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            for (final cls in const [
              null,
              AssetClass.acoesBr,
              AssetClass.fiis,
              AssetClass.stocksEua,
            ])
              Semantics(
                selected: state.selectedClass == cls,
                child: TextButton(
                  onPressed: () => edit(
                    state.copyWith(selectedClass: cls, clearClass: cls == null),
                  ),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.standard,
                    minimumSize: const Size(44, 44),
                    foregroundColor: state.selectedClass == cls
                        ? c.primary
                        : c.textSecondary,
                    backgroundColor: state.selectedClass == cls
                        ? c.primarySoft
                        : null,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: Text(cls?.label ?? 'Todas'),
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
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.divisions,
  });

  final String label;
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
          Text(label, style: context.cntText.label),
          const SizedBox(height: 6),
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
