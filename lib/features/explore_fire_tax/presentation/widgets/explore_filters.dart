import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_flow_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_slider_field.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_term_help.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_catalog_service.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:material_ui/material_ui.dart';

/// Um limite do painel. Na ponta em que ele não restringe, some da consulta: a
/// de baixo num mínimo, a de cima num máximo.
enum ExploreLimit {
  dy(
    ScreenerKey.dividendYieldPct,
    'DY mínimo (12m)',
    CntTerm.rendimento12m,
    max: 14,
    divisions: 28,
    decimals: 2,
  ),
  pvp(
    ScreenerKey.pvp,
    'P/VP máximo',
    CntTerm.precoPatrimonio,
    min: .5,
    max: 10,
    divisions: 19,
  ),
  pl(
    ScreenerKey.pl,
    'P/L máximo',
    CntTerm.precoLucro,
    min: 1,
    max: 40,
    divisions: 39,
  ),
  roe(
    ScreenerKey.roePct,
    'ROE mínimo',
    CntTerm.retornoPatrimonio,
    max: 40,
    divisions: 40,
  ),
  netMargin(
    ScreenerKey.netMarginPct,
    'Margem líquida mínima',
    CntTerm.margemLiquida,
    max: 40,
    divisions: 40,
  ),
  netDebt(
    ScreenerKey.netDebtToEbitda,
    'Dív. líq./EBITDA máxima',
    CntTerm.dividaSobreEbitda,
    max: 6,
    divisions: 12,
  ),
  evEbitda(
    ScreenerKey.evEbitda,
    'EV/EBITDA máximo',
    CntTerm.valorSobreEbitda,
    min: 1,
    max: 30,
    divisions: 29,
  ),
  revenueGrowth(
    ScreenerKey.revenueGrowthPct,
    'Crescimento da receita mínimo',
    CntTerm.crescimentoReceita,
    max: 50,
    divisions: 50,
  ),
  marketCap(
    ScreenerKey.marketCapBn,
    'Valor de mercado mínimo',
    CntTerm.valorMercado,
    max: 50,
    divisions: 50,
  ),
  liquidity(
    ScreenerKey.dailyTradedValueMn,
    'Liquidez diária mínima',
    CntTerm.liquidezDiaria,
    max: 20,
    divisions: 40,
  ),
  equity(
    ScreenerKey.equityBn,
    'Patrimônio do fundo mínimo',
    CntTerm.patrimonioFundo,
    max: 5,
    divisions: 50,
  ),
  investors(
    ScreenerKey.totalInvestors,
    'Mínimo de cotistas',
    CntTerm.cotistas,
    max: 200000,
    divisions: 40,
  );

  const ExploreLimit(
    this.key,
    this.label,
    this.term, {
    this.min = 0,
    required this.max,
    required this.divisions,
    this.decimals = 1,
  });

  final ScreenerKey key;
  final String label;
  final CntTerm term;
  final double min, max;
  final int divisions, decimals;

  bool get ceiling => ExploreCriteria.ceilings.contains(key);
  double get _none => ceiling ? max : min;

  /// O percentual e o múltiplo aceitam o número exato. Dinheiro e contagem, só
  /// o deslizante: o campo não diria se o número está em milhões ou bilhões.
  bool get _typed =>
      key.unit == ReadingUnit.percent || key.unit == ReadingUnit.multiple;

  double positionIn(ExploreCriteria criteria) =>
      (criteria.limits[key] ?? _none).clamp(min, max);

  double? toLimit(double position) =>
      (ceiling ? position >= max : position <= min) ? null : position;

  String text(double value) => switch (key.unit) {
    ReadingUnit.percent => CntFormat.percent(value, decimals: decimals),
    ReadingUnit.multiple => CntFormat.multiple(value, decimals: decimals),
    ReadingUnit.brlMn => CntFormat.brlCompact(value * 1e6),
    ReadingUnit.brlBn => CntFormat.brlCompact(value * 1e9),
    ReadingUnit.brl => CntFormat.brl(value),
    ReadingUnit.count ||
    ReadingUnit.squareMeters => CntFormat.decimal(value, decimals: 0),
  };

  String _position(double value) =>
      key.unit != ReadingUnit.percent && toLimit(value) == null
      ? 'Sem limite'
      : text(value);

  static List<ExploreLimit> forMarket(ScreenerMarket market) => [
    for (final limit in values)
      if (market.keys.contains(limit.key)) limit,
  ];

  Widget field(ExploreCriteria draft, ValueChanged<ExploreCriteria> edit) =>
      CntSliderField(
        key: ValueKey(this),
        label: label,
        help: CntTermHelpButton(term),
        format: _position,
        value: positionIn(draft),
        min: min,
        max: max,
        divisions: divisions,
        editable: _typed,
        kind: key.unit == ReadingUnit.percent
            ? CntNumberKind.percent
            : CntNumberKind.quantity,
        maxLabel: ceiling ? 'Sem limite' : null,
        onChangeEnd: (v) => edit(draft.withLimit(key, toLimit(v))),
      );
}

/// Os limites em uma a quatro colunas, sem deixar um sozinho na última linha.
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
      final columns = [4, 3].firstWhere(
        (n) => n <= fit && children.length % n != 1,
        orElse: () => math.min(fit, 2),
      );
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

/// A busca e o painel de limites de um mercado. Do rascunho, só os limites
/// valem: a classe, o setor e a ordem podem ter mudado com o painel aberto.
class ExploreFilters extends StatelessWidget {
  const ExploreFilters({
    super.key,
    required this.controller,
    required this.applied,
    required this.market,
    required this.placeholder,
    required this.onSearch,
    required this.onApply,
    this.initiallyOpen = false,
  });

  final TextEditingController controller;
  final ExploreCriteria applied;
  final ScreenerMarket market;
  final String placeholder;
  final ValueChanged<String> onSearch;
  final ValueChanged<ExploreCriteria> onApply;
  final bool initiallyOpen;

  @override
  Widget build(BuildContext context) => CntFilterBar<ExploreCriteria>(
    controller: controller,
    placeholder: placeholder,
    applied: applied,
    empty: applied.withLimits(const {}),
    query: applied.query,
    tags: {
      for (final limit in ExploreLimit.forMarket(market))
        if (applied.limits[limit.key] case final value?)
          '${limit.term.shortLabel} ${limit.ceiling ? '≤' : '≥'} ${limit.text(value)}':
              applied.withLimit(limit.key, null),
    },
    onSearch: onSearch,
    onApply: (next, text) =>
        onApply(applied.withLimits(next.limits).withQuery(text)),
    initiallyOpen: initiallyOpen,
    builder: (context, draft, edit, _) => _FilterGrid(
      children: [
        for (final limit in ExploreLimit.forMarket(market))
          limit.field(draft, edit),
      ],
    ),
  );
}
