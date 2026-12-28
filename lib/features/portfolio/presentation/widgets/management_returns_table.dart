import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

String _reason(String code) => switch (code) {
  'missing_price' || 'missing_close' => 'Sem preço de fechamento',
  'missing_open' => 'Sem saldo inicial',
  'missing_cost' => 'Custo indisponível',
  'missing_flow' => 'Movimentação sem conversão',
  'missing_fx' => 'Cotação de câmbio indisponível',
  'unpaired_conversion' => 'Troca de ativos incompleta',
  'missing_month' => 'Competência ausente',
  'carried_cdi' => 'Estimativa com o último CDI disponível',
  'missing_cdi' => 'CDI indisponível por aplicação e dia',
  'estimated_cdi' => 'CDI diário estimado pela taxa anual',
  'bank_statement' => 'Saldo bruto do extrato bancário',
  'income_conflict' => 'Registros de proventos divergentes',
  'missing_symbol' => 'Ativo sem código',
  'invalid_event' => 'Evento sem posição correspondente',
  'unsupported_flow' => 'Tipo de movimentação sem cálculo',
  'unsupported_currency' => 'Moeda sem conversão disponível',
  'rdb_curve' => 'Taxa do RDB indisponível',
  'missing_units' => 'Quantidade do ativo indisponível',
  'oversold' => 'Venda acima da quantidade em carteira',
  'invalid_snapshot' => 'Saldo informado inválido',
  'negative_nav' => 'Patrimônio negativo',
  'missing_basis' => 'Sem saldo de referência',
  'investidor10_balance' => 'Saldo informado pelo arquivo importado',
  'investidor10_payments' => 'Pagamentos do arquivo importado',
  'conversion_mark' => 'Valor estimado na conversão',
  'price_older_than_week' => 'Cotação com mais de uma semana',
  'rdb_gross_cdi' => 'RDB estimado pelo CDI bruto',
  'rdb_excess_redemption' => 'Resgate acima do saldo de RDB',
  'no_exposure' => 'Sem posição no período',
  'invalid_opening' => 'Saldo inicial inválido',
  'ptax' => 'Conversão pelo dólar oficial',
  'nonpositive_base' => 'Base nula ou negativa',
  'income_coverage' || 'income_review' => 'Proventos pendentes de revisão',
  'known_payments_only' => 'Apenas proventos conhecidos',
  'ledger_cost' || 'split_cost' => 'Custo remanescente',
  'estimated_opening' => 'Abertura estimada',
  'carried_price' || 'repeated_price' => 'Última cotação disponível',
  'rounded_exit' => 'Arredondamento na saída',
  'paired_conversion' => 'Conversão vinculada',
  _ => 'Outros dados do cálculo',
};

String _period(String key) => CntFormat.monthKey(key);

class ManagementReturnsTable extends StatefulWidget {
  const ManagementReturnsTable({
    super.key,
    required this.window,
    required this.masked,
  });
  final ManagementWindow window;
  final bool masked;

  @override
  State<ManagementReturnsTable> createState() => _ManagementReturnsTableState();
}

class _ManagementReturnsTableState extends State<ManagementReturnsTable> {
  bool annual = false;
  int visible = 12;
  final _expanded = <String>{};

