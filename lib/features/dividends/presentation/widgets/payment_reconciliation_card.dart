import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_disclosure.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/cnt_format.dart';
import '../../../../core/theme/cnt_theme.dart';
import '../../domain/services/payment_reconciliation.dart';

/// Dinheiro no meio de uma frase, com a máscara de sempre.
String paymentMoney(double? value, {required bool masked}) => value == null
    ? CntFormat.missing
    : masked
    ? CntChartFrame.maskedAmount
    : CntFormat.brl(value);

class PaymentReconciliationCard extends StatefulWidget {
  const PaymentReconciliationCard({
    super.key,
    required this.lines,
    required this.year,
    required this.through,
    this.masked = false,
  });

  /// Só o dinheiro some. Contagens, datas e situações continuam.
  final bool masked;
  final List<PaymentLine> lines;
  final int year;
  final String through;
  @override
  State<PaymentReconciliationCard> createState() =>
      _PaymentReconciliationCardState();
}

class _PaymentReconciliationCardState extends State<PaymentReconciliationCard>
    with AutomaticKeepAliveClientMixin {
  /// O filtro continua valendo quando o card sai da tela na rolagem.
  @override
  bool get wantKeepAlive => true;

  PaymentResult? filter;
  bool all = false;
  int limit = 12;
  String _money(double? value) => paymentMoney(value, masked: widget.masked);

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final rows = widget.lines
        .where((r) => all || r.day.startsWith('${widget.year}-'))
        .toList();
    final counts = <PaymentResult, int>{};
    for (final r in rows) {
      counts.update(r.result, (n) => n + 1, ifAbsent: () => 1);
    }
    final added = rows.where((r) => r.result.added);
    final amount = added.fold<double>(0, (v, r) => v + r.reference!);
    final adjusted = rows.where((r) => r.result == PaymentResult.adjusted);
    final delta = adjusted.fold<double>(
      0,
      (s, r) => s + r.appliedCents / 100 - r.wallet!,
    );
    final pending = rows.where((r) => r.result.pending).length;
    final selected = counts.containsKey(filter) ? filter : null;
    final show = rows
        .where(
          (r) => selected == null ? r.result.pending : r.result == selected,
        )
        .toList();
    final t = context.cntText;
    final note = switch (selected) {
      PaymentResult.outside => 'O resumo limita a lista a 500 registros. Nestes dias usamos a referência sem presumir que o pagamento está ausente da carteira.',
      PaymentResult.principal => 'Devolução de capital na liquidação do fundo. O valor não entra nos rendimentos.',
      PaymentResult.paired => 'A mesma parcela aparece com um dia de diferença. Mantivemos a data da carteira e contamos uma vez.',
      PaymentResult.nearby => 'Mantivemos o crédito da carteira quando há outra data em até 7 dias ou valor equivalente em até 31 dias.',
      _ => null,
    };
    final matched = counts[PaymentResult.matched] ?? 0;
    return CntSectionCard(
      child: CntDisclosure(
        heading: true,
        title:
            'Conferência com o arquivo importado · ${all ? "Histórico" : widget.year}',
        subtitle:
            '$matched conferem · ${added.length} incluídos (${_money(amount)}) · ${rows.length - added.length - pending - matched} classificados · $pending para conferir',
        summary: pending == 0
            ? CntBadge.status(CntStatus.checked)
            : CntBadge.status(CntStatus.toCheck, label: '$pending a conferir'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x3,
          children: [
            CntReadingWidth(
              child: Text(
                'Até ${CntFormat.dateBr(widget.through)} · ${rows.length} grupos por ativo e dia. As inclusões já fazem parte dos recebidos desta análise. Diferenças de até R\$ 0,01 contam como iguais. Nos pagamentos automáticos com várias parcelas e data corroborada, usamos o valor líquido do arquivo importado. O extrato original fica preservado.',
                style: t.label,
              ),
            ),
            if (adjusted.isNotEmpty)
              CntReadingWidth(
                child: Text(
                  'Ajuste líquido de ${_money(delta)} em ${adjusted.length} grupos de parcelas, já incluído no total.',
                  style: t.label,
                ),
              ),
            Wrap(
              spacing: CntSpace.x2,
              runSpacing: CntSpace.x1,
              children: [
                CntFilterChip(
                  multi: true,
                  label: 'Todo o histórico',
                  selected: all,
                  onTap: () => setState(() {
                    all = !all;
                    filter = null;
                    limit = 12;
                  }),
                ),
                for (final s in PaymentResult.values)
                  if (counts[s] case final count?)
                    CntFilterChip(
                      label: s.label,
                      count: count,
                      selected: selected == s,
                      onTap: () => setState(() {
                        filter = selected == s ? null : s;
                        limit = 12;
                      }),
                    ),
              ],
            ),
            Text(
              selected?.label ?? 'Para conferir no extrato',
              style: t.bodyStrong,
            ),
            if (note != null)
              CntReadingWidth(child: Text(note, style: t.label)),
            if (show.isEmpty)
              const CntEmptyState(
                kind: CntEmptyKind.done,
                size: CntStateSize.inline,
                title: 'Sem divergências identificadas neste recorte',
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, r) in show.take(limit).indexed)
                    CntDataRow(
                      divider: i < show.length - 1,
                      child: _PaymentRow(r, masked: widget.masked),
                    ),
                ],
              ),
            if (show.length > limit)
              Align(
                alignment: Alignment.centerLeft,
                child: CntButton.ghost(
                  label: 'Ver mais pagamentos',
                  onPressed: () => setState(() => limit += 24),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow(this.line, {required this.masked});
  final bool masked;
  final PaymentLine line;

  @override
  Widget build(BuildContext context) {
    String money(double? n) => paymentMoney(n, masked: masked);
    final details = [
      if (line.parts.length > 1)
        line.parts.map((v) => money(v / 100)).join(' + '),
      if (line.linkedDay != null)
        'Vínculo com ${CntFormat.dateBr(line.linkedDay)}',
      if (line.result == PaymentResult.adjusted)
        'Usado no dia ${money(line.appliedCents / 100)}',
      if (line.dated) 'Data presente no calendário',
    ];
    return CntRecord(
      title: Text('${CntFormat.dateBr(line.day)} · ${line.ticker}'),
      subtitle: Text(
        [
          'Carteira ${money(line.wallet)} · Arquivo ${money(line.reference)}${line.count > 1 ? " (${line.count} parcelas)" : ""}',
          ...details,
        ].join('\n'),
      ),
      trailing: CntBadge(
        line.result.label,
        tone: line.result.pending
            ? CntTone.warning
            : line.result == PaymentResult.matched
            ? CntTone.positive
            : CntTone.neutral,
      ),
    );
  }
}
