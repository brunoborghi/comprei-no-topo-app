import '../widgets/ledger_date_range.dart';

import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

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
        useCardSurface: true,
        title: 'Histórico da carteira',
        subtitle: 'Movimentos, renda e direitos têm consultas separadas. Os filtros daqui não alteram o extrato.',
        width: 700,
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
    const icon = Icon(LucideIcons.history, size: 17);
    return widget.compact
        ? IconButton(
            tooltip: 'Consultar histórico',
            onPressed: open,
            icon: icon,
          )
        : TextButton.icon(
            onPressed: open,
            icon: icon,
            label: const Text('Consultar histórico'),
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
  final money = NumberFormat.simpleCurrency(locale: 'pt_BR');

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
        ? '••••'
        : money.format(n);
    Widget recordTile(LedgerRow? row) => CntDataRow(
      child: CntRecord(
        title: row == null
            ? const CntBone(.8, 16)
            : Text(
                [
                  row.instrument,
                  row.type,
                ].where((part) => part.trim().isNotEmpty).join(' · '),
              ),
        subtitle: row == null
            ? const CntBone(.55, 14)
            : Text(
                [
                  CntFormat.dateBr(row.date.split('T').first),
                  row.source,
                  row.status,
                ].where((part) => part.trim().isNotEmpty).join(' · '),
              ),
        trailing: row == null
            ? const SizedBox(width: 72, child: CntBone(1, 16))
            : Text(amount(row.amountBrl)),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        CntUnderlineTabs<String>(
          wrap: true,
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
        const SizedBox(height: 14),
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
              spacing: 12,
              runSpacing: 16,
              children: [
                LedgerDateRange(draft: draft, onChanged: edit),
                for (final entry in labels.entries.where(
                  (e) => !LedgerDateRange.labels.containsKey(e.key),
                ))
                  SizedBox(
                    width: box.maxWidth < 420
                        ? box.maxWidth
                        : (box.maxWidth - 12) / 2,
                    child: CntFieldWell(
                      label: entry.value,
                      child: _DraftField(
                        key: ValueKey(entry.key),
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
                  ),
              ],
            ),
          ),
        ),
        if (busy && result == null)
          CntAreaSkeleton.custom(
            label: 'Consultando lançamentos',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                const CntBone(.55, 16),
                const SizedBox(height: 12),
                const CntBone(.75, 16),
                for (int i = 0; i < 4; i++) recordTile(null),
              ],
            ),
          ),
        if (error != null)
          CntNotice(
            type: CntNoticeType.error,
            message: error,
            action: TextButton(
              onPressed: request,
              child: const Text('Reiniciar'),
            ),
          ),
        if (result != null) ...[
          if (busy)
            const CntRefreshMark(
              label: 'Atualizando consulta',
              child: SizedBox(height: 16),
            )
          else
            const SizedBox(height: 16),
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
                ? 'Valores por lançamento, sem compensar saídas.'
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
            for (final m in result.months)
              CntDataRow(
                child: CntRecord(
                  title: Text(m.month.split('-').reversed.join('/')),
                  trailing: Text(amount(m.amountBrl)),
                ),
              )
          else if (result.rows.isEmpty)
            const CntNotice(
              type: CntNoticeType.info,
              message: 'Nenhum registro para os filtros selecionados.',
            )
          else
            for (final row in result.rows) recordTile(row),
          if (filters.isNotEmpty)
            Text(
              'Filtros aplicados · ${filters.entries.map((entry) => "${labels[entry.key]} ${entry.value}").join(" · ")}',
            ),
          if (state.masked)
            const Text(
              'CSV indisponível no modo privacidade. Mostre os valores no extrato para exportar.',
            ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (!monthly &&
                  (state.number > 1 || result.nextCursor != null)) ...[
                IconButton(
                  tooltip: 'Anterior',
                  onPressed: busy || state.number < 2
                      ? null
                      : () => bloc.add(const LedgerPrevious()),
                  icon: const Icon(LucideIcons.chevronLeft),
                ),
                Text('Página ${state.number}'),
                IconButton(
                  tooltip: 'Próxima',
                  onPressed: busy || result.nextCursor == null
                      ? null
                      : () => bloc.add(const LedgerNext()),
                  icon: const Icon(LucideIcons.chevronRight),
                ),
              ],
              TextButton(
                onPressed: state.canExport
                    ? () => bloc.add(const LedgerExport())
                    : null,
                child: const Text('Exportar consulta em CSV'),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _DraftField extends StatefulWidget {
  const _DraftField({super.key, required this.value, required this.onChanged});
  final String value;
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
  Widget build(BuildContext context) => TextField(
    controller: controller,
    decoration: CntFieldWell.innerDecoration(context),
    onChanged: widget.onChanged,
  );
}
