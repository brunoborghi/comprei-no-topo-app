import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/entities/ledger_entities.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/repositories/ledger_repository.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/ledger_csv_export_service.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/cubit/ledger_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/ledger_date_range.dart';

class LedgerPanel extends StatefulWidget {
  const LedgerPanel({
    super.key,
    this.cubitFactory,
    required this.initialView,
    required this.masked,
    this.year,
    this.month,
    this.instrument,
    this.compact = false,
  });

  /// Optional factory override for isolated tests; defaults to `getIt<LedgerCubit>()`.
  final LedgerCubit Function()? cubitFactory;
  final String initialView;
  final bool masked;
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
        widget.instrument != oldWidget.instrument ||
        widget.cubitFactory != oldWidget.cubitFactory) {
      session = _HistorySession(widget);
    }
  }

  LedgerCubit _createCubit() {
    if (widget.cubitFactory != null) return widget.cubitFactory!();
    return getIt<LedgerCubit>();
  }

  @override
  Widget build(BuildContext context) {
    void open() => showCntRightDrawer<void>(
      context: context,
      useCardSurface: true,
      title: 'Histórico da carteira',
      subtitle:
          'Movimentos, renda e direitos têm consultas separadas. Os filtros daqui não alteram o extrato.',
      width: 700,
      body: BlocProvider<LedgerCubit>(
        create: (_) {
          final cubit = _createCubit();
          cubit.configure(
            view: session.view,
            filters: session.filters,
            searchQuery: session.query,
            savedStatuses: session.statuses,
          );
          cubit.load(masked: widget.masked);
          return cubit;
        },
        child: _History(panel: widget, session: session),
      ),
    );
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
  _HistorySession(LedgerPanel panel) : view = panel.initialView {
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
  const _History({required this.panel, required this.session});

  final _HistorySession session;
  final LedgerPanel panel;

  @override
  State<_History> createState() => _LedgerPanelState();
}

class _LedgerPanelState extends State<_History> {
  late final TextEditingController search = TextEditingController(
    text: widget.session.query,
  );
  static const Map<String, String> labels = {
    ...LedgerDateRange.labels,
    'instrument': 'Ativo',
    'assetClass': 'Classe',
    'source': 'Origem',
    'status': 'Status',
  };
  final NumberFormat money = NumberFormat.simpleCurrency(locale: 'pt_BR');

  String amount(num? n) => n == null
      ? 'Sem cobertura'
      : widget.panel.masked
      ? '••••'
      : money.format(n);

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<LedgerCubit>();

    Widget recordTile(LedgerRowEntity? row) => CntDataRow(
      child: CntRecord(
        title: row == null
            ? const CntBone(.8, 16)
            : Text(
                [row.instrument, row.type]
                    .whereType<String>()
                    .where((part) => part.trim().isNotEmpty)
                    .join(' · '),
              ),
        subtitle: row == null
            ? const CntBone(.55, 14)
            : Text(
                [
                      if (row.date != null)
                        CntFormat.dateBr(row.date!.split('T').first),
                      row.source,
                      row.status,
                    ]
                    .whereType<String>()
                    .where((part) => part.trim().isNotEmpty)
                    .join(' · '),
              ),
        trailing: row == null
            ? const SizedBox(width: 72, child: CntBone(1, 16))
            : Text(amount(row.amountBrl)),
      ),
    );

    return BlocBuilder<LedgerCubit, LedgerState>(
      builder: (context, state) {
        final view = state.view;
        final filters = state.filters;
        final result = state.page;
        final busy = state.busy;
        final error = state.errorMessage;
        final count = result?.knownCount ?? 0;
        final unpriced = result?.unpriced ?? 0;
        final history = state.cursorHistory;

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
                final nextFilters = Map<String, String>.of(filters);
                final status = nextFilters.remove('status');
                if (status == null) {
                  widget.session.statuses.remove(view);
                } else {
                  widget.session.statuses[view] = status;
                }
                widget.session.view = next;
                if (widget.session.statuses[next] case final saved?) {
                  nextFilters['status'] = saved;
                }
                widget.session.filters
                  ..clear()
                  ..addAll(nextFilters);
                widget.session.query = search.text.trim();
                cubit.reset(
                  view: next,
                  filters: nextFilters,
                  searchQuery: widget.session.query,
                  savedStatuses: widget.session.statuses,
                );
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
              onSearch: (_) {
                widget.session.query = search.text.trim();
                cubit.reset(searchQuery: widget.session.query);
              },
              onApply: (next, q) {
                widget.session.filters
                  ..clear()
                  ..addAll(next);
                widget.session.query = search.text.trim();
                cubit.reset(
                  filters: next,
                  searchQuery: widget.session.query,
                );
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
                  onPressed: () {
                    widget.session.query = search.text.trim();
                    cubit.load(
                      masked: widget.panel.masked,
                      searchQueryOverride: widget.session.query,
                    );
                  },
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
                '${count == 1 ? "1 registro conhecido" : "${CntFormat.decimal(count.toDouble(), decimals: 0)} registros conhecidos"}${result.coverageStart == null ? "" : " · Desde ${CntFormat.dateBr(result.coverageStart!.split("T").first)}"}',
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
                  message:
                      'Cobertura parcial. Meses sem dados não indicam ausência de pagamentos. Exportação indisponível.',
                ),
              if (result.months.isNotEmpty)
                CntUnderlineTabs<bool>.labels(
                  items: const [
                    (id: false, label: 'Registros'),
                    (id: true, label: 'Totais mensais'),
                  ],
                  selected: state.monthly,
                  onChanged: cubit.toggleMonthly,
                ),
              if (state.monthly && result.months.isNotEmpty)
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
              if (widget.panel.masked)
                const Text(
                  'CSV indisponível no modo privacidade. Mostre os valores no extrato para exportar.',
                ),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (!state.monthly &&
                      (history.length > 1 || result.nextCursor != null)) ...[
                    IconButton(
                      tooltip: 'Anterior',
                      onPressed: busy || history.length < 2
                          ? null
                          : () => cubit.load(
                              cursor: history[history.length - 2],
                              back: true,
                              masked: widget.panel.masked,
                            ),
                      icon: const Icon(LucideIcons.chevronLeft, size: 18),
                    ),
                    Text('Página ${history.length}'),
                    IconButton(
                      tooltip: 'Próxima',
                      onPressed: busy || result.nextCursor == null
                          ? null
                          : () => cubit.load(
                              cursor: result.nextCursor,
                              masked: widget.panel.masked,
                            ),
                      icon: const Icon(LucideIcons.chevronRight, size: 18),
                    ),
                  ],
                  TextButton(
                    onPressed: busy || widget.panel.masked || !result.complete
                        ? null
                        : () => cubit.load(
                            export: true,
                            masked: widget.panel.masked,
                          ),
                    child: const Text('Exportar consulta em CSV'),
                  ),
                ],
              ),
            ],
          ],
        );
      },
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

/// Convenience helper for testing or direct CSV export from typed [LedgerPageEntity].
String buildLedgerCsv(LedgerPageEntity page) =>
    const LedgerCsvExportService().buildCsv(page);

/// Convenience helper for creating a [LedgerCubit] backed by a custom repository.
LedgerCubit createLedgerCubit({
  required LedgerRepository repository,
  required LedgerFileSaver fileSaver,
}) => LedgerCubit(repository, const LedgerCsvExportService(), fileSaver);
