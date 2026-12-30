import 'dart:async';
import 'dart:ui' show PointerDeviceKind;

import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_readings.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/wealth_daily.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/wealth_daily_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/pages/portfolio_overview_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_wealth_card.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/pages/risk_cerrado_page.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/overview_lens_fixture.dart';

class _Portfolio extends Mock implements PortfolioBloc {}

class _Repo extends Mock implements PortfolioRepository {}

/// 60 dias, com o pico de R$ 200 mil no dia 30 e um fim de R$ 150 mil.
WealthDailySeries _series({int? estimatedFrom, int? adjusted}) =>
    WealthDailySeries(
      revision: 7,
      days: [
        for (var i = 0; i < 60; i++)
          WealthDay(
            date: DateTime(2026, 10, 1 + i),
            balanceBrl: i <= 30
                ? 140000 + i * 2000
                : 200000 - (i - 30) * 50000 / 29,
            netFlowBrl: i == 10 ? 5000 : 0,
            estimated: estimatedFrom != null && i >= estimatedFrom,
            adjusted: i == adjusted,
          ),
      ],
    );

final _published = overviewLensSnapshot();

PortfolioSnapshot _snapshot({
  bool indicators = false,
  bool unavailable = false,
}) => PortfolioSnapshot(
  assets: _published.assets,
  consolidatedHistory: _published.consolidatedHistory,
  dividendsSummary: _published.dividendsSummary,
  returnReport: _published.returnReport,
  projectionRevision: 7,
  wealthDailyUnavailable: unavailable,
  wealthPeak: indicators
      ? WealthPeak(
          date: DateTime(2026, 10, 31),
          balanceBrl: 200000,
          estimated: true,
        )
      : null,
  fromPeakPct: indicators ? -25 : null,
);

