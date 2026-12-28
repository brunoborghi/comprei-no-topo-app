import 'package:comprei_no_topo_app/features/dividends/domain/services/dividend_ledger_service.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/composer_summary.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/widgets/monthly_income_summary.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/portfolio_pricing_gaps.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

Widget _preview(
  BuildContext context, {
  required List<Widget> children,
  double maxWidth = 1200,
}) => Material(
  color: context.cnt.canvas,
  child: Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: ListView(padding: const EdgeInsets.all(16), children: children),
    ),
  ),
);

/// Keep navigation within the catalog. These previews never access a portfolio.
Future<void> _showDestination(BuildContext context, String title) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(title)),
          body: const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Destino de demonstração com dados fictícios.'),
          ),
        ),
      ),
    );

class CatalogIncomePreview extends StatelessWidget {
  const CatalogIncomePreview({super.key});

  @override
  Widget build(BuildContext context) {
    final masked = context.select((PrivacyCubit c) => c.state);
    return _preview(
      context,
      children: [
        Text(
          'Mapa anual · dados fictícios',
          style: context.cntText.sectionTitle,
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton(
            onPressed: () => context.read<PrivacyCubit>().setMasked(!masked),
            child: Text(masked ? 'Mostrar valores' : 'Ocultar valores'),
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = (constraints.maxWidth / 360).floor().clamp(1, 3);
            final width = (constraints.maxWidth - 16 * (columns - 1)) / columns;
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                for (final (month, paid, count, expected, coverage) in const [
                  ('Jan', 1254.78, 1, 0.0, DividendCoverage.complete),
                  ('Fev', 0.0, 0, 0.0, DividendCoverage.complete),
                  ('Mar', 0.0, 2, 0.0, DividendCoverage.complete),
                  ('Abr', -27.50, 1, 0.0, DividendCoverage.complete),
                  ('Mai', 0.0, 0, 0.0, DividendCoverage.partial),
                  ('Jun', 0.0, 0, 85.0, DividendCoverage.unconfirmed),
                ])
                  Container(
                    width: width,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: context.cnt.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: context.cnt.borderSubtle),
                    ),
                    child: MonthlyIncomeSummary(
                      ticker: 'TEST11',
                      period: '$month/2026',
                      receivedBrl: paid,
                      receivedCount: count,
                      expectedBrl: expected,
                      expectedCount: expected > 0 ? 1 : 0,
                      coverage: coverage,
                      onOpenLedger: () =>
                          _showDestination(context, 'Extrato · $month/2026'),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class CatalogPricingPreview extends StatelessWidget {
  const CatalogPricingPreview({super.key});

  static PortfolioAssetEntity _asset(
    String symbol,
    AssetClass type,
    String reason,
  ) => PortfolioAssetEntity(
    id: symbol,
    ownerId: 'catalog',
    ticker: symbol,
    name: 'Exemplo $symbol',
    assetClass: type,
    sector: 'Exemplo',
    currency: type == AssetClass.stocksEua
        ? CurrencyCode.usd
        : CurrencyCode.brl,
    quantity: 1,
    avgPrice: 10,
    currentPrice: 0,
    fxRate: 1,
    balanceBrl: 0,
    investedBrl: 10,
    createdAt: DateTime.utc(2026),
    updatedAt: DateTime.utc(2026),
    pricing: {'valueBrl': null, 'costBrl': 10.0, 'reason': reason},
  );

  @override
  Widget build(BuildContext context) => _preview(
    context,
    children: [
      PortfolioPricingGaps(
        assets: [
          _asset('TEST3', AssetClass.acoesBr, 'missing_price'),
          _asset('DEMO', AssetClass.stocksEua, 'missing_fx'),
          _asset('CDB', AssetClass.rendaFixa, 'missing_rate'),
        ],
        onOpenPosition: (ctx, asset) =>
            _showDestination(ctx, 'Raio-X · ${asset.ticker}'),
      ),
    ],
  );
}

class CatalogComposerPreview extends StatelessWidget {
  const CatalogComposerPreview({super.key, required this.sale});
  final bool sale;

  @override
  Widget build(BuildContext context) => _preview(
    context,
    maxWidth: 560,
    children: [
      Text('Revisão · dados fictícios', style: context.cntText.sectionTitle),
      const SizedBox(height: 16),
      ComposerSummary(
        rows: {
          'Ativo': sale ? 'TEST3' : 'DEMO',
          'Data': '10/04/2026',
          'Quantidade': '4',
          'Preço por unidade': sale ? r'R$ 25,00' : r'US$ 25,00',
          'Taxas': r'R$ 1,00',
        },
        total: sale ? r'R$ 100,00' : r'R$ 500,00',
        sale: sale,
        usd: !sale,
      ),
    ],
  );
}
