import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_portfolio_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_allocation_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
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

import '../position_reference.dart';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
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

String _gap(double v) =>
    '${v >= .005 ? '+' : ''}${CntFormat.decimal(v.abs() < .005 ? 0 : v)} p.p.';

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
      ? ' às ${two(read.hour)}h${two(read.minute)}'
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
  });
  final String? quotedAt;

  /// The highest balance of the whole wallet. Shown while nothing is filtered.
  final CntHighWater? summit;

  /// Null while the first read is under way.
  final PositionInsights? data;
  final List<AssetClassGroupSummary> classes;
  final int count, all;
  final ValueChanged<PortfolioAssetEntity> onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText, d = data;
    final total = CntFormat.plural(all, 'ativo', 'ativos');
    final holding = CntMetric(
      label: count == all ? 'Saldo em ativos' : 'Saldo filtrado',
      loadingArea: SkeletonArea.assets,
      value: d == null ? null : CntAmount(d.visibleBalance, rolling: true),
      caption: d == null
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
            ),
    );
    final whole = d != null && count == all && d.unpriced == 0;
    final balance = whole
        ? CntStatStrip(
            minItemWidth: 150,
            children: [holding, CntSummitMetric(summit)],
          )
        : holding;
    final guide = CntIconButton(
      tooltip: 'Como começar sua carteira',
      icon: LucideIcons.info,
      onPressed: () => CntEmptyPortfolioState.showGuide(context),
    );
    final allocation = CntAllocationBar(
      compact: true,
      loading: d == null,
      parts: [
        for (final group in classes)
          if (group.hasValue)
            CntAllocationPart(
              label: group.assetClass.label,
              value: group.totalBalanceBrl,
            ),
      ],
    );
    if (d == null) return balance;

    Widget mover(String title, PortfolioAssetEntity asset) => CntPressable(
      onTap: () => onOpen(asset),
      borderRadius: CntRadius.controls,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: CntSize.controlSm),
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
    );
    final session = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x3,
      children: [
        Text(
          d.observed == 0
              ? 'Sem variação de pregão disponível'
              : 'Último pregão · ${CntFormat.plural(d.observed, "ativo", "ativos")}',
          style: t.label,
        ),
        if (d.observed > 0)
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
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        // On a phone the list is what matters: no cards and no session.
        if (width < 620) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x2,
            children: [balance, allocation],
          );
        }
        Widget card(Widget child) => AssetSurface(
          padding: const EdgeInsets.all(CntSpace.x4),
          child: Align(alignment: Alignment.topLeft, child: child),
        );
        final balanceCard = card(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: balance),
              guide,
            ],
          ),
        );
        final divided = card(
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x1,
            children: [
              Text('Alocação por classe', style: t.label),
              allocation,
            ],
          ),
        );
        if (width >= 1040) {
          return CntEqualHeightRow(
            gap: CntSpace.x4,
            children: [balanceCard, divided, card(session)],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x4,
          children: [
            CntEqualHeightRow(
              gap: CntSpace.x4,
              children: [balanceCard, card(session)],
            ),
            divided,
          ],
        );
      },
    );
  }
}

String _allocation(AllocationGap? target, double? goal) => target == null
    ? (goal == null
          ? 'Sem meta'
          : 'Meta ${CntFormat.percent(goal)} · Peso indisponível')
    : '${CntFormat.percent(target.actual)} · Meta ${CntFormat.percent(target.goal)} · ${_gap(target.gap)}';

String _price(double value, String currency) => currency.toUpperCase() == 'USD'
    ? AppFormatters.usd(value)
    : AppFormatters.brl(value);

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
    required this.masked,
    this.launch,
    this.onOpen,
  });
  final Widget? launch;
  final VoidCallback? onOpen;
  final PortfolioAssetEntity asset;
  final PositionInsights data;
  final bool masked;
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
    String own(double? value) => masked ? 'R\$ •••••' : _money(value);
    final fields = [
      // The compact line has it when known; its absence is told here.
      if (compact && asset.observedReturn == null)
        (
          CntTerm.rentabilidade.label,
          asset.profitabilityBlocker == null
              ? 'Indisponível'
              : returnReasonLabel(asset.profitabilityBlocker!),
        ),
      // On a phone the line shortens the balance.
      if (compact && !asset.lacksValuation) ('Saldo', own(asset.referenceBrl)),
      if (asset.listed &&
          !asset.lacksValuation &&
          asset.currentPrice.isFinite &&
          asset.currentPrice > 0)
        (
          'Preço usado no saldo',
          _price(asset.currentPrice, asset.currency.code),
        ),
      if (quote != null)
        (
          'Cotação · ${CntFormat.dateTimeBr(quote.updatedAt.toLocal())}',
          _price(quote.price, quote.currency),
        ),
      ('Custo', own(asset.displayCost)),
      ('Resultado em aberto', own(asset.comparableGain)),
      ('Proventos acumulados', own(asset.totalDividendsBrl)),
      (
        asset.targetPct > 0
            ? 'Meta do ativo'
            : 'Classe · ${asset.assetClass.label}',
        '${_allocation(target, goal)}${data.incompleteWeights ? " · Parcial" : ""}',
      ),
    ];
    final rows = [
      for (final (label, value) in fields)
        CntKeyValue(
          label: label,
          value: Text(
            value,
            semanticsLabel: value.contains('•') ? 'Valor oculto' : null,
          ),
        ),
    ];
    final split = (rows.length / 2).ceil();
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
          if (compact)
            CntKeyValueList(children: rows)
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: CntSpace.x8,
              children: [
                Expanded(
                  child: CntKeyValueList(children: rows.take(split).toList()),
                ),
                Expanded(
                  child: CntKeyValueList(children: rows.skip(split).toList()),
                ),
              ],
            ),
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
}

