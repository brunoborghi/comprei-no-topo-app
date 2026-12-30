import '../../domain/services/dividend_ledger_service.dart';

import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_disclosure.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/page_size_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:comprei_no_topo_app/core/widgets/visible_refresh.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// O que ainda não foi pago tem um nome só, como quer que tenha sido gravado.
String statementStatus(String status) {
  final trimmed = status.trim();
  return switch (trimmed.toLowerCase()) {
    'a receber' || 'previsto' || 'anunciado' => 'A receber',
    _ => trimmed,
  };
}

/// Mesmo limite que `CntFilterBar` dá ao campo de busca.
Widget statementSearchBox(BuildContext context, Widget field) => ConstrainedBox(
  constraints: BoxConstraints(
    maxWidth: MediaQuery.textScalerOf(context).scale(460),
  ),
  child: field,
);

/// Até seis casas, sem os zeros do fim.
Widget statementQuantity(double value, {TextStyle? style}) => CntMaskedValue(
  CntFormat.decimal(
    value,
    decimals: 6,
  ).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r',$'), ''),
  placeholder: '•••••',
  style: style,
);

/// Casas que o valor unitário usa, de duas a seis.
int _unitDecimals(double value) => CntFormat.decimal(
  value,
  decimals: 6,
).split(',').last.replaceFirst(RegExp(r'0{1,4}$'), '').length;

/// [decimals] alinha uma coluna. Sem ele, valem as casas do próprio valor.
CntAmount statementUnitPrice(
  PortfolioTransactionEntity tx, {
  int? decimals,
  CntAmountSize? size,
}) => CntAmount(
  tx.unitPrice,
  currency: tx.currency == CurrencyCode.usd ? CntCurrency.usd : CntCurrency.brl,
  decimals: decimals ?? _unitDecimals(tx.unitPrice ?? 0),
  size: size,
);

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
    Widget metric(String title, double amount, String caption) => CntMetric(
      label: title,
      loadingArea: SkeletonArea.ledger,
      value: loading ? null : CntAmount(amount),
      caption: Text(caption),
    );
    final metrics = [
      if (loading ||
          (!payerOnly &&
              (counts[TransactionType.aporte] ?? 0) +
                      (counts[TransactionType.retirada] ?? 0) >
                  0))
        metric(
          'Aportes − retiradas',
          (totals[TransactionType.aporte] ?? 0) -
              (totals[TransactionType.retirada] ?? 0),
          '${count(TransactionType.aporte, "aporte", "aportes")} · ${count(TransactionType.retirada, "retirada", "retiradas")}',
        ),
      if (loading || payments > 0)
        metric(
          'Proventos recebidos',
          received,
          statementCount(payments, 'pagamento', 'pagamentos'),
        ),
      // The list groups the forecasts. They only lead when nothing else exists.
      if (forecasts > 0 && (payerOnly || settled.isEmpty))
        metric(
          'Proventos a receber',
          expected,
          statementCount(forecasts, 'pagamento', 'pagamentos'),
        ),
      for (final type in [TransactionType.compra, TransactionType.venda])
        if (loading || (!payerOnly && (counts[type] ?? 0) > 0))
          metric(
            type == TransactionType.compra ? 'Compras' : 'Vendas',
            totals[type] ?? 0,
            count(type, 'operação', 'operações'),
          ),
    ];
    return CntStatStrip(
      minItemWidth: 150,
      maxItemWidth: CntStatStrip.itemMax,
      children: metrics,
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

  /// Larguras do texto curto e das duas linhas, sem e com grupo de nome longo.
  static const _short = 520.0, _stacked = 275.0, _stackedLong = 410.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
      final compact = width < _short;
      final field = CntSearchField(
        controller: widget.controller,
        hint: compact
            ? 'Buscar no extrato'
            : 'Ticker, tipo, classe ou observação',
        onSubmitted: (_) => _submit(),
        onChanged: (text) {
          cancelFilter();
          if (text.trim().isEmpty) {
            _submit();
          } else {
            debounceFilter(CntMotion.debounce, _submit);
          }
        },
      );
      final groups = CntFilterMenu<TransactionGroup?>(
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
      );
      if (width < _stacked ||
          (width < _stackedLong && (widget.group?.label.length ?? 0) > 6)) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x2,
          children: [field, groups],
        );
      }
      return Row(
        spacing: CntSpace.x2,
        children: [
          Flexible(child: statementSearchBox(context, field)),
          groups,
        ],
      );
    },
  );
}

