import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_month_strip.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/services/dividends_analytics_service.dart';

enum PayerSort {
  valor('Valor'),
  participacao('Participação'),
  meses('Meses'),
  dy('DY'),
  yoc('YoC');

  const PayerSort(this.label);

  /// Explicação do título da coluna.
  CntTerm? get term => switch (this) {
    dy => CntTerm.rendimento12m,
    yoc => CntTerm.rendimentoSobreCusto,
    _ => null,
  };
  final String label;
}

class _Activity {
  final months = <int>[];
  final events = <PortfolioTransactionEntity>[];

  DividendPayerRank announcedRank(String ticker, double annualTotal) {
    final amount = events.fold<double>(0, (sum, e) => sum + e.totalBrl);
    return DividendPayerRank(
      ticker: ticker,
      assetClass: events.first.assetClass,
      totalBrl: amount,
      sharePct: annualTotal > 0 ? amount / annualTotal * 100 : 0,
    );
  }
}

/// The annual map and this ranking share the same reconciled monthly events.
class DividendPayersCard extends StatelessWidget {
  const DividendPayersCard({
    super.key,
    required this.year,
    required this.summary,
    required this.assets,
    required this.assetClass,
    required this.announced,
    required this.sort,
    required this.ascending,
    required this.onClassChanged,
    required this.onStatusChanged,
    required this.onSort,
    required this.onOpen,
  });

  /// Área interna da tabela, e quanto cada rendimento acrescenta.
  static const _table = 800.0, _yieldColumn = 92.0;

  /// Área interna em que a tabela cabe com todas as colunas.
  static const tableMax = _table + 2 * _yieldColumn;

  /// Larguras dos controles em uma linha e dos menus em duas.
  static const _inline = 540.0, _narrow = 248.0;

  final int year;
  final DividendsSummaryEntity? summary;
  final List<PortfolioAssetEntity> assets;
  final AssetClass? assetClass;
  final bool announced, ascending;
  final PayerSort sort;
  final ValueChanged<AssetClass?> onClassChanged;
  final ValueChanged<bool> onStatusChanged;
  final ValueChanged<PayerSort> onSort;
  final void Function(DividendPayerRank, List<PortfolioTransactionEntity>)
  onOpen;

