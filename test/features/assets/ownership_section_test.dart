import 'dart:async';

import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/next_earnings_cubit.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/ownership_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/insider_trades_chart.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/next_earnings_badge.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/ownership_section.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_raiox_pane.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/follow_up_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_follow_up.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x_controle.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/cume_widths.dart';
import '../../support/raiox_fixture.dart';
import '../../support/tap_tab.dart';

class _Companies extends Mock implements MarketIntelligenceRepository {}

class _Calendar extends Mock implements LiveMarketRepository {}

class _Portfolio extends Mock implements PortfolioBloc {}

class _Analyst extends Mock implements AiAnalystBloc {}

const CumeCase _phone = (width: 375, scale: 1, dark: true, masked: false);
const CumeCase _wide = (width: 1440, scale: 1, dark: true, masked: false);

InsiderMonth _trade(
  DateTime month,
  InsiderRole role,
  InsiderDirection direction,
  double? volume, [
  double? quantity = 100,
]) => InsiderMonth(
  month: month,
  role: role,
  direction: direction,
  quantity: quantity,
  volumeBrl: volume,
);

void main() {
  setUpAll(() {
    initializeDateFormatting('pt_BR');
    registerFallbackValue(MarketRead());
  });

  group('os 24 meses', () {
    final asOf = DateTime.utc(2026, 12, 30);

    test('mês sem negociação entra, e mês sem formulário fica vazio', () {
      final trades = InsiderTimeline(
        InsiderActivity(
          latestReportDate: DateTime(2026, 11),
          months: [
            _trade(
              DateTime(2026, 3),
              InsiderRole.board,
              InsiderDirection.sell,
              500,
            ),
          ],
        ),
        asOf: asOf,
      );
      expect(trades.months, hasLength(24));
      expect(trades.months.first, DateTime(2025));
      expect(trades.months.last, DateTime(2026, 12));
      double? at(DateTime month) => trades.value(
        trades.months.indexOf(month),
        InsiderRole.board,
        InsiderDirection.sell,
        InsiderUnit.value,
      );
      expect(at(DateTime(2026, 3)), 500);
      expect(at(DateTime(2026, 4)), 0);
      expect(at(DateTime(2026, 12)), isNull);
    });

    test('grupos desconhecidos do mesmo mês somam, e um sem valor anula', () {
      InsiderTimeline of(double? second) => InsiderTimeline(
        InsiderActivity(
          months: [
            for (final volume in [300.0, second])
              _trade(
                DateTime(2026, 5),
                InsiderRole.unknown,
                InsiderDirection.buy,
                volume,
              ),
          ],
        ),
        asOf: asOf,
      );
      double? may(InsiderTimeline trades, InsiderUnit unit) => trades.value(
        trades.months.indexOf(DateTime(2026, 5)),
        InsiderRole.unknown,
        InsiderDirection.buy,
        unit,
      );
      expect(may(of(200), InsiderUnit.value), 500);
      expect(may(of(null), InsiderUnit.value), isNull);
      expect(may(of(null), InsiderUnit.quantity), 200);
      expect(of(null).unread(InsiderUnit.value), 1);
      expect(of(200).unread(InsiderUnit.value), 0);
    });

    test('com o mês mais antigo de fora, a janela começa no que se sabe', () {
      final trades = InsiderTimeline(
        InsiderActivity(
          months: [
            _trade(
              DateTime(2026, 6),
              InsiderRole.director,
              InsiderDirection.buy,
              10,
            ),
          ],
        ),
        asOf: asOf,
        partial: true,
      );
      expect(trades.months.first, DateTime(2026, 6));
      expect(trades.months, hasLength(7));
    });
  });

  for (final at in [
    ...cumeCases,
    for (final width in [375.0, 1024.0])
      for (final dark in [true, false])
        (width: width, scale: 1.0, dark: dark, masked: false),
  ]) {
    testWidgets('todos os estados cabem em $at', (tester) async {
      for (final kind in OwnershipPreviewKind.values) {
        await showCume(
          tester,
          OwnershipPreview(kind, key: ValueKey(kind)),
          at,
          height: 3000,
        );
        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull, reason: kind.name);
        // A seção é embutida: quem tem moldura é o painel do Raio-X.
        expect(
          cumeProblems(tester, at)
            ..remove('nenhum card, grade ou tabela na tela'),
          isEmpty,
          reason: kind.name,
        );
      }
    });
  }

  Future<void> show(
    WidgetTester tester,
    OwnershipPreviewKind kind, [
    CumeCase at = _wide,
  ]) async {
    await showCume(
      tester,
      OwnershipPreview(kind, key: ValueKey(kind)),
      at,
      height: 3000,
    );
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  }

  CntChartFrame chart(WidgetTester tester) =>
      tester.widget<CntChartFrame>(find.byType(CntChartFrame));

  testWidgets('acionistas: free float, data, quinze linhas e o controlador', (
    tester,
  ) async {
    await show(tester, OwnershipPreviewKind.full);
    expect(find.text('Controle'), findsOneWidget);
    expect(find.text(CntTerm.freeFloat.label), findsOneWidget);
    expect(find.text('38,5%'), findsOneWidget);
    expect(find.text('Referência: 30/11/2026'), findsOneWidget);
    expect(find.byType(CntDataRow), findsNWidgets(15));
    expect(find.textContaining('Controlador'), findsWidgets);
    expect(find.text('41,20%'), findsOneWidget);
  });

  testWidgets('no celular, os acionistas viram lista', (tester) async {
    await show(tester, OwnershipPreviewKind.full, _phone);
    expect(find.byType(CntRecord), findsNWidgets(15));
  });

  testWidgets('compra e venda no mesmo mês ficam em sentidos opostos', (
    tester,
  ) async {
    await show(tester, OwnershipPreviewKind.full);
    final frame = chart(tester);
    expect(frame.labels, hasLength(24));
    expect(frame.kind, CntPlotKind.stacked);
    final i = frame.labels.indexOf('set/2026');
    double at(String label) =>
        frame.series.singleWhere((line) => line.label == label).at(i)!;
    expect(at('Diretoria, compras'), greaterThan(0));
    expect(at('Conselho de administração, vendas'), lessThan(0));
  });

  testWidgets('o gráfico não usa cor de ganho e perda, nem anima', (
    tester,
  ) async {
    await show(tester, OwnershipPreviewKind.full);
    final frame = find.byType(CntChartFrame);
    final c = tester.element(frame).cnt;
    for (final line in chart(tester).series) {
      expect([c.positive, c.negative], isNot(contains(line.color)));
      expect(c.gainLoss, isNot(contains(line.color)));
    }
    expect(MediaQuery.disableAnimationsOf(tester.element(frame)), isTrue);
    expect(
      find.descendant(of: frame, matching: find.byType(RepaintBoundary)),
      findsWidgets,
    );
  });

  testWidgets('a leitura vai para o leitor de tela, sem recomendação', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await show(tester, OwnershipPreviewKind.full);
    final label = tester
        .getSemantics(find.bySemanticsLabel(RegExp('^Em 24 meses')))
        .label;
    expect(label, contains('compraram'));
    expect(label, contains('venderam'));
    expect(find.textContaining('recomend'), findsNothing);
    handle.dispose();
  });

  testWidgets('Quantidade troca a unidade', (tester) async {
    await show(tester, OwnershipPreviewKind.full);
    expect(chart(tester).axisPrefix, isNotEmpty);
    await tester.tap(find.text('Quantidade'));
    await tester.pump();
    expect(chart(tester).axisPrefix, isEmpty);
    expect(chart(tester).format(-1200), '−1.200 ações');
  });

  testWidgets('soma sem valor da fonte é dita, e não vira zero', (
    tester,
  ) async {
    await show(tester, OwnershipPreviewKind.partial);
    expect(
      find.text('O mês mais antigo das negociações ficou de fora.'),
      findsOneWidget,
    );
    // Abre na unidade completa. Em Valor, a falta aparece.
    expect(chart(tester).axisPrefix, isEmpty);
    await tester.tap(find.text('Valor'));
    await tester.pump();
    expect(find.textContaining('sem valor na fonte'), findsOneWidget);
    expect(find.textContaining('unknown'), findsNothing);
    expect(
      chart(tester).series.map((line) => line.label),
      contains('Grupo não informado, compras'),
    );
  });

  testWidgets('sem um dos blocos, o outro continua', (tester) async {
    await show(tester, OwnershipPreviewKind.noInsiders);
    expect(find.text('Sem negociações na fonte'), findsOneWidget);
    expect(find.text(CntTerm.freeFloat.label), findsOneWidget);
    expect(find.byType(CntChartFrame), findsNothing);
    await show(tester, OwnershipPreviewKind.noShareholders);
    expect(find.text('Sem acionistas na fonte'), findsOneWidget);
    expect(find.byType(CntChartFrame), findsOneWidget);
    await show(tester, OwnershipPreviewKind.quiet);
    expect(find.text('Nenhuma negociação em 24 meses'), findsOneWidget);
    expect(find.text('Sem negociações na fonte'), findsNothing);
  });

  testWidgets('não se aplica: some. Sem dado e falha: dizem', (tester) async {
    await show(tester, OwnershipPreviewKind.notApplicable);
    expect(find.byType(CntSectionCard), findsNothing);
    await show(tester, OwnershipPreviewKind.missing);
    expect(find.textContaining('Sem dados de controle'), findsOneWidget);
    expect(find.text('Tentar de novo'), findsNothing);
    await show(tester, OwnershipPreviewKind.failed);
    expect(find.text('Tentar de novo'), findsOneWidget);
    await show(tester, OwnershipPreviewKind.loading);
    expect(find.text('Controle'), findsOneWidget);
    expect(find.text('—'), findsNothing);
  });

  testWidgets('valores ocultos não mascaram dado público', (tester) async {
    await show(tester, OwnershipPreviewKind.full, (
      width: 1440,
      scale: 1,
      dark: true,
      masked: true,
    ));
    expect(find.textContaining('•', findRichText: true), findsNothing);
  });

  test('outro pedido e o fechamento cancelam o pendente', () async {
    final companies = _Companies();
    final reads = <MarketRead>[];
    final answers = <Completer<Result<Reading<CompanyOwnership>>>>[];
    when(() => companies.getOwnership(any(), read: any(named: 'read')))
        .thenAnswer((call) {
          reads.add(call.namedArguments[#read] as MarketRead);
          answers.add(Completer());
          return answers.last.future;
        });
    final bloc = OwnershipBloc(LoadOwnership(companies))
      ..add(const OwnershipRequested('CNTA3'));
    await pumpEventQueue();
    bloc.add(const OwnershipRequested('CNTB3'));
    await pumpEventQueue();
    expect(reads.first.cancelled, isTrue);
    answers.first.complete(const Err(NetworkFailure()));
    await pumpEventQueue();
    expect(bloc.state, const OwnershipState(ticker: 'CNTB3', loading: true));
    answers.last.complete(
      const Success(ReadingMissing(ReadingGap.notAvailable)),
    );
    await pumpEventQueue();
    expect(bloc.state.gap, ReadingGap.notAvailable);
    bloc.add(const OwnershipRequested('CNTC3'));
    await pumpEventQueue();
    final closing = bloc.close();
    expect(reads.last.cancelled, isTrue);
    answers.last.complete(const Err(NetworkFailure()));
    await closing;
  });

  group('próximo resultado', () {
    MarketEventEntity event(String? confirmation) => MarketEventEntity(
      id: 'r',
      date: '2027-02-24',
      title: 'Balanço CNTA3',
      category: 'Balanços',
      ticker: 'CNTA3',
      confirmation: confirmation,
    );

    test('só a data confirmada vai sem ressalva', () {
      String text(String? confirmation, {int year = 2027}) =>
          nextEarningsLabel(event(confirmation), today: DateTime(year));
      expect(text('confirmed'), 'Resultado em 24/02');
      expect(text('estimated'), 'Resultado em 24/02 · estimada');
      expect(text('unknown'), 'Resultado em 24/02 · a confirmar');
      expect(text(null), 'Resultado em 24/02 · a confirmar');
      expect(text('confirmed', year: 2026), 'Resultado em 24/02/2027');
    });

    test('sem data e com falha, o selo não aparece', () async {
      final calendar = _Calendar();
      for (final answer in <Result<List<MarketEventEntity>>>[
        const Success([]),
        const Err(NetworkFailure()),
      ]) {
        when(
          () => calendar.fetchMarketCalendar(
            tickers: any(named: 'tickers'),
            category: any(named: 'category'),
            from: any(named: 'from'),
            to: any(named: 'to'),
            read: any(named: 'read'),
          ),
        ).thenAnswer((_) async => answer);
        final cubit = NextEarningsCubit(LoadNextEarnings(calendar));
        await cubit.load('CNTA3');
        expect(cubit.state, (event: null, loading: false));
        await cubit.close();
      }
    });
  });

  group('no Raio-X', () {
    late int ownership, calendar;

    setUp(() {
      ownership = calendar = 0;
      final companies = _Companies(), live = _Calendar();
      when(() => companies.getOwnership(any(), read: any(named: 'read')))
          .thenAnswer((_) async {
            ownership++;
            return Success(
              ReadingReady(catalogOwnership(OwnershipPreviewKind.full)!),
            );
          });
      when(
        () => live.fetchMarketCalendar(
          tickers: any(named: 'tickers'),
          category: any(named: 'category'),
          from: any(named: 'from'),
          to: any(named: 'to'),
          read: any(named: 'read'),
        ),
      ).thenAnswer((call) async {
        calendar++;
        final ticker = (call.namedArguments[#tickers] as List<String>).single;
        final day = DateTime.now().add(const Duration(days: 30));
        return Success([
          MarketEventEntity(
            id: 'r',
            date: day.toIso8601String().substring(0, 10),
            title: 'Balanço $ticker',
            category: 'Balanços',
            ticker: ticker,
            confirmation: 'estimated',
          ),
        ]);
      });
      registerRaioX();
      getIt
        ..registerFactory<LoadOwnership>(() => LoadOwnership(companies))
        ..registerFactory<LoadNextEarnings>(() => LoadNextEarnings(live))
        ..registerFactory<AiAnalystBloc>(() {
          final analyst = _Analyst();
          when(() => analyst.state).thenReturn(const AiAnalystState());
          when(() => analyst.stream).thenAnswer((_) => const Stream.empty());
          when(analyst.close).thenAnswer((_) async {});
          return analyst;
        });
      addTearDown(() async {
        await getIt.unregister<LoadOwnership>();
        await getIt.unregister<LoadNextEarnings>();
        await getIt.unregister<AiAnalystBloc>();
      });
    });

    Finder tab(String label) => find.descendant(
      of: find.byWidgetPredicate((w) => w is CntUnderlineTabs).first,
      matching: find.text(label),
    );

    Future<void> open(WidgetTester tester, String ticker) async {
      SharedPreferences.setMockInitialValues({});
      final lens = LensCubit(
        SharedDevicePreferences(await SharedPreferences.getInstance()),
      );
      addTearDown(lens.close);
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
      await showCume(
        tester,
        AppPortfolioScope.value(
          value: portfolio,
          child: BlocProvider.value(
            value: lens,
            child: SecurityRaioXPane(asset: raioxAsset(ticker)),
          ),
        ),
        _wide,
        height: 6000,
      );
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    }

    testWidgets('ação: o selo no cabeçalho e Controle no fim, uma leitura só', (
      tester,
    ) async {
      await open(tester, raioxStock);
      final badge = find.textContaining('Resultado em');
      expect(badge, findsOneWidget);
      expect(find.textContaining('· estimada'), findsOneWidget);
      expect(
        tester.getTopLeft(badge).dy,
        lessThan(tester.getTopLeft(find.text('Valuation').first).dy),
      );
      expect(find.byType(OwnershipSection), findsOneWidget);
      await tapTab(tester, tab('Proventos'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(OwnershipSection), findsNothing);
      await tapTab(tester, tab('Fundamentos'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(OwnershipSection), findsOneWidget);
      expect((ownership, calendar), (1, 1));
    });

    testWidgets('fundo imobiliário não pede nem mostra nada disso', (
      tester,
    ) async {
      await open(tester, raioxFund);
      expect(find.byType(OwnershipSection), findsNothing);
      expect(find.textContaining('Resultado em'), findsNothing);
      expect((ownership, calendar), (0, 0));
    });
  });
}
