import '../widgets/ledger_date_range.dart';

import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/ledger.dart';
import '../bloc/ledger_bloc.dart';

class LedgerPanel extends StatefulWidget {
  const LedgerPanel({
    super.key,
    required this.createBloc,
    required this.initialView,
    this.year,
    this.month,
    this.instrument,
    this.compact = false,
  });
  final LedgerBloc Function() createBloc;
  final LedgerView initialView;
  final bool compact;
  final int? year, month;
  final String? instrument;
  @override
  State<LedgerPanel> createState() => _LauncherState();
}

/// Retain only the local filter context while the parent statement stays open.
class _LauncherState extends State<LedgerPanel> {
  late _HistorySession session = _HistorySession(widget);

  @override
  void didUpdateWidget(LedgerPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialView != oldWidget.initialView ||
        widget.year != oldWidget.year ||
        widget.month != oldWidget.month ||
        widget.instrument != oldWidget.instrument) {
      session = _HistorySession(widget);
    }
  }

  LedgerBloc? _panel;

  Future<void> open() async {
    if (_panel != null) return;
    final bloc = _panel = widget.createBloc();
    try {
      await showCntRightDrawer<void>(
        context: context,
        title: 'Histórico da carteira',
        subtitle: 'Movimentos, renda e direitos têm consultas separadas. Os filtros daqui não alteram o extrato.',
        size: CntPanelSize.lg,
        body: BlocProvider.value(
          value: bloc,
          child: _History(session: session),
        ),
      );
    } finally {
      if (identical(_panel, bloc)) {
        _panel = null;
        await bloc.close();
      }
    }
  }

  @override
  void dispose() {
    final bloc = _panel;
    _panel = null;
    if (bloc != null) unawaited(bloc.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const icon = LucideIcons.history;
    return widget.compact
        ? CntIconButton(
            icon: icon,
            tooltip: 'Escolher período',
            onPressed: open,
          )
        : CntButton.ghost(
            label: 'Escolher período',
            icon: icon,
            onPressed: open,
          );
  }
}

class _HistorySession {
  _HistorySession(LedgerPanel panel) : view = panel.initialView.name {
    if (panel.year case final year?) {
      if (panel.month case final month?) {
        filters.addAll(LedgerDateRange.month(DateTime(year, month)));
      } else {
        filters['from'] = '01/01/$year';
        filters['to'] = '31/12/$year';
      }
    }
    if (panel.instrument case final ticker?) filters['instrument'] = ticker;
    if (view == 'income') filters['status'] = 'Pago';
  }

  String view;
  String query = '';
  final filters = <String, String>{};
  final statuses = {'income': 'Pago'};
}

class _History extends StatefulWidget {
  const _History({required this.session});
  final _HistorySession session;
  @override
  State<_History> createState() => _LedgerPanelState();
}

class _LedgerPanelState extends State<_History> {
  String get view => widget.session.view;
  late final search = TextEditingController(text: widget.session.query);
  Map<String, String> get filters => widget.session.filters;
  bool monthly = false;
  static const labels = {
    ...LedgerDateRange.labels,
    'instrument': 'Ativo',
    'assetClass': 'Classe',
    'source': 'Origem',
    'status': 'Status',
  };