  @override
  void didUpdateWidget(ManagementReturnsTable oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = oldWidget.window, after = widget.window;
    if (before.revision != after.revision ||
        before.through != after.through ||
        before.daily != after.daily ||
        before.months.length != after.months.length ||
        oldWidget.masked != widget.masked) {
      visible = 12;
      _expanded.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.window, t = context.cntText, c = context.cnt;
    if (widget.masked) {
      return const CntEmptyState(
        kind: CntEmptyKind.masked,
        title: 'Rentabilidade oculta',
      );
    }
    if (w.months.isEmpty) {
      return const CntEmptyState(
        kind: CntEmptyKind.unavailable,
        title: 'Sem meses disponíveis neste período.',
      );
    }
    final groups = <String, List<ManagementMonth>>{};
    final cumulative = <String, double?>{};
    for (final (i, m) in w.months.indexed) {
      final key = annual ? m.month.substring(0, 4) : m.month;
      (groups[key] ??= []).add(m);
      cumulative[key] = w.accumulated[i];
    }
    final labels = [
      annual ? 'Ano' : 'Mês',
      w.daily ? 'Rentabilidade' : 'Método mensal',
      if (w.daily) 'Método mensal',
      'Acumulado',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CntUnderlineTabs<bool>.labels(
          items: const [
            (id: false, label: 'Mensal'),
            (id: true, label: 'Anual'),
          ],
          selected: annual,
          expand: true,
          onChanged: (v) => setState(() {
            annual = v;
            visible = 12;
            _expanded.clear();
          }),
        ),
        const SizedBox(height: CntSpace.x2),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: CntSpace.x4,
          children: [
            Text(
              'Abra os períodos marcados com uma seta para conferir o cálculo.',
              style: t.caption.copyWith(color: c.textSecondary),
            ),
            CntPopover(
              announce: true,
              maxWidth: 400,
              builder: (_, node, toggle, _) => CntButton.ghost(
                label: 'Como ler os resultados',
                icon: LucideIcons.info,
                size: CntControlSize.sm,
                focusNode: node,
                onPressed: toggle,
              ),
              content: (context) => _guide(context, w, annual: annual),
            ),
          ],
        ),
        if (w.daily && w.rdbSource == 'investidor10')
          const Padding(
            padding: EdgeInsets.symmetric(vertical: CntSpace.x2),
            child: CntNotice(
              type: CntNoticeType.warning,
              title: 'Conferência com a instituição pendente',
              message: 'As aplicações e os resgates dos RDBs vieram do arquivo importado. O saldo pode ser o valor informado ou uma estimativa pelo CDI.',
            ),
          ),
        LayoutBuilder(
          builder: (context, box) {
            final wide =
                box.maxWidth >=
                (w.daily ? 540 : 410) *
                    MediaQuery.textScalerOf(context).scale(1);
            TextStyle valueStyle(String cell) => t.tableValue.copyWith(
              color: cell == '—' ? c.textSecondary : c.textPrimary,
            );
            Widget row(
              List<String> cells, {
              bool heading = false,
              double? returnPct,
            }) => Row(
              spacing: CntSpace.x2,
              children: [
                for (final (i, cell) in cells.indexed)
                  Expanded(
                    child: i == 1 && returnPct != null
                        ? Align(
                            alignment: Alignment.centerRight,
                            child: CntDelta(returnPct),
                          )
                        : Text(
                            cell,
                            textAlign: i == 0 ? TextAlign.start : TextAlign.end,
                            style: heading
                                ? CntTableHeader.style(context)
                                : i == 0
                                ? t.labelSemiBold
                                : valueStyle(cell),
                          ),
                  ),
              ],
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (wide)
                  CntTableHeader(
                    inset: CntSpace.x3,
                    expandable: true,
                    child: row(labels, heading: true),
                  ),
                for (final key in groups.keys.toList().reversed.take(visible))
                  Builder(
                    builder: (context) {
                      final ms = groups[key]!;
                      final pct = annual
                          ? ManagementWindow.compound(ms)
                          : ms.first.available
                          ? ms.first.returnPct
                          : null;
                      final shown = pct != null && pct.isFinite ? pct : null;
                      final sameScope = annual
                          ? _linkedDietz(ms)
                          : ms.first.available
                          ? ms.first.dietzPct
                          : null;
                      final title = annual ? key : _period(key);
                      String format(double? v) => v == null || !v.isFinite
                          ? '—'
                          : AppFormatters.percent(v);
                      final cells = [
                        title,
                        format(pct),
                        if (w.daily) format(sameScope),
                        format(cumulative[key]),
                      ];
                      final notes = [
                        if (annual && ms.length < 12)
                          '${_period(ms.first.month)} a ${_period(ms.last.month)}',
                        if (ms.any((m) => m.provisional)) 'Mês em andamento',
                        if (pct == null) 'Retorno indisponível',
                        if (ms.any(
                          (m) =>
                              m.estimated ||
                              (w.fromOrigin && m.linkedQuality == 'estimated'),
                        ))
                          'Estimado',
                        if (pct != null && cumulative[key] == null)
                          'Acumulado indisponível',
                      ];
                      final reasons = <String, int>{};
                      for (final m in ms) {
                        for (final e in [
                          ...m.estimates.entries,
                          ...m.blockers.entries,
                        ]) {
                          reasons.update(
                            e.key,
                            (n) => n + e.value,
                            ifAbsent: () => e.value,
                          );
                        }
                      }
                      final dates = ms.expand((m) => m.missingCdiDates);
                      final comparisons = ms
                          .map((m) => m.paymentComparison)
                          .whereType<PaymentComparison>();
                      int count(int Function(PaymentComparison) read) =>
                          comparisons.fold(
                            0,
                            (total, item) => total + read(item),
                          );
                      final details = <(String, String, bool)>[
                        if (comparisons.isNotEmpty)
                          (
                            'Proventos por ativo e data de pagamento',
                            '${count((p) => p.matched)} iguais, '
                                '${count((p) => p.referenceOnly)} só no arquivo importado, '
                                '${count((p) => p.bookOnly)} só na carteira e '
                                '${count((p) => p.differentAmount)} com valor diferente',
                            true,
                          ),
                        if (dates.isNotEmpty)
                          (
                            'Dias sem CDI',
                            dates.map((d) => CntFormat.dateBr(d)).join(', '),
                            true,
                          ),
                        for (final e in reasons.entries)
                          (_reason(e.key), '${e.value}', false),
                      ];
                      final hasDetails = details.isNotEmpty;
                      final open = hasDetails && _expanded.contains(key);
                      final label = [
                        title,
                        for (var i = 1; i < cells.length; i++)
                          '${labels[i]} ${cells[i] == '—' ? 'indisponível' : cells[i]}',
                        ...notes,
                        if (open)
                          for (final (name, value, _) in details)
                            '$name $value',
                      ].join(', ');
                      void toggle() => setState(() {
                        if (open) {
                          _expanded.remove(key);
                        } else {
                          _expanded.add(key);
                        }
                      });
                      final status = Text(
                        notes.join(' · '),
                        style: t.caption.copyWith(color: c.textSecondary),
                      );
                      return Semantics(
                        container: true,
                        excludeSemantics: true,
                        label: label,
                        button: hasDetails,
                        expanded: hasDetails ? open : null,
                        onTap: hasDetails ? toggle : null,
                        child: CntDataRow(
                          inset: wide ? CntSpace.x3 : CntSpace.x1,
                          onTap: hasDetails ? toggle : null,
                          expanded: open,
                          detail: hasDetails
                              ? Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  spacing: CntSpace.x1,
                                  children: [
                                    Text(
                                      'Detalhes do cálculo',
                                      style: t.labelStrong,
                                    ),
                                    CntKeyValueList(
                                      children: [
                                        for (final (name, value, long)
                                            in details)
                                          CntKeyValue(
                                            label: name,
                                            value: Text(value),
                                            kind: long
                                                ? CntKeyValueKind.stacked
                                                : CntKeyValueKind.row,
                                          ),
                                      ],
                                    ),
                                  ],
                                )
                              : null,
                          child: Padding(
                            // Rows that do not open keep the same columns.
                            padding: EdgeInsets.only(
                              left: hasDetails ? 0 : CntDataRow.disclosureWidth,
                            ),
                            child: wide
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    spacing: CntSpace.x0_5,
                                    children: [
                                      row(cells, returnPct: shown),
                                      if (notes.isNotEmpty) status,
                                    ],
                                  )
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    spacing: CntSpace.x1_5,
                                    children: [
                                      Wrap(
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        spacing: CntSpace.x3,
                                        children: [
                                          Text(title, style: t.bodyStrong),
                                          if (notes.isNotEmpty) status,
                                        ],
                                      ),
                                      Wrap(
                                        spacing: CntSpace.x4,
                                        runSpacing: CntSpace.x2,
                                        children: [
                                          for (var i = 1; i < cells.length; i++)
                                            Column(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  labels[i],
                                                  style: t.caption.copyWith(
                                                    color: c.textSecondary,
                                                  ),
                                                ),
                                                if (i == 1 && shown != null)
                                                  CntDelta(shown)
                                                else
                                                  Text(
                                                    cells[i],
                                                    style: valueStyle(cells[i]),
                                                  ),
                                              ],
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            );
          },
        ),
        if (visible < groups.length)
          Padding(
            padding: const EdgeInsets.only(top: CntSpace.x2),
            child: CntButton.ghost(
              label: annual ? 'Ver anos anteriores' : 'Ver meses anteriores',
              onPressed: () => setState(() => visible += 12),
            ),
          ),
      ],
    );
  }

  // A yearly comparison needs the same uninterrupted months for both methods.
  double? _linkedDietz(List<ManagementMonth> months) {
    if (ManagementWindow.compound(months) == null) return null;
    var factor = 1.0;
    for (final m in months) {
      final v = m.dietzPct;
      if (v == null || !v.isFinite) return null;
      factor *= 1 + v / 100;
    }
    return (factor - 1) * 100;
  }
}

Widget _guide(
  BuildContext context,
  ManagementWindow w, {
  required bool annual,
}) {
  final t = context.cntText;
  final dates = [
    ('Última cotação usada', w.lastQuoteDate),
    ('Último CDI disponível', w.lastCdiDate),
    ('Último dólar oficial usado', w.lastPtaxDate),
    ('Pagamentos de referência até', w.referencePaymentsThrough),
  ];
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CntSpace.x2,
    children: [
      if (annual)
        Text(
          'O retorno anual combina os meses disponíveis de cada ano.',
          style: t.label,
        ),
      Text(
        'O acumulado reúne os retornos desde o primeiro mês. Se faltar um mês, a sequência para. O traço (—) indica um valor indisponível.',
        style: t.label,
      ),
      if (w.daily)
        Text(
          'A rentabilidade combina os retornos de cada dia. O método mensal considera quanto tempo cada aporte ou resgate afetou o saldo. Os dois incluem os RDBs.',
          style: t.label,
        ),
      Text('Como ler as estimativas', style: t.bodyStrong),
      Text(
        'Quando falta uma cotação, o cálculo pode usar o último preço ou o custo da compra. Algumas oscilações podem ficar de fora. Proventos conhecidos são os pagamentos já registrados.',
        style: t.label,
      ),
      Text(
        'Os números ao lado de cada motivo contam ocorrências. Para preços e custos, contamos uma por ativo e por dia, inclusive nos fins de semana.',
        style: t.label,
      ),
      if (dates.any((entry) => entry.$2 != null)) ...[
        Text('Datas de referência', style: t.bodyStrong),
        for (final (label, date) in dates)
          if (date != null)
            Text('$label ${CntFormat.dateBr(date)}', style: t.label),
      ],
    ],
  );
}
