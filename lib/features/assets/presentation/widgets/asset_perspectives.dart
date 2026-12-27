import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_portfolio_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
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
Color _direction(CntColors c, double? n) => n == null || n == 0
    ? c.textSecondary
    : n > 0
    ? c.positive
    : c.negative;
String _pct(double? n) => n == null ? '—' : AppFormatters.percent(n);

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

/// Total, count and time in a single block above the list on phones.
class PositionsTotal extends StatelessWidget {
  const PositionsTotal({
    super.key,
    required this.data,
    required this.count,
    required this.all,
    this.quotedAt,
  });
  final PositionInsights data;
  final int count, all;
  final String? quotedAt;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return Semantics(
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 2,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              CntMaskedValue(
                AppFormatters.brl(data.visibleBalance),
                style: t.kpiValueSm,
                maxLines: null,
              ),
              Text(
                count == all
                    ? CntFormat.plural(count, 'ativo', 'ativos')
                    : '$count de ${CntFormat.plural(all, 'ativo', 'ativos')}',
                style: t.labelSemiBold,
              ),
            ],
          ),
          if (data.unpriced > 0)
            Text(
              '${data.unpriced} de $count sem preço, fora do saldo',
              style: t.label,
            ),
          if (quotedAt != null) Text(quotedAt!, style: t.label),
        ],
      ),
    );
  }
}

class MarketSnapshotHeader extends StatelessWidget {
  const MarketSnapshotHeader({
    super.key,
    required this.data,
    required this.count,
    required this.all,
    required this.onOpen,
    required this.masked,
    this.orderMenu,
    this.quotedAt,
  });
  final String? quotedAt;
  final Widget? orderMenu;
  final PositionInsights data;
  final int count, all;
  final ValueChanged<PortfolioAssetEntity> onOpen;
  final bool masked;
  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText, d = data;
    final hidden = masked;
    final balance = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            count == all ? 'Saldo em ativos' : 'Saldo filtrado',
            style: t.labelSemiBold.copyWith(color: c.primary),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: CntMaskedValue(
              AppFormatters.brl(d.visibleBalance),
              style: t.kpiValue,
              overflow: TextOverflow.visible,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            d.unpriced > 0
                ? '${d.unpriced} de $count sem preço, fora do saldo'
                : '$count de $all posições${d.partial ? ' · Parcial' : ''}',
            style: CntMetric.captionStyle(context),
          ),
          if (quotedAt != null)
            Text(quotedAt!, style: CntMetric.captionStyle(context)),
        ],
      ),
    );
    Widget mover(String title, PortfolioAssetEntity? a) => a == null
        ? Text('$title  —', style: t.label)
        : CntPressable(
            onTap: () => onOpen(a),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: t.label),
                  const SizedBox(height: 5),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(a.ticker, style: t.sectionTitle),
                      CntMetricChange(
                        change: a.sessionMove,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              a.sessionMove! > 0
                                  ? LucideIcons.arrowUpRight
                                  : LucideIcons.arrowDownRight,
                              size: 14,
                              color: _direction(c, a.sessionMove),
                            ),
                            Flexible(child: Text(_pct(a.sessionMove))),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(a.assetClass.label, style: t.micro),
                ],
              ),
            ),
          );
    final breadth = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          d.observed == 0
              ? 'Sem variação de pregão disponível'
              : 'Último pregão · ${CntFormat.plural(d.observed, "ativo", "ativos")}',
          style: t.label,
        ),
        if (d.observed > 0) ...[
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Row(
              children: [
                for (final pair in [
                  (d.rising, c.positive),
                  (d.unchanged, c.borderStrong),
                  (d.falling, c.negative),
                ])
                  if (pair.$1 > 0)
                    Expanded(
                      flex: pair.$1,
                      child: ColoredBox(
                        color: pair.$2,
                        child: const SizedBox(height: 7),
                      ),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 7),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            children: [
              Text(
                '${d.rising} em alta',
                style: t.labelSemiBold.copyWith(color: c.positive),
              ),
              Text('${d.unchanged} estáveis', style: t.label),
              Text(
                '${d.falling} em queda',
                style: t.labelSemiBold.copyWith(color: c.negative),
              ),
            ],
          ),
        ],
      ],
    );
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        final large = width >= 1040;
        final compact = width < 620;
        final showBreadth = !hidden && (!compact || d.observed > 0);
        final showMovers = !hidden && large && d.observed > 0;
        final balanceCard = AssetSurface(
          tone: CntCardTone.featured,
          padding: EdgeInsets.all(compact ? 6 : 10),
          child: Row(
            children: [
              Expanded(child: balance),
              ?orderMenu,
              IconButton(
                tooltip: 'Como começar sua carteira',
                icon: const Icon(LucideIcons.info, size: 18),
                onPressed: () => CntEmptyPortfolioState.showGuide(context),
              ),
            ],
          ),
        );
        final breadthCard = AssetSurface(
          padding: EdgeInsets.symmetric(
            horizontal: 14,
            vertical: compact ? 8 : 12,
          ),
          child: Align(alignment: Alignment.centerLeft, child: breadth),
        );
        Widget moverCard(String title, PortfolioAssetEntity? asset) =>
            AssetSurface(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: mover(title, asset),
              ),
            );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: compact ? 8 : 12,
          children: [
            if (compact || !showBreadth) ...[
              balanceCard,
              if (showBreadth) breadthCard,
            ] else
              IntrinsicHeight(
                child: Row(
                  spacing: 12,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 4, child: balanceCard),
                    Expanded(flex: 5, child: breadthCard),
                    if (showMovers) ...[
                      Expanded(
                        flex: 3,
                        child: moverCard('Maior alta', d.leader),
                      ),
                      Expanded(
                        flex: 3,
                        child: moverCard('Maior queda', d.laggard),
                      ),
                    ],
                  ],
                ),
              ),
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