  @override
  Widget build(BuildContext context) {
    final data = summary;
    if (data == null) {
      return const CntSectionCard(
        title: 'Maiores pagadores',
        loadingPlaceholder: CntShapedSkeleton.table(columns: [4, 3, 2, 2]),
        child: SizedBox.shrink(),
      );
    }
    final masked = context.select((PrivacyCubit c) => c.state);
    final positions = {for (final a in assets) a.ticker.toUpperCase(): a};
    final activity = <String, _Activity>{};
    for (final entry in data.incomeMonths.entries) {
      final month = entry.value;
      final events = announced ? month.expected : month.received;
      if (events.isEmpty) continue;
      final (ticker, number) = entry.key;
      final item = activity.putIfAbsent(ticker, _Activity.new);
      item.months.add(number);
      item.events.addAll(events);
    }
    for (final item in activity.values) {
      item.months.sort();
      item.events.sort((a, b) => b.date.compareTo(a.date));
    }
    final all = announced
        ? [
            for (final entry in activity.entries)
              entry.value.announcedRank(entry.key, data.announcedYearBrl),
          ]
        : data.topPayers;
    final payers = [
      for (final p in all)
        if (assetClass == null || assetClass == p.assetClass) p,
    ];
    final total = payers.fold<double>(0, (sum, p) => sum + p.totalBrl);
    final top = payers.fold<double>(
      0,
      (most, p) => p.totalBrl > most ? p.totalBrl : most,
    );
    double? share(DividendPayerRank p) =>
        total > 0 ? p.totalBrl / total * 100 : null;
    final available = {
      PayerSort.valor,
      PayerSort.participacao,
      PayerSort.meses,
      if (payers.any((p) => positions[p.ticker]?.dy12m != null)) PayerSort.dy,
      if (payers.any((p) => positions[p.ticker]?.yoc12m != null)) PayerSort.yoc,
    };
    final order = available.contains(sort) ? sort : PayerSort.valor;
    final increasing = order == sort && ascending;
    num? metric(DividendPayerRank p) => switch (order) {
      PayerSort.valor => p.totalBrl,
      PayerSort.participacao => share(p),
      PayerSort.meses => activity[p.ticker]?.months.length,
      PayerSort.dy => positions[p.ticker]?.dy12m,
      PayerSort.yoc => positions[p.ticker]?.yoc12m,
    };
    payers.sort((a, b) {
      final x = metric(a), y = metric(b);
      // Missing yields are distinct from 0% and stay last in either direction.
      if (x == null && y != null) return 1;
      if (x != null && y == null) return -1;
      if (x != null && y != null && x != y) {
        return increasing ? x.compareTo(y) : y.compareTo(x);
      }
      final byTotal = b.totalBrl.compareTo(a.totalBrl);
      return byTotal == 0 ? a.ticker.compareTo(b.ticker) : byTotal;
    });

    final count = CntFormat.plural(payers.length, 'pagador', 'pagadores');
    final amount = masked
        ? CntChartFrame.maskedAmount
        : AppFormatters.brl(total);
    final subtitle = payers.isEmpty
        ? '$year'
        : '$year  ·  $count  ·  $amount ${announced ? "a receber" : "recebidos"}';
    return LayoutBuilder(
      builder: (context, box) {
        final width =
            (box.maxWidth - 2 * context.cntDensity.cardPadding) /
            MediaQuery.textScalerOf(context).scale(1);
        final wide = width >= _table + (available.length - 3) * _yieldColumn;
        return CntSectionCard(
          title: 'Maiores pagadores',
          subtitle: subtitle,
          action: _controls(context, wide, width, available, order, increasing),
          child: payers.isEmpty
              ? CntEmptyState(
                  kind: assetClass == null
                      ? CntEmptyKind.unavailable
                      : CntEmptyKind.filtered,
                  size: CntStateSize.inline,
                  title:
                      'Nenhum provento ${announced ? "a receber" : "recebido"} em $year${assetClass == null ? "" : " para ${assetClass!.label}"}',
                  actionLabel: 'Ver todas as classes',
                  onAction: assetClass == null
                      ? null
                      : () => onClassChanged(null),
                )
              : CntPagedList<DividendPayerRank>(
                  items: payers,
                  filterKey:
                      '$year|${assetClass?.name}|$announced|${order.name}|$increasing',
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  header: wide
                      ? CntTableHeader(
                          inset: CntSpace.x2,
                          child: _header(context, available, order, increasing),
                        )
                      : null,
                  itemBuilder: (context, payer, index) {
                    final item = activity[payer.ticker] ?? _Activity();
                    return CntDataRow(
                      inset: wide ? CntSpace.x2 : 0,
                      divider: index < payers.length - 1,
                      onTap: () => onOpen(payer, item.events),
                      arrow: false,
                      child: _row(
                        context,
                        width,
                        index,
                        payer,
                        positions[payer.ticker],
                        share(payer),
                        top,
                        item,
                        wide,
                        available,
                      ),
                    );
                  },
                ),
        );
      },
    );
  }