/// O que falta receber, recolhido perto do que já aconteceu.
class StatementForecasts extends StatelessWidget {
  const StatementForecasts({
    super.key,
    required this.summary,
    required this.filterKey,
    required this.onOpen,
    this.expanded = false,
  });

  /// Já aberto quando montado: alguém pediu esta seção.
  final bool expanded;
  final StatementTotals summary;
  final String filterKey;
  final ValueChanged<PortfolioTransactionEntity> onOpen;

  @override
  Widget build(BuildContext context) => CntSectionCard(
    child: CntDisclosure(
      heading: true,
      title: 'A receber',
      subtitle: statementCount(summary.forecasts, 'pagamento', 'pagamentos'),
      summary: CntAmount(summary.expected, size: CntAmountSize.body),
      // Sem mais nada na tela, recolhido pareceria uma página vazia.
      initiallyExpanded: expanded || summary.settled.isEmpty,
      child: StatementList(
        items: summary.upcoming,
        filterKey: '$filterKey|previstos',
        soonestFirst: true,
        onOpen: onOpen,
      ),
    ),
  );
}

enum _Order { date, amount }

class StatementList extends StatefulWidget {
  const StatementList({
    super.key,
    required this.items,
    required this.filterKey,
    required this.onOpen,
    this.soonestFirst = false,
    this.footer,
  });

  /// A ordem em que [items] chega. Padrão: do mais novo ao mais antigo.
  final bool soonestFirst;
  final List<PortfolioTransactionEntity> items;
  final String filterKey;
  final ValueChanged<PortfolioTransactionEntity> onOpen;

  /// Linha de total, só quando todos os registros somam a mesma coisa.
  final Widget? footer;

  @override
  State<StatementList> createState() => _StatementListState();
}

class _StatementListState extends State<StatementList> {
  _Order _order = _Order.date;
  late bool _ascending = widget.soonestFirst;
  late Map<String, StatementTotals> _months = _byMonth();
  late int _decimals = _columnDecimals();

  /// Área da tabela e a das colunas de quantidade, valor unitário e observação.
  static const _table = 800.0, _full = 1280.0;

  int _columnDecimals() => widget.items.fold(
    2,
    (most, tx) => math.max(most, _unitDecimals(tx.unitPrice ?? 0)),
  );

  static String _month(PortfolioTransactionEntity tx) =>
      tx.date.length < 7 ? tx.date : tx.date.substring(0, 7);

  /// O mês inteiro, e não só a parte dele que está na página.
  Map<String, StatementTotals> _byMonth() {
    final groups = <String, List<PortfolioTransactionEntity>>{};
    for (final tx in widget.items) {
      (groups[_month(tx)] ??= []).add(tx);
    }
    final today = DateTime.now();
    return {
      for (final MapEntry(:key, :value) in groups.entries)
        key: StatementTotals.calculate(value, today),
    };
  }

  @override
  void didUpdateWidget(StatementList old) {
    super.didUpdateWidget(old);
    if (!identical(old.items, widget.items)) {
      _months = _byMonth();
      _decimals = _columnDecimals();
    }
  }

