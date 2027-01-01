import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_portfolio_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_allocation_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_scope.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_flow_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_freshness.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_summit_chart.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_high_water.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:go_router/go_router.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/copy/return_reasons.dart';
import 'package:comprei_no_topo_app/shared/portfolio/position_sparkline.dart';

import '../assets_surfaces.dart';
import '../position_reference.dart';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/services/asset_class_summary_service.dart';
import '../../domain/services/position_insights.dart';

/// Shared treatment for each independent block on the positions page.
class AssetSurface extends StatelessWidget {
  const AssetSurface({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.tone = CntCardTone.standard,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final CntCardTone tone;

  @override
  Widget build(BuildContext context) => CntCardSurface(
    padding: padding,
    clipBehavior: Clip.antiAlias,
    tone: tone,
    child: child,
  );
}

/// The day shared by the list, with the time of the last reading.
String? quotesLabel(PositionInsights data, DateTime? readAt) {
  final read = readAt?.toLocal();
  final readDay = read == null
      ? null
      : DateTime(read.year, read.month, read.day);
  final day = data.quotesDay ?? readDay;
  if (day == null) return null;
  String two(int n) => n.toString().padLeft(2, '0');
  final time = read != null && readDay == day
      ? ' às ${two(read.hour)}:${two(read.minute)}'
      : '';
  return 'Cotações de ${CntFormat.dateBr(day)}$time';
}

/// A personal result with the name of its reference.
class PositionResult extends StatelessWidget {
  PositionResult(CntTerm term, this.value, {super.key})
    : label = term.shortLabel;

  /// The market move, which is public.
  const PositionResult.session(this.value, {super.key}) : label = 'Pregão';
  final String label;
  final double? value;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(text: '$label '),
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: CntDelta(value),
        ),
      ],
    ),
    style: context.cntText.caption.copyWith(color: context.cnt.textSecondary),
  );
}

/// What the positions add up to, how they divide and how the last session went.
/// The balance is the value of the page, outside any card. The rest supports it.
class MarketSnapshotHeader extends StatelessWidget {
  const MarketSnapshotHeader({
    super.key,
    required this.data,
    required this.classes,
    required this.count,
    required this.all,
    required this.onOpen,
    this.quotedAt,
    this.summit,
    this.arrange,
  }) : line = false;

  /// Above the dense table: the balance and its notes in one line.
  const MarketSnapshotHeader.line({
    super.key,
    required this.data,
    required this.count,
    required this.all,
    this.quotedAt,
  }) : line = true,
       classes = const [],
       onOpen = null,
       arrange = null,
       summit = null;

  /// Below this, the list is what matters: no session.
  static const _sessionMin = 620.0;

  /// Room for the two bars, and for a balance in the main role: below it, the
  /// distance from the summit goes under the balance, which stays in full.
  static const _blockMin = 480.0, _figureMin = 340.0;

  final bool line;
  final String? quotedAt;

  /// The highest balance of the whole wallet. Shown while nothing is filtered.
  final CntHighWater? summit;

  /// Põe os blocos ao lado do saldo no arranjo da pessoa, por id de
  /// [AssetsBlock], e deixa o saldo fora do modo Organizar. Nula, na ordem de
  /// sempre.
  final Widget Function(Map<String, Widget> blocks)? arrange;

