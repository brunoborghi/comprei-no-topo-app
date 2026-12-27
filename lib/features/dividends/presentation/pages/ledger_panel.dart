import '../widgets/ledger_date_range.dart';

import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

typedef LedgerData = Map<String, dynamic>;

class LedgerPanel extends StatefulWidget {
  const LedgerPanel({
    super.key,
    required this.dio,
    required this.initialView,
    required this.masked,
    this.year,
    this.month,
    this.instrument,
    this.compact = false,
  });
  final Dio dio;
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
        widget.dio != oldWidget.dio) {
      session = _HistorySession(widget);
    }
  }

  @override
  Widget build(BuildContext context) {
    void open() => showCntRightDrawer<void>(
      context: context,
      useCardSurface: true,
      title: 'Histórico da carteira',
      subtitle: 'Movimentos, renda e direitos têm consultas separadas. Os filtros daqui não alteram o extrato.',
      width: 700,
      body: _History(panel: widget, session: session),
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
  String get view => widget.session.view;
  late final search = TextEditingController(text: widget.session.query);
  Map<String, String> get filters => widget.session.filters;
  final history = <String?>[];
  bool monthly = false;
  static const labels = {
    ...LedgerDateRange.labels,
    'instrument': 'Ativo',
    'assetClass': 'Classe',
    'source': 'Origem',
    'status': 'Status',
  };
  CancelToken? token;
  int request = 0;
  LedgerData? data;
  String? error;
  bool busy = false;
  final money = NumberFormat.simpleCurrency(locale: 'pt_BR');
  String amount(dynamic n) => n == null
      ? 'Sem cobertura'
      : widget.panel.masked
      ? '••••'
      : money.format(n);
  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    request++;
    token?.cancel();

    search.dispose();
    super.dispose();
  }

  void reset() {
    monthly = false;

    token?.cancel();
    request++;
    setState(() {
      data = null;
      error = null;
      busy = true;
      history.clear();
    });
    load();
  }

  Future<void> load({
    String? cursor,
    bool export = false,
    bool back = false,
  }) async {
    widget.session.query = search.text.trim();
    final current = ++request;
    token?.cancel();
    token = CancelToken();
    final previous = data;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final response = await widget.panel.dio.get<LedgerData>(
        '/api/v1/portfolio/ledger',
        cancelToken: token,
        queryParameters: {
          'view': view,
          ...LedgerDateRange.requestFilters(filters),
          if (search.text.trim().isNotEmpty) 'q': search.text.trim(),
          'cursor': ?cursor,
          if (export) 'exportQuery': previous!['queryId'],
        },
      );
      if (!mounted || current != request) return;
      final result = response.data!;
      if ((export || cursor != null || back) &&
          result['queryId'] != previous?['queryId']) {
        throw StateError('restart');
      }
      if (export) {
        if (widget.panel.masked ||
            result['complete'] != true ||
            result['totalCount'] != (result['rows'] as List).length) {
          throw StateError('restart');
        }
        await FilePicker.saveFile(
          fileName: 'extrato-$view-${result["revision"]}.csv',
          bytes: utf8.encode(ledgerCsv(result)),
          mimeType: 'text/csv',
        );
      } else {
        if (back) {
          history.removeLast();
        } else if (cursor == null) {
          history.clear();
        }
        if (!back) history.add(cursor);
        data = result;
      }
    } catch (e) {
      if (!mounted || current != request) return;
      data = null;
      history.clear();
      error = e is DioException && e.response?.statusCode == 400
          ? 'Revise as datas e os filtros.'
          : 'Consulta interrompida ou carteira atualizada. Reinicie a consulta.';
    } finally {
      if (mounted && current == request) {
        setState(() {
          busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget recordTile(Map? row) => CntDataRow(
      child: CntRecord(
        title: row == null
            ? const CntBone(.8, 16)
            : Text(
                [row["instrument"], row["type"]]
                    .whereType<String>()
                    .where((part) => part.trim().isNotEmpty)
                    .join(' · '),
              ),
        subtitle: row == null
            ? const CntBone(.55, 14)
            : Text(
                [
                      if (row['date'] != null)
                        CntFormat.dateBr(
                          row['date'].toString().split('T').first,
                        ),
                      row['source'],
                      row['status'],
                    ]
                    .whereType<String>()
                    .where((part) => part.trim().isNotEmpty)
                    .join(' · '),
              ),
        trailing: row == null
            ? const SizedBox(width: 72, child: CntBone(1, 16))
            : Text(amount(row["amountBrl"])),
      ),
    );
    final result = data;
    final count = result?['knownCount'] as int? ?? 0;
    final unpriced = result?['unpriced'] as int? ?? 0;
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
            message: error!,
            action: TextButton(
              onPressed: () => load(),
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
            '${count == 1 ? "1 registro conhecido" : "${CntFormat.decimal(count.toDouble(), decimals: 0)} registros conhecidos"}${result["coverageStart"] == null ? "" : " · Desde ${CntFormat.dateBr(result["coverageStart"].toString().split("T").first)}"}',
          ),
          if (unpriced > 0)
            Text(
              unpriced == 1
                  ? '1 registro sem valor em reais.'
                  : '$unpriced registros sem valor em reais.',
            ),
          if (count > unpriced)
            Text(
              'Soma dos valores conhecidos · ${amount(result["knownAmountBrl"])}',
            ),
          Text(
            view == 'transactions'
                ? 'Valores por lançamento, sem compensar saídas.'
                : view == 'rights'
                ? 'Por data-base. Direitos não se somam à renda.'
                : 'Por data de pagamento.',
          ),
          if (result['complete'] != true)
            const CntNotice(
              type: CntNoticeType.warning,
              message: 'Cobertura parcial. Meses sem dados não indicam ausência de pagamentos. Exportação indisponível.',
            ),
          if ((result['months'] as List).isNotEmpty)
            CntUnderlineTabs<bool>.labels(
              items: const [
                (id: false, label: 'Registros'),
                (id: true, label: 'Totais mensais'),
              ],
              selected: monthly,
              onChanged: (v) => setState(() => monthly = v),
            ),
          if (monthly && (result['months'] as List).isNotEmpty)
            for (final m in result['months'] as List)
              CntDataRow(
                child: CntRecord(
                  title: Text(
                    m['month'].toString().split('-').reversed.join('/'),
                  ),
                  trailing: Text(amount(m['amountBrl'])),
                ),
              )
          else if ((result['rows'] as List).isEmpty)
            const CntNotice(
              type: CntNoticeType.info,
              message: 'Nenhum registro para os filtros selecionados.',
            )
          else
            for (final row in result['rows'] as List) recordTile(row),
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
              if (!monthly &&
                  (history.length > 1 || result['nextCursor'] != null)) ...[
                IconButton(
                  tooltip: 'Anterior',
                  onPressed: busy || history.length < 2
                      ? null
                      : () => load(
                          cursor: history[history.length - 2],
                          back: true,
                        ),
                  icon: const Icon(Icons.chevron_left),
                ),
                Text('Página ${history.length}'),
                IconButton(
                  tooltip: 'Próxima',
                  onPressed: busy || result['nextCursor'] == null
                      ? null
                      : () => load(cursor: result['nextCursor'] as String),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
              TextButton(
                onPressed:
                    busy || widget.panel.masked || result['complete'] != true
                    ? null
                    : () => load(export: true),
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

String ledgerCsv(LedgerData result) {
  String field(dynamic value) {
    var text = (value ?? '')
        .toString()
        .replaceAll(RegExp(r'[\r\n\t]'), ' ')
        .replaceAll('"', '""');
    if (value is! num && RegExp(r'^\s*[=+@-]').hasMatch(text)) text = "'$text";
    return '"$text"';
  }

  const columns = [
    'id',
    'date',
    'instrument',
    'assetClass',
    'type',
    'source',
    'status',
    'amountBrl',
  ];
  return [
    '\uFEFFrevision;queryId;${columns.join(';')}',
    for (final row in result['rows'] as List)
      [
        result['revision'],
        result['queryId'],
        for (final key in columns) row[key],
      ].map(field).join(';'),
  ].join('\r\n');
}
