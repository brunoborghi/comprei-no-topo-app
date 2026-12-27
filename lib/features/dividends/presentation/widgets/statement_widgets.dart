import '../../domain/services/dividend_ledger_service.dart';

import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:comprei_no_topo_app/core/widgets/visible_refresh.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

String statementStatus(String status) {
  final trimmed = status.trim();
  return trimmed.toLowerCase() == 'a receber' ? 'A receber' : trimmed;
}

String statementCount(int count, String singular, String plural) =>
    '${CntFormat.decimal(count.toDouble(), decimals: 0)} ${count == 1 ? singular : plural}';

class StatementSummary extends StatelessWidget {
  const StatementSummary({
    super.key,
    required this.summary,
    required this.payerOnly,
    required this.loading,
  });
  final StatementTotals summary;
  final bool payerOnly, loading;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final StatementTotals(
      :totals,
      :counts,
      :received,
      :expected,
      :payments,
      :forecasts,
      :settled,
    ) = summary;
    String count(TransactionType type, String one, String many) =>
        statementCount(counts[type] ?? 0, one, many);
    Widget metric(String title, IconData icon, double amount, Widget caption) =>
        CntMetric(
          label: title,
          loadingArea: SkeletonArea.ledger,
          icon: icon,
          value: loading ? null : CntMaskedValue(AppFormatters.brl(amount)),
          caption: caption,
        );
    final metrics = [
      if (loading ||
          (!payerOnly &&
              (counts[TransactionType.aporte] ?? 0) +
                      (counts[TransactionType.retirada] ?? 0) >
                  0))
        metric(
          'Aportes − retiradas',
          LucideIcons.wallet,
          (totals[TransactionType.aporte] ?? 0) -
              (totals[TransactionType.retirada] ?? 0),
          Text(
            '${count(TransactionType.aporte, "aporte", "aportes")} · ${count(TransactionType.retirada, "retirada", "retiradas")}',
          ),
        ),
      if (loading || payments > 0)
        metric(
          'Proventos recebidos',
          LucideIcons.coins,
          received,
          Text(statementCount(payments, 'pagamento', 'pagamentos')),
        ),
      // The list groups the forecasts. They only lead when nothing else exists.
      if (forecasts > 0 && (payerOnly || settled.isEmpty))
        metric(
          'Proventos previstos',
          LucideIcons.calendarClock,
          expected,
          Text(statementCount(forecasts, 'previsão', 'previsões')),
        ),
      for (final type in [TransactionType.compra, TransactionType.venda])
        if (loading || (!payerOnly && (counts[type] ?? 0) > 0))
          metric(
            type == TransactionType.compra ? 'Compras' : 'Vendas',
            type == TransactionType.compra
                ? LucideIcons.arrowDownLeft
                : LucideIcons.arrowUpRight,
            totals[type] ?? 0,
            Text(count(type, 'operação', 'operações')),
          ),
    ];
    if (metrics.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        if (width < 760) {
          return CntMetricGrid(
            minWidth: width < 600 ? 134 : 170,
            children: metrics,
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (index, child) in metrics.indexed) ...[
              if (index > 0)
                Container(
                  width: 1,
                  height: 64,
                  color: c.borderSubtle,
                  margin: const EdgeInsets.symmetric(
                    vertical: 11,
                    horizontal: 16,
                  ),
                ),
              Expanded(child: child),
            ],
          ],
        );
      },
    );
  }
}

class StatementFilters extends StatefulWidget {
  const StatementFilters({
    super.key,
    required this.controller,
    required this.group,
    required this.onGroup,
    required this.onSearch,
  });

  final TextEditingController controller;
  final TransactionGroup? group;
  final ValueChanged<TransactionGroup?> onGroup;
  final ValueChanged<String> onSearch;

  @override
  State<StatementFilters> createState() => _StatementFiltersState();
}