  /// Null while the first read is under way.
  final PositionInsights? data;
  final List<AssetClassGroupSummary> classes;
  final int count, all;
  final ValueChanged<PortfolioAssetEntity>? onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText, d = data;
    final total = CntFormat.plural(all, 'ativo', 'ativos');
    final label = count == all
        ? CntTerm.patrimonio.label
        : '${CntTerm.patrimonio.label} filtrado';
    final notes = d == null
        ? null
        : Wrap(
            spacing: CntSpace.x3,
            runSpacing: CntSpace.x1,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                [
                  count == all ? total : '$count de $total',
                  if (d.unpriced > 0)
                    '${d.unpriced} sem preço, fora do saldo'
                  else if (d.partial)
                    'Parcial',
                ].join(' · '),
              ),
              if (quotedAt != null) CntFreshness.delayed(quotedAt!),
            ],
          );
    final guide = CntIconButton(
      tooltip: 'Como começar sua carteira',
      icon: LucideIcons.info,
      onPressed: () => CntEmptyPortfolioState.showGuide(context),
    );
    if (line) {
      return Row(
        spacing: CntSpace.x4,
        children: [
          Flexible(child: Text(label, style: t.label)),
          CntAmount(
            d?.visibleBalance,
            size: CntAmountSize.hero,
            loading: d == null,
            rolling: true,
          ),
          if (notes != null)
            Flexible(
              flex: 3,
              child: DefaultTextStyle(
                style: CntMetric.captionStyle(context),
                child: notes,
              ),
            ),
          if (d != null) guide,
        ],
      );
    }
    final balance = CntMetric.hero(
      label: label,
      loadingArea: SkeletonArea.assets,
      value: d == null ? null : CntAmount(d.visibleBalance, rolling: true),
      caption: notes,
    );
    // Without a price, the balance of today is not comparable to the summit.
    final whole = d == null || count == all && d.unpriced == 0;

    Widget block(String title, Widget child) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x2,
      children: [
        Text(title, style: t.label),
        child,
      ],
    );
    final allocation = d == null
        ? const _BarSkeleton('Carregando alocação', CntSpace.x3)
        : CntAllocationBar(
            compact: true,
            parts: [
              for (final group in classes)
                if (group.hasValue)
                  CntAllocationPart(
                    label: group.assetClass.label,
                    value: group.totalBalanceBrl,
                  ),
            ],
          );
    Widget fixed(Widget child) =>
        arrange == null ? child : CntArrangeInert(child: child);
    return LayoutBuilder(
      builder: (context, box) {
        final phone =
            box.maxWidth / MediaQuery.textScalerOf(context).scale(1) <
            _sessionMin;
        final gap = phone ? CntSpace.x4 : CntSpace.x6;
        return CntFlowGrid(
          minItemWidth: _blockMin,
          maxColumns: 2,
          rowGap: gap,
          children: [
            fixed(
              CntFlowGrid(
                minItemWidth: _figureMin,
                maxColumns: 2,
                rowGap: gap,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Flexible(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.textScalerOf(context)
                                .scale(CntStatStrip.itemMax),
                          ),
                          child: balance,
                        ),
                      ),
                      if (!phone && d != null) guide,
                    ],
                  ),
                  if (whole) CntSummitMetric(summit, loading: d == null),
                ],
              ),
            ),
            (arrange ?? _stacked)({
              AssetsBlock.allocation: phone
                  ? allocation
                  : block('Alocação por classe', allocation),
              if (!phone)
                AssetsBlock.session: d == null
                    ? block(
                        'Último pregão',
                        const Padding(
                          // The two movers, once they are known.
                          padding: EdgeInsets.only(bottom: CntSize.touch),
                          child: _BarSkeleton('Carregando pregão', CntSpace.x2),
                        ),
                      )
                    : d.observed == 0
                    ? Text(
                        'Sem variação de pregão disponível',
                        style: t.caption.copyWith(color: c.textSecondary),
                      )
                    : block(
                        'Último pregão · '
                        '${CntFormat.plural(d.observed, "ativo", "ativos")}',
                        _session(context, d),
                      ),
            }),
          ],
        );
      },
    );
  }

  static Widget _stacked(Map<String, Widget> blocks) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CntSpace.x4,
    children: [...blocks.values],
  );

  Widget _session(BuildContext context, PositionInsights d) {
    final c = context.cnt, t = context.cntText;
    Widget mover(String title, PortfolioAssetEntity asset) => CntPressable(
      onTap: () => onOpen?.call(asset),
      borderRadius: CntRadius.controls,
      bleed: const EdgeInsets.symmetric(horizontal: CntSpace.x2),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: CntSize.touch),
        child: Align(
          alignment: Alignment.centerLeft,
          widthFactor: 1,
          heightFactor: 1,
          child: Wrap(
            spacing: CntSpace.x2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(title, style: t.caption.copyWith(color: c.textSecondary)),
              Text(asset.ticker, style: t.labelStrong),
              CntDelta(asset.sessionMove),
            ],
          ),
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Market moves are public.
        CntSplitBar(
          private: false,
          parts: [
            for (final (label, value, color) in [
              ('Em alta', d.rising, c.positive),
              ('Estáveis', d.unchanged, c.borderStrong),
              ('Em queda', d.falling, c.negative),
            ])
              CntSplitPart(
                label: label,
                value: value.toDouble(),
                color: color,
                text: '$value',
              ),
          ],
        ),
        if (d.leader != null || d.laggard != null)
          Wrap(
            spacing: CntSpace.x4,
            children: [
              if (d.leader case final asset?) mover('Maior alta', asset),
              if (d.laggard case final asset?) mover('Maior queda', asset),
            ],
          ),
      ],
    );
  }
}

/// A bar and its legend, in the space they will take.
class _BarSkeleton extends StatelessWidget {
  const _BarSkeleton(this.label, this.height);
  final String label;
  final double height;

