import 'package:comprei_no_topo_app/core/theme/cnt_tokens.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/pages/risk_cerrado_page.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_readings.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_journey_signals.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_summit_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_portfolio_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_path_list.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/wealth_daily.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/models/risk_drawdown_view.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/models/risk_reading.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/widgets/risk_drawdown_card.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/risco.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cume_widths.dart';
import '../../support/lead_finder.dart';
import '../../support/tap_tab.dart';

const _lead = 'Concentração moderada: três posições somam 67% da carteira.';
const _sentence = 'A maior queda foi de 9,1%, de fevereiro a abril de 2026.';
const _dates = 'De 03/02/2026 a 07/04/2026';

MaxDrawdown _fall({
  double pct = 9.1,
  DateTime? from,
  DateTime? to,
  bool estimated = false,
  bool partial = false,
}) => MaxDrawdown(
  pct: pct,
  peakDate: from ?? DateTime(2026, 2, 3),
  troughDate: to ?? DateTime(2026, 4, 7),
  estimated: estimated,
  partial: partial,
);

RiskDrawdownView? _view(MaxDrawdown? fall, Map<String, double> balances) =>
    RiskDrawdownView.of(
      PortfolioSnapshot(
        maxDrawdown: fall,
        consolidatedHistory: [
          for (final MapEntry(key: month, value: wealth) in balances.entries)
            MonthlyWealthPointEntity(
              month: month,
              label: month,
              wealthBrl: wealth,
              investedBrl: 100,
            ),
        ],
      ),
      null,
    );

RiskMetricsSummary _summary(List<double> weights) => RiskMetricsSummary(
  top3ConcentrationPct: weights.take(3).fold(0, (a, b) => a + b),
  correlationClasses: const [],
  correlationMatrix: const [],
  cerradoAllocations: [
    for (final (i, weight) in weights.indexed)
      CerradoAssetAllocation(
        ticker: 'ATIV$i',
        name: '',
        assetClass: AssetClass.acoesBr,
        score: 5,
        currentBalanceBrl: weight,
        currentWeightPct: weight,
        idealWeightPct: 0,
        gapPp: 0,
        suggestedContributionBrl: 0,
      ),
  ],
);