class PositionOrderMenu extends StatelessWidget {
  const PositionOrderMenu({
    super.key,
    required this.order,
    required this.descending,
    required this.onSort,
  });
  final PositionOrder order;
  final bool descending;
  final ValueChanged<PositionOrder> onSort;

  @override
  Widget build(BuildContext context) => PopupMenuButton<PositionOrder>(
    tooltip: 'Ordenar posições',
    requestFocus: true,
    offset: const Offset(0, 4),
    style: CntActionStyles.of(context, CntActionKind.icon),
    icon: const Icon(LucideIcons.arrowDownUp, size: 18),
    color: context.cnt.card,
    onSelected: onSort,
    itemBuilder: (_) => [
      for (final field in PositionOrder.values)
        PopupMenuItem(
          value: field,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  field.label,
                  style: field == order
                      ? context.cntText.bodySemiBold.copyWith(
                          color: context.cnt.primary,
                        )
                      : context.cntText.body,
                ),
              ),
              if (field == order)
                Icon(
                  descending ? LucideIcons.arrowDown : LucideIcons.arrowUp,
                  semanticLabel: descending ? 'Decrescente' : 'Crescente',
                  size: 16,
                  color: context.cnt.primary,
                ),
            ],
          ),
        ),
    ],
  );
}

String _price(double value, String currency) => currency.toUpperCase() == 'USD'
    ? AppFormatters.usd(value)
    : AppFormatters.brl(value);

class SessionQuote extends StatelessWidget {
  const SessionQuote({super.key, required this.asset, required this.data});
  final PortfolioAssetEntity asset;
  final PositionInsights data;
  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final q = data.quoteFor(asset);
    final move = asset.sessionMove;
    final price = q == null ? '—' : _price(q.price, q.currency);
    final detail = q == null
        ? 'Sem cotação de mercado disponível'
        : '${q.source} · ${CntFormat.dateTimeBr(q.updatedAt.toLocal())} · ${q.currency}';
    final change = Text(
      move == null ? '—' : CntFormat.percent(move, showPlusSign: true),
      style: t.labelSemiBold.copyWith(color: _direction(c, move)),
    );
    return Tooltip(
      message: '$detail\nVariação sobre o fechamento anterior',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(price, style: t.tableValue),
          if (q != null || move != null) change,
        ],
      ),
    );
  }
}

