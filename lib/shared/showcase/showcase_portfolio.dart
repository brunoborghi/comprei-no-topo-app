/// A carteira de exemplo: uma fonte só para as miniaturas da entrada e para o
/// catálogo. Os ativos são inventados, sem correspondente em nenhuma bolsa, e
/// nenhum número é de alguém. Ver `openspec/changes/entrada-travessia`, D6.
library;

import 'package:comprei_no_topo_app/core/widgets/charts/cnt_summit_chart.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';

const showcaseSummary = PortfolioSummaryEntity(
  totalBalanceBrl: 428750.42,
  totalInvestedBrl: 361200,
  totalProfitBrl: 67550.42,
  totalProfitPct: 18.7,
  weightedDy12mPct: 7.4,
  projectedAnnualDividendsBrl: 31720,
  weightedFundamentalScore: 78,
  estimatedVolatilityPct: 14.2,
  estimatedSharpe: 1.18,
  top3ConcentrationPct: 41.5,
  allocations: [],
  topGainers: [],
  topLosers: [],
  topPositions: [],
);

const showcaseWealth = <WealthPoint>[
  WealthPoint(label: 'Jan', wealth: 280000, invested: 250000),
  WealthPoint(label: 'Abr', wealth: 312000, invested: 275000),
  WealthPoint(label: 'Jul', wealth: 348500, invested: 301000),
  WealthPoint(label: 'Out', wealth: 401200, invested: 340000),
  WealthPoint(label: 'Dez', wealth: 428750, invested: 361200),
];

/// Fechamentos mensais de 2025 e 2026. O topo é agosto de 2026 e o último
/// ponto é o patrimônio de [showcaseSummary].
const showcaseMonthlyWealth = <WealthPoint>[
  WealthPoint(label: '2025-01', wealth: 231400, invested: 215000),
  WealthPoint(label: '2025-02', wealth: 236900, invested: 221500),
  WealthPoint(label: '2025-03', wealth: 233200, invested: 228000),
  WealthPoint(label: '2025-04', wealth: 241800, invested: 233500),
  WealthPoint(label: '2025-05', wealth: 252600, invested: 240000),
  WealthPoint(label: '2025-06', wealth: 249100, invested: 246500),
  WealthPoint(label: '2025-07', wealth: 258700, invested: 252000),
  WealthPoint(label: '2025-08', wealth: 268300, invested: 258500),
  WealthPoint(label: '2025-09', wealth: 266900, invested: 265000),
  WealthPoint(label: '2025-10', wealth: 276200, invested: 271000),
  WealthPoint(label: '2025-11', wealth: 288400, invested: 277500),
  WealthPoint(label: '2025-12', wealth: 296500, invested: 284000),
  WealthPoint(label: '2026-01', wealth: 312000, invested: 290500),
  WealthPoint(label: '2026-02', wealth: 308400, invested: 297000),
  WealthPoint(label: '2026-03', wealth: 326700, invested: 303000),
  WealthPoint(label: '2026-04', wealth: 345900, invested: 310000),
  WealthPoint(label: '2026-05', wealth: 368200, invested: 316500),
  WealthPoint(label: '2026-06', wealth: 391400, invested: 323000),
  WealthPoint(label: '2026-07', wealth: 417800, invested: 329000),
  WealthPoint(label: '2026-08', wealth: 440600, invested: 335500),
  WealthPoint(label: '2026-09', wealth: 421300, invested: 342000),
  WealthPoint(label: '2026-10', wealth: 404700, invested: 348000),
  WealthPoint(label: '2026-11', wealth: 412900, invested: 355000),
  WealthPoint(label: '2026-12', wealth: 428750.42, invested: 361200),
];

/// Percentuais por classe, na ordem fixa do contrato visual.
const showcaseAllocation = <String, double>{
  'Ações BR': 34,
  'FIIs': 21,
  'Stocks EUA': 12,
  'BDRs': 5,
  'ETFs': 7,
  'Cripto': 4,
  'Tesouro': 8,
  'Renda Fixa': 6,
  'Previdência / Outros': 3,
};

/// Números da primeira dobra que não fazem parte de [showcaseSummary].
const showcaseOverview = (
  dayChangeBrl: 2895.84,
  dayChangePct: .68,
  income12mBrl: 29840.0,
  returnPct: 21.3,
  returnAboveCdiPp: 5.8,
  nextIncomeBrl: 2310.0,
  independencePct: 15.0,
  triggeredAlerts: 2,
);

/// Posições listadas da carteira de exemplo.
const showcasePositions = <ShowcasePosition>[
  ShowcasePosition(
    ticker: 'TOPO3',
    name: 'Companhia do Topo',
    weightPct: 31.3,
    dyPct: 2.4,
    balanceBrl: 134208,
    variationPct: 1.12,
    profitabilityPct: 22.4,
    sparkline: [32.1, 33.4, 34.0, 35.2, 36.8, 38.4],
  ),
  ShowcasePosition(
    ticker: 'CUME11',
    name: 'Cume Renda Imobiliária',
    weightPct: 18.6,
    dyPct: 8.7,
    balanceBrl: 79733.5,
    variationPct: -0.42,
    profitabilityPct: 9.8,
    sparkline: [107.8, 107.1, 105.8, 106.4, 105.2, 104.5],
  ),
  ShowcasePosition(
    ticker: 'TRVS34',
    name: 'Travessia Global',
    weightPct: 12.1,
    dyPct: 0.5,
    balanceBrl: 51897.6,
    variationPct: 0.86,
    profitabilityPct: 14.2,
    sparkline: [57.9, 58.9, 58.3, 59.9, 60.5, 61.2],
  ),
];

/// Uma linha de posição, só com o que a lista mostra.
class ShowcasePosition {
  const ShowcasePosition({
    required this.ticker,
    required this.name,
    required this.weightPct,
    required this.dyPct,
    required this.balanceBrl,
    required this.variationPct,
    required this.profitabilityPct,
    required this.sparkline,
  });

  final String ticker;
  final String name;
  final double weightPct;
  final double dyPct;
  final double balanceBrl;
  final double variationPct;
  final double profitabilityPct;
  final List<double> sparkline;
}