  @override
  Widget build(BuildContext context) {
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
        return Text(label, textAlign: TextAlign.end);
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

    final paged = MediaQuery.sizeOf(context).width >= CntBreakpoint.tablet.min;
    final pageSize = watchPageSize(context);
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        final wide = width >= _table, full = width >= _full;
        final date = heading(_Order.date, 'Data');
        final amount = heading(_Order.amount, 'Valor');
        final header = CntTableHeader(
          arrow: !wide,
          child: wide
              ? _columns(
                  date,
                  const Text('Ativo'),
                  const Text('Movimentação'),
                  const Text('Grupo'),
                  const Text('Situação'),
                  amount,
                  extra: full
                      ? (
                          note: const Text('Observação'),
                          quantity: const Text('Quantidade'),
                          unit: const Text('Valor unitário'),
                        )
                      : null,
                )
              : Row(
                  children: [
                    Expanded(child: date),
                    Expanded(child: amount),
                  ],
                ),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Abaixo de 768 px, a lista paginada não mostra o cabeçalho.
            if (!paged) header,
            CntPagedList<PortfolioTransactionEntity>(
              items: items,
              filterKey: '${widget.filterKey}|$order|$ascending',
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              header: paged ? header : null,
              footer: widget.footer,
              itemBuilder: (context, tx, index) {
                final row = CntDataRow(
                  onTap: () => widget.onOpen(tx),
                  arrow: !wide,
                  divider: index < items.length - 1,
                  child: StatementRecord(
                    tx: tx,
                    wide: wide,
                    unitDecimals: full ? _decimals : null,
                  ),
                );
                final starts =
                    order == _Order.date &&
                    (index == 0 ||
                        (paged && index % pageSize == 0) ||
                        _month(items[index - 1]) != _month(tx));
                return starts
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _MonthHeading(
                            _month(tx),
                            _months[_month(tx)],
                            wide: wide,
                          ),
                          row,
                        ],
                      )
                    : row;
              },
            ),
          ],
        );
      },
    );
  }
}

/// Começo de um mês, com quantos registros ele tem e a soma dos proventos.
/// Compras, vendas e aportes não se somam entre si.
class _MonthHeading extends StatelessWidget {
  const _MonthHeading(this.month, this.totals, {required this.wide});

  /// O subtotal fica sob o valor das linhas, antes da seta.
  final bool wide;
  final String month;
  final StatementTotals? totals;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText, c = context.cnt;
    final note = t.caption.copyWith(color: c.textSecondary);
    final data = totals;
    final count = data == null ? 0 : data.settled.length + data.upcoming.length;
    final income = data == null || data.payments + data.forecasts == 0
        ? null
        : data.payments > 0
        ? data.received
        : data.expected;
    return Padding(
      padding: const EdgeInsets.only(top: CntSpace.x4, bottom: CntSpace.x1),
      child: Row(
        spacing: CntSpace.x3,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text.rich(
                TextSpan(
                  text: CntFormat.monthKey(month),
                  style: t.labelStrong,
                  children: [
                    TextSpan(
                      text:
                          ' · ${statementCount(count, 'registro', 'registros')}',
                      style: note,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (income != null)
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: CntSpace.x1_5,
                children: [
                  Text('Proventos', style: note),
                  Flexible(
                    child: CntAmount(income, size: CntAmountSize.caption),
                  ),
                ],
              ),
            ),
          SizedBox(
            width: wide ? CntSize.iconSm : CntDataRow.arrowWidth - CntSpace.x3,
          ),
        ],
      ),
    );
  }
}

/// Total de [totals] quando há um só tipo de registro, ou só proventos. Nos
/// outros casos a soma misturaria entradas e saídas.
Widget? statementTotal(StatementTotals totals) {
  final settled = totals.settled;
  if (settled.length < 2) return null;
  final type = settled.first.type;
  final (label, amount) = totals.payments == settled.length
      ? ('Total recebido', totals.received)
      : settled.every((tx) => tx.type == type)
      ? ('Total · ${type.label}', totals.totals[type] ?? 0.0)
      : (null, 0.0);
  return label == null
      ? null
      : Padding(
          padding: const EdgeInsets.symmetric(vertical: CntSpace.x3),
          child: CntKeyValue(
            label: label,
            kind: CntKeyValueKind.emphasis,
            value: CntAmount(amount),
          ),
        );
}

typedef _Extra = ({Widget note, Widget quantity, Widget unit});