String _money(double? v) => v == null ? '—' : AppFormatters.brl(v);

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
            'Custo ${AppFormatters.brl(reference)}',
            placeholder: 'Custo •••••',
            maxLines: null,
            style: t.caption,
          ),
      ],
    );
  }
}

/// Header and data rows use the same layout, including the space for actions.
class MarketColumns extends StatelessWidget {
  const MarketColumns.header({
    super.key,
    required this.order,
    required this.descending,
    required this.onSort,
    required this.byClass,
  }) : asset = null,
       data = null,
       heading = null,
       actions = null,
       syncing = false,
       masked = false;
  const MarketColumns.row({
    super.key,
    required this.asset,
    required this.heading,
    required this.actions,
    required this.data,
    required this.masked,
    required this.byClass,
    this.syncing = false,
  }) : order = null,
       descending = false,
       onSort = null;
  final PortfolioAssetEntity? asset;
  final Widget? heading, actions;
  final PositionInsights? data;
  final bool masked, byClass, syncing;
  final PositionOrder? order;
  final bool descending;
  final ValueChanged<PositionOrder>? onSort;
  static bool fits(double width, double scale) => width >= 930 * scale;
  @override
  Widget build(BuildContext context) {
    final a = asset;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    Widget title(PositionOrder field) {
      final active = order == field;
      final atStart = field == PositionOrder.ticker;
      final text = field == PositionOrder.session
          ? 'Cotação · Pregão'
          : field.label;
      return CntTooltip(
        message:
            (switch (field) {
              PositionOrder.session =>
                'Ordenar pela variação sobre o fechamento anterior',
              PositionOrder.variation =>
                'Diferença entre o valor atual e o que você pagou',
              PositionOrder.profitability =>
                'Rentabilidade acumulada da posição',
              PositionOrder.result => 'Resultado em aberto sobre o custo',
              _ => 'Ordenar por ${field.label.toLowerCase()}',
            }) +
            (byClass ? ' · Dentro de cada classe' : ''),
        child: CntSortHeading(
          label: text,
          active: active,
          ascending: !descending,
          right: !atStart,
          onPressed: () => onSort!(field),
        ),
      );
    }

    Widget amount(double? value, {bool signed = false}) => CntAmount(
      value,
      size: CntAmountSize.body,
      signed: signed,
      tone: signed,
    );
    Widget value(PositionOrder field) {
      if (a == null) return title(field);
      return switch (field) {
        PositionOrder.ticker => heading!,
        PositionOrder.session => _quote(context, a, data!, syncing: syncing),
        PositionOrder.cost => amount(a.displayCost),
        PositionOrder.result => amount(a.comparableGain, signed: true),
        PositionOrder.variation => CntDelta(a.observedVariation),
        PositionOrder.profitability => CntDelta(a.observedReturn),
        PositionOrder.balance => Row(
          mainAxisAlignment: MainAxisAlignment.end,
          spacing: CntSpace.x2,
          children: [
            if (!a.lacksValuation) PositionSparkline(asset: a, width: 44),
            Flexible(child: PositionBalance(a)),
          ],
        ),
      };
    }

    return LayoutBuilder(
      builder: (context, box) {
        final full = box.maxWidth >= 1260 * scale;
        final spacious = box.maxWidth >= 1530 * scale;
        final extra = spacious ? (box.maxWidth - 1530 * scale) / 8 : 0.0;
        Widget cell(PositionOrder field, double width) => SizedBox(
          width: width * scale + extra,
          child: Padding(
            padding: const EdgeInsets.only(left: CntSpace.x2),
            child: Align(alignment: Alignment.centerRight, child: value(field)),
          ),
        );
        return Row(
          children: [
            Expanded(child: value(PositionOrder.ticker)),
            cell(PositionOrder.session, 155),
            if (full) cell(PositionOrder.cost, 156),
            if (full) cell(PositionOrder.result, 158),
            cell(PositionOrder.variation, 114),
            cell(PositionOrder.profitability, 138),
            cell(PositionOrder.balance, 210),
            const SizedBox(width: CntSpace.x2),
            SizedBox(width: CntSize.touch * 2, child: actions),
          ],
        );
      },
    );
  }
}
