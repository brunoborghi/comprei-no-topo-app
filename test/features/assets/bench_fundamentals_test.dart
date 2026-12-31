import 'dart:async';

import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/bench_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_data_grid.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/bench_positions.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/position_insights.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/position_fundamentals_cubit.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/pages/assets_page.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_fundamentals.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/bench_fixture.dart';

typedef _Reply = Result<Reading<List<PositionFundamentals>>>;

class _Portfolio extends Mock implements PortfolioBloc {}

class _Repository implements MarketIntelligenceRepository {
  _Repository(this.answer);
  Future<_Reply> Function() answer;
  final owners = <String>[];

  @override
  Future<_Reply> getPortfolioFundamentals(String ownerId, {MarketRead? read}) {
    owners.add(ownerId);
    return answer();
  }

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _at = DateTime.utc(2026, 12, 28, 18);
PositionFundamentals _position(
  String ticker,
  Map<FundamentalKey, double> values,
) => PositionFundamentals(
  ticker: ticker,
  assetClass: 'Ações BR',
  source: 'proprio',
  collectedAt: _at,
  values: values,
);

final _list = [
  _position('ITUB4', const {
    FundamentalKey.pl: 9.13,
    FundamentalKey.pvp: 1.47,
    FundamentalKey.dividendYieldPct: 7.31,
    FundamentalKey.roePct: 18.2,
  }),
  _position('PETR4', const {FundamentalKey.pl: -3.2, FundamentalKey.pvp: .8}),
];

Future<_Reply> _ready() async => Success(ReadingReady(_list));

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  group('linha', () {
    final state = benchState(), assets = state.snapshot.assets;
    final insights = PositionInsights(
      state.snapshot,
      assets,
      quotes: state.liveQuotes,
    );
    final report = BenchReport(state.snapshot.returnReport, assets);
    BenchRow row(String ticker) => BenchRow(
      assets.singleWhere((asset) => asset.ticker == ticker),
      insights,
      report,
      indicators: _list.where((item) => item.ticker == ticker).firstOrNull,
    );

    test('os quatro indicadores vêm da leitura da carteira', () {
      final item = row('ITUB4');
      expect(item.value(BenchColumn.priceEarnings), 9.13);
      expect(item.value(BenchColumn.priceBook), 1.47);
      expect(item.value(BenchColumn.yield), 7.31);
      expect(item.value(BenchColumn.returnOnEquity), 18.2);
    });

    test('múltiplo negativo e indicador ausente são nulos, e não zero', () {
      final item = row('PETR4');
      expect(item.value(BenchColumn.priceEarnings), isNull);
      expect(item.value(BenchColumn.returnOnEquity), isNull);
      // A leitura trouxe o ativo sem o DY: não vale o da posição.
      expect(item.value(BenchColumn.yield), isNull);
    });

    test('ativo fora da leitura mantém o DY da posição', () {
      final item = row('HGLG11');
      expect(item.value(BenchColumn.priceEarnings), isNull);
      expect(item.value(BenchColumn.yield), item.asset.dy12m);
    });

    test('não há média de P/L, P/VP nem ROE no rodapé', () {
      for (final column in [
        BenchColumn.priceEarnings,
        BenchColumn.priceBook,
        BenchColumn.returnOnEquity,
      ]) {
        expect(benchTotal([row('ITUB4')], column), isNull);
      }
    });

    test('estão no padrão de Fundamentos, e não no de Técnica', () {
      const added = [
        BenchColumn.priceEarnings,
        BenchColumn.priceBook,
        BenchColumn.yield,
        BenchColumn.returnOnEquity,
      ];
      expect(BenchColumn.defaults(CntLens.business), containsAll(added));
      for (final column in added) {
        expect(BenchColumn.defaults(CntLens.price), isNot(contains(column)));
      }
    });
  });

  group('bloco', () {
    final first = DateTime(2026), second = DateTime(2027);

    test('uma chamada por carga da carteira', () async {
      final repository = _Repository(_ready);
      final cubit = PositionFundamentalsCubit(
        LoadPortfolioFundamentals(repository),
      );
      addTearDown(cubit.close);
      expect(cubit.of('uid').waiting, isTrue);
      await cubit.show('uid', first);
      await cubit.show('uid', first);
      expect(repository.owners, ['uid']);
      expect(cubit.of('uid').byTicker.keys, ['ITUB4', 'PETR4']);
      await cubit.show('uid', second);
      expect(repository.owners, hasLength(2));
    });

    test('falha não se repete sozinha, e a nova tentativa pede', () async {
      final repository = _Repository(() async => const Err(NetworkFailure()));
      final cubit = PositionFundamentalsCubit(
        LoadPortfolioFundamentals(repository),
      );
      addTearDown(cubit.close);
      await cubit.show('uid', first);
      await cubit.show('uid', first);
      expect(repository.owners, hasLength(1));
      expect(cubit.of('uid').failed, isTrue);
      repository.answer = _ready;
      await cubit.retry();
      expect(cubit.of('uid').failed, isFalse);
      expect(cubit.of('uid').byTicker, isNotEmpty);
    });

    test('a resposta de um titular não aparece para outro', () async {
      final late = Completer<_Reply>();
      final repository = _Repository(() => late.future);
      final cubit = PositionFundamentalsCubit(
        LoadPortfolioFundamentals(repository),
      );
      addTearDown(cubit.close);
      final old = cubit.show('uid', first);
      repository.answer = () async => const Success(ReadingReady([]));
      await cubit.show('outro', first);
      late.complete(Success(ReadingReady(_list)));
      await old;
      expect(cubit.of('outro').byTicker, isEmpty);
      expect(cubit.of('uid').byTicker, isEmpty);
    });

    test('sem o caso de uso, nada espera', () {
      final cubit = PositionFundamentalsCubit(null);
      addTearDown(cubit.close);
      expect(cubit.of('uid').waiting, isFalse);
      expect(cubit.of('uid').failed, isFalse);
    });
  });