  @override
  void initState() {
    super.initState();
    request();
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void request() {
    widget.session.query = search.text.trim();
    context.read<LedgerBloc>().add(
      LedgerRequested(
        LedgerFilters(
          view: LedgerView.values.byName(view),
          from: LedgerDateRange.parse(filters['from']),
          to: LedgerDateRange.parse(filters['to']),
          instrument: filters['instrument'],
          assetClass: filters['assetClass'],
          status: filters['status'],
          source: filters['source'],
          search: widget.session.query.isEmpty ? null : widget.session.query,
        ),
      ),
    );
  }

  void reset() {
    setState(() => monthly = false);
    request();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<LedgerBloc, LedgerState>(builder: _buildHistory);

  Widget _buildHistory(BuildContext context, LedgerState state) {
    final bloc = context.read<LedgerBloc>();
    final result = state.page;
    final count = result?.knownCount ?? 0;
    final unpriced = result?.unpriced ?? 0;
    final error = state.failure?.message;
    final busy = state.busy;
    String amount(num? n) => n == null
        ? 'Sem cobertura'
        : state.masked
        ? '•••••'
        : CntFormat.brl(n.toDouble());
    Widget recordTile(LedgerRow row, {required bool last}) => CntDataRow(
      divider: !last,
      child: CntRecord(
        title: Text(
          [
            row.instrument,
            row.type,
          ].where((part) => part.trim().isNotEmpty).join(' · '),
        ),
        subtitle: Text(
          [
            CntFormat.dateBr(row.date.split('T').first),
            row.source,
            row.status,
          ].where((part) => part.trim().isNotEmpty).join(' · '),
        ),
        trailing: Text(amount(row.amountBrl)),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x3,
      children: [
        CntUnderlineTabs<String>(
          selected: view,
          items: const [
            (id: 'transactions', label: 'Movimentos', count: null),
            (id: 'income', label: 'Renda', count: null),
            (id: 'rights', label: 'Direitos', count: null),
          ],
          onChanged: (next) {
            if (next == view) return;
            final status = filters.remove('status');
            if (status == null) {
              widget.session.statuses.remove(view);
            } else {
              widget.session.statuses[view] = status;
            }
            widget.session.view = next;
            if (widget.session.statuses[next] case final saved?) {
              filters['status'] = saved;
            }
            reset();
          },
        ),
        CntFilterBar<Map<String, String>>(
          key: ValueKey(view),
          controller: search,
          placeholder: 'Buscar ativo, tipo ou ID',
          applied: {...filters},
          empty: const {},
          tags: {
            for (final e in filters.entries)
              '${labels[e.key]} · ${e.value}': {...filters}..remove(e.key),
          },
          canApply: (draft) => LedgerDateRange.errors(draft).isEmpty,
          onSearch: (_) => reset(),
          onApply: (next, q) {
            filters
              ..clear()
              ..addAll(next);
            reset();
          },
          builder: (context, draft, edit, compact) => LayoutBuilder(
            builder: (context, box) => Wrap(
              spacing: CntSpace.x3,
              runSpacing: CntSpace.x4,
              children: [
                LedgerDateRange(draft: draft, onChanged: edit),
                for (final entry in labels.entries.where(
                  (e) => !LedgerDateRange.labels.containsKey(e.key),
                ))
                  SizedBox(
                    width: box.maxWidth < 420
                        ? box.maxWidth
                        : (box.maxWidth - 12) / 2,
                    child: _DraftField(
                      key: ValueKey(entry.key),
                      label: entry.value,
                      value: draft[entry.key] ?? '',
                      onChanged: (s) {
                        final next = {...draft};
                        if (s.trim().isEmpty) {
                          next.remove(entry.key);
                        } else {
                          next[entry.key] = s.trim();
                        }
                        edit(next);
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (busy && result == null)
          const CntAreaSkeleton.custom(
            label: 'Consultando movimentações',
            child: CntShapedSkeleton.table(columns: [4, 2], rows: 6),
          ),
        if (error != null)
          CntNotice(
            type: CntNoticeType.error,
            message: error,
            action: CntButton.ghost(
              label: 'Tentar de novo',
              size: CntControlSize.sm,
              onPressed: request,
            ),
          ),
        if (result != null) ...[
          if (busy) const CntRefreshMark(label: 'Atualizando consulta'),
          Text(
            '${count == 1 ? "1 registro conhecido" : "${CntFormat.decimal(count.toDouble(), decimals: 0)} registros conhecidos"}${result.coverageStart == null ? "" : " · Desde ${CntFormat.dateBr(result.coverageStart.toString().split("T").first)}"}',
          ),
          if (unpriced > 0)
            Text(
              unpriced == 1
                  ? '1 registro sem valor em reais.'
                  : '$unpriced registros sem valor em reais.',
            ),
          if (count > unpriced)
            Text(
              'Soma dos valores conhecidos · ${amount(result.knownAmountBrl)}',
            ),
          Text(
            view == 'transactions'
                ? 'Valores por movimentação, sem compensar saídas.'
                : view == 'rights'
                ? 'Por data-base. Direitos não se somam à renda.'
                : 'Por data de pagamento.',
          ),
          if (!result.complete)
            const CntNotice(
              type: CntNoticeType.warning,
              message: 'Cobertura parcial. Meses sem dados não indicam ausência de pagamentos. Exportação indisponível.',
            ),
          if (result.months.isNotEmpty)
            CntUnderlineTabs<bool>.labels(
              items: const [
                (id: false, label: 'Registros'),
                (id: true, label: 'Totais mensais'),
              ],
              selected: monthly,
              onChanged: (v) => setState(() => monthly = v),
            ),
          if (monthly && result.months.isNotEmpty)
            for (final (i, m) in result.months.indexed)
              CntDataRow(
                divider: i < result.months.length - 1,
                child: CntRecord(
                  title: Text(CntFormat.monthKey(m.month)),
                  trailing: Text(amount(m.amountBrl)),
                ),
              )
          else if (result.rows.isEmpty)
            const CntEmptyState(
              kind: CntEmptyKind.filtered,
              size: CntStateSize.inline,
              title: 'Nenhum registro para os filtros selecionados',
            )
          else
            for (final (i, row) in result.rows.indexed)
              recordTile(row, last: i == result.rows.length - 1),
          if (filters.isNotEmpty)
            Text(
              'Filtros aplicados · ${filters.entries.map((entry) => "${labels[entry.key]} ${entry.value}").join(" · ")}',
            ),
          if (state.masked)
            const Text(
              'CSV indisponível no modo privacidade. Mostre os valores no extrato para exportar.',
            ),
          Wrap(
            spacing: CntSpace.x3,
            runSpacing: CntSpace.x2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (!monthly && (state.number > 1 || result.nextCursor != null))
                _CursorPager(
                  page: state.number,
                  onPrevious: busy || state.number < 2
                      ? null
                      : () => bloc.add(const LedgerPrevious()),
                  onNext: busy || result.nextCursor == null
                      ? null
                      : () => bloc.add(const LedgerNext()),
                ),
              CntButton.secondary(
                label: 'Exportar consulta em CSV',
                icon: LucideIcons.download,
                onPressed: state.canExport
                    ? () => bloc.add(const LedgerExport())
                    : null,
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// A consulta pagina por cursor e não informa quantas páginas há, então
/// `CntPager` não serve: ele mostra o total.
class _CursorPager extends StatelessWidget {
  const _CursorPager({
    required this.page,
    required this.onPrevious,
    required this.onNext,
  });
  final int page;
  final VoidCallback? onPrevious, onNext;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: CntSpace.x1,
    children: [
      CntIconButton(
        icon: LucideIcons.chevronLeft,
        tooltip: 'Página anterior',
        size: CntControlSize.sm,
        onPressed: onPrevious,
      ),
      Text('Página $page', style: context.cntText.labelStrong),
      CntIconButton(
        icon: LucideIcons.chevronRight,
        tooltip: 'Próxima página',
        size: CntControlSize.sm,
        onPressed: onNext,
      ),
    ],
  );
}

class _DraftField extends StatefulWidget {
  const _DraftField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final String label, value;
  final ValueChanged<String> onChanged;
  @override
  State<_DraftField> createState() => _DraftFieldState();
}

class _DraftFieldState extends State<_DraftField> {
  late final controller = TextEditingController(text: widget.value);
  @override
  void didUpdateWidget(_DraftField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != controller.text.trim()) controller.text = widget.value;
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CntTextField(
    label: widget.label,
    controller: controller,
    reserveMessage: false,
    onChanged: widget.onChanged,
  );
}
