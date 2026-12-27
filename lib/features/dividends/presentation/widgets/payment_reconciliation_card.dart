import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/cnt_format.dart';
import '../../../../core/widgets/cnt_card.dart';
import '../../../../core/theme/cnt_theme.dart';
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
            '${counts[PaymentResult.matched] ?? 0} conferem · ${added.length} incluídos (${money(amount)}) · ${rows.length - added.length - pending - (counts[PaymentResult.matched] ?? 0)} classificados · $pending para conferir',
            style: style,
          ),
          children: [
            Text(
              'Até ${CntFormat.dateBr(widget.through)} · ${rows.length} grupos por ativo e dia. As inclusões já fazem parte dos recebidos desta análise. Diferenças de até R\$ 0,01 contam como iguais. Nos pagamentos automáticos com várias parcelas e data corroborada, usamos o líquido do Investidor10 para a análise gerencial. O extrato original fica preservado.',
              style: style,
            ),
            if (adjusted.isNotEmpty)
              Text(
                'Ajuste líquido de ${money(delta)} em ${adjusted.length} grupos de parcelas, já incluído no total.',
                style: style,
              ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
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
                  if (counts.containsKey(s))
                    CntFilterChip(
                      label: '${s.label} · ${counts[s]}',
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