  @override
  Widget build(BuildContext context) => CntAreaSkeleton.custom(
    label: label,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CntSpace.x2,
      children: [CntBone(1, height), const CntBone(.6, CntSpace.x4)],
    ),
  );
}

/// The weight against its goal, with the distance between them.
Widget _allocation(AllocationGap? target, double? goal, {String note = ''}) {
  if (target == null) {
    return Text(
      '${goal == null ? 'Sem meta' : 'Meta ${CntFormat.percent(goal)} · Peso indisponível'}$note',
    );
  }
  return Wrap(
    alignment: WrapAlignment.end,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: CntSpace.x2,
    children: [
      Text(
        '${CntFormat.percent(target.actual)} · '
        'Meta ${CntFormat.percent(target.goal)}',
      ),
      CntDelta.points(target.gap, decimals: 2, neutral: true),
      if (note.isNotEmpty) Text(note),
    ],
  );
}

CntCurrency _currency(String code) =>
    code.toUpperCase() == 'USD' ? CntCurrency.usd : CntCurrency.brl;

/// Price and session of a listed asset. Both are public.
Widget _quote(
  BuildContext context,
  PortfolioAssetEntity asset,
  PositionInsights data, {
  required bool syncing,
}) {
  final q = data.quoteFor(asset);
  final move = asset.sessionMove;
  if (q == null && move == null && syncing) {
    return const CntAreaSkeleton.custom(
      label: 'Carregando cotação',
      child: SizedBox(width: CntSpace.x16, child: CntBone(1, CntSpace.x4)),
    );
  }
  final detail = q == null
      ? 'Sem cotação de mercado disponível'
      : '${q.source} · ${CntFormat.dateTimeBr(q.updatedAt.toLocal())} · ${q.currency}';
  return CntTooltip(
    message: '$detail\nVariação sobre o fechamento anterior',
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        CntAmount(
          q?.price,
          currency: _currency(q?.currency ?? asset.currency.code),
          size: CntAmountSize.body,
          masked: false,
        ),
        if (q != null || move != null) CntDelta(move),
      ],
    ),
  );
}

class PositionDetails extends StatelessWidget {
  const PositionDetails({
    super.key,
    required this.asset,
    required this.data,
    this.launch,
    this.onOpen,
  });
  final Widget? launch;
  final VoidCallback? onOpen;
  final PortfolioAssetEntity asset;
  final PositionInsights data;
  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final quote = data.quoteFor(asset);
    final goal = asset.targetPct > 0
        ? asset.targetPct
        : data.classGoals[asset.assetClass];
    final target = asset.targetPct > 0
        ? data.individual[asset.id]
        : data.classes[asset.assetClass];
    final compact = launch != null;
    // A quote is public. What the investor paid or holds is not.
    Widget price(double value, String currency) =>
        CntAmount(value, currency: _currency(currency), masked: false);
    final rows = [
      for (final (label, value) in [
        // The compact line has it when known; its absence is told here.
        if (compact && asset.observedReturn == null)
          (
            CntTerm.rentabilidade.label,
            Text(
              asset.profitabilityBlocker == null
                  ? 'Indisponível'
                  : returnReasonLabel(asset.profitabilityBlocker!),
            ),
          ),
        // On a phone the line shortens the balance.
        if (compact && !asset.lacksValuation)
          ('Saldo', CntAmount(asset.referenceBrl)),
        if (asset.listed &&
            !asset.lacksValuation &&
            asset.currentPrice.isFinite &&
            asset.currentPrice > 0)
          (
            'Preço usado no saldo',
            price(asset.currentPrice, asset.currency.code),
          ),
        if (quote != null)
          (
            'Cotação · ${CntFormat.dateTimeBr(quote.updatedAt.toLocal())}',
            price(quote.price, quote.currency),
          ),
        ('Custo', CntAmount(asset.displayCost)),
        ('Resultado em aberto', CntAmount(asset.comparableGain)),
        ('Proventos acumulados', CntAmount(asset.totalDividendsBrl)),
        (
          asset.targetPct > 0
              ? 'Meta do ativo'
              : 'Classe · ${asset.assetClass.label}',
          _allocation(
            target,
            goal,
            note: data.incompleteWeights ? ' · Parcial' : '',
          ),
        ),
      ])
        CntKeyValue(label: label, value: value),
    ];
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? CntSpace.x3 : CntSpace.x4,
        vertical: CntSpace.x3,
      ),
      color: c.elevated,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x2,
        children: [
          if (compact && asset.showPricingContext && !asset.hasPricingGap)
            Text(
              asset.pricingLabel
                  .replaceFirst('Última cotação', 'Cotação do saldo')
                  .replaceFirst(RegExp(r' · BRL$'), ''),
              style: t.caption.copyWith(color: c.textSecondary),
            ),
          if (compact) CntKeyValueList(children: rows) else _columns(rows),
          Wrap(
            spacing: CntSpace.x2,
            children: [
              ?launch,
              if (GoRouter.maybeOf(context) != null)
                CntActionLink(
                  label: 'Ver proventos',
                  onTap: () => context.go(
                    Uri(
                      path: AppDestination.proventos.path,
                      queryParameters: {'tab': 'mapa', 'ticker': asset.ticker},
                    ).toString(),
                  ),
                ),
              if (onOpen != null)
                CntActionLink(label: 'Abrir Raio-X', onTap: onOpen),
            ],
          ),
        ],
      ),
    );
  }

  /// As many lists as fit, so that a wide area does not part a label from its
  /// value. The limit of each one is the same of the metrics.
  Widget _columns(List<CntKeyValue> rows) => LayoutBuilder(
    builder: (context, box) {
      final columns = CntFlowGrid.columnsFor(
        box.maxWidth,
        minItemWidth: MediaQuery.textScalerOf(context)
            .scale(CntStatStrip.itemMax),
        gap: CntSpace.x8,
        maxColumns: rows.length,
      );
      final each = (rows.length / columns).ceil();
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: CntSpace.x8,
        children: [
          for (var i = 0; i < rows.length; i += each)
            Expanded(
              child: CntKeyValueList(
                children: rows.skip(i).take(each).toList(),
              ),
            ),
        ],
      );
    },
  );
}

