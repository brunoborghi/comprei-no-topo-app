part of 'tax_report_page.dart';

class _ExportGuide extends StatelessWidget {
  const _ExportGuide({required this.report, required this.generate});
  final TaxData report;
  final VoidCallback generate;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final periods = _list(report['assessment']?['periods'] ?? []);
    final months = periods.where((p) => (p['warnings'] as List).isNotEmpty);
    final pending = periods.where((p) => p['settlement']?['principal'] == null);
    final initial =
        periods.isNotEmpty &&
        _list(periods.first['balances'])
            .any((b) => b['assumedOpening'] == true);
    final names = months
        .map((p) => _months[(p['month'] as int) - 1])
        .join(' · ');
    final holdings = _list(report['assessment']?['holdings'] ?? []);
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
            _Resources.links['Manual do ReVar']!,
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
