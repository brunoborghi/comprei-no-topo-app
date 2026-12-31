import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_dividend_years.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/cvm_financials_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/cvm_financials_section.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:material_ui/material_ui.dart';

/// Os estados de resultados do Raio-X. Da Onda 1 de `brapi-fundamentos`.
const raioXResultadosScreens = <ScreenStory>[
  ScreenStory('Raio-X · Resultados', [
    ScreenState('Anual', _annual),
    ScreenState('Trimestral', _quarterly),
    ScreenState('Banco', _bank),
    ScreenState('Lucro por ação em revisão', _withheld),
    ScreenState('Moeda não informada', _foreign),
    ScreenState('Carregando', _loading),
    ScreenState('Sem demonstrações', _empty),
    ScreenState('Falha', _failed),
  ]),
];

Widget _annual(BuildContext _) =>
    const ResultsPreview(key: ValueKey('resultados-anual'));
Widget _quarterly(BuildContext _) => const ResultsPreview(
  key: ValueKey('resultados-trimestral'),
  period: StatementPeriod.quarterly,
);
Widget _bank(BuildContext _) => const ResultsPreview(
  key: ValueKey('resultados-banco'),
  answer: ResultsAnswer.bank,
);
Widget _withheld(BuildContext _) => const ResultsPreview(
  key: ValueKey('resultados-lpa'),
  answer: ResultsAnswer.withheld,
);
Widget _foreign(BuildContext _) => const ResultsPreview(
  key: ValueKey('resultados-moeda'),
  answer: ResultsAnswer.foreign,
);
Widget _loading(BuildContext _) => const ResultsPreview(
  key: ValueKey('resultados-carregando'),
  answer: ResultsAnswer.loading,
);
Widget _empty(BuildContext _) => const ResultsPreview(
  key: ValueKey('resultados-vazio'),
  answer: ResultsAnswer.empty,
);
Widget _failed(BuildContext _) => const ResultsPreview(
  key: ValueKey('resultados-falha'),
  answer: ResultsAnswer.failed,
);

/// Como a API responde às demonstrações.
enum ResultsAnswer {
  company,
  bank,

  /// O lucro por ação foi retido pela API.
  withheld,

  /// Os valores em dinheiro vêm nulos.
  foreign,
  loading,
  empty,
  failed,
}

/// A seção de resultados de uma empresa fictícia, sem rede, na largura do painel.
class ResultsPreview extends StatefulWidget {
  const ResultsPreview({
    super.key,
    this.answer = ResultsAnswer.company,
    this.period = StatementPeriod.annual,
  });

  final ResultsAnswer answer;
  final StatementPeriod period;

  @override
  State<ResultsPreview> createState() => _ResultsPreviewState();
}

