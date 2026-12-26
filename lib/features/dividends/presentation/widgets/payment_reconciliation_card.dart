import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/cnt_theme.dart';
import '../../../../core/utils/cnt_format.dart';
import '../../../../core/widgets/cnt_card.dart';
import '../../../../core/widgets/cnt_primitives.dart';
import '../../domain/services/payment_reconciliation.dart';

class PaymentReconciliationCard extends StatefulWidget {
  const PaymentReconciliationCard({
    super.key,
    required this.lines,
    required this.year,
    required this.through,
  });

  final List<PaymentLine> lines;
  final int year;
  final String through;

  @override
  State<PaymentReconciliationCard> createState() =>
      _PaymentReconciliationCardState();
}

class _PaymentReconciliationCardState extends State<PaymentReconciliationCard> {
  PaymentResult? filter;
  bool all = false;
  int limit = 12;

  @override
  Widget build(BuildContext context) {
    final summary = PaymentReconciliationSummary.compute(
      lines: widget.lines,
      year: widget.year,
      allHistory: all,
      filter: filter,
    );
    final selected = summary.selectedFilter;
    final show = summary.visibleRows;
    final style = context.cntText.label;
    String money(double? n) => n == null ? '—' : CntFormat.brl(n);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CntCardSurface(
        child: ExpansionTile(
          tilePadding: EdgeInsets.zero,
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          title: Text(
            'Conciliação com o Investidor10 · ${all ? "Histórico" : widget.year}',
            style: context.cntText.tableValue,
          ),
          subtitle: Text(
            '${summary.counts[PaymentResult.matched] ?? 0} conferem · ${summary.addedCount} incluídos (${money(summary.addedAmount)}) · ${summary.classifiedCount} classificados · ${summary.pendingCount} para conferir',
            style: style,
          ),
          children: [
            Text(
              'Até ${CntFormat.dateBr(widget.through)} · ${summary.rows.length} grupos por ativo e dia. As inclusões já fazem parte dos recebidos desta análise. Diferenças de até R\$ 0,01 contam como iguais. Nos pagamentos automáticos com várias parcelas e data corroborada, usamos o líquido do Investidor10 para a análise gerencial. O extrato original fica preservado.',
              style: style,
            ),
            if (summary.adjustedCount > 0)
              Text(
                'Ajuste líquido de ${money(summary.adjustedDelta)} em ${summary.adjustedCount} grupos de parcelas, já incluído no total.',
                style: style,
              ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _ReconciliationFilterPill(
                  label: 'Todo o histórico',
                  selected: all,
                  onTap: () => setState(() {
                    all = !all;
                    filter = null;
                    limit = 12;
                  }),
                ),
                for (final s in PaymentResult.values)
                  if (summary.counts.containsKey(s))
                    _ReconciliationFilterPill(
                      label: '${s.label} · ${summary.counts[s]}',
                      selected: selected == s,
                      onTap: () => setState(() {
                        filter = selected == s ? null : s;
                        limit = 12;
                      }),
                    ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              selected?.label ?? 'Para conferir no extrato',
              style: context.cntText.tableValue,
            ),
            if (selected == PaymentResult.outside)
              Text(
                'O resumo limita a lista a 500 lançamentos. Nestes dias usamos a referência sem presumir que o pagamento está ausente da carteira.',
                style: style,
              ),
            if (selected == PaymentResult.principal)
              Text(
                'Devolução de capital na liquidação do fundo. O valor não entra nos rendimentos.',
                style: style,
              ),
            if (selected == PaymentResult.paired)
              Text(
                'A mesma parcela aparece com um dia de diferença. Mantivemos a data da carteira e contamos uma vez.',
                style: style,
              ),
            if (selected == PaymentResult.nearby)
              Text(
                'Mantivemos o crédito da carteira quando há outra data em até 7 dias ou valor equivalente em até 31 dias.',
                style: style,
              ),
            if (show.isEmpty)
              Text(
                'Sem divergências identificadas neste recorte.',
                style: style,
              ),
            for (final r in show.take(limit))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Wrap(
                  spacing: 15,
                  runSpacing: 4,
                  children: [
                    Text(
                      '${CntFormat.dateBr(r.day)} · ${r.ticker} · ${r.result.label}',
                    ),
                    Text(
                      'Carteira ${money(r.wallet)}   ·   Investidor10 ${money(r.reference)}${r.count > 1 ? " (${r.count} parcelas)" : ""}',
                      style: style,
                    ),
                    if (r.parts.length > 1)
                      Text(
                        r.parts.map((v) => money(v / 100)).join(' + '),
                        style: style,
                      ),
                    if (r.linkedDay != null)
                      Text(
                        'Vínculo com ${CntFormat.dateBr(r.linkedDay)}',
                        style: style,
                      ),
                    if (r.result == PaymentResult.adjusted)
                      Text(
                        'Usado no dia ${money(r.appliedCents / 100)}',
                        style: style,
                      ),
                    if (r.dated)
                      Text('Data presente no calendário', style: style),
                  ],
                ),
              ),
            if (show.length > limit)
              TextButton(
                onPressed: () => setState(() => limit += 24),
                child: const Text('Ver mais pagamentos'),
              ),
          ],
        ),
      ),
    );
  }
}

class _ReconciliationFilterPill extends StatelessWidget {
  const _ReconciliationFilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: CntPressable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? c.primarySoft : c.elevated,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? c.primary : c.borderSubtle,
            ),
          ),
          child: Text(
            label,
            style: t.label.copyWith(
              color: selected ? c.primary : c.textSecondary,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
