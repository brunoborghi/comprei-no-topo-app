import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/cnt_format.dart';
import '../../../../core/widgets/cnt_primitives.dart';
import '../../../../core/widgets/cnt_disclosure.dart';
import '../../../../core/widgets/cnt_key_value.dart';
import '../../../../core/widgets/cnt_numbers.dart';
import '../../../../core/widgets/cnt_page_scaffold.dart';
import '../../../../core/theme/cnt_theme.dart';
import '../../domain/services/stock_income.dart';
import 'payment_reconciliation_card.dart';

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
    if (income == null) return const SizedBox.shrink();
    final StockIncomeSummary(:paid, :gross, :net, :usd, :year) = income;
    String real(double value) => paymentMoney(value, masked: masked);
    String dollar(double value) => masked
        ? 'US\$ •••••'
        : 'US\$ ${CntFormat.decimal(value, decimals: value < 0.01 ? 6 : 2)}';
    final title = [
      if (paid.isNotEmpty) '${real(net)} recebidos',
      if (gross.isNotEmpty) '${dollar(usd)} brutos estimados',
      if (paid.isEmpty && gross.isEmpty) 'Sem pagamentos identificados',
    ].join('  ·  ');
    final t = context.cntText;
    return CntSectionCard(
      child: CntDisclosure(
        heading: true,
        title: 'Proventos de stocks · $year',
        subtitle: title,
        rememberAs: 'proventos-stocks-$year',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x3,
          children: [
            if (paid.isNotEmpty) ...[
              Text('Incluídos nos recebidos', style: t.bodyStrong),
              CntKeyValueList(
                children: [
                  for (final p in paid)
                    CntKeyValue(
                      label:
                          '${CntFormat.dateBr(p.date)} · ${p.ticker}${p.id.startsWith("ref-stock:") ? " · Arquivo importado" : ""}',
                      value: CntAmount(p.totalBrl, masked: masked),
                    ),
                ],
              ),
            ],
            if (gross.isNotEmpty) ...[
              Text('Bruto antes de impostos e taxas', style: t.bodyStrong),
              CntReadingWidth(
                child: Text(
                  'Estimativa pela posição anterior à data ex. Pode corresponder aos mesmos pagamentos acima. Não soma ao recebido. Conversão pelo dólar oficial de venda quando disponível.',
                  style: t.label,
                ),
              ),
              CntKeyValueList(
                children: [
                  for (final g in gross)
                    CntKeyValue(
                      label: '${CntFormat.dateBr(g.day)} · ${g.ticker}',
                      value: Text(
                        '${dollar(g.usd)} · ${g.brl == null ? "Sem PTAX" : real(g.brl!)}',
                      ),
                    ),
                ],
              ),
            ],
            if (paid.isEmpty && gross.isEmpty)
              CntReadingWidth(
                child: Text(
                  'Ainda não há dados suficientes para confirmar os créditos desse ano.',
                  style: t.label,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
