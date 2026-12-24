import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:material_ui/material_ui.dart';

String _reason(String code) => switch (code) {
  'missing_price' || 'missing_close' => 'Sem preço de fechamento',
  'missing_open' => 'Sem saldo inicial',
  'missing_cost' => 'Custo indisponível',
  'missing_flow' => 'Fluxo sem conversão',
  'missing_month' => 'Competência ausente',
  'carried_cdi' => 'Estimativa com o último CDI disponível',
  'missing_cdi' => 'CDI ausente por produto e dia',
  'investidor10_balance' => 'Saldo informado pelo Investidor 10',
  'investidor10_payments' => 'Pagamentos do Investidor 10',
  'conversion_mark' => 'Valor estimado na conversão',
  'price_older_than_week' => 'Cotação com mais de uma semana',
  'rdb_gross_cdi' => 'RDB estimado pelo CDI bruto',
  'rdb_excess_redemption' => 'Resgate acima do saldo de RDB',
  'no_exposure' => 'Sem posição no período',
  'invalid_opening' => 'Saldo inicial inválido',
  'ptax' => 'Conversão pela PTAX',
  'nonpositive_base' => 'Base nula ou negativa',
  'income_coverage' || 'income_review' => 'Proventos pendentes de revisão',
  'known_payments_only' => 'Apenas proventos conhecidos',
  'ledger_cost' || 'split_cost' => 'Custo remanescente',
  'estimated_opening' => 'Abertura estimada',
  'carried_price' || 'repeated_price' => 'Preço repetido',
  'rounded_exit' => 'Arredondamento na saída',
  'paired_conversion' => 'Conversão vinculada',
  _ => code.replaceAll('_', ' '),
};

String _period(String key) => '${key.substring(5)}/${key.substring(0, 4)}';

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
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.window, t = context.cntText, c = context.cnt;
    if (widget.masked) return Text('Rentabilidade oculta', style: t.label);
    if (w.months.isEmpty) {
      return Text('Sem competências neste período.', style: t.label);
    }
    final groups = <String, List<ManagementMonth>>{};
    final cumulative = <String, double?>{};
    for (final (i, m) in w.months.indexed) {
      final key = annual ? m.month.substring(0, 4) : m.month;
      (groups[key] ??= []).add(m);
      cumulative[key] = w.accumulated[i];
    }
    final labels = [
      annual ? 'Ano' : 'Competência',
      w.daily ? 'TWR' : 'Dietz',
      if (w.daily) 'Dietz com RDB',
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
          }),
        ),
        const SizedBox(height: 12),
        Text(
          annual
              ? 'Retorno composto dos meses exibidos em cada ano. O acumulado considera toda a janela até o fim de cada período.'
              : 'O acumulado considera os meses desde o início da janela. Uma lacuna interrompe a sequência.',
          style: t.label,
        ),
        if (w.daily && w.rdbSource == 'investidor10')
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Os fluxos dos RDBs vieram do Investidor 10. O saldo pode usar o valor informado ou uma estimativa pelo CDI. Conferência com o Nubank pendente.',
              style: t.labelSemiBold,
            ),
          ),
        for (final (label, date) in [
          ('Última cotação usada', w.lastQuoteDate),
          ('Último CDI disponível', w.lastCdiDate),
          ('Última PTAX usada nos fluxos', w.lastPtaxDate),
          ('Pagamentos de referência até', w.referencePaymentsThrough),
        ])
          if (date != null)
            Text('$label ${CntFormat.dateBr(date)}', style: t.label),
        if (w.daily && annual)
          Text(
            'O Dietz anual compõe as taxas mensais com RDB nos mesmos meses do TWR.',
            style: t.label,
          ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, box) {
            final wide =
                box.maxWidth >=
                (w.daily ? 540 : 410) *
                    MediaQuery.textScalerOf(context).scale(1);
            TextStyle valueStyle(String cell) => t.tableValue.copyWith(
              color: cell == '—' ? c.textSecondary : c.textPrimary,
            );
            Widget row(List<String> cells, {bool heading = false}) => Row(
              spacing: 8,
              children: [
                for (final (i, cell) in cells.indexed)
                  Expanded(
                    child: Text(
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
                  CntTableHeader(inset: 10, child: row(labels, heading: true)),
                for (final (index, key)
                    in groups.keys.toList().reversed.take(visible).indexed)
                  Builder(
                    builder: (context) {
                      final ms = groups[key]!;
                      final pct = annual
                          ? ManagementWindow.compound(ms)
                          : ms.first.available
                          ? ms.first.returnPct
                          : null;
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
                      final detail = [
                        if (comparisons.isNotEmpty)
                          'Proventos por ativo e data de pagamento na janela do Investidor 10 · '
                              '${count((p) => p.matched)} iguais, '
                              '${count((p) => p.referenceOnly)} só no Investidor 10, '
                              '${count((p) => p.bookOnly)} só na carteira e '
                              '${count((p) => p.differentAmount)} com valor diferente',
                        if (dates.isNotEmpty)
                          'Dias sem CDI: ${dates.map((d) => CntFormat.dateBr(d)).join(', ')}',
                        ...notes,
                        for (final e in reasons.entries)
                          '${_reason(e.key)} (${e.value})',
                      ].join(' · ');
                      return Semantics(
                        container: true,
                        excludeSemantics: true,
                        label: [
                          title,
                          for (var i = 1; i < cells.length; i++)
                            '${labels[i]} ${cells[i] == '—' ? 'indisponível' : cells[i]}',
                          if (detail.isNotEmpty) detail,
                        ].join(', '),
                        child: CntDataRow(
                          index: index,
                          inset: wide ? 10 : 6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (wide)
                                row(cells)
                              else ...[
                                Text(title, style: t.tableValue),
                                const SizedBox(height: 6),
                                CntMetricGrid(
                                  minWidth: 95,
                                  children: [
                                    for (var i = 1; i < cells.length; i++)
                                      Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(labels[i], style: t.micro),
                                          Text(
                                            cells[i],
                                            style: valueStyle(cells[i]),
                                          ),
                                        ],
                                      ),
                                  ],
                                ),
                              ],
                              if (detail.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    detail,
                                    style: t.label.copyWith(
                                      color: c.textSecondary,
                                    ),
                                  ),
                                ),
                            ],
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
          TextButton(
            onPressed: () => setState(() => visible += 12),
            child: Text(
              annual ? 'Ver anos anteriores' : 'Ver meses anteriores',
            ),
          ),
        const Divider(height: 24),
        Text('Como ler as estimativas', style: t.bodySemiBold),
        const SizedBox(height: 6),
        Text(
          'Preços repetidos mantêm a última cotação disponível. O custo pode substituir um preço ausente e ocultar oscilações. Proventos conhecidos incluem apenas pagamentos registrados.',
          style: t.label,
        ),
        Text(
          'Os números entre parênteses contam ocorrências. No TWR, preço repetido e custo contam uma vez por ativo e por dia, inclusive nos fins de semana.',
          style: t.label,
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
