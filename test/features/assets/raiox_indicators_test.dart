import 'dart:async';

import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_dividend_ladder.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_provenance.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_valuation_strip.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_raiox_pane.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_fundamentals.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/raiox_fixture.dart';

typedef _Answer = Future<Result<Reading<TickerFundamentals>>>;

class _Portfolio extends Mock implements PortfolioBloc {}

class _Repository implements MarketIntelligenceRepository {
  _Repository(this.answer);
  _Answer Function(String ticker) answer;
  final asked = <String>[];
  final reads = <MarketRead?>[];

  @override
  _Answer getTickerFundamentals(String ticker, {MarketRead? read}) {
    asked.add(ticker);
    reads.add(read);
    return answer(ticker);
  }

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

TickerFundamentals _reading(
  String ticker,
  Map<FundamentalKey, double> values, {
  Map<FundamentalKey, IndicatorOrigin> origins = const {},
}) => TickerFundamentals(
  ticker: ticker,
  assetClass: ticker == raioxFund ? 'FIIs' : 'Ações BR',
  source: 'brapi',
  collectedAt: raioxToday,
  stale: false,
  values: values,
  origins: origins,
);

const _stock = {
  FundamentalKey.pl: 9.13,
  FundamentalKey.pvp: 1.47,
  FundamentalKey.roePct: 18.2,
  FundamentalKey.dividendYieldPct: 7.31,
  FundamentalKey.evEbitda: 5.62,
  FundamentalKey.roicPct: 13.4,
};

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  Future<_Repository> show(
    WidgetTester tester,
    String ticker,
    _Answer Function(String ticker) answer, {
    double width = 900,
    bool settle = true,
  }) async {
    tester.view
      ..physicalSize = Size(width, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    final privacy = PrivacyCubit(prefs), lens = LensCubit(prefs);
    addTearDown(privacy.close);
    addTearDown(lens.close);
    registerRaioX();
    final repository = _Repository(answer);
    final portfolio = _Portfolio();
    when(() => portfolio.state).thenReturn(
      PortfolioState(
        ownerId: 'uid',
        isAuthenticated: true,
        status: PortfolioLoadStatus.ready,
        snapshot: raioxSnapshot(),
      ),
    );
    when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          AppPortfolioScope.value(value: portfolio),
          BlocProvider<PrivacyCubit>.value(value: privacy),
          BlocProvider<LensCubit>.value(value: lens),
        ],
        child: Provider<AssetAnalysisBuilder>.value(
          value: ({required asset}) => const SizedBox.shrink(),
          child: MaterialApp(
            theme: CntTheme.dark(),
            home: Scaffold(
              body: SecurityRaioXPane(
                asset: raioxAsset(ticker),
                fundamentals: () => LoadTickerFundamentals(repository),
              ),
            ),
          ),
        ),
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(tester.takeException(), isNull);
    return repository;
  }

  _Answer ready(TickerFundamentals reading) =>
      Future.value(Success(ReadingReady(reading)));

  Finder metric(CntTerm term) => find.descendant(
    of: find.byType(CntValuationStrip),
    matching: find.byWidgetPredicate((w) => w is CntMetric && w.term == term),
  );
  Finder inMetric(CntTerm term, String text) =>
      find.descendant(of: metric(term), matching: find.text(text));
  Finder pair(CntTerm term) =>
      find.byWidgetPredicate((w) => w is CntKeyValue && w.term == term);

  for (final width in [375.0, 1024.0, 1440.0]) {
    testWidgets('ação: os indicadores vêm da leitura do ativo · $width', (
      tester,
    ) async {
      final asked = await show(
        tester,
        raioxStock,
        (ticker) => ready(_reading(ticker, _stock)),
        width: width,
      );
      expect(asked.asked, [raioxStock]);
      expect(inMetric(CntTerm.valorSobreEbitda, '5,6x'), findsOneWidget);
      expect(inMetric(CntTerm.precoLucro, '9,1x'), findsOneWidget);
      expect(inMetric(CntTerm.precoPatrimonio, '1,47x'), findsOneWidget);
      expect(inMetric(CntTerm.rendimento12m, '7,3%'), findsOneWidget);
      expect(
        find.descendant(
          of: pair(CntTerm.retornoCapital),
          matching: find.text('13,4%'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: pair(CntTerm.retornoPatrimonio),
          matching: find.text('18,2%'),
        ),
        findsOneWidget,
      );
      // O mesmo DY em toda a tela.
      expect(
        tester
            .widget<CntDividendLadder>(find.byType(CntDividendLadder))
            .yieldPct,
        7.31,
      );
      expect(find.text('DY 7,31%'), findsOneWidget);
      // Sem divergência, nenhuma marca.
      expect(
        find.descendant(
          of: find.byType(CntValuationStrip),
          matching: find.byType(CntProvenance),
        ),
        findsNothing,
      );
    });
  }

  testWidgets('FII: a vacância vem da leitura, sem EV/EBITDA nem ROIC', (
    tester,
  ) async {
    await show(
      tester,
      raioxFund,
      (ticker) => ready(
        _reading(ticker, const {
          FundamentalKey.pvp: .93,
          FundamentalKey.dividendYieldPct: 9.4,
          FundamentalKey.vacancyPct: 4.6,
        }),
      ),
    );
    expect(inMetric(CntTerm.vacanciaFisica, '4,6%'), findsOneWidget);
    expect(inMetric(CntTerm.precoPatrimonio, '0,93x'), findsOneWidget);
    expect(metric(CntTerm.rendimentoFfo), findsNothing);
    expect(pair(CntTerm.retornoCapital), findsNothing);
    expect(metric(CntTerm.valorSobreEbitda), findsNothing);
  });

  testWidgets('vacância zero é valor, e não falta de dado', (tester) async {
    await show(
      tester,
      raioxFund,
      (ticker) => ready(_reading(ticker, const {FundamentalKey.vacancyPct: 0})),
    );
    expect(inMetric(CntTerm.vacanciaFisica, '0,0%'), findsOneWidget);
  });

  testWidgets('divergente: o valor aparece igual, e a ajuda diz', (
    tester,
  ) async {
    await show(
      tester,
      raioxStock,
      (ticker) => ready(
        _reading(
          ticker,
          _stock,
          origins: const {
            FundamentalKey.pl: IndicatorOrigin(
              source: 'brapi',
              agreement: IndicatorAgreement.divergent,
            ),
            FundamentalKey.evEbitda: IndicatorOrigin(
              source: 'brapi',
              agreement: IndicatorAgreement.consistent,
            ),
            FundamentalKey.roicPct: IndicatorOrigin(
              source: 'brapi',
              agreement: IndicatorAgreement.divergent,
            ),
          },
        ),
      ),
    );
    expect(inMetric(CntTerm.precoLucro, '9,1x'), findsOneWidget);
    expect(find.textContaining('conferência interna'), findsNothing);
    await tester.tap(metric(CntTerm.precoLucro));
    await tester.pumpAndSettle();
    expect(find.textContaining('conferência interna difere'), findsOneWidget);
    // A ajuda do termo continua lá.
    expect(find.text(CntTerm.precoLucro.help), findsOneWidget);
    await tester.tapAt(const Offset(2, 2));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: metric(CntTerm.valorSobreEbitda),
        matching: find.byType(CntProvenance),
      ),
      findsNothing,
    );
    await tester.tap(
      find.descendant(
        of: pair(CntTerm.retornoCapital),
        matching: find.byType(CntProvenance),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('conferência interna difere'), findsOneWidget);
  });

