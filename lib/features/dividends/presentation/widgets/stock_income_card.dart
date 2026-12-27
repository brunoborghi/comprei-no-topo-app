import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/cnt_format.dart';
import '../../../../core/widgets/cnt_card.dart';
import '../../../../core/theme/cnt_theme.dart';
import '../../domain/services/stock_income.dart';

class StockIncomeCard extends StatelessWidget {
  const StockIncomeCard({
    super.key,
    required this.summary,
    required this.masked,
  });
  final StockIncomeSummary? summary;
  final bool masked;

  @override
  Widget build(BuildContext context) {
    final income = summary;
    if (masked || income == null) return const SizedBox.shrink();
    final StockIncomeSummary(:paid, :gross, :net, :usd, :year) = income;
    String dollar(double value) =>
        'US\$ ${CntFormat.decimal(value, decimals: value < 0.01 ? 6 : 2)}';
    final title = [
      if (paid.isNotEmpty) '${CntFormat.brl(net)} recebidos',
      if (gross.isNotEmpty) '${dollar(usd)} brutos estimados',
      if (paid.isEmpty && gross.isEmpty) 'Sem pagamentos identificados',
    ].join('  ·  ');
    final style = context.cntText.label;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: CntCardSurface(
        child: ExpansionTile(
          tilePadding: EdgeInsets.zero,
          childrenPadding: const EdgeInsets.only(bottom: 10),
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          title: Text(
            'Proventos de stocks · $year',
            style: context.cntText.tableValue,
          ),
          subtitle: Text(title, style: style),
          children: [
            if (paid.isNotEmpty) ...[
              Text(
                'Incluídos nos recebidos',
                style: context.cntText.tableValue,
              ),
              for (final p in paid)
                Text(
                  '${CntFormat.dateBr(p.date)} · ${p.ticker} · ${CntFormat.brl(p.totalBrl)}${p.id.startsWith("ref-stock:") ? " · Arquivo importado" : ""}',
                ),
            ],
            if (gross.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                'Bruto antes de impostos e taxas',
                style: context.cntText.tableValue,
              ),
              Text(
                'Estimativa pela posição anterior à data ex. Pode corresponder aos mesmos pagamentos acima. Não soma ao recebido. Conversão pelo dólar oficial de venda quando disponível.',
                style: style,
              ),
              for (final g in gross)
                Text(
                  '${CntFormat.dateBr(g.day)} · ${g.ticker} · ${dollar(g.usd)} · ${g.brl == null ? "Sem PTAX" : CntFormat.brl(g.brl!)}',
                ),
            ],
            if (paid.isEmpty && gross.isEmpty)
              Text(
                'Ainda não há dados suficientes para confirmar os créditos desse ano.',
                style: style,
              ),
          ],
        ),
      ),
    );
  }
}