class PositionDetails extends StatelessWidget {
  const PositionDetails({
    super.key,
    required this.asset,
    required this.data,
    required this.masked,
    this.launch,
  });
  final Widget? launch;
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
    final fields = [
      if (compact && asset.sessionMove != null)
        ('Pregão', CntFormat.percent(asset.sessionMove!, showPlusSign: true)),
      // The compact line has it when known; its absence is told here.
      if (compact && asset.observedReturn == null)
        (
          CntTerm.rentabilidade.label,
          asset.profitabilityBlocker == null
              ? 'Indisponível'
              : returnReasonLabel(asset.profitabilityBlocker!),
        ),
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
      ('Custo', _money(asset.displayCost)),
      ('Resultado em aberto', _money(asset.comparableGain)),
      ('Proventos acumulados', _money(asset.totalDividendsBrl)),
      (
        asset.targetPct > 0
            ? 'Meta do ativo'
            : 'Classe · ${asset.assetClass.label}',
        '${_allocation(target, goal)}${data.incompleteWeights ? " · Parcial" : ""}',
      ),
    ];
    Widget field((String, String) item) {
      final label = Text(item.$1, style: t.micro);
      final value = Text(
        masked ? '•••••' : item.$2,
        style: t.labelSemiBold,
        textAlign: compact ? TextAlign.end : TextAlign.start,
      );
      if (compact) {
        return Wrap(
          spacing: 10,
          runSpacing: 2,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [label, value],
        );
      }
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [label, value],
      );
    }

    final dividends = GoRouter.maybeOf(context) == null
        ? null
        : TextButton.icon(
            icon: const Icon(LucideIcons.calendarDays, size: 16),
            label: const Text('Ver proventos'),
            onPressed: () => context.go(
              Uri(
                path: AppDestination.proventos.path,
                queryParameters: {'tab': 'mapa', 'ticker': asset.ticker},
              ).toString(),
            ),
          );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: c.elevated,
        borderRadius: CntRadius.controls,
      ),
      child: compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                if (asset.showPricingContext && !asset.hasPricingGap)
                  Text(
                    asset.pricingLabel
                        .replaceFirst('Última cotação', 'Cotação do saldo')
                        .replaceFirst(RegExp(r' · BRL$'), ''),
                    style: t.micro,
                  ),
                ...fields.map(field),
                Divider(height: 1, color: c.borderSubtle),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  children: [?launch, ?dividends],
                ),
              ],
            )
          : Wrap(
              spacing: 26,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [...fields.map(field), ?dividends],
            ),
    );
  }
}

String _money(double? v) => v == null ? '—' : AppFormatters.brl(v);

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
       masked = false;
  const MarketColumns.row({
    super.key,
    required this.asset,
    required this.heading,
    required this.actions,
    required this.data,
    required this.masked,
    required this.byClass,
  }) : order = null,
       descending = false,
       onSort = null;
  final PortfolioAssetEntity? asset;
  final Widget? heading, actions;
  final PositionInsights? data;
  final bool masked, byClass;
  final PositionOrder? order;
  final bool descending;
  final ValueChanged<PositionOrder>? onSort;
  static bool fits(double width, double scale) => width >= 930 * scale;
  @override
  Widget build(BuildContext context) {
    final t = context.cntText, c = context.cnt;
    final a = asset;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    Widget title(PositionOrder field) {
      final active = order == field;
      final atStart = field == PositionOrder.ticker;
      final text = field == PositionOrder.session
          ? 'Cotação · Pregão'
          : field.label;
      return Tooltip(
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

    Widget metric(String value, [double? sign]) => Text(
      masked ? '•••••' : value,
      textAlign: TextAlign.right,
      style: t.tableValue.copyWith(
        color: masked || value == '—'
            ? c.textSecondary
            : sign == null
            ? c.textPrimary
            : _direction(c, sign),
      ),
    );
    Widget value(PositionOrder field) {
      if (a == null) return title(field);
      return switch (field) {
        PositionOrder.ticker => heading!,
        PositionOrder.session =>
          masked ? metric('—') : SessionQuote(asset: a, data: data!),
        PositionOrder.cost => metric(_money(a.displayCost)),
        PositionOrder.result => metric(
          _money(a.comparableGain),
          a.comparableGain,
        ),
        PositionOrder.variation => metric(
          _pct(a.observedVariation),
          a.observedVariation,
        ),
        PositionOrder.profitability => metric(
          _pct(a.observedReturn),
          a.observedReturn,
        ),
        PositionOrder.balance => Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (!masked && !a.lacksValuation) ...[
              PositionSparkline(asset: a, width: 44),
              const SizedBox(width: 9),
            ],
            Flexible(
              child: !masked && a.lacksValuation
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        metric('Sem preço'),
                        if (a.referenceBrl != null)
                          Text(
                            'Custo ${_money(a.referenceBrl)}',
                            style: t.label,
                            textAlign: TextAlign.end,
                          ),
                      ],
                    )
                  : metric(_money(a.referenceBrl)),
            ),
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
            padding: const EdgeInsets.only(left: 8),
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
            const SizedBox(width: 8),
            SizedBox(width: 88, child: actions),
          ],
        );
      },
    );
  }
}
