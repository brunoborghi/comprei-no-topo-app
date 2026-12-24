import 'dart:async';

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
    required this.items,
    required this.payerOnly,
    required this.isUpcoming,
    required this.loading,
  });

  final List<PortfolioTransactionEntity> items;
  final bool payerOnly, loading;
  final bool Function(PortfolioTransactionEntity) isUpcoming;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final totals = <TransactionType, double>{};
    final counts = <TransactionType, int>{};
    var received = 0.0, expected = 0.0;
    var payments = 0, forecasts = 0;
    for (final tx in items) {
      totals[tx.type] = (totals[tx.type] ?? 0) + tx.totalBrl;
      counts[tx.type] = (counts[tx.type] ?? 0) + 1;
      if (tx.type.isIncome || tx.group == TransactionGroup.renda) {
        if (isUpcoming(tx)) {
          expected += tx.totalBrl;
          forecasts++;
        } else {
          received += tx.totalBrl;
          payments++;
        }
      }
    }

    String count(TransactionType type, String one, String many) =>
        statementCount(counts[type] ?? 0, one, many);
    Widget metric(
      String title,
      IconData icon,
      double amount,
      Widget caption, {
      bool featured = false,
    }) => CntMetric(
      label: title,
      loadingArea: SkeletonArea.ledger,
      icon: icon,
      tone: featured ? CntCardTone.featured : CntCardTone.standard,
      value: loading ? null : CntMaskedValue(AppFormatters.brl(amount)),
      caption: caption,
    );
    final metrics = [
      if (!payerOnly)
        metric(
          'Aportes − retiradas',
          LucideIcons.wallet,
          (totals[TransactionType.aporte] ?? 0) -
              (totals[TransactionType.retirada] ?? 0),
          Text(
            '${count(TransactionType.aporte, "aporte", "aportes")} · ${count(TransactionType.retirada, "retirada", "retiradas")}',
          ),
          featured: true,
        ),
      if (!payerOnly || payments > 0 || forecasts == 0)
        metric(
          'Proventos recebidos',
          LucideIcons.coins,
          received,
          forecasts == 0 || payerOnly
              ? Text(statementCount(payments, 'pagamento', 'pagamentos'))
              : Wrap(
                  spacing: 4,
                  children: [
                    CntMaskedValue(
                      AppFormatters.brl(expected),
                      style: CntMetric.captionStyle(context)
                          .copyWith(color: c.info),
                    ),
                    const Text('a receber'),
                  ],
                ),
          featured: payerOnly,
        ),
      if (payerOnly && forecasts > 0)
        metric(
          'Proventos previstos',
          LucideIcons.calendarClock,
          expected,
          Text(statementCount(forecasts, 'previsão', 'previsões')),
          featured: payments == 0,
        ),
      if (!payerOnly)
        for (final type in [TransactionType.compra, TransactionType.venda])
          metric(
            type == TransactionType.compra ? 'Compras' : 'Vendas',
            type == TransactionType.compra
                ? LucideIcons.arrowDownLeft
                : LucideIcons.arrowUpRight,
            totals[type] ?? 0,
            Text(count(type, 'operação', 'operações')),
          ),
    ];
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

class _StatementFiltersState extends State<StatementFilters> {
  Timer? _pending;

  void _submit() {
    _pending?.cancel();
    widget.onSearch(widget.controller.text.trim());
  }

  @override
  void dispose() {
    _pending?.cancel();
    super.dispose();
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
            _pending?.cancel();
            if (text.trim().isEmpty) {
              _submit();
            } else {
              _pending = Timer(const Duration(milliseconds: 300), _submit);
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
          tooltip: 'Grupo do lançamento',
          icon: LucideIcons.slidersHorizontal,
          selected: widget.group,
          active: widget.group != null,
          compact: compact,
          options: {
            null: compact ? 'Todos' : 'Todos os grupos',
            for (final item in TransactionGroup.values) item: item.label,
          },
          onSelected: (group) {
            if (_pending?.isActive == true) _submit();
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

enum _Order { date, amount }

class StatementList extends StatefulWidget {
  const StatementList({
    super.key,
    required this.items,
    required this.filterKey,
    required this.onOpen,
  });

  final List<PortfolioTransactionEntity> items;
  final String filterKey;
  final ValueChanged<PortfolioTransactionEntity> onOpen;

  @override
  State<StatementList> createState() => _StatementListState();
}

class _StatementListState extends State<StatementList> {
  _Order _order = _Order.date;
  bool _ascending = false;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final masked = context.watch<PrivacyCubit>().state;
    final order = masked ? _Order.date : _order;
    final ascending = _ascending && _order == order;
    // The ledger is already sorted newest first. Keep the cubit's list intact.
    final items = order == _Order.date
        ? ascending
              ? widget.items.reversed.toList()
              : widget.items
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
    final masked = context.watch<PrivacyCubit>().state;
    final ticker = tx.ticker?.trim() ?? '';
    final date = CntFormat.dateBr(tx.date);
    final status = statementStatus(tx.status);
    final color = switch (status.toLowerCase()) {
      'pago' || 'recebido' || 'confirmado' => c.positive,
      'anunciado' || 'a receber' || 'previsto' => c.info,
      'cancelado' || 'cancelada' => c.negative,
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
