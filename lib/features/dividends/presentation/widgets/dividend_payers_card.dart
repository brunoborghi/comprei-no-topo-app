import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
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
  dy('Rend. 12m'),
  yoc('Sobre o custo');

  const PayerSort(this.label);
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
        embedded: true,
        title: 'Quem mais pagou',
        loadingPlaceholder: CntBone(1, 186),
        child: SizedBox.shrink(),
      );
    }
    final t = context.cntText;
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
    final amount = masked ? 'R\$ •••' : AppFormatters.brl(total);
    final subtitle = payers.isEmpty
        ? '$year'
        : '$year  ·  $count  ·  $amount ${announced ? "anunciados" : "recebidos"}';
    return CntSectionCard(
      embedded: true,
      child: LayoutBuilder(
        builder: (context, box) {
          final width =
              box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
          final wide = width >= 800 + (available.length - 3) * 92;
          final title = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Quem mais pagou', style: t.sectionTitle),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: t.label.copyWith(fontFeatures: CntTheme.tabular),
              ),
            ],
          );
          final controls = _controls(
            context,
            wide,
            width,
            available,
            order,
            increasing,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (wide)
                Row(
                  spacing: 12,
                  children: [
                    Expanded(child: title),
                    controls,
                  ],
                )
              else ...[
                title,
                const SizedBox(height: 12),
                controls,
              ],
              const SizedBox(height: 12),
              if (payers.isEmpty)
                Wrap(
                  spacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Nenhum provento ${announced ? "anunciado" : "recebido"} encontrado em $year${assetClass == null ? "" : " para ${assetClass!.label}"}.',
                      style: t.label,
                    ),
                    if (assetClass != null)
                      TextButton(
                        onPressed: () => onClassChanged(null),
                        child: const Text('Ver todas as classes'),
                      ),
                  ],
                )
              else ...[
                if (wide)
                  CntTableHeader(
                    inset: 8,
                    child: _header(context, available, order, increasing),
                  ),
                CntPagedList<DividendPayerRank>(
                  items: payers,
                  filterKey:
                      '$year|${assetClass?.name}|$announced|${order.name}|$increasing',
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, payer, index) {
                    final item = activity[payer.ticker] ?? _Activity();
                    return CntDataRow(
                      index: wide ? index : null,
                      inset: wide ? 8 : 0,
                      onTap: () => onOpen(payer, item.events),
                      child: _row(
                        context,
                        width,
                        index,
                        payer,
                        positions[payer.ticker],
                        share(payer),
                        item,
                        masked,
                        wide,
                        available,
                      ),
                    );
                  },
                ),
              ],
            ],
          );
        },
      ),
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
    final compact = width < 540;
    final status = CntSegmentedTabs<bool>(
      expand: compact,
      items: const [
        (id: false, label: 'Recebido'),
        (id: true, label: 'Anunciado'),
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
        spacing: 16,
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
        spacing: 8,
        runSpacing: 8,
        children: [status, classes, ordering],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        status,
        const SizedBox(height: 8),
        if (width < 248)
          Wrap(spacing: 8, runSpacing: 8, children: [classes, ordering])
        else
          Row(
            spacing: 8,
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
    required Widget trailing,
  }) {
    Widget cell(int flex, Widget value, {bool left = false}) => Expanded(
      flex: flex,
      child: Align(
        alignment: left ? Alignment.centerLeft : Alignment.centerRight,
        child: value,
      ),
    );
    return Row(
      spacing: 12,
      children: [
        cell(24, payer, left: true),
        cell(24, months, left: true),
        cell(20, date, left: true),
        if (dy != null) cell(12, dy),
        if (yoc != null) cell(12, yoc),
        cell(18, share),
        cell(20, amount),
        trailing,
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
        PayerSort.dy => 'Dividend yield dos últimos 12 meses',
        PayerSort.yoc =>
          'Rendimento sobre o custo da posição nos últimos 12 meses',
        PayerSort.participacao => 'Parcela do total dos pagadores filtrados',
        PayerSort.valor =>
          'Total ${announced ? "anunciado" : "recebido"} em $year',
      };
      return Tooltip(
        message:
            '$description\nOrdenar do ${active && !increasing ? "menor para o maior" : "maior para o menor"}',
        child: CntSortHeading(
          label: months
              ? (announced ? 'Meses previstos' : 'Meses com renda')
              : key.label,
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
          SizedBox(width: 34, child: Text('#', style: style)),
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
      trailing: const SizedBox(width: 16),
    );
  }

  Widget _row(
    BuildContext context,
    double width,
    int index,
    DividendPayerRank payer,
    PortfolioAssetEntity? asset,
    double? share,
    _Activity item,
    bool masked,
    bool wide,
    Set<PayerSort> available,
  ) {
    final c = context.cnt, t = context.cntText;
    final color = c.assetClassColor(payer.assetClass.label);
    final months = item.months;
    final events = item.events;
    final date = masked
        ? '•••'
        : events.isEmpty
        ? '—'
        : CntFormat.dateBr(announced ? events.last.date : events.first.date);
    final count = CntFormat.plural(events.length, 'registro', 'registros');
    final style = t.tableValue.copyWith(
      fontSize: 14,
      fontWeight: FontWeight.w500,
    );
    final identity = Row(
      children: [
        if (wide || width >= 380)
          SizedBox(width: 34, child: Text('${index + 1}', style: t.micro)),
        if (width >= 250) ...[
          CntAssetMonogram(ticker: payer.ticker, accentColor: color, size: 34),
          const SizedBox(width: 10),
        ],
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(payer.ticker, style: t.labelSemiBold.copyWith(fontSize: 14)),
              Text(payer.assetClass.label, style: t.micro),
            ],
          ),
        ),
      ],
    );
    final amount = CntMaskedValue(
      AppFormatters.brl(payer.totalBrl),
      placeholder: 'R\$ •••',
      style: t.tableValue.copyWith(color: announced ? c.accent : c.positive),
      maxLines: null,
    );
    final chevron = Icon(
      LucideIcons.chevronRight,
      color: c.textSecondary,
      size: 16,
    );
    String percent(double? value, {int decimals = 2}) => masked
        ? '•••'
        : value == null
        ? '—'
        : CntFormat.percent(value, decimals: decimals);
    final frequency = masked
        ? '•••'
        : months.isEmpty
        ? '—'
        : CntFormat.plural(months.length, 'mês', 'meses');
    final dy = percent(asset?.dy12m), yoc = percent(asset?.yoc12m);
    final weight = percent(share, decimals: 1);
    if (wide) {
      return _columns(
        payer: identity,
        months: Row(
          spacing: 10,
          children: [
            if (!masked && months.isNotEmpty)
              Flexible(child: _calendar(context, months, color)),
            Text(frequency, style: t.micro),
          ],
        ),
        date: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(date, style: style),
            if (!masked && events.isNotEmpty) Text(count, style: t.micro),
          ],
        ),
        dy: available.contains(PayerSort.dy) ? Text(dy, style: style) : null,
        yoc: available.contains(PayerSort.yoc) ? Text(yoc, style: style) : null,
        share: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          spacing: 10,
          children: [
            if (!masked && share != null)
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 132),
                  child: ClipRRect(
                    borderRadius: CntRadius.controls,
                    child: LinearProgressIndicator(
                      minHeight: 5,
                      value: (share / 100).clamp(0.0, 1.0),
                      color: color,
                      backgroundColor: color.withValues(alpha: .10),
                    ),
                  ),
                ),
              ),
            Text(weight, style: style),
          ],
        ),
        amount: amount,
        trailing: chevron,
      );
    }
    final totals = Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        amount,
        Text('$weight do total', style: t.micro),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (width < 250) ...[
          Row(
            children: [
              Expanded(child: identity),
              chevron,
            ],
          ),
          const SizedBox(height: 6),
          amount,
          Text('$weight do total', style: t.micro),
        ] else
          Row(
            spacing: 8,
            children: [
              Expanded(child: identity),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth:
                      width * .50 * MediaQuery.textScalerOf(context).scale(1),
                ),
                child: totals,
              ),
              chevron,
            ],
          ),
        if (!masked) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 5,
                children: [
                  Icon(LucideIcons.calendarDays, color: color, size: 14),
                  Text(frequency, style: t.micro),
                ],
              ),
              if (events.isNotEmpty)
                Text(
                  '${announced ? "Próximo" : "Último"} em $date',
                  style: t.micro,
                ),
              if (asset?.dy12m != null) Text('Rend. 12m  $dy', style: t.micro),
              if (asset?.yoc12m != null)
                Text('Sobre o custo  $yoc', style: t.micro),
            ],
          ),
        ],
      ],
    );
  }

  Widget _calendar(BuildContext context, List<int> months, Color color) {
    const names = [
      'Jan',
      'Fev',
      'Mar',
      'Abr',
      'Mai',
      'Jun',
      'Jul',
      'Ago',
      'Set',
      'Out',
      'Nov',
      'Dez',
    ];
    final label = months.map((m) => names[m - 1]).join(', ');
    return Tooltip(
      message: '$year · $label',
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 130),
        child: Row(
          spacing: 3,
          children: [
            for (var m = 1; m <= 12; m++)
              Expanded(
                child: Container(
                  height: 14,
                  decoration: BoxDecoration(
                    color: months.contains(m)
                        ? color
                        : context.cnt.borderSubtle,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