void main() {
  late _Repo repo;
  setUpAll(() => registerFallbackValue(DateTime(2026)));
  setUp(() => repo = _Repo());
  tearDown(getIt.reset);

  void answer(FutureOr<Result<WealthDailySeries>> Function() result) => when(
    () => repo.wealthDaily(
      any(),
      any(),
      any(),
      cancellation: any(named: 'cancellation'),
    ),
  ).thenAnswer((_) async => result());

  int calls() => verify(
    () => repo.wealthDaily(
      any(),
      any(),
      any(),
      cancellation: any(named: 'cancellation'),
    ),
  ).callCount;

  Future<SharedPreferences> open(
    WidgetTester tester, {
    PortfolioSnapshot? snapshot,
    double width = 1440,
    bool dark = false,
    bool masked = false,
    bool readings = false,
    CntLens lens = CntLens.business,
    String? period,
  }) async {
    tester.view
      ..physicalSize = Size(width, 1400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'comprei_no_topo_privacy_masked': masked,
      'comprei_no_topo_wealth_period': ?period,
    });
    final store = await SharedPreferences.getInstance();
    final prefs = SharedDevicePreferences(store);
    await prefs.setLens(lens);
    getIt.registerSingleton<DevicePreferences>(prefs);
    final shown = snapshot ?? _snapshot();
    final portfolio = _Portfolio();
    when(() => portfolio.state).thenReturn(
      PortfolioState(
        ownerId: 'uid',
        isAuthenticated: true,
        status: PortfolioLoadStatus.ready,
        quotesSettled: true,
        snapshot: shown,
        summary: const PortfolioValuationService().computeSummary(shown),
      ),
    );
    when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          AppPortfolioScope.value(value: portfolio),
          BlocProvider(create: (_) => PrivacyCubit(prefs)),
          BlocProvider(create: (_) => LensCubit(prefs)),
        ],
        child: MaterialApp(
          theme: dark ? CntTheme.dark() : CntTheme.light(),
          home: Scaffold(
            body: CntReadings(
              shown: readings,
              child: PortfolioOverviewPage(
                activeAlertTickersFor: (_) => const [],
                wealthDaily: () => WealthDailyBloc(repo),
                marketPanel: ({
                  required state,
                  required pendingPortfolio,
                  required isWide,
                }) => const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return store;
  }

  final card = find.byType(OverviewWealthCard);
  Finder inCard(Finder finder) => find.descendant(of: card, matching: finder);
  CntSummitChart chart(WidgetTester tester) =>
      tester.widget(inCard(find.byType(CntSummitChart)));
  CntChartFrame frame(WidgetTester tester) =>
      tester.widget(inCard(find.byType(CntChartFrame)));
  Future<void> choose(WidgetTester tester, String label) async {
    await tester.tap(inCard(find.text(label)));
    await tester.pumpAndSettle();
  }

  final tip = find.byKey(const ValueKey('cnt-chart-tooltip'));
  var pointer = Offset.zero;

  /// Leva o cursor ao dia, sem depender das margens do desenho.
  Future<void> hoverDay(WidgetTester tester, String day) async {
    final area = tester.getRect(inCard(find.byType(LineChart)));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    for (var x = area.left + 1; x < area.right; x += 3) {
      pointer = Offset(x, area.center.dy);
      await mouse.moveTo(pointer);
      await tester.pump();
      final shown = find.descendant(
        of: tip,
        matching: find.textContaining(day),
      );
      if (shown.evaluate().isNotEmpty) {
        await mouse.removePointer();
        // A dica fica até o próximo quadro.
        return;
      }
    }
    await mouse.removePointer();
    fail('Nenhum ponto do gráfico mostra $day');
  }

  /// Tudo o que o leitor de tela diz no card.
  String spoken(WidgetTester tester) {
    final said = <String>[];
    bool visit(SemanticsNode node) {
      said.addAll([
        node.label,
        node.value,
        node.increasedValue,
        node.decreasedValue,
        node.tooltip,
        node.hint,
      ]);
      node.visitChildren(visit);
      return true;
    }

    visit(tester.getSemantics(card));
    return said.join('\n');
  }

  /// Todo texto desenhado no card, com a dica e a tabela.
  String written(WidgetTester tester) => tester
      .widgetList<RichText>(inCard(find.byType(RichText)))
      .map((text) => text.text.toPlainText())
      .join('\n');

  for (final width in [390.0, 800.0, 1440.0]) {
    for (final dark in [false, true]) {
      testWidgets(
        'valores ocultos no desenho, na dica, na tabela e na voz · $width · '
        '${dark ? 'escuro' : 'claro'}',
        (tester) async {
          final semantics = tester.ensureSemantics();
          final money = RegExp(r'R\$\s*\d|\d{2,3}[.,]\d{3}|\d+ mil');
          for (final masked in [false, true]) {
            answer(() => Success(_series(estimatedFrom: 50, adjusted: 20)));
            await open(
              tester,
              width: width,
              dark: dark,
              masked: masked,
              readings: true,
              snapshot: _snapshot(indicators: true),
            );
            await choose(tester, '3M');
            // Sem a máscara o dinheiro aparece: a busca abaixo não é vazia.
            final seen = masked ? isNot(contains(money)) : contains(money);
            expect(written(tester), seen);
            expect(spoken(tester), seen);
            expect(written(tester), contains('25,0%'));
            expect(spoken(tester), contains('queda de 25,0%'));
            if (width > 600) {
              await hoverDay(tester, '21/10/2026');
              expect(written(tester), seen);
            }
            final data = inCard(find.byTooltip('Ver dados do gráfico'));
            await tester.ensureVisible(data);
            await tester.pumpAndSettle();
            await tester.tap(data);
            await tester.pumpAndSettle();
            expect(inCard(find.text('Dados · 60 registros')), findsOne);
            expect(written(tester), seen);
            expect(spoken(tester), seen);
            expect(tester.takeException(), isNull);
            await tester.pumpWidget(const SizedBox());
            await getIt.reset();
          }
          semantics.dispose();
        },
      );
    }
  }

  for (final width in [390.0, 800.0, 1440.0]) {
    for (final dark in [false, true]) {
      testWidgets(
        'pico no meio do mês · $width · ${dark ? 'escuro' : 'claro'}',
        (tester) async {
          answer(() => Success(_series(estimatedFrom: 50, adjusted: 20)));
          await open(
            tester,
            width: width,
            dark: dark,
            snapshot: _snapshot(indicators: true),
          );
          await choose(tester, '3M');
          final drawn = frame(tester);
          final top = drawn.marks.whereType<CntTopMark>().single;
          expect((top.high.peak, top.high.top), (30, 200000));
          expect(drawn.labels[30], '31/10/2026');
          final pin = drawn.marks.whereType<CntPinMark>().singleWhere(
            (p) => p.nearTop,
          );
          expect(pin.index, 30);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('só consulta no período diário, uma vez por período', (
    tester,
  ) async {
    answer(() => Success(_series()));
    final store = await open(tester);
    verifyNever(
      () => repo.wealthDaily(
        any(),
        any(),
        any(),
        cancellation: any(named: 'cancellation'),
      ),
    );
    await choose(tester, '3M');
    await choose(tester, 'Tudo');
    await choose(tester, '3M');
    expect(calls(), 1);
    expect(chart(tester).data, hasLength(60));
    expect(store.getString('comprei_no_topo_wealth_period'), 'm3');
  });

  for (final (label, months) in [('1M', 1), ('3M', 3), ('6M', 6), ('1A', 12)]) {
    testWidgets('$label pede a série dos últimos $months meses', (
      tester,
    ) async {
      answer(() => Success(_series()));
      await open(tester);
      await choose(tester, label);
      final [from as DateTime, to as DateTime] = verify(
        () => repo.wealthDaily(
          'uid',
          captureAny(),
          captureAny(),
          cancellation: any(named: 'cancellation'),
        ),
      ).captured;
      expect(from, WealthDailyBloc.monthsBefore(to, months));
      expect(chart(tester).data, hasLength(60));
    });
  }

  testWidgets('"Tudo" continua mensal, mesmo com a série lida', (tester) async {
    answer(() => Success(_series()));
    await open(tester);
    List<String> labels() => [for (final p in chart(tester).data) p.label];
    final monthly = labels();
    await choose(tester, '3M');
    await choose(tester, 'Tudo');
    expect(labels(), monthly);
    expect(chart(tester).readout, isNull);
  });

  testWidgets('a dica do dia ajustado diz o motivo', (tester) async {
    answer(() => Success(_series(adjusted: 20)));
    await open(tester);
    await choose(tester, '3M');
    await hoverDay(tester, '21/10/2026');
    expect(
      find.descendant(
        of: tip,
        matching: find.text(
          'Saldo ajustado pelo fechamento ou por saldo informado',
        ),
      ),
      findsOne,
    );
    await hoverDay(tester, '22/10/2026');
    expect(
      find.descendant(of: tip, matching: find.textContaining('ajustado')),
      findsNothing,
    );
  });

  testWidgets('o leitor de tela diz o topo, o ajuste e a estimativa', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    answer(() => Success(_series(estimatedFrom: 50, adjusted: 20)));
    await open(tester);
    await choose(tester, '3M');
    expect(
      spoken(tester),
      contains(
        'Maior patrimônio do período: R\$ 200 mil, em 31/10/2026. '
        'Desde então, queda de 25,0%.',
      ),
    );
    expect(spoken(tester), contains('Estimado'));
    await hoverDay(tester, '21/10/2026');
    await tester.tapAt(pointer);
    await tester.pumpAndSettle();
    expect(
      spoken(tester),
      contains('Saldo ajustado pelo fechamento ou por saldo informado'),
    );
    semantics.dispose();
  });

  testWidgets('o período escolhido volta na próxima abertura', (tester) async {
    answer(() => Success(_series()));
    await open(tester, period: 'm1');
    expect(chart(tester).data, hasLength(60));
  });

  testWidgets('o mensal fica até a série chegar', (tester) async {
    final gate = Completer<Result<WealthDailySeries>>();
    answer(() => gate.future);
    await open(tester);
    await choose(tester, '3M');
    expect(chart(tester).data, hasLength(4));
    gate.complete(Success(_series()));
    await tester.pumpAndSettle();
    expect(chart(tester).data, hasLength(60));
  });

  testWidgets('sem a série, o mensal de hoje e nenhum aviso', (tester) async {
    answer(() => Success(WealthDailySeries(unavailable: true)));
    await open(tester);
    await choose(tester, '1A');
    expect(chart(tester).data, hasLength(12));
    expect(find.text('Tentar de novo'), findsNothing);
  });

  testWidgets('o servidor avisou que não há série: nem oferece, nem pede', (
    tester,
  ) async {
    await open(tester, snapshot: _snapshot(unavailable: true), period: 'm1');
    expect(inCard(find.text('1M')), findsNothing);
    expect(chart(tester).data.length, greaterThan(12));
    await choose(tester, '6M');
    verifyNever(
      () => repo.wealthDaily(
        any(),
        any(),
        any(),
        cancellation: any(named: 'cancellation'),
      ),
    );
  });

  testWidgets('erro mantém o mensal, com "Tentar de novo"', (tester) async {
    var fail = true;
    answer(
      () => fail
          ? const Err(ServerFailure(message: 'fora do ar'))
          : Success(_series()),
    );
    await open(tester);
    await choose(tester, '3M');
    expect(chart(tester).data, hasLength(4));
    fail = false;
    await tester.tap(inCard(find.text('Tentar de novo')));
    await tester.pumpAndSettle();
    expect(chart(tester).data, hasLength(60));
    expect(find.text('Tentar de novo'), findsNothing);
  });

  testWidgets('trecho estimado tracejado e marca no dia ajustado', (
    tester,
  ) async {
    answer(() => Success(_series(estimatedFrom: 50, adjusted: 20)));
    await open(tester);
    await choose(tester, '3M');
    final bars = tester
        .widget<LineChart>(inCard(find.byType(LineChart)))
        .data
        .lineBarsData;
    expect(bars.first.dashArray, isNull);
    expect(bars.last.dashArray, CntChartTheme.investedDash);
    expect((bars.first.spots.last.x, bars.last.spots.first.x), (49, 49));
    expect(bars.last.spots.last.x, 59);
    final adjusted = frame(tester).marks
        .whereType<CntPinMark>()
        .singleWhere((pin) => !pin.nearTop);
    expect(
      (adjusted.index, adjusted.spoken),
      (20, 'Saldo ajustado pelo fechamento ou por saldo informado'),
    );
    expect(inCard(find.textContaining('Tracejado: saldo estimado')), findsOne);
    // O cursor começa no último dia, que é estimado.
    expect(inCard(find.text('Estimado')), findsWidgets);
  });

  testWidgets('os aportes acumulados partem do saldo inicial', (tester) async {
    answer(() => Success(_series()));
    await open(tester);
    await choose(tester, '3M');
    final data = chart(tester).data;
    expect(
      (data[9].invested, data[10].invested, data.last.invested),
      (140000, 145000, 145000),
    );
  });

  testWidgets('a frase só aparece quando pedida', (tester) async {
    answer(() => Success(_series()));
    await open(tester, readings: true);
    await choose(tester, '3M');
    expect(
      inCard(find.textContaining('em 31/10/2026', findRichText: true)),
      findsOne,
    );
    expect(
      chart(tester).readout!.text,
      'Maior patrimônio do período: R\$ 200 mil, em 31/10/2026. '
      'Desde então, queda de 25,0%.',
    );
  });

  testWidgets('sem a preferência, a frase fica só no leitor de tela', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    answer(() => Success(_series()));
    await open(tester);
    await choose(tester, '3M');
    expect(
      find.textContaining('Desde então', findRichText: true),
      findsNothing,
    );
    expect(find.bySemanticsLabel(RegExp('Desde então')), findsWidgets);
    semantics.dispose();
  });

  testWidgets('valores ocultos: o saldo some e o percentual fica', (
    tester,
  ) async {
    answer(() => Success(_series()));
    await open(
      tester,
      masked: true,
      readings: true,
      snapshot: _snapshot(indicators: true),
    );
    await choose(tester, '3M');
    expect(
      inCard(find.textContaining(RegExp(r'200'), findRichText: true)),
      findsNothing,
    );
    expect(
      inCard(find.textContaining('25,0%', findRichText: true)),
      findsWidgets,
    );
  });

  for (final lens in CntLens.values) {
    testWidgets('indicadores na visão ${lens.name}, e fora sem os campos', (
      tester,
    ) async {
      // Ao lado do valor principal, a faixa pode usar o rótulo curto.
      Finder named(CntTerm term) => find.byWidgetPredicate(
        (w) => w is Text && (w.data == term.label || w.data == term.shortLabel),
      );
      final highest = named(CntTerm.maiorPatrimonio);
      final distance = named(CntTerm.distanciaDoPico);
      await open(tester, lens: lens, snapshot: _snapshot(indicators: true));
      expect(highest, findsOne);
      expect(distance, findsOne);
      expect(find.textContaining('Em 31/10/2026'), findsOne);
      expect(find.text('Pelo saldo, com aportes e retiradas'), findsOne);
      expect(find.text('${CntFormat.minus}25,0%'), findsOne);
      await getIt.reset();
      await tester.pumpWidget(const SizedBox());
      await open(tester, lens: lens);
      expect(highest, findsNothing);
      // A visão Técnica mede a distância pela série, com o mesmo nome.
      expect(find.text('Pelo saldo, com aportes e retiradas'), findsNothing);
    });
  }

  group('Queda máxima', () {
    Future<void> show(
      WidgetTester tester,
      MaxDrawdown? drawdown, {
      double width = 1440,
      bool dark = false,
      bool masked = false,
    }) async {
      tester.view
        ..physicalSize = Size(width, 1400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({
        'comprei_no_topo_privacy_masked': masked,
      });
      final prefs = SharedDevicePreferences(
        await SharedPreferences.getInstance(),
      );
      await tester.pumpWidget(
        BlocProvider(
          create: (_) => PrivacyCubit(prefs),
          child: MaterialApp(
            theme: dark ? CntTheme.dark() : CntTheme.light(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: RiskKpiStrip(
                  summary: const RiskMetricsSummary(
                    weightedVolatilityPct: 11.3,
                    weightedBeta: .69,
                    estimatedSharpe: .78,
                    top3ConcentrationPct: 33.3,
                    correlationClasses: [],
                    correlationMatrix: [],
                    cerradoAllocations: [],
                  ),
                  drawdown: drawdown,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    MaxDrawdown fall({bool estimated = false, bool partial = false}) =>
        MaxDrawdown(
          pct: 9.1,
          peakDate: DateTime(2026, 2, 3),
          troughDate: DateTime(2026, 4, 7),
          estimated: estimated,
          partial: partial,
        );

    for (final width in [390.0, 800.0, 1440.0]) {
      for (final dark in [false, true]) {
        testWidgets('percentual e datas · $width · $dark', (tester) async {
          await show(tester, fall(), width: width, dark: dark, masked: true);
          expect(find.text(CntTerm.quedaMaxima.label), findsOne);
          expect(find.text('${CntFormat.minus}9,1%'), findsOne);
          expect(find.text('De 03/02/2026 a 07/04/2026'), findsOne);
          expect(find.text('Estimado'), findsNothing);
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('selo com estimativa ou série dividida', (tester) async {
      await show(tester, fall(estimated: true));
      expect(find.text('Estimado'), findsOne);
      await show(tester, fall(partial: true));
      expect(find.text('Estimado'), findsOne);
    });

    testWidgets('sem o campo não há indicador; sem queda, não há datas', (
      tester,
    ) async {
      await show(tester, null);
      expect(find.text(CntTerm.quedaMaxima.label), findsNothing);
      final day = DateTime(2026, 2, 3);
      await show(tester, MaxDrawdown(pct: 0, peakDate: day, troughDate: day));
      expect(find.text('0,0%'), findsWidgets);
      expect(find.text('Nenhuma queda até agora'), findsOne);
    });
  });
}
