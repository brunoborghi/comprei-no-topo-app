import 'dart:async';
import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/fii_insight_section.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_fundamentals.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:material_ui/material_ui.dart';

/// Os estados de fundo imobiliário no Raio-X. Da Onda 2 de `brapi-fundamentos`.
const raioXFiiScreens = <ScreenStory>[
  ScreenStory('Raio-X, FII', [
    ScreenState('Fundo de tijolo', _brick),
    ScreenState('Fundo de papel', _paper),
    ScreenState('Imóveis sem taxa de vacância', _unrated),
    ScreenState('Sem histórico', _noHistory),
    ScreenState('Carregando', _loading),
    ScreenState('Falha', _failed),
    ScreenState('Sem leitura na fonte', _missing),
    ScreenState('Valores ocultos', _brick, masked: true),
  ]),
];

Widget _brick(BuildContext _) =>
    const FiiInsightPreview(FiiPreviewKind.brick, key: ValueKey('tijolo'));
Widget _paper(BuildContext _) =>
    const FiiInsightPreview(FiiPreviewKind.paper, key: ValueKey('papel'));
Widget _unrated(BuildContext _) =>
    const FiiInsightPreview(FiiPreviewKind.unrated, key: ValueKey('sem-taxa'));
Widget _noHistory(BuildContext _) => const FiiInsightPreview(
  FiiPreviewKind.noHistory,
  key: ValueKey('sem-historico'),
);
Widget _loading(BuildContext _) => const FiiInsightPreview(
  FiiPreviewKind.loading,
  key: ValueKey('carregando'),
);
Widget _failed(BuildContext _) =>
    const FiiInsightPreview(FiiPreviewKind.failed, key: ValueKey('falha'));
Widget _missing(BuildContext _) =>
    const FiiInsightPreview(FiiPreviewKind.missing, key: ValueKey('sem-dado'));

enum FiiPreviewKind {
  brick,
  paper,

  /// Tem imóveis, e a fonte não publica a vacância deles.
  unrated,
  noHistory,
  loading,
  failed,
  missing,
}

/// A seção com um fundo fictício, sem rede: a largura do celular e, a partir do
/// tablet, a do painel do Raio-X.
class FiiInsightPreview extends StatelessWidget {
  const FiiInsightPreview(this.kind, {super.key});

  final FiiPreviewKind kind;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return SingleChildScrollView(
      padding: EdgeInsets.all(CntPageScaffold.marginFor(width)),
      child: Align(
        alignment: Alignment.topRight,
        child: SizedBox(
          width: width < CntBreakpoint.tablet.min
              ? null
              : AppLayoutTokens.drawerWidth(
                  width,
                  minimum: CntPanelSize.lg.width,
                ),
          child: FiiInsightScope(
            ticker: _fund,
            load: LoadFiiInsight(_Funds(kind)),
            child: const FiiInsightSection(),
          ),
        ),
      ),
    );
  }
}

class _Funds implements MarketIntelligenceRepository {
  const _Funds(this.kind);
  final FiiPreviewKind kind;

  @override
  Future<Result<Reading<FiiInsight>>> getFiiInsight(
    String ticker, {
    MarketRead? read,
  }) => switch (kind) {
    FiiPreviewKind.loading => Completer<Result<Reading<FiiInsight>>>().future,
    FiiPreviewKind.failed => Future.value(const Err(NetworkFailure())),
    FiiPreviewKind.missing => Future.value(
      const Success(ReadingMissing(ReadingGap.notAvailable)),
    ),
    _ => Future.value(Success(ReadingReady(catalogFii(kind)))),
  };

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _fund = 'CNTF11';

/// Um fundo fictício: 60 meses até novembro de 2026 e 12 imóveis.
FiiInsight catalogFii(FiiPreviewKind kind) {
  final paper = kind == FiiPreviewKind.paper;
  final unrated = kind == FiiPreviewKind.unrated;
  final filing = DateTime(2026, 9, 30);
  return FiiInsight(
    ticker: _fund,
    name: 'Fundo fictício',
    source: 'brapi',
    fetchedAt: DateTime(2026, 12, 30, 9),
    segmentType: paper || unrated ? 'papel' : 'tijolo',
    reasons: [if (paper) 'no_properties'],
    asOfDate: DateTime(2026, 11),
    indicators: const {
      FiiIndicator.pvp: .96,
      FiiIndicator.dividendYield12mPct: 9.2,
      FiiIndicator.navPerShare: 163.42,
      FiiIndicator.equityBn: 5.2717,
      FiiIndicator.totalInvestors: 482310,
    },
    history: [
      if (kind != FiiPreviewKind.noHistory)
        for (var i = 0; i < 60; i++)
          FiiMonth(
            referenceDate: DateTime(2021, 12 + i),
            pvp: .96 + math.sin((59 - i) / 8) * .09,
            dividendYield12mPct: 9.2 - math.sin((59 - i) / 11) * 1.4,
          ),
    ],
    vacancy: paper
        ? null
        : FiiVacancy(
            referenceDate: filing,
            propertyCount: 12,
            vacancyPct: unrated ? null : 2.5,
            averageVacancyPct: unrated ? null : 2.9,
            totalAreaM2: 812000,
          ),
    vacancyHistory: [
      if (!paper)
        for (var i = 0; i < 12; i++)
          FiiVacancyPoint(
            DateTime(2024, 1 + i * 3, 0),
            unrated ? null : 2.5 + (11 - i) * .35,
          ),
    ],
    properties: [
      if (!paper)
        for (var i = 1; i <= 12; i++)
          FiiProperty(
            name: 'Galpão fictício $i',
            propertyClass: 'Imóveis para renda acabados',
            areaM2: 98000.0 - i * 5000,
            vacancyPct: unrated
                ? null
                : i == 3
                ? 12.5
                : 0,
            delinquencyPct: unrated ? null : 0,
            revenueSharePct: unrated ? null : 14.6 - i,
          ),
    ],
    allocations: FiiAllocations(filing, [
      FiiAllocation(assetClass: 'cri', sharePct: paper ? 81.5 : 6.2),
      FiiAllocation(assetClass: 'fii', sharePct: paper ? 18.5 : 12.8),
      if (!paper) ...const [
        FiiAllocation(assetClass: 'real_estate_company', sharePct: 81),
        FiiAllocation(assetClass: 'real_estate'),
      ],
    ]),
  );
}