class _ResultsPreviewState extends State<ResultsPreview> {
  late final _bloc = CvmFinancialsBloc(_Results(widget.answer))
    ..add(CvmPeriodChanged(widget.period));

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final phone = width < CntBreakpoint.tablet.min;
    return SingleChildScrollView(
      padding: EdgeInsets.all(CntPageScaffold.marginFor(width)),
      child: Align(
        alignment: Alignment.topRight,
        child: SizedBox(
          width: phone
              ? null
              : AppLayoutTokens.drawerWidth(
                  width,
                  minimum: CntPanelSize.lg.width,
                ),
          child: CvmFinancialsSection(
            ticker: 'CNTA3',
            bloc: _bloc,
            dividends: [
              for (var year = 2021; year <= 2025; year++)
                CntDividendYear(year, .9 + .1 * (year - 2021)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Results implements MarketIntelligenceRepository {
  const _Results(this.answer);
  final ResultsAnswer answer;

  @override
  Future<Result<Reading<CvmFinancialsEntity>>> getFinancials(
    String ticker, {
    StatementPeriod period = StatementPeriod.annual,
    MarketRead? read,
  }) => switch (answer) {
    ResultsAnswer.loading => Completer<Never>().future,
    ResultsAnswer.failed => Future.value(const Err(NetworkFailure())),
    ResultsAnswer.empty => Future.value(
      const Success(ReadingMissing(ReadingGap.notAvailable)),
    ),
    _ => Future.value(
      Success(ReadingReady(catalogResults(ticker, period, answer))),
    ),
  };

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Dez exercícios até 2025, ou doze trimestres até o terceiro de 2026.
CvmFinancialsEntity catalogResults(
  String ticker,
  StatementPeriod period, [
  ResultsAnswer answer = ResultsAnswer.company,
]) {
  final annual = period == StatementPeriod.annual;
  final bank = answer == ResultsAnswer.bank;
  final known = answer != ResultsAnswer.foreign;
  final ends = annual
      ? [for (var i = 9; i >= 0; i--) DateTime(2025 - i, 12, 31)]
      : [for (var i = 11; i >= 0; i--) DateTime(2026, 10 - i * 3, 0)];
  DateTime filed(DateTime end) => end.add(const Duration(days: 45));
  double? bn(double value) => known ? value / (annual ? 1 : 4) : null;
  return CvmFinancialsEntity(
    ticker: ticker,
    companyName: bank ? 'Banco Fictício S.A.' : 'Companhia Fictícia S.A.',
    source: 'brapi',
    updatedAt: '2026-12-30T12:00:00Z',
    fetchedAt: DateTime.utc(2026, 12, 30, 12),
    referenceDate: ends.last,
    period: period.name,
    method: annual ? 'annual.v1' : 'quarterly.v1',
    ratios: CvmRatiosEntity(
      fiscalYear: annual ? 2025 : null,
      asOf: ends.last,
      roePct: 19.4,
      roicPct: bank ? null : 14.2,
      netMarginPct: 11.8,
      ebitdaMarginPct: bank ? null : 27.3,
      netDebtToEbitda: bank ? null : .8,
      currentLiquidity: bank ? null : 1.6,
      reasons: {
        if (bank)
          for (final key in [
            'roicPct',
            'ebitdaMarginPct',
            'netDebtToEbitda',
            'currentLiquidity',
          ])
            key: 'financial_institution',
        if (!known) 'amounts': 'currency_unverified',
        if (answer == ResultsAnswer.withheld) 'epsBrl': 'restricted',
      },
    ),
    incomes: [
      for (final (i, end) in ends.indexed)
        CvmIncomeRowEntity(
          year: end.year,
          period: annual
              ? 'Anual'
              : '${(end.month + 2) ~/ 3}T${end.year % 100}',
          revenueBn: bn(40.0 + i * 4),
          ebitdaBn: bank ? null : bn(9.0 + i * 1.3),
          netIncomeBn: bn(i == 2 ? -1.1 : 3 + i * .6),
          netMarginPct: known ? (i == 2 ? -2.3 : 7.5 + i * .4) : null,
          epsBrl: !annual || !known || answer == ResultsAnswer.withheld
              ? null
              : i == 2
              ? -.4
              : 1.1 + i * .2,
          endDate: end,
          filingDate: filed(end),
          consolidation: 'consolidated',
        ),
    ],
    balances: [
      for (final (i, end) in ends.indexed)
        CvmBalanceRowEntity(
          year: end.year,
          totalAssetsBn: known ? 90.0 + i * 5 : null,
          cashAndEquivalentsBn: known ? 6 : null,
          grossDebtBn: known && !bank ? 18.0 - i : null,
          netDebtBn: known && !bank ? 12.0 - i : null,
          equityBn: known ? 28.0 + i * 2 : null,
          endDate: end,
          filingDate: filed(end),
          consolidation: 'consolidated',
        ),
    ],
    cashFlows: [
      for (final (i, end) in ends.indexed)
        CvmCashFlowRowEntity(
          year: end.year,
          operatingCfBn: bn(5.0 + i),
          investingCfBn: bn(-2),
          financingCfBn: bn(-1),
          freeCashFlowBn: bn(3.0 + i),
          endDate: end,
          filingDate: filed(end),
          consolidation: 'consolidated',
        ),
    ],
    documents: const [],
  );
}