Future<void> _show(
  WidgetTester tester,
  Widget page, {
  double width = 1440,
  bool masked = false,
}) async {
  await showCume(tester, page, (
    width: width,
    scale: 1,
    dark: true,
    masked: masked,
  ), height: 5000);
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  group('Desenho da queda', () {
    const falling = {
      '2025-11': 90.0,
      '2025-12': 95.0,
      '2026-01': 98.0,
      '2026-02': 100.0,
      '2026-03': 94.0,
      '2026-04': 91.0,
      '2026-05': 120.0,
    };

    test('vai de dois meses antes do topo ao ponto mais baixo', () {
      final view = _view(_fall(), falling)!;
      expect(view.points.map((p) => p.wealth), [95, 98, 100, 94, 91]);
      expect(view.peak, 2);
      expect(view.sentence.text, _sentence);
      expect(view, _view(_fall(), falling));
    });

    test('o topo no fechamento do mês anterior também vale', () {
      expect(_view(_fall(), {...falling, '2026-01': 101})!.peak, 1);
    });

    test('um aporte que esconde a queda deixa só a frase e as datas', () {
      for (final balances in [
        {...falling, '2026-04': 130.0},
        {...falling, '2026-03': 130.0},
        {...falling, '2025-12': 130.0},
      ]) {
        final view = _view(_fall(), balances)!;
        expect(view.points, isEmpty);
        expect(view.peak, isNull);
        expect(view.dates, _dates);
      }
    });

    test('sem série, sem o mês do ponto mais baixo, sem queda ou sem dado', () {
      expect(_view(_fall(), const {})!.peak, isNull);
      expect(_view(_fall(), {...falling}..remove('2026-04'))!.peak, isNull);
      final none = _view(_fall(pct: 0), falling)!;
      expect((none.peak, none.dates), (null, null));
      expect(_view(null, falling), isNull);
    });

    test('estimativa ou série dividida pedem o selo', () {
      expect(_view(_fall(), falling)!.estimated, isFalse);
      expect(_view(_fall(estimated: true), falling)!.estimated, isTrue);
      expect(_view(_fall(partial: true), falling)!.estimated, isTrue);
    });
  });

  group('Frase e caminhos', () {
    test('a frase conta só posições com saldo', () {
      expect(RiskReading.lead(null), CntReadout.none);
      expect(
        RiskReading.lead(_summary([60, 40, 0])).text,
        'Toda a carteira está em 2 posições.',
      );
      expect(RiskReading.lead(_summary([])), CntReadout.none);
    });

    test('o desvio entra a partir de 5 p.p., só em classe com meta', () {
      PortfolioSummaryEntity? summary(double fiis) =>
          const PortfolioValuationService().computeSummary(
            PortfolioSnapshot(
              assets: [
                for (final (cls, balance) in [
                  (AssetClass.acoesBr, 100 - fiis),
                  (AssetClass.fiis, fiis),
                ])
                  PortfolioAssetEntity(
                    id: cls.label,
                    ownerId: 'a',
                    ticker: cls.label,
                    name: '',
                    assetClass: cls,
                    sector: '',
                    currency: CurrencyCode.brl,
                    quantity: 1,
                    avgPrice: balance,
                    currentPrice: balance,
                    fxRate: 1,
                    balanceBrl: balance,
                    investedBrl: balance,
                    createdAt: DateTime(2026),
                    updatedAt: DateTime(2026),
                  ),
              ],
            ),
          );
      const targets = {AssetClass.acoesBr: 60.0, AssetClass.fiis: 0.0};
      final path = RiskReading.goal(summary(31), targets)!;
      expect(path.text, 'Ações BR está 9 p.p. acima da meta');
      expect(path.target, CntPathTarget.goals);
      expect(RiskReading.goal(summary(37), targets), isNull);
      expect(RiskReading.goal(null, targets), isNull);
    });

    test('a maior posição entra a partir de 25%', () {
      expect(RiskReading.position(_summary([24, 20])), isNull);
      expect(RiskReading.position(_summary([20, 34]))!.text, contains('ATIV1'));
    });
  });

  group('Página', () {
    testWidgets('a frase abre a aba, e a queda vem antes da concentração', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _show(tester, const CatalogRiskPage());
      final lead = tester.getRect(find.byType(CntLeadLine));
      final fall = tester.getRect(find.byType(RiskDrawdownCard));
      expect(tester.getSemantics(findLead(_lead)), isSemantics(isHeader: true));
      expect(lead.bottom, lessThan(fall.top));
      expect(
        fall.bottom,
        lessThan(tester.getRect(find.text('Concentração')).top),
      );
      expect(find.text(_sentence), findsOne);
      expect(find.text(_dates), findsOne);
      // O número não aparece de novo em Volatilidade.
      expect(find.text(CntTerm.quedaMaxima.label), findsOne);
      expect(
        find.descendant(
          of: find
              .ancestor(
                of: find.text('Volatilidade'),
                matching: find.byType(CntSectionCard),
              )
              .first,
          matching: find.byType(CntMetric),
        ),
        findsNWidgets(2),
      );
      final frame = tester.widget<CntChartFrame>(
        find.descendant(
          of: find.byType(CntSummitChart),
          matching: find.byType(CntChartFrame),
        ),
      );
      final top = frame.marks.whereType<CntTopMark>().single;
      expect(frame.marks.whereType<CntPinMark>().single.index, top.high.peak);
      // O percentual é um só, o da frase: o desenho não tem nota.
      expect(frame.note, isNull);
      expect(top.high.atTop, isFalse);
      // As outras abas não abrem com ela.
      await tapTab(tester, find.text('Simulações'));
      await tester.pumpAndSettle();
      expect(find.byType(CntLeadLine), findsNothing);
      handle.dispose();
    });

    testWidgets('valores ocultos: só a escala em reais sai', (tester) async {
      await _show(tester, const CatalogRiskPage(), masked: true);
      expect(findLead(_lead), findsOne);
      expect(find.text(_sentence), findsOne);
      expect(find.text(_dates), findsOne);
      final chart = find.byType(CntSummitChart);
      expect(chart, findsOne);
      expect(
        find.descendant(
          of: chart,
          matching: find.textContaining(RegExp(r'\d mil'), findRichText: true),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: chart,
          matching: find.textContaining('TOPO', findRichText: true),
        ),
        findsOne,
      );
    });

    testWidgets('a leitura dos gráficos ligada não repete a frase', (
      tester,
    ) async {
      await _show(
        tester,
        const CntReadings(shown: true, child: CatalogRiskPage()),
      );
      expect(find.text(_sentence), findsOne);
      expect(find.text(''), findsNothing);
    });

    testWidgets('sem série, a frase e as datas; sem queda, só a frase', (
      tester,
    ) async {
      await _show(tester, const CatalogRiskPage(fall: CatalogFall.datesOnly));
      expect(find.text(_sentence), findsOne);
      expect(find.text(_dates), findsOne);
      expect(find.byType(CntSummitChart), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await _show(tester, const CatalogRiskPage(fall: CatalogFall.none));
      expect(find.text('Nenhuma queda no período analisado.'), findsOne);
      expect(find.byType(CntSummitChart), findsNothing);
    });

    for (final (at, shown) in [
      (CatalogRiskState.empty, CntEmptyPortfolioState),
      (CatalogRiskState.closed, CntClosedPortfolioState),
    ]) {
      testWidgets('${at.name}: vazio em toda aba, sem frase nem queda', (
        tester,
      ) async {
        await _show(tester, CatalogRiskPage(at: at));
        for (final tab in ['Risco', 'Metas', 'Notas por ativo', 'Simulações']) {
          await tapTab(tester, find.text(tab));
          await tester.pumpAndSettle();
          expect(find.byType(shown), findsOne, reason: tab);
          expect(find.byType(CntLeadLine), findsNothing, reason: tab);
          expect(find.byType(RiskDrawdownCard), findsNothing, reason: tab);
          expect(find.byType(CntPathList), findsNothing, reason: tab);
        }
      });
    }

    testWidgets('carregando e falha não têm frase', (tester) async {
      for (final at in [CatalogRiskState.loading, CatalogRiskState.failure]) {
        await _show(tester, CatalogRiskPage(at: at));
        expect(find.byType(CntLeadLine), findsNothing, reason: at.name);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('os caminhos levam a Metas, Topos e Raio-X', (tester) async {
      final opened = <CntPathTarget>[];
      await _show(
        tester,
        CntPathOpener(
          onOpen: opened.add,
          child: const CntJourneySignals(
            crossings: 2,
            child: CatalogRiskPage(),
          ),
        ),
        masked: true,
      );
      final links = find.descendant(
        of: find.byType(CntPathList),
        matching: find.byType(CntPressable),
      );
      expect(links, findsNWidgets(3));
      expect(find.textContaining('da meta'), findsWidgets);
      // Logo depois dos indicadores, na largura de leitura.
      final block = tester.getRect(find.byType(CntPathList));
      expect(
        block.top,
        greaterThan(tester.getRect(find.byType(RiskKpiStrip)).bottom),
      );
      expect(
        block.bottom,
        lessThan(tester.getRect(find.text('Maiores exposições')).top),
      );
      expect(block.width, lessThanOrEqualTo(CntSize.readingMax));
      expect(find.text('2 compras em travessia'), findsOne);
      expect(find.text('ITSA4 é 34% da carteira'), findsOne);
      for (var i = 0; i < 3; i++) {
        await tester.tap(links.at(i));
        await tester.pump();
      }
      expect(opened, const [
        CntPathTarget.goals,
        CntPathTarget.tops,
        CntPathTarget.asset('ITSA4'),
      ]);
    });

    testWidgets('os caminhos entram e saem sem fechar as amostras', (
      tester,
    ) async {
      final opens = ValueNotifier(false);
      addTearDown(opens.dispose);
      final page = CatalogRiskPage(key: GlobalKey());
      await _show(
        tester,
        ValueListenableBuilder(
          valueListenable: opens,
          // Sem quem abra, o bloco inteiro sai.
          builder: (_, open, _) =>
              open ? CntPathOpener(onOpen: (_) {}, child: page) : page,
        ),
      );
      final grid = find.byKey(const ValueKey('grade'));
      final before = tester.element(grid);
      for (final open in [true, false]) {
        opens.value = open;
        await tester.pump();
        expect(find.byType(CntPathList), open ? findsOne : findsNothing);
        expect(tester.element(grid), same(before));
      }
    });

    testWidgets('sem quem abra, nenhum caminho', (tester) async {
      await _show(tester, const CatalogRiskPage());
      expect(find.byType(CntPathList), findsNothing);
    });
  });
}