Widget _columns(
  Widget date,
  Widget asset,
  Widget type,
  Widget group,
  Widget status,
  Widget amount, {
  _Extra? extra,
  Widget? trailing,
}) => Row(
  spacing: CntSpace.x3,
  children: [
    Expanded(flex: 14, child: date),
    Expanded(flex: 20, child: asset),
    Expanded(flex: 23, child: type),
    Expanded(flex: 17, child: group),
    Expanded(flex: 15, child: status),
    if (extra != null) ...[
      Expanded(flex: 24, child: extra.note),
      for (final cell in [extra.quantity, extra.unit])
        Expanded(
          flex: 17,
          child: Align(alignment: Alignment.centerRight, child: cell),
        ),
    ],
    Expanded(
      flex: 19,
      child: Align(alignment: Alignment.centerRight, child: amount),
    ),
    SizedBox(width: CntSize.iconSm, child: trailing),
  ],
);

CntBadge _statusBadge(String status) => switch (status.toLowerCase()) {
  'cancelado' || 'cancelada' => CntBadge(status, tone: CntTone.warning),
  'confirmado' ||
  'confirmada' ||
  'pago' ||
  'paga' ||
  'recebido' => CntBadge.status(CntStatus.confirmed, label: status),
  'a receber' ||
  'previsto' ||
  'anunciado' => CntBadge.status(CntStatus.expected, label: status),
  _ => CntBadge(status, variant: CntBadgeVariant.dot),
};

class StatementRecord extends StatelessWidget {
  const StatementRecord({
    super.key,
    required this.tx,
    this.wide = false,
    this.unitDecimals,
  });

  /// Com ele, a linha larga ganha observação, quantidade e valor unitário.
  final int? unitDecimals;

  final PortfolioTransactionEntity tx;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final masked = context.select((PrivacyCubit c) => c.state);
    final ticker = tx.ticker?.trim() ?? '';
    final date = CntFormat.dateBr(tx.date);
    final status = statementStatus(tx.status);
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
    final caption = t.caption.copyWith(color: c.textSecondary);
    final amount = CntAmount(
      tx.totalBrl,
      size: CntAmountSize.body,
      tone: tx.totalBrl < 0,
    );
    final badge = status.isEmpty
        ? Text(CntFormat.missing, style: caption)
        : _statusBadge(status);
    final type = CntBadge(tx.type.label);
    final observation = CntTooltip(
      message: note,
      child: Text(
        note,
        style: caption,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
    final color = c.assetClassColor(tx.assetClass.label);
    if (wide) {
      final decimals = unitDecimals;
      final none = Text(CntFormat.missing, style: caption);
      final quantity = tx.quantity ?? 0;
      return _columns(
        Text(date, style: t.body),
        ticker.isEmpty
            ? Text(CntFormat.missing, style: t.body)
            : CntAssetCell(
                ticker: ticker,
                name: tx.assetClass.label,
                accentColor: color,
              ),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: CntSpace.x1,
          children: [type, if (showNote && decimals == null) observation],
        ),
        Text(tx.group.label, style: t.label),
        Align(alignment: Alignment.centerLeft, child: badge),
        amount,
        extra: decimals == null
            ? null
            : (
                note: masked && note.isNotEmpty
                    ? CntMaskedValue(note, placeholder: '•••••', style: caption)
                    : showNote
                    ? observation
                    : none,
                quantity: quantity == 0
                    ? none
                    : statementQuantity(quantity, style: t.body),
                unit: (tx.unitPrice ?? 0) == 0
                    ? none
                    : statementUnitPrice(
                        tx,
                        decimals: decimals,
                        size: CntAmountSize.body,
                      ),
              ),
        trailing: CntIcon(
          LucideIcons.chevronRight,
          size: CntIconSize.sm,
          tone: CntTone.neutral,
        ),
      );
    }
    return CntRecord(
      leading: ticker.isEmpty
          ? SizedBox.square(
              dimension: CntSize.logoMd,
              child: Center(
                child: CntIcon(
                  LucideIcons.arrowDownUp,
                  size: CntIconSize.md,
                  tone: CntTone.neutral,
                ),
              ),
            )
          : CntAssetLogo(ticker: ticker, accentColor: color),
      title: Wrap(
        spacing: CntSpace.x1_5,
        runSpacing: CntSpace.x1,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [if (ticker.isNotEmpty) Text(ticker), type],
      ),
      subtitle: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$date · ${tx.group.label}'),
          if (showNote) observation,
        ],
      ),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: CntSpace.x1,
        children: [amount, if (status.isNotEmpty) badge],
      ),
    );
  }
}
