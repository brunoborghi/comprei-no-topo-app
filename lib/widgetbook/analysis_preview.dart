import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/account_preference_status.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/widgets/ledger_date_range.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/asset_comparison.dart';
import 'package:material_ui/material_ui.dart';

class CatalogComparison extends StatelessWidget {
  const CatalogComparison({super.key});

  @override
  Widget build(BuildContext context) => _Preview(
    title: 'Comparar ativos · exemplo fictício',
    child: const AssetComparison(
      tickers: ['ALFA3', 'BETA4', 'CORA3'],
      rows: [
        ComparisonRow(
          group: 'Mercado',
          label: 'Cotação',
          values: [r'R$ 21,70', r'R$ 15,41', r'R$ 18,00'],
          periods: ['22/12/2026', '22/12/2026', '21/12/2026'],
        ),
        ComparisonRow(
          group: 'Rentabilidade',
          label: 'ROE',
          values: ['12,4%', 'N/D', '0,0%'],
          periods: ['2025', null, '2025'],
        ),
        ComparisonRow(
          group: 'Rentabilidade',
          label: 'Margem líquida',
          values: ['-3,2%', '5,4%', '2,1%'],
          periods: ['2025', '2025', '2025'],
        ),
      ],
    ),
  );
}

class CatalogAccountStatus extends StatelessWidget {
  const CatalogAccountStatus({super.key});

  @override
  Widget build(BuildContext context) => _Preview(
    title: 'Preferências · estados da gravação',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final state in ['', 'local', 'saving', 'confirmed', 'failed']) ...[
          AccountPreferenceStatus(preferenceStatus: state),
          const Divider(height: 32),
        ],
      ],
    ),
  );
}

class CatalogPeriod extends StatefulWidget {
  const CatalogPeriod({super.key});
  @override
  State<CatalogPeriod> createState() => _CatalogPeriodState();
}

class _CatalogPeriodState extends State<CatalogPeriod> {
  Map<String, String> draft = {'from': '31/02/2026', 'to': '01/02/2026'};
  @override
  Widget build(BuildContext context) => _Preview(
    title: 'Histórico · período de consulta',
    child: LedgerDateRange(
      draft: draft,
      onChanged: (value) => setState(() => draft = value),
    ),
  );
}

class CatalogAdaptiveDrawer extends StatelessWidget {
  const CatalogAdaptiveDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final mobile = width < AppLayoutTokens.tabletMinWidth;
    return _Preview(
      title: 'Detalhes da carteira',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            mobile
                ? 'Folha inferior'
                : 'Painel lateral · ${AppLayoutTokens.drawerWidth(width).round()} px',
            style: context.cntText.body,
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => showCntRightDrawer<void>(
              context: context,
              useRootNavigator: false,
              title: 'Filtrar extrato',
              subtitle: 'Selecione o período dos lançamentos.',
              body: const _PeriodEditor(),
            ),
            child: const Text('Abrir filtros'),
          ),
        ],
      ),
    );
  }
}

class _PeriodEditor extends StatefulWidget {
  const _PeriodEditor();
  @override
  State<_PeriodEditor> createState() => _PeriodEditorState();
}

class _PeriodEditorState extends State<_PeriodEditor> {
  Map<String, String> draft = {};
  @override
  Widget build(BuildContext context) => LedgerDateRange(
    draft: draft,
    onChanged: (value) => setState(() => draft = value),
  );
}

class _Preview extends StatelessWidget {
  const _Preview({required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Material(
    color: context.cnt.canvas,
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [CntSectionCard(title: title, child: child)],
    ),
  );
}
