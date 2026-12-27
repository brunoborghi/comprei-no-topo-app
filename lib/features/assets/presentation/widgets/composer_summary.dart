import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:material_ui/material_ui.dart';

/// The caller supplies localized values including currency and units.
class ComposerSummary extends StatelessWidget {
  const ComposerSummary({
    super.key,
    required this.ticker,
    required this.quantity,
    required this.unitPrice,
    required this.fees,
    required this.date,
    required this.total,
    required this.sale,
    required this.usd,
  });

  final String ticker, quantity, unitPrice, fees, date, total;
  final bool sale, usd;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final c = context.cnt;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.elevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.borderSubtle),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                sale ? 'Resumo da venda' : 'Resumo da movimentação',
                style: t.sectionTitle,
              ),
            ),
            for (final entry in {
              'Ativo': ticker,
              'Data': date,
              'Quantidade': quantity,
              'Preço por unidade': unitPrice,
              'Taxas': fees,
              'Total bruto em reais': total,
            }.entries) ...[
              const SizedBox(height: 12),
              MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(entry.key, style: t.label),
                    Text(
                      entry.value.isEmpty ? 'A informar' : entry.value,
                      style: t.tableValue,
                    ),
                  ],
                ),
              ),
            ],
            if (usd) ...[
              const SizedBox(height: 12),
              Text(
                'Confira o total em reais com a nota da corretora.',
                style: t.body,
              ),
            ],
            if (sale) ...[
              const SizedBox(height: 12),
              Text(
                'Este registro atualiza sua carteira. Nenhuma ordem será enviada à corretora.',
                style: t.body,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
