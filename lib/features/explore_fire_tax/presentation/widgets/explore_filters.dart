import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_flow_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_slider_field.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_term_help.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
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

/// Os quatro limites em uma, duas ou quatro colunas. Três deixariam um sozinho.
class _FilterGrid extends StatelessWidget {
  const _FilterGrid({required this.children});
  final List<Widget> children;

  static const _gap = CntSpace.x8;

  /// A coluna quando o painel de [CntFilterBar] passa a duas, em 670.
  static const _itemMin = (670 - CntSpace.x5 * 2 - _gap) / 2;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scaler = MediaQuery.textScalerOf(context);
      final fit = CntFlowGrid.columnsFor(
        box.maxWidth,
        minItemWidth: scaler.scale(_itemMin),
        gap: _gap,
      );
      final columns = fit >= 4 ? 4 : math.min(fit, 2);
      final widest =
          scaler.scale(CntStatStrip.itemMax) * columns + _gap * (columns - 1);
      return Align(
        alignment: Alignment.topLeft,
        heightFactor: 1,
        child: SizedBox(
          width: columns == 1 ? box.maxWidth : math.min(box.maxWidth, widest),
          child: CntFlowGrid(
            minItemWidth: _itemMin,
            maxColumns: columns,
            gap: _gap,
            rowGap: CntSpace.x4,
            children: children,
          ),
        ),
      );
    },
  );
}

class ExploreFilters extends StatelessWidget {
  const ExploreFilters({
    super.key,
    required this.controller,
    required this.applied,
    required this.onSearch,
    required this.onApply,
    this.initiallyOpen = false,
    this.count,
  });
  final TextEditingController controller;
  final ExploreState applied;
  final ValueChanged<String> onSearch;
  final ValueChanged<ExploreState> onApply;
  final bool initiallyOpen;

  /// Quantos ativos já carregados atendem ao rascunho. Nulo quando só uma nova
  /// consulta diria, como na troca de classe.
  final int? Function(ExploreState draft)? count;
  String pct(double v) =>
      CntFormat.percent(v, decimals: 1, showPlusSign: false);
  @override
  Widget build(BuildContext context) {
    final a = applied;

    final tags = <String, ExploreState>{
      if (a.selectedClass != null)
        a.selectedClass!.label: a.copyWith(clearClass: true),
      if (a.minDy > 0)
        'DY ≥ ${CntFormat.percent(a.minDy)}': a.copyWith(minDy: 0),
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
    bool _,
  ) {
    final matches = count?.call(state);
    final metrics = <Widget>[
      CntSliderField(
        label: 'DY mínimo (12m)',
        help: const CntTermHelpButton(CntTerm.rendimento12m),
        format: CntFormat.percent,
        value: state.minDy.clamp(0, 14),
        min: 0,
        max: 14,
        divisions: 28,
        editable: true,
        onChangeEnd: (v) => edit(state.copyWith(minDy: v)),
      ),
      CntSliderField(
        label: 'P/VP máximo',
        help: const CntTermHelpButton(CntTerm.precoPatrimonio),
        format: (v) => _limit(v, 10),
        value: state.maxPvp.clamp(0.5, 10),
        min: 0.5,
        max: 10,
        divisions: 19,
        editable: true,
        kind: CntNumberKind.quantity,
        maxLabel: 'Sem limite',
        onChangeEnd: (v) => edit(state.copyWith(maxPvp: v >= 10 ? 50 : v)),
      ),
      CntSliderField(
        label: 'P/L máximo',
        help: const CntTermHelpButton(CntTerm.precoLucro),
        format: (v) => _limit(v, 40),
        value: state.maxPl.clamp(1, 40),
        min: 1,
        max: 40,
        divisions: 39,
        editable: true,
        kind: CntNumberKind.quantity,
        maxLabel: 'Sem limite',
        onChangeEnd: (v) => edit(state.copyWith(maxPl: v >= 40 ? 50 : v)),
      ),
      CntSliderField(
        label: 'ROE mínimo',
        help: const CntTermHelpButton(CntTerm.retornoPatrimonio),
        format: pct,
        value: state.minRoe.clamp(0, 40),
        min: 0,
        max: 40,
        divisions: 40,
        editable: true,
        onChangeEnd: (v) => edit(state.copyWith(minRoe: v)),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Classe de ativo', style: context.cntText.labelStrong),
        const SizedBox(height: CntSpace.x1),
        Wrap(
          spacing: CntSpace.x2,
          children: [
            for (final cls in const [
              null,
              AssetClass.acoesBr,
              AssetClass.fiis,
              AssetClass.fundosListados,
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
        const SizedBox(height: CntSpace.x5),
        _FilterGrid(children: metrics),
        if (matches != null) ...[
          const SizedBox(height: CntSpace.x4),
          Semantics(
            liveRegion: true,
            child: Text(
              CntFormat.plural(
                matches,
                'ativo carregado atende',
                'ativos carregados atendem',
              ),
              style: context.cntText.labelStrong,
            ),
          ),
        ],
      ],
    );
  }

  static String _limit(double v, double none) =>
      v >= none ? 'Sem limite' : CntFormat.multiple(v, decimals: 1);
}
