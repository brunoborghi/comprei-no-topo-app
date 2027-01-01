import 'package:comprei_no_topo_app/features/insights/domain/entities/insight_input.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/thesis.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/insight_engine.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/findings_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/widgetbook/insights_fixture.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:material_ui/material_ui.dart';

/// Bússola, aba Achados.
const bussolaAchadosScreens = <ScreenStory>[
  ScreenStory('Bússola · Achados', [
    ScreenState('Pronto', _ready),
    ScreenState('Todos os tipos', _all),
    ScreenState('Fundos sem avaliação', _funds),
    ScreenState('Carregando', _loading),
    ScreenState('Nada fora do lugar', _empty),
    ScreenState('Histórico parcial', _partial),
    ScreenState('Falha', _failure),
    ScreenState('Dado antigo', _stale),
    ScreenState('Sem conexão', _offline),
    ScreenState('Aba sem fonte', _unlinked),
    ScreenState('Valores ocultos', _ready, masked: true),
  ]),
];

InsightAsset _asset(String ticker, double weight, [AssetClass? type]) => (
  ticker: ticker,
  assetClass: type ?? AssetClass.acoesBr,
  sector: null,
  weightPct: weight,
);
InsightIncome _paid(String ticker, int year, int month, double total) => (
  ticker: ticker,
  date: DateTime.utc(year, month, 10),
  exDate: null,
  totalBrl: total,
  received: true,
);

/// Uma carteira fictícia, em 28/12/2026, com motivo para os treze tipos.
final catalogInsightInput = InsightInput(
  complete: true,
  now: DateTime.utc(2026, 12, 28),
  assets: [
    _asset('PETR4', 31),
    _asset('ITUB4', 20),
    _asset('BBDC4', 15),
    _asset('CNTF11', 14, AssetClass.fiis),
    _asset('TAEE11', 12),
    _asset('VALE3', 8),
  ],
  classes: const [
    (
      assetClass: AssetClass.acoesBr,
      actualPct: 86,
      targetPct: 75,
      deviationPp: 11,
    ),
    (
      assetClass: AssetClass.fiis,
      actualPct: 14,
      targetPct: 20,
      deviationPp: -6,
    ),
  ],
  topThreePct: 66,
  incomeShare: const [
    (name: 'PETR4', sharePct: 44),
    (name: 'TAEE11', sharePct: 21),
  ],
  incomeEntries: [
    for (final month in const [4, 8]) ...[
      _paid('TAEE11', 2025, month, 100),
      _paid('TAEE11', 2026, month, 65),
      _paid('ITUB4', 2025, month, 50),
      _paid('ITUB4', 2026, month, 61),
    ],
    (
      ticker: 'CNTF11',
      date: DateTime.utc(2027, 1, 14),
      exDate: DateTime.utc(2026, 12, 31),
      totalBrl: 40,
      received: false,
    ),
  ],
  pairs: const [
    (first: 'ITUB4', second: 'BBDC4', correlation: .91, months: 24),
  ],
  fromPeakPct: -12.4,
  months: [
    for (var i = 0; i < 12; i++)
      (
        month: i == 0 ? '2025-12' : '2026-${'$i'.padLeft(2, '0')}',
        portfolioPct: .9,
        cdiPct: 1.1,
      ),
  ],
  sectors: const [
    (name: 'Financeiro', sharePct: 42),
    (name: 'Energia', sharePct: 31),
  ],
  theses: [
    Thesis(
      ticker: 'VALE3',
      text: 'Cresce com a demanda por minério.',
      version: 1,
      updatedAt: DateTime.utc(2026, 8, 3),
      check: ThesisCheck(
        status: ThesisStatus.broken,
        checkedAt: DateTime.utc(2026, 12, 20, 15),
      ),
    ),
  ],
  vacancy: const {
    'CNTF11': [
      (month: '2026-03', vacancyPct: 6),
      (month: '2026-09', vacancyPct: 9),
    ],
  },
);

/// O que o motor de verdade tira dela. Os dois primeiros são novos.
final catalogEngineFindings = FindingsView(
  findings: [
    for (final (i, insight) in InsightEngine.findings(
      catalogInsightInput,
    ).indexed)
      FindingView(insight, isNew: i < 2),
  ],
);

Widget _ready(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaAchadosScreens_ready'),
  InsightTab.achados,
);
Widget _all(BuildContext _) => CatalogCompassPage(
  key: const ValueKey('bussolaAchadosScreens_all'),
  InsightTab.achados,
  findings: catalogEngineFindings,
);
Widget _funds(BuildContext _) => CatalogCompassPage(
  key: const ValueKey('bussolaAchadosScreens_funds'),
  InsightTab.achados,
  findings: catalogFundsSkipped,
);
Widget _loading(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaAchadosScreens_loading'),
  InsightTab.achados,
  read: CatalogCompassRead.loading,
);
Widget _empty(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaAchadosScreens_empty'),
  InsightTab.achados,
  read: CatalogCompassRead.empty,
);
Widget _partial(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaAchadosScreens_partial'),
  InsightTab.achados,
  read: CatalogCompassRead.partial,
);
Widget _failure(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaAchadosScreens_failure'),
  InsightTab.achados,
  read: CatalogCompassRead.failure,
);
Widget _stale(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaAchadosScreens_stale'),
  InsightTab.achados,
  read: CatalogCompassRead.stale,
);
Widget _offline(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaAchadosScreens_offline'),
  InsightTab.achados,
  offline: true,
);
Widget _unlinked(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaAchadosScreens_unlinked'),
  InsightTab.achados,
  linked: false,
);