  Widget _controls(
    BuildContext context,
    bool wide,
    double width,
    Set<PayerSort> available,
    PayerSort order,
    bool increasing,
  ) {
    final compact = width < _inline;
    final status = CntSegmentedTabs<bool>(
      expand: compact,
      items: const [
        (id: false, label: 'Recebido'),
        (id: true, label: 'A receber'),
      ],
      selected: announced,
      onChanged: onStatusChanged,
    );
    final classes = CntFilterMenu<AssetClass?>(
      active: assetClass != null,
      tooltip: 'Filtrar por classe',
      icon: LucideIcons.layers,
      options: {
        null: 'Todas as classes',
        for (final cls in AssetClass.values) cls: cls.label,
      },
      selected: assetClass,
      onSelected: onClassChanged,
      compact: compact,
    );
    if (wide) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        spacing: CntSpace.x4,
        children: [status, classes],
      );
    }
    final ordering = CntFilterMenu<PayerSort>(
      tooltip: 'Ordenar pagadores',
      icon: increasing ? LucideIcons.arrowUp : LucideIcons.arrowDown,
      options: {for (final key in available) key: key.label},
      selected: order,
      onSelected: onSort,
      compact: compact,
    );
    if (!compact) {
      return Wrap(
        spacing: CntSpace.x2,
        runSpacing: CntSpace.x2,
        children: [status, classes, ordering],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        status,
        const SizedBox(height: CntSpace.x2),
        if (width < _narrow)
          Wrap(
            spacing: CntSpace.x2,
            runSpacing: CntSpace.x2,
            children: [classes, ordering],
          )
        else
          Row(
            spacing: CntSpace.x2,
            children: [
              Expanded(flex: 3, child: classes),
              Expanded(flex: 2, child: ordering),
            ],
          ),
      ],
    );
  }

  Widget _columns({
    required Widget payer,
    required Widget months,
    required Widget date,
    Widget? dy,
    Widget? yoc,
    required Widget share,
    required Widget amount,
    Widget? trailing,
  }) {
    Widget cell(int flex, Widget value, {bool left = false}) => Expanded(
      flex: flex,
      child: Align(
        alignment: left ? Alignment.centerLeft : Alignment.centerRight,
        child: value,
      ),
    );
    return Row(
      spacing: CntSpace.x3,
      children: [
        cell(24, payer, left: true),
        cell(24, months, left: true),
        cell(20, date, left: true),
        if (dy != null) cell(12, dy),
        if (yoc != null) cell(12, yoc),
        cell(18, share),
        cell(20, amount),
        SizedBox(width: CntSize.iconSm, child: trailing),
      ],
    );
  }

  Widget _header(
    BuildContext context,
    Set<PayerSort> available,
    PayerSort order,
    bool increasing,
  ) {
    final style = CntTableHeader.style(context);
    Widget heading(PayerSort key) {
      final active = order == key;
      final months = key == PayerSort.meses;
      final description = switch (key) {
        PayerSort.meses => 'Meses com registros de janeiro a dezembro',
        PayerSort.dy => 'Dividend Yield dos últimos 12 meses',
        PayerSort.yoc => 'Yield on Cost dos últimos 12 meses',
        PayerSort.participacao => 'Parcela do total dos pagadores filtrados',
        PayerSort.valor =>
          'Total ${announced ? "a receber" : "recebido"} em $year',
      };
      return CntTooltip(
        message:
            '$description\nOrdenar do ${active && !increasing ? "menor para o maior" : "maior para o menor"}',
        child: CntSortHeading(
          label: months
              ? (announced ? 'Meses a receber' : 'Meses com renda')
              : key.label,
          term: key.term,
          active: active,
          ascending: increasing,
          right: !months,
          onPressed: () => onSort(key),
        ),
      );
    }

    return _columns(
      payer: Row(
        children: [
          SizedBox(
            width: _rank,
            child: Text('#', style: style),
          ),
          Text('Ativo', style: style),
        ],
      ),
      months: heading(PayerSort.meses),
      date: Text(
        announced ? 'Próximo pagamento' : 'Último pagamento',
        style: style,
      ),
      dy: available.contains(PayerSort.dy) ? heading(PayerSort.dy) : null,
      yoc: available.contains(PayerSort.yoc) ? heading(PayerSort.yoc) : null,
      share: heading(PayerSort.participacao),
      amount: heading(PayerSort.valor),
    );
  }

  /// Lugar do número de ordem.
  static const _rank = 28.0;

  Widget _row(
    BuildContext context,
    double width,
    int index,
    DividendPayerRank payer,
    PortfolioAssetEntity? asset,
    double? share,
    double top,
    _Activity item,
    bool wide,
    Set<PayerSort> available,
  ) {
    final c = context.cnt, t = context.cntText;
    final color = c.assetClassColor(payer.assetClass.label);
    final months = item.months;
    final events = item.events;
    final date = events.isEmpty
        ? CntFormat.missing
        : CntFormat.dateBr(announced ? events.last.date : events.first.date);
    final count = CntFormat.plural(events.length, 'registro', 'registros');
    final note = t.caption.copyWith(color: c.textSecondary);
    final identity = Row(
      children: [
        if (wide || width >= 380)
          SizedBox(
            width: _rank,
            child: Text('${index + 1}', style: note),
          ),
        Expanded(
          child: CntAssetCell(
            ticker: payer.ticker,
            name: payer.assetClass.label,
            accentColor: color,
          ),
        ),
      ],
    );
    final amount = CntAmount(payer.totalBrl, size: CntAmountSize.body);
    final chevron = CntIcon(
      LucideIcons.chevronRight,
      size: CntIconSize.sm,
      tone: CntTone.neutral,
    );
    String percent(double? value, {int decimals = 2}) => value == null
        ? CntFormat.missing
        : CntFormat.percent(value, decimals: decimals);
    final frequency = months.isEmpty
        ? CntFormat.missing
        : CntFormat.plural(months.length, 'mês', 'meses');
    final dy = percent(asset?.dy12m), yoc = percent(asset?.yoc12m);
    final weight = percent(share, decimals: 1);
    final strip = months.isEmpty
        ? null
        : CntMonthStrip(
            inline: true,
            paid: announced ? const {} : months.toSet(),
            expected: announced ? months.toSet() : const {},
            color: color,
          );
    if (wide) {
      return _columns(
        payer: identity,
        months: Row(
          spacing: CntSpace.x3,
          children: [
            if (strip != null)
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 160),
                  child: strip,
                ),
              ),
            Text(frequency, style: note),
          ],
        ),
        date: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(date, style: t.bodyStrong),
            if (events.isNotEmpty) Text(count, style: note),
          ],
        ),
        dy: available.contains(PayerSort.dy)
            ? Text(dy, style: t.bodyStrong)
            : null,
        yoc: available.contains(PayerSort.yoc)
            ? Text(yoc, style: t.bodyStrong)
            : null,
        share: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          spacing: CntSpace.x3,
          children: [
            if (share != null)
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 132),
                  child: CntProgress.weight(
                    payer.totalBrl,
                    max: top,
                    text: '$weight dos pagadores à vista',
                    color: color,
                    mini: true,
                  ),
                ),
              ),
            Text(weight, style: t.bodyStrong),
          ],
        ),
        amount: amount,
        trailing: chevron,
      );
    }
    final portion = Text('$weight do total', style: note);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x2,
      children: [
        Row(
          spacing: CntSpace.x2,
          children: [
            Expanded(child: identity),
            if (width >= 250)
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth:
                      width * .5 * MediaQuery.textScalerOf(context).scale(1),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [amount, portion],
                ),
              ),
            chevron,
          ],
        ),
        if (width < 250) ...[amount, portion],
        ?strip,
        Wrap(
          spacing: CntSpace.x3,
          runSpacing: CntSpace.x1,
          children: [
            Text(frequency, style: note),
            if (events.isNotEmpty)
              Text('${announced ? "Próximo" : "Último"} em $date', style: note),
            if (asset?.dy12m != null) Text('DY  $dy', style: note),
            if (asset?.yoc12m != null) Text('YoC  $yoc', style: note),
          ],
        ),
      ],
    );
  }
}