  group('tela', () {
    Future<LensCubit> open(
      WidgetTester tester,
      _Repository repository, {
      double width = 1440,
      CntLens lens = CntLens.business,
      bool masked = false,
      bool dark = true,
      double sidebar = 0,
    }) async {
      tester.view
        ..physicalSize = Size(width, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({
        'comprei_no_topo_bench': true,
        'comprei_no_topo_privacy_masked': masked,
      });
      final prefs = SharedDevicePreferences(
        await SharedPreferences.getInstance(),
      );
      final bench = BenchCubit(prefs), lenses = LensCubit(prefs);
      await lenses.setLens(lens);
      addTearDown(bench.close);
      addTearDown(lenses.close);
      final bloc = _Portfolio();
      when(() => bloc.state).thenReturn(
        benchState().copyWith(ownerId: 'uid', isAuthenticated: true),
      );
      when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            AppPortfolioScope.value(value: bloc),
            BlocProvider<PrivacyCubit>(create: (_) => PrivacyCubit(prefs)),
            BlocProvider<LensCubit>.value(value: lenses),
            BlocProvider<BenchCubit>.value(value: bench),
          ],
          child: MaterialApp(
            theme: dark ? CntTheme.dark() : CntTheme.light(),
            home: Scaffold(
              body: Padding(
                padding: EdgeInsets.only(left: sidebar),
                child: AssetsPage(
                  fundamentals: () => LoadPortfolioFundamentals(repository),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      return lenses;
    }

    for (final dark in [true, false]) {
      testWidgets('P/L, P/VP, DY e ROE, num pedido só · escuro: $dark', (
        tester,
      ) async {
        final repository = _Repository(_ready);
        await open(tester, repository, dark: dark, width: 1500);
        for (final label in ['P/L', 'P/VP', 'DY', 'ROE']) {
          expect(find.text(label), findsOneWidget, reason: label);
        }
        for (final value in ['9,1x', '1,47x', '7,31%', '18,2%']) {
          expect(find.text(value), findsOneWidget, reason: value);
        }
        expect(repository.owners, ['uid']);
      });
    }

    testWidgets('em 1440 px, com a barra lateral aberta, cabem todas', (
      tester,
    ) async {
      await open(tester, _Repository(_ready), sidebar: CntSize.sidebar);
      expect(find.text('Proventos'), findsOneWidget);
      expect(find.textContaining('Mais 1 coluna'), findsNothing);
    });

    testWidgets('valores ocultos não cobrem os indicadores', (tester) async {
      await open(tester, _Repository(_ready), masked: true);
      expect(find.text('9,1x'), findsOneWidget);
      expect(find.text('18,2%'), findsOneWidget);
    });

    testWidgets('trocar de visão pelo teclado não pede de novo', (
      tester,
    ) async {
      final repository = _Repository(_ready);
      final lens = await open(tester, repository, lens: CntLens.price);
      expect(find.text('P/L'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyL);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(lens.state, CntLens.business);
      expect(find.text('9,1x'), findsOneWidget);
      expect(repository.owners, hasLength(1));
    });

    testWidgets('abaixo de 1200 px não há Tabela nem pedido', (tester) async {
      for (final width in [375.0, 1024.0]) {
        final repository = _Repository(_ready);
        await open(tester, repository, width: width);
        expect(find.byWidgetPredicate((w) => w is CntDataGrid), findsNothing);
        expect(repository.owners, isEmpty);
      }
    });

    testWidgets('falha: aviso com nova tentativa, e a tabela continua', (
      tester,
    ) async {
      final repository = _Repository(() async => const Err(NetworkFailure()));
      await open(tester, repository);
      expect(
        find.text('Não foi possível carregar os indicadores'),
        findsOneWidget,
      );
      expect(find.byWidgetPredicate((w) => w is CntDataGrid), findsOneWidget);
      repository.answer = _ready;
      await tester.tap(find.text('Tentar de novo'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(
        find.text('Não foi possível carregar os indicadores'),
        findsNothing,
      );
      expect(find.text('9,1x'), findsOneWidget);
    });
  });
}