class _StatementFiltersState extends VisibleFilterState<StatementFilters> {
  void _submit() {
    cancelFilter();
    widget.onSearch(widget.controller.text.trim());
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
      final compact = width < 520;
      final field = ValueListenableBuilder(
        valueListenable: widget.controller,
        builder: (context, value, _) => TextField(
          controller: widget.controller,
          scrollPadding: const EdgeInsets.only(bottom: 20),
          textInputAction: TextInputAction.search,
          style: context.cntText.body,
          onSubmitted: (_) => _submit(),
          onChanged: (text) {
            cancelFilter();
            if (text.trim().isEmpty) {
              _submit();
            } else {
              debounceFilter(const Duration(milliseconds: 300), _submit);
            }
          },
          decoration: cntSearchDecoration(
            context,
            hintText: compact
                ? 'Buscar no extrato'
                : 'Ticker, tipo, classe ou observação',
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Limpar busca',
                    onPressed: () {
                      widget.controller.clear();
                      _submit();
                    },
                    icon: const Icon(LucideIcons.x, size: 18),
                  ),
          ),
        ),
      );
      final groups = ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: CntFilterMenu<TransactionGroup?>(
          tooltip: 'Grupo da movimentação',
          icon: LucideIcons.slidersHorizontal,
          selected: widget.group,
          active: widget.group != null,
          compact: compact,
          options: {
            null: compact ? 'Todos' : 'Todos os grupos',
            for (final item in TransactionGroup.values) item: item.label,
          },
          onSelected: (group) {
            if (filterPending) _submit();
            widget.onGroup(group);
          },
        ),
      );
      if (width < 275 ||
          (width < 410 && (widget.group?.label.length ?? 0) > 6)) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [field, groups],
        );
      }
      return Row(
        spacing: 8,
        children: [
          Expanded(child: field),
          groups,
        ],
      );
    },
  );
}

/// Announced income, folded above what already happened.
class StatementForecasts extends StatefulWidget {
  const StatementForecasts({
    super.key,
    required this.summary,
    required this.filterKey,
    required this.onOpen,
  });

  final StatementTotals summary;
  final String filterKey;
  final ValueChanged<PortfolioTransactionEntity> onOpen;

  @override
  State<StatementForecasts> createState() => _StatementForecastsState();
}

class _StatementForecastsState extends State<StatementForecasts> {
  bool? _choice;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText, c = context.cnt;
    final StatementTotals(:upcoming, :settled, :expected, :forecasts) =
        widget.summary;
    // With nothing else to show, a folded group would look like an empty page.
    final open = _choice ?? settled.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: open,
          child: CntDataRow(
            onTap: () => setState(() => _choice = !open),
            inset: 6,
            divider: !open,
            child: Row(
              spacing: 10,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text('Previstos', style: t.bodySemiBold),
                      Text(
                        statementCount(forecasts, 'pagamento', 'pagamentos'),
                        style: t.label,
                      ),
                    ],
                  ),
                ),
                CntMaskedValue(
                  AppFormatters.brl(expected),
                  placeholder: 'R\$ •••',
                  style: t.tableValue.copyWith(color: c.textPrimary),
                ),
                Icon(
                  open ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                  size: 16,
                  color: c.textSecondary,
                ),
              ],
            ),
          ),
        ),
        if (open)
          StatementList(
            items: upcoming,
            filterKey: '${widget.filterKey}|previstos',
            soonestFirst: true,
            onOpen: widget.onOpen,
          ),
      ],
    );
  }
}

enum _Order { date, amount }

class StatementList extends StatefulWidget {
  const StatementList({
    super.key,
    required this.items,
    required this.filterKey,
    required this.onOpen,
    this.soonestFirst = false,
  });

  /// Matches the order of [items]. The default is newest first.
  final bool soonestFirst;
  final List<PortfolioTransactionEntity> items;
  final String filterKey;
  final ValueChanged<PortfolioTransactionEntity> onOpen;

  @override
  State<StatementList> createState() => _StatementListState();
}

class _StatementListState extends State<StatementList> {
  _Order _order = _Order.date;
  late bool _ascending = widget.soonestFirst;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final masked = context.select((PrivacyCubit c) => c.state);
    final order = masked ? _Order.date : _order;
    final ascending = _ascending && _order == order;
    final items = order == _Order.date
        ? ascending == widget.soonestFirst
              ? widget.items
              : widget.items.reversed.toList()
        : (widget.items.toList()..sort((a, b) {
            final byAmount = a.totalBrl.compareTo(b.totalBrl);
            if (byAmount == 0) return b.date.compareTo(a.date);
            return ascending ? byAmount : -byAmount;
          }));
    Widget heading(_Order field, String label) {
      if (field == _Order.amount && masked) {
        return Text(
          label,
          style: CntTableHeader.style(context),
          textAlign: TextAlign.end,
        );
      }
      return CntSortHeading(
        label: label,
        right: field == _Order.amount,
        active: field == order,
        ascending: ascending,
        onPressed: () => setState(() {
          _ascending = order == field && !ascending;
          _order = field;
        }),
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        final wide = width >= 800;
        final date = heading(_Order.date, 'Data');
        final amount = heading(_Order.amount, 'Valor');
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: DefaultTextStyle(
                style: CntTableHeader.style(context),
                child: wide
                    ? _columns(
                        date,
                        const Text('Ativo'),
                        const Text('Movimentação'),
                        const Text('Grupo'),
                        const Text('Situação'),
                        amount,
                      )
                    : Row(
                        children: [
                          Expanded(child: date),
                          Expanded(child: amount),
                        ],
                      ),
              ),
            ),
            Divider(height: 1, color: c.borderSubtle),
            CntPagedList<PortfolioTransactionEntity>(
              items: items,
              filterKey: '${widget.filterKey}|$order|$ascending',
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, tx, index) => CntDataRow(
                onTap: () => widget.onOpen(tx),
                inset: 6,
                divider: index < items.length - 1,
                child: StatementRecord(tx: tx, wide: wide),
              ),
            ),
          ],
        );
      },
    );
  }
}

