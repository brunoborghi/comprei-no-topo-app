import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/external_url_helper.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/entities/tax_report_entities.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/tax/tax_format_helpers.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class TaxExportGuide extends StatelessWidget {
  const TaxExportGuide({
    super.key,
    required this.report,
    required this.generate,
  });

  final TaxReportEntity report;
  final VoidCallback generate;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final periods =
        report.assessment?.periods ?? const <TaxPeriodAssessmentEntity>[];
    final months = periods.where((p) => p.warnings.isNotEmpty);
    final pending = periods.where((p) => p.settlement?.principal == null);
    final initial =
        periods.isNotEmpty &&
        periods.first.balances.any((b) => b.assumedOpening);
    final names = months
        .map((p) => TaxFormatHelpers.shortMonths[p.month - 1])
        .join(' · ');
    final holdings = report.assessment?.holdings ?? const <TaxHoldingEntity>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Guia de preenchimento', style: t.sectionTitle),
        const SizedBox(height: 8),
        Text(
          'O Comprei no Topo calcula os resultados a partir do extrato e dos ajustes fiscais da carteira. O PDF inclui Copia e Cola, fichas do ano, memória dos cálculos e documentos para revisão.',
          style: t.body,
        ),
        const Divider(height: 26),
        for (final item in [
          (
            'Bens e direitos',
            '${holdings.length} ativos com histórico em bolsa',
          ),
          ('Apuração', '${periods.length} meses'),
          if (months.isNotEmpty) ('Meses com alertas', names),
          if (pending.isNotEmpty)
            ('Fechamento pendente', '${pending.length} meses'),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.$1, style: t.label),
                Text(item.$2, style: t.bodySemiBold),
              ],
            ),
          ),
        if (initial)
          Text(
            'Confirme os prejuízos iniciais na última declaração. O cálculo usa zero onde não há saldo informado.',
            style: t.label.copyWith(color: context.cnt.warning),
          ),
        if (periods.isEmpty)
          Text(
            'Este ano tem apenas conferência de registros. A apuração está disponível em 2025 e 2026.',
            style: t.label,
          ),
        const Divider(height: 26),
        Text('Antes de declarar', style: t.bodySemiBold),
        const SizedBox(height: 6),
        Text(
          'Confira os CNPJs e rendimentos nos informes das instituições. Use as notas para validar taxas e IRRF. O arquivo contém dados financeiros e fica sem senha.',
          style: t.label,
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          icon: const Icon(LucideIcons.externalLink, size: 16),
          onPressed: () => openExternalArticle(
            context,
            TaxFormatHelpers.rfbLinks['Manual do ReVar']!,
          ),
          label: const Text('Manual do ReVar'),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () {
            Navigator.of(context).pop();
            generate();
          },
          icon: const Icon(LucideIcons.fileText, size: 16),
          label: const Text('Gerar PDF'),
        ),
      ],
    );
  }
}