/// The balance, or the cost of a position without a price.
class PositionBalance extends StatelessWidget {
  const PositionBalance(this.asset, {super.key});
  final PortfolioAssetEntity asset;

  @override
  Widget build(BuildContext context) {
    final reference = asset.referenceBrl;
    if (!asset.lacksValuation) {
      return CntAmount(reference, size: CntAmountSize.body);
    }
    final t = context.cntText;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text('Sem preço', style: t.bodyStrong),
        if (reference != null)
          CntMaskedValue(
            'Custo ${CntFormat.brl(reference)}',
            placeholder: 'Custo •••••',
            maxLines: null,
            style: t.caption,
          ),
      ],
    );
  }
}

/// One grid for the header, the classes and the positions, including the space
/// for actions.
class MarketColumns extends StatelessWidget {
  const MarketColumns.header({
    super.key,
    required PositionOrder this.order,
    required this.descending,
    required ValueChanged<PositionOrder> this.onSort,
    required this.byClass,
  }) : asset = null,
       group = null,
       data = null,
       heading = null,
       actions = null,
       classReturn = null,
       syncing = false;
  const MarketColumns.row({
    super.key,
    required PortfolioAssetEntity this.asset,
    required Widget this.heading,
    required this.actions,
    required PositionInsights this.data,
    this.syncing = false,
  }) : order = null,
       group = null,
       classReturn = null,
       byClass = false,
       descending = false,
       onSort = null;

  /// A class has a weight, two results and a balance. Session, cost and open
  /// result are of each position: their columns stay empty.
  const MarketColumns.group({
    super.key,
    required AssetClassGroupSummary this.group,
    required Widget this.heading,
    required this.classReturn,
  }) : order = null,
       asset = null,
       data = null,
       actions = null,
       syncing = false,
       byClass = true,
       descending = false,
       onSort = null;

  final PortfolioAssetEntity? asset;
  final AssetClassGroupSummary? group;
  final Widget? heading, actions;
  final PositionInsights? data;
  final double? classReturn;
  final bool byClass, syncing;
  final PositionOrder? order;
  final bool descending;
  final ValueChanged<PositionOrder>? onSort;

  /// Width of each column, before the text scale.
  static const _share = 96.0,
      _session = 155.0,
      _cost = 156.0,
      _result = 158.0,
      _variation = 114.0,
      _profitability = 138.0,
      _balance = 210.0;

  /// From here the table fits; then it gains cost and result; then every column
  /// takes a part of what is left.
  static const _tableMin = 930.0 + _share,
      _fullMin = 1260.0 + _share,
      _spaciousMin = 1530.0 + _share;

  /// Six columns share what is left, and the name takes two parts. The weight
  /// stays beside the bar of the class.
  static const _parts = 8;

  static bool fits(double width, double scale) => width >= _tableMin * scale;