Widget _columns(
  Widget date,
  Widget asset,
  Widget type,
  Widget group,
  Widget status,
  Widget amount, {
  Widget? trailing,
}) => Row(
  spacing: 12,
  children: [
    Expanded(flex: 14, child: date),
    Expanded(flex: 20, child: asset),
    Expanded(flex: 23, child: type),
    Expanded(flex: 17, child: group),
    Expanded(flex: 15, child: status),
    Expanded(flex: 19, child: amount),
    SizedBox(width: 16, child: trailing),
  ],
);

class StatementRecord extends StatelessWidget {
  const StatementRecord({super.key, required this.tx, this.wide = false});

  final PortfolioTransactionEntity tx;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final masked = context.select((PrivacyCubit c) => c.state);
    final ticker = tx.ticker?.trim() ?? '';
    final date = CntFormat.dateBr(tx.date);
    final status = statementStatus(tx.status);
    final color = switch (status.toLowerCase()) {
      'cancelado' || 'cancelada' => c.warning,
      _ => c.textSecondary,
    };
    final note = tx.notes.trim();
    final showNote =
        !masked &&
        note.isNotEmpty &&
        ![
          tx.type.label,
          tx.group.label,
          ticker,
          status,
        ].any((value) => value.toLowerCase() == note.toLowerCase());
    final logo = ticker.isNotEmpty
        ? CntAssetMonogram(
            ticker: ticker,
            size: 32,
            accentColor: c.assetClassColor(tx.assetClass.label),
          )
        : Icon(LucideIcons.arrowDownUp, color: c.textSecondary, size: 18);
    final amount = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerRight,
      child: CntMaskedValue(
        AppFormatters.brl(tx.totalBrl),
        placeholder: 'R\$ •••',
        style: t.tableValue.copyWith(
          color: !masked && tx.totalBrl < 0 ? c.negative : c.textPrimary,
        ),
      ),
    );
    final statusLabel = Text(
      status.isEmpty ? '—' : status,
      style: t.labelSemiBold.copyWith(color: color),
    );
    final observation = Tooltip(
      message: note,
      child: Text(
        note,
        style: t.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
    if (wide) {
      return _columns(
        Text(date, style: t.label.copyWith(color: c.textPrimary)),
        Row(
          spacing: 10,
          children: [
            SizedBox(width: 32, child: logo),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ticker.isEmpty ? '—' : ticker,
                    style: t.tableValue,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (ticker.isNotEmpty)
                    Text(tx.assetClass.label, style: t.micro),
                ],
              ),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tx.type.label, style: t.tableValue),
            if (showNote) observation,
          ],
        ),
        Text(tx.group.label, style: t.label),
        Row(
          spacing: 7,
          children: [
            if (status.isNotEmpty)
              CircleAvatar(radius: 3, backgroundColor: color),
            Flexible(child: statusLabel),
          ],
        ),
        Align(alignment: Alignment.centerRight, child: amount),
        trailing: Icon(
          LucideIcons.chevronRight,
          size: 15,
          color: c.textSecondary,
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        final identity = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  ticker.isEmpty ? tx.type.label : ticker,
                  style: t.tableValue,
                ),
                if (ticker.isNotEmpty) Text(tx.type.label, style: t.label),
              ],
            ),
            Text('$date · ${tx.group.label}', style: t.label),
          ],
        );
        final figures = Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [amount, if (status.isNotEmpty) statusLabel],
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            if (width < 235) ...[
              identity,
              figures,
            ] else
              Row(
                spacing: 10,
                children: [
                  if (width >= 315) SizedBox(width: 32, child: logo),
                  Expanded(flex: 3, child: identity),
                  Flexible(
                    flex: 2,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: figures,
                    ),
                  ),
                ],
              ),
            if (showNote) observation,
          ],
        );
      },
    );
  }
}
