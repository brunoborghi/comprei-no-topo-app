import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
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

/// Os filtros guardam o que se lê nas etiquetas: `dd/mm/aaaa`.
DateTime? _day(String? text) {
  final match = text == null
      ? null
      : RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(text);
  return match == null
      ? null
      : DateTime(
          int.parse(match[3]!),
          int.parse(match[2]!),
          int.parse(match[1]!),
        );
}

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
        subtitle: 'Os filtros daqui não alteram o extrato',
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

  static const _label = 'Histórico e exportação';

  @override
  Widget build(BuildContext context) {
    const icon = LucideIcons.history;
    return widget.compact
        ? CntIconButton(icon: icon, tooltip: _label, onPressed: open)
        : CntButton.ghost(label: _label, icon: icon, onPressed: open);
  }
}

class _HistorySession {
  _HistorySession(LedgerPanel panel) : view = panel.initialView.name {
    if (panel.year case final year?) {
      if (panel.month case final month?) {
        filters['from'] = CntFormat.dateBr(DateTime(year, month));
        filters['to'] = CntFormat.dateBr(DateTime(year, month + 1, 0));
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

  /// O filtro em edição. O período avisa a validade e o valor em separado, e o
  /// segundo aviso não pode partir de um rascunho antigo.
  Map<String, String> _draft = const {};

  /// Marca, no rascunho, um período que não vale. Nunca chega à consulta.
  static const _invalidPeriod = 'invalid';

  /// Largura em que os campos do filtro ficam em duas colunas.
  static const _twoFields = 420.0;

  /// Os nomes que a consulta reconhece.
  static final _classes = {
    '': 'Todas as classes',
    for (final item in AssetClass.values) item.label: item.label,
  };

  static const labels = {
    'from': 'De',
    'to': 'Até',
    'instrument': 'Ativo',
    'assetClass': 'Classe',
    'source': 'Origem',
    'status': 'Situação',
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
          from: _day(filters['from']),
          to: _day(filters['to']),
          instrument: filters['instrument'],
          assetClass: filters['assetClass'],
          status: filters['status'],
          source: filters['source'],
          search: widget.session.query.isEmpty ? null : widget.session.query,
        ),
      ),
    );
  }

  void clear() {
    filters.clear();
    widget.session.statuses.remove(view);
    search.clear();
    reset();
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
    Widget amount(num? n) => n == null
        ? const Text('Sem cobertura')
        : CntAmount(
            n.toDouble(),
            masked: state.masked,
            size: CntAmountSize.body,
          );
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
        trailing: amount(row.amountBrl),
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
          canApply: (draft) => !draft.containsKey(_invalidPeriod),
          onSearch: (_) => reset(),
          onApply: (next, q) {
            filters
              ..clear()
              ..addAll(next)
              ..remove(_invalidPeriod);
            reset();
          },
          builder: (context, draft, edit, compact) {
            _draft = draft;
            void change(Map<String, String?> values) {
              final next = {..._draft};
              for (final MapEntry(:key, :value) in values.entries) {
                if (value == null || value.isEmpty) {
                  next.remove(key);
                } else {
                  next[key] = value;
                }
              }
              edit(_draft = next);
            }

            final fields = [
              _DraftField(
                key: const ValueKey('instrument'),
                label: labels['instrument']!,
                hint: 'Ex.: ABCD4',
                value: draft['instrument'] ?? '',
                onChanged: (text) => change({'instrument': text.trim()}),
              ),
              CntSelectField<String>(
                key: const ValueKey('assetClass'),
                label: labels['assetClass']!,
                options: _classes,
                value: draft['assetClass'] ?? '',
                onChanged: (value) => change({'assetClass': value}),
              ),
              for (final (key, hint) in const [
                ('source', 'Ex.: manual'),
                ('status', 'Ex.: Pago'),
              ])
                _DraftField(
                  key: ValueKey(key),
                  label: labels[key]!,
                  hint: hint,
                  value: draft[key] ?? '',
                  onChanged: (text) => change({key: text.trim()}),
                ),
            ];
            return LayoutBuilder(
              builder: (context, box) => Wrap(
                spacing: CntSpace.x3,
                runSpacing: CntSpace.x4,
                children: [
                  CntDateRange(
                    value: (from: _day(draft['from']), to: _day(draft['to'])),
                    firstDate: DateTime(1),
                    lastDate: DateTime(9999, 12, 31),
                    onChanged: (span) => change({
                      'from': span.from == null
                          ? null
                          : CntFormat.dateBr(span.from),
                      'to': span.to == null ? null : CntFormat.dateBr(span.to),
                    }),
                    onValidityChanged: (valid) =>
                        change({_invalidPeriod: valid ? null : _invalidPeriod}),
                  ),
                  for (final field in fields)
                    SizedBox(
                      width: box.maxWidth < _twoFields
                          ? box.maxWidth
                          : (box.maxWidth - CntSpace.x3) / 2,
                      child: field,
                    ),
                ],
              ),
            );
          },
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
          CntStatStrip(
            maxItemWidth: CntStatStrip.itemMax,
            children: [
              CntMetric(
                label: 'Registros conhecidos',
                value: Text(CntFormat.decimal(count.toDouble(), decimals: 0)),
                caption: result.coverageStart == null
                    ? null
                    : Text(
                        'Desde ${CntFormat.dateBr(result.coverageStart.toString().split('T').first)}',
                      ),
              ),
              if (count > unpriced)
                CntMetric(
                  label: 'Soma dos valores conhecidos',
                  value: CntAmount(
                    result.knownAmountBrl.toDouble(),
                    masked: state.masked,
                  ),
                ),
            ],
          ),
          CntReadingWidth(
            child: Text(
              [
                if (unpriced > 0)
                  unpriced == 1
                      ? '1 registro sem valor em reais.'
                      : '$unpriced registros sem valor em reais.',
                view == 'transactions'
                    ? 'Valores por movimentação, sem compensar saídas.'
                    : view == 'rights'
                    ? 'Por data-base. Direitos não se somam à renda.'
                    : 'Por data de pagamento.',
              ].join(' '),
              style: context.cntText.caption,
            ),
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
                  trailing: amount(m.amountBrl),
                ),
              )
          else if (result.rows.isEmpty)
            filters.isNotEmpty || widget.session.query.isNotEmpty
                ? CntEmptyState(
                    kind: CntEmptyKind.filtered,
                    size: CntStateSize.inline,
                    title: 'Nenhum registro para os filtros selecionados',
                    onAction: clear,
                  )
                : CntEmptyState(
                    kind: result.complete
                        ? CntEmptyKind.first
                        : CntEmptyKind.unavailable,
                    size: CntStateSize.inline,
                    title: result.complete
                        ? 'Seu histórico ainda não tem registros'
                        : 'Nenhum registro disponível para conferir',
                  )
          else
            for (final (i, row) in result.rows.indexed)
              recordTile(row, last: i == result.rows.length - 1),
          if (state.masked)
            CntReadingWidth(
              child: Text(
                'CSV indisponível com valores ocultos. Mostre os valores no extrato para exportar.',
                style: context.cntText.caption,
              ),
            ),
          Wrap(
            spacing: CntSpace.x3,
            runSpacing: CntSpace.x2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (!monthly && (state.number > 1 || result.nextCursor != null))
                CntPager.cursor(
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

class _DraftField extends StatefulWidget {
  const _DraftField({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.onChanged,
  });

  /// Um valor de exemplo. A API aceita texto livre e não publica a lista.
  final String hint;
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
    hint: widget.hint,
    controller: controller,
    reserveMessage: false,
    onChanged: widget.onChanged,
  );
}