  Widget _title(PositionOrder field) {
    final text = switch (field) {
      PositionOrder.ticker => 'Ativo',
      PositionOrder.session => 'Cotação · Pregão',
      _ => field.label,
    };
    return CntTooltip(
      message:
          (switch (field) {
            PositionOrder.session =>
              'Ordenar pela variação sobre o fechamento anterior',
            PositionOrder.variation =>
              'Diferença entre o valor atual e o que você pagou',
            PositionOrder.profitability => 'Rentabilidade acumulada da posição',
            PositionOrder.result => 'Resultado em aberto sobre o custo',
            _ => 'Ordenar por ${text.toLowerCase()}',
          }) +
          (byClass ? ' · Dentro de cada classe' : ''),
      child: CntSortHeading(
        label: text,
        active: order == field,
        ascending: !descending,
        right: field != PositionOrder.ticker,
        onPressed: () => onSort!(field),
      ),
    );
  }

  Widget _asset(
    BuildContext context,
    PositionOrder field,
    PortfolioAssetEntity a,
  ) => switch (field) {
    PositionOrder.ticker => heading!,
    PositionOrder.session => _quote(context, a, data!, syncing: syncing),
    PositionOrder.cost => CntAmount(a.displayCost, size: CntAmountSize.body),
    PositionOrder.result => CntAmount(
      a.comparableGain,
      size: CntAmountSize.body,
      signed: true,
      tone: true,
    ),
    PositionOrder.variation => CntDelta(a.observedVariation),
    PositionOrder.profitability => CntDelta(a.observedReturn),
    PositionOrder.balance => Row(
      mainAxisAlignment: MainAxisAlignment.end,
      spacing: CntSpace.x2,
      children: [
        if (!a.lacksValuation)
          PositionSparkline(asset: a, width: positionTrendWidth),
        Flexible(child: PositionBalance(a)),
      ],
    ),
  };

  Widget _group(
    BuildContext context,
    PositionOrder field,
    AssetClassGroupSummary group,
  ) => switch (field) {
    PositionOrder.ticker => heading!,
    PositionOrder.variation => CntDelta(group.profitPct),
    PositionOrder.profitability => CntDelta(classReturn),
    PositionOrder.balance => ClassBalance(group),
    _ => const SizedBox.shrink(),
  };

  Widget _weight(BuildContext context) {
    final a = asset, g = group;
    if (a == null && g == null) {
      return Text('% da carteira', style: CntTableHeader.style(context));
    }
    final known = g?.hasValue ?? !a!.lacksValuation;
    final share = known
        ? CntFormat.percent(g?.portfolioWeightPct ?? a!.weightPct, decimals: 1)
        : CntFormat.missing;
    return Text(
      share,
      semanticsLabel: known ? '$share da carteira' : 'sem dado',
      style: context.cntText.labelStrong.copyWith(
        fontFeatures: CntTheme.tabular,
        color: known ? null : context.cnt.textTertiary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final a = asset, g = group;
    Widget value(PositionOrder field) => a != null
        ? _asset(context, field, a)
        : g != null
        ? _group(context, field, g)
        : _title(field);

    return LayoutBuilder(
      builder: (context, box) {
        final full = box.maxWidth >= _fullMin * scale;
        final rest = box.maxWidth - _spaciousMin * scale;
        final extra = rest > 0 ? rest / _parts : 0.0;
        Widget cell(Widget child, double width) => SizedBox(
          width: width,
          child: Padding(
            padding: const EdgeInsets.only(left: CntSpace.x2),
            child: Align(alignment: Alignment.centerRight, child: child),
          ),
        );
        return Row(
          children: [
            Expanded(child: value(PositionOrder.ticker)),
            cell(_weight(context), _share * scale),
            for (final (field, width) in [
              (PositionOrder.session, _session),
              if (full) (PositionOrder.cost, _cost),
              if (full) (PositionOrder.result, _result),
              (PositionOrder.variation, _variation),
              (PositionOrder.profitability, _profitability),
              (PositionOrder.balance, _balance),
            ])
              cell(value(field), width * scale + extra),
            const SizedBox(width: CntSpace.x2),
            SizedBox(width: CntSize.touch * 2, child: actions),
          ],
        );
      },
    );
  }
}

/// Width of the recent closes beside a balance.
const positionTrendWidth = 44.0;

/// The balance of a class, or why it has none.
class ClassBalance extends StatelessWidget {
  const ClassBalance(this.group, {super.key});
  final AssetClassGroupSummary group;

  @override
  Widget build(BuildContext context) => group.hasValue
      ? CntAmount(group.totalBalanceBrl, size: CntAmountSize.body)
      : Text('Sem preço', style: context.cntText.bodyStrong);
}