  testWidgets('retido: travessão com o motivo, sem o número do perfil', (
    tester,
  ) async {
    const kept = IndicatorOrigin(
      source: IndicatorOrigin.withheld,
      agreement: IndicatorAgreement.divergent,
    );
    await show(
      tester,
      raioxStock,
      (ticker) => ready(
        _reading(
          ticker,
          const {FundamentalKey.pvp: 1.47},
          origins: const {
            FundamentalKey.pl: kept,
            FundamentalKey.evEbitda: kept,
            FundamentalKey.roicPct: kept,
          },
        ),
      ),
    );
    expect(inMetric(CntTerm.precoLucro, '—'), findsOneWidget);
    expect(inMetric(CntTerm.valorSobreEbitda, '—'), findsOneWidget);
    expect(
      find.descendant(
        of: pair(CntTerm.retornoCapital),
        matching: find.text('—'),
      ),
      findsOneWidget,
    );
    expect(find.text('8,4x'), findsNothing);
    await tester.tap(metric(CntTerm.valorSobreEbitda));
    await tester.pumpAndSettle();
    expect(find.text('Indicador em revisão'), findsOneWidget);
    expect(find.textContaining('withheld'), findsNothing);
  });

  testWidgets('ausente: travessão, e nunca zero', (tester) async {
    await show(
      tester,
      raioxStock,
      (ticker) => ready(_reading(ticker, const {FundamentalKey.pl: 9.13})),
    );
    expect(inMetric(CntTerm.valorSobreEbitda, '—'), findsOneWidget);
    expect(inMetric(CntTerm.precoPatrimonio, '—'), findsOneWidget);
    expect(
      find.descendant(
        of: pair(CntTerm.retornoCapital),
        matching: find.text('—'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('sem leitura do ativo, o perfil continua valendo', (
    tester,
  ) async {
    await show(
      tester,
      raioxStock,
      (_) =>
          Future.value(const Success(ReadingMissing(ReadingGap.notAvailable))),
    );
    expect(inMetric(CntTerm.precoLucro, '8,4x'), findsOneWidget);
    expect(inMetric(CntTerm.valorSobreEbitda, '—'), findsOneWidget);
    expect(find.textContaining('Não foi possível'), findsNothing);
  });

  testWidgets('falha: diz o que faltou, e tentar de novo traz', (tester) async {
    final repository = await show(
      tester,
      raioxStock,
      (_) => Future.value(const Err(NetworkFailure())),
    );
    expect(inMetric(CntTerm.precoLucro, '8,4x'), findsOneWidget);
    expect(metric(CntTerm.valorSobreEbitda), findsNothing);
    expect(
      find.text('Não foi possível carregar EV/EBITDA e ROIC'),
      findsOneWidget,
    );
    repository.answer = (ticker) => ready(_reading(ticker, _stock));
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();
    expect(inMetric(CntTerm.valorSobreEbitda, '5,6x'), findsOneWidget);
    expect(find.textContaining('Não foi possível'), findsNothing);
    expect(repository.asked, hasLength(2));
  });

  testWidgets('carregando: esqueleto, e a saída da tela cancela', (
    tester,
  ) async {
    final pending = Completer<Result<Reading<TickerFundamentals>>>();
    final repository = await show(
      tester,
      raioxStock,
      (_) => pending.future,
      settle: false,
    );
    expect(
      tester.widget<CntValuationStrip>(find.byType(CntValuationStrip)).loading,
      isTrue,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    expect(repository.reads.single!.cancelled, isTrue);
    pending.complete(Success(ReadingReady(_reading(raioxStock, _stock))));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });
}
