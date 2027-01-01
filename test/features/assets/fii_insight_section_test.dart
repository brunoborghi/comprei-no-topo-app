import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_disclosure.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_dividend_ladder.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_valuation_strip.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/fii_insight_section.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_raiox_pane.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_fundamentals.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x_fii.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/cume_widths.dart';
import '../../support/raiox_fixture.dart';
import '../../support/tap_tab.dart';

class _Funds extends Mock implements MarketIntelligenceRepository {}

class _Portfolio extends Mock implements PortfolioBloc {}

class _Analyst extends Mock implements AiAnalystBloc {}

const CumeCase _phone = (width: 375, scale: 1, dark: true, masked: false);
const CumeCase _wide = (width: 1440, scale: 1, dark: true, masked: false);

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  // As larguras de toda tela, mais as do celular estreito e do tablet deitado.
  for (final at in [
    ...cumeCases,
    for (final width in [375.0, 1024.0])
      for (final dark in [true, false])
        (width: width, scale: 1.0, dark: dark, masked: false),
  ]) {
    testWidgets('todos os estados cabem em $at', (tester) async {
      for (final kind in FiiPreviewKind.values) {
        await showCume(
          tester,
          FiiInsightPreview(kind, key: ValueKey(kind)),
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
    FiiPreviewKind kind, [
    CumeCase at = _wide,
  ]) async {
    await showCume(tester, FiiInsightPreview(kind), at, height: 4000);
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  }

  List<String?> titles(WidgetTester tester) => [
    for (final card in tester.widgetList<CntSectionCard>(
      find.byType(CntSectionCard),
    ))
      card.title,
  ];
  CntSectionCard card(WidgetTester tester, String title) => tester
      .widgetList<CntSectionCard>(find.byType(CntSectionCard))
      .singleWhere((card) => card.title == title);
  List<CntChartFrame> charts(WidgetTester tester) =>
      tester.widgetList<CntChartFrame>(find.byType(CntChartFrame)).toList();

  testWidgets('tijolo: os cinco blocos, em ordem e com a data', (tester) async {
    await show(tester, FiiPreviewKind.brick);
    expect(titles(tester), [
      'Indicadores',
      'P/VP e DY',
      'Vacância física',
      'Imóveis',
      'Alocação',
    ]);
    for (final (title, month) in const [
      ('Indicadores', 'nov/2026'),
      ('P/VP e DY', 'nov/2026'),
      ('Vacância física', 'set/2026'),
      ('Imóveis', 'set/2026'),
      ('Alocação', 'set/2026'),
    ]) {
      expect(card(tester, title).subtitle, 'Referência: $month');
    }
    expect(find.text('163,42', findRichText: true), findsNothing);
    expect(find.textContaining('163', findRichText: true), findsWidgets);
    expect(find.text('482.310'), findsOneWidget);
    expect(charts(tester), hasLength(3));
  });

  testWidgets('papel: sem Vacância e sem Imóveis', (tester) async {
    await show(tester, FiiPreviewKind.paper);
    expect(titles(tester), ['Indicadores', 'P/VP e DY', 'Alocação']);
  });

  testWidgets('imóveis sem taxa: os blocos ficam, com travessão', (
    tester,
  ) async {
    // O tipo do fundo é papel: quem decide é a lista de imóveis.
    expect(catalogFii(FiiPreviewKind.unrated).segmentType, 'papel');
    await show(tester, FiiPreviewKind.unrated);
    expect(titles(tester), containsAll(['Vacância física', 'Imóveis']));
    expect(find.text('Sem histórico de vacância'), findsOneWidget);
    expect(charts(tester), hasLength(2));
    expect(find.text('0,0%'), findsNothing);
  });

  testWidgets('sem histórico: vazio no lugar das linhas', (tester) async {
    await show(tester, FiiPreviewKind.noHistory);
    expect(find.text('Sem histórico de P/VP e DY'), findsOneWidget);
    expect(find.text('3 anos'), findsNothing);
    expect(charts(tester), hasLength(1));
  });

  testWidgets('o período corta as duas linhas juntas', (tester) async {
    await show(tester, FiiPreviewKind.brick);
    List<int> months() => [
      for (final chart in charts(tester).take(2)) chart.labels.length,
    ];
    expect(months(), [60, 60]);
    await tester.tap(find.text('1 ano'));
    await tester.pump();
    expect(months(), [12, 12]);
    expect(charts(tester).first.labels.first, 'dez/2025');
    await tester.tap(find.text('3 anos'));
    await tester.pump();
    expect(months(), [36, 36]);
  });

  test('mês sem dado vira lacuna, e não encurta a linha', () {
    final months = fiiTimeline([
      (at: DateTime(2026), value: 1),
      (at: DateTime(2026, 4), value: 2),
    ]);
    expect(
      [for (final month in months) (month.label, month.value)],
      [
        ('jan/2026', 1),
        ('fev/2026', null),
        ('mar/2026', null),
        ('abr/2026', 2),
      ],
    );
    final quarters = fiiTimeline([
      (at: DateTime(2025, 12, 31), value: 3),
      (at: DateTime(2026, 6, 30), value: 4),
    ], step: 3);
    expect(
      [for (final quarter in quarters) (quarter.label, quarter.value)],
      [('dez/2025', 3), ('mar/2026', null), ('jun/2026', 4)],
    );
    expect(fiiTimeline<int>(const []), isEmpty);
  });

  testWidgets('Imóveis: dez linhas, e o painel mostra todos', (tester) async {
    await show(tester, FiiPreviewKind.brick);
    expect(find.text('Galpão fictício 10'), findsOneWidget);
    expect(find.text('Galpão fictício 11'), findsNothing);
    double top(int i) => tester.getTopLeft(find.text('Galpão fictício $i')).dy;
    expect(top(1), lessThan(top(2)));
    await tester.tap(find.text('Ver todos'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Galpão fictício 12'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Galpão fictício 12')).dx,
      tester.getTopLeft(find.text('Imóveis de CNTF11')).dx,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('abaixo de 768 px, Imóveis e Alocação abrem recolhidos', (
    tester,
  ) async {
    await show(tester, FiiPreviewKind.brick, _phone);
    expect(find.byType(CntDisclosure), findsNWidgets(2));
    expect(find.text('Galpão fictício 1'), findsNothing);
    expect(find.byType(CntProgress), findsNothing);
    await tester.tap(find.text('Imóveis'));
    await tester.pumpAndSettle();
    expect(find.text('Galpão fictício 1'), findsOneWidget);
    // Em lista, e não em tabela espremida.
    expect(find.byType(CntRecord), findsNWidgets(10));
    await tester.tap(find.text('Alocação'));
    await tester.pumpAndSettle();
    expect(find.byType(CntProgress), findsNWidgets(3));
  });

  testWidgets('imóveis na alocação: travessão, sem barra e com o motivo', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await show(tester, FiiPreviewKind.brick);
    expect(find.byType(CntProgress), findsNWidgets(3));
    expect(find.bySemanticsLabel('Imóveis: sem dado'), findsOneWidget);
    expect(
      find.textContaining('não informa o valor dos imóveis'),
      findsOneWidget,
    );
    expect(find.textContaining('real_estate'), findsNothing);
    handle.dispose();
  });

  testWidgets('valores ocultos não mascaram o fundo', (tester) async {
    await show(tester, FiiPreviewKind.brick, (
      width: 1440,
      scale: 1,
      dark: true,
      masked: true,
    ));
    expect(find.textContaining('•', findRichText: true), findsNothing);
    expect(find.text('482.310'), findsOneWidget);
  });

  testWidgets('cada gráfico tem a leitura para o leitor de tela', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await show(tester, FiiPreviewKind.brick);
    for (final title in [
      'P/VP',
      CntTerm.rendimento12m.label,
      'Vacância física',
    ]) {
      expect(
        find.bySemanticsLabel(RegExp('^${RegExp.escape(title)} por ')),
        findsOneWidget,
      );
    }
    handle.dispose();
  });

  testWidgets('carregando, sem leitura e falha', (tester) async {
    await show(tester, FiiPreviewKind.loading);
    expect(titles(tester), ['Indicadores', 'P/VP e DY']);
    expect(find.text('—'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await show(tester, FiiPreviewKind.missing);
    expect(find.byType(CntEmptyState), findsOneWidget);
    expect(find.text('Tentar de novo'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await show(tester, FiiPreviewKind.failed);
    expect(
      find.text('Não foi possível carregar os dados do fundo'),
      findsOneWidget,
    );
    expect(find.text('Tentar de novo'), findsOneWidget);
  });

  group('no Raio-X', () {
    late _Funds funds;
    late int reads;
    late Result<Reading<FiiInsight>> Function() answer;

    setUp(() {
      registerFallbackValue(MarketRead());
      reads = 0;
      answer = () => Success(ReadingReady(catalogFii(FiiPreviewKind.brick)));
      funds = _Funds();
      when(() => funds.getFiiInsight(any(), read: any(named: 'read')))
          .thenAnswer((_) async {
            reads++;
            return answer();
          });
      registerRaioX();
      getIt.registerFactory<LoadFiiInsight>(() => LoadFiiInsight(funds));
      getIt.registerFactory<AiAnalystBloc>(() {
        final analyst = _Analyst();
        when(() => analyst.state).thenReturn(const AiAnalystState());
        when(() => analyst.stream).thenAnswer((_) => const Stream.empty());
        when(analyst.close).thenAnswer((_) async {});
        return analyst;
      });
      addTearDown(() async {
        await getIt.unregister<LoadFiiInsight>();
        await getIt.unregister<AiAnalystBloc>();
      });
    });

    Finder tab(String label) => find.descendant(
      of: find.byWidgetPredicate((w) => w is CntUnderlineTabs).first,
      matching: find.text(label),
    );

    Future<void> open(
      WidgetTester tester,
      String ticker, {
      Future<Result<Reading<TickerFundamentals>>>? indicators,
      CumeCase view = _wide,
    }) async {
      final checks = _Funds();
      when(() => checks.getTickerFundamentals(any(), read: any(named: 'read')))
          .thenAnswer((_) => indicators!);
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
            child: SecurityRaioXPane(
              asset: raioxAsset(ticker),
              fundamentals: () =>
                  indicators == null ? null : LoadTickerFundamentals(checks),
            ),
          ),
        ),
        view,
        height: 6000,
      );
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    }

    testWidgets('fica depois de Valuation, com uma leitura só', (tester) async {
      await open(tester, raioxFund);
      double top(String text) => tester.getTopLeft(find.text(text).first).dy;
      expect(top('Valuation'), lessThan(top('Indicadores')));
      expect(top('Alocação'), lessThan(top('Preço-teto')));
      expect(reads, 1);
      // A volta à aba não busca de novo.
      await tapTab(tester, tab('Proventos'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(FiiInsightSection), findsNothing);
      await tapTab(tester, tab('Fundamentos'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(FiiInsightSection), findsOneWidget);
      expect(reads, 1);
    });

    Future<Result<Reading<TickerFundamentals>>> reading(
      Map<FundamentalKey, double> values, [
      FinancialVacancy? financial,
      YieldOrigin? yieldOrigin,
      ProviderGap? gap,
    ]) => Future.value(
      Success(
        ReadingReady(
          TickerFundamentals(
            ticker: raioxFund,
            assetClass: 'FIIs',
            source: 'CVM+B3',
            collectedAt: DateTime(2026, 12, 31),
            stale: false,
            values: values,
            financialVacancy: financial,
            yieldOrigin: yieldOrigin,
            providerGap: gap,
          ),
        ),
      ),
    );
    Finder cost(String text) => find.descendant(
      of: find.byType(CntValuationStrip),
      matching: find.text(text),
    );

    FinancialVacancy declared(DateTime until) => FinancialVacancy(
      valuePct: 1.1,
      referenceMonth: DateTime(2026, 11),
      validUntil: until,
      source: 'manager_report',
      document: 'https://example.com/relatorio.pdf',
    );
    const both = {FundamentalKey.pvp: .96, FundamentalKey.vacancyPct: 2.5};

    for (final view in <CumeCase>[
      for (final width in [390.0, 1024.0, 1440.0])
        for (final dark in [true, false])
          (width: width, dark: dark, scale: 1, masked: dark),
    ]) {
      testWidgets('as duas vacâncias, cada uma com o nome · $view', (
        tester,
      ) async {
        await open(
          tester,
          raioxFund,
          view: view,
          indicators: reading(both, declared(DateTime(2999))),
        );
        // Em coluna estreita, o rótulo é o curto.
        for (final (term, text) in [
          (CntTerm.vacanciaFisica, '2,5%'),
          (CntTerm.vacanciaFinanceira, '1,1%'),
        ]) {
          final metric = find.descendant(
            of: find.byType(CntValuationStrip),
            matching: find.byWidgetPredicate(
              (w) => w is CntMetric && w.term == term,
            ),
          );
          expect(
            find.descendant(of: metric, matching: find.text(text)),
            findsOneWidget,
          );
        }
        expect(cost('Relatório do gestor · nov/2026'), findsOneWidget);
        expect(find.text('Vacância'), findsNothing);
      });
    }

    testWidgets('a ajuda da financeira abre o relatório', (tester) async {
      await open(
        tester,
        raioxFund,
        indicators: reading(both, declared(DateTime(2999))),
      );
      await tester.tap(cost('1,1%'));
      await tester.pumpAndSettle();
      expect(find.text('Relatório do gestor'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byWidgetPredicate(
            (w) => w is CntKeyValue && w.label == 'Período',
          ),
          matching: find.text('nov/2026'),
        ),
        findsOneWidget,
      );
      expect(find.text('Abrir relatório'), findsOneWidget);
      expect(find.text('Abrir documento da CVM'), findsNothing);
    });

    testWidgets('vencida, a financeira não aparece', (tester) async {
      await open(
        tester,
        raioxFund,
        indicators: reading(both, declared(DateTime(2020))),
      );
      expect(cost('Vacância física'), findsOneWidget);
      expect(cost('Vacância financeira'), findsNothing);
      expect(find.textContaining('Relatório do gestor'), findsNothing);
    });

    testWidgets('sem a física na leitura, vale a da seção, com a data', (
      tester,
    ) async {
      await open(
        tester,
        raioxFund,
        indicators: reading(const {FundamentalKey.pvp: .96}),
      );
      expect(cost('Vacância física'), findsOneWidget);
      expect(cost('2,5%'), findsOneWidget);
      expect(cost('Referência: set/2026'), findsOneWidget);
    });

    testWidgets('DY completado pela API diz a fonte e a data', (tester) async {
      await open(
        tester,
        raioxFund,
        indicators: reading(
          const {FundamentalKey.pvp: .96, FundamentalKey.dividendYieldPct: 9.9},
          null,
          YieldOrigin(
            source: 'brapi',
            referenceDate: DateTime(2026, 12, 30),
            collectedAt: DateTime(2026, 12, 31),
          ),
        ),
      );
      expect(cost('Referência: dez/2026'), findsOneWidget);
      await tester.tap(cost('9,9%'));
      await tester.pumpAndSettle();
      for (final text in ['BRAPI', '30/12/2026', '31/12/2026']) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('DY vencido da BRAPI diz que está defasado', (tester) async {
      await open(
        tester,
        raioxFund,
        indicators: reading(
          const {FundamentalKey.pvp: .96, FundamentalKey.dividendYieldPct: 9.9},
          null,
          YieldOrigin(
            source: 'brapi',
            collectedAt: DateTime(2026, 12, 28),
            stale: true,
          ),
        ),
      );
      await tester.tap(cost('9,9%'));
      await tester.pumpAndSettle();
      for (final text in [
        'Dado defasado',
        'A última coleta da BRAPI tem mais de um dia',
        'BRAPI',
        '28/12/2026',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('a ajuda do que falta diz o motivo', (tester) async {
      answer = () => const Err(NetworkFailure());
      await open(
        tester,
        raioxFund,
        indicators: reading(
          const {FundamentalKey.pvp: .96},
          null,
          null,
          ProviderGap.stale,
        ),
      );
      final dy = find.descendant(
        of: find.byType(CntValuationStrip),
        matching: find.byWidgetPredicate(
          (w) => w is CntMetric && w.term == CntTerm.rendimento12m,
        ),
      );
      await tester.tap(dy);
      await tester.pumpAndSettle();
      expect(
        find.text('A última coleta da BRAPI tem mais de um dia'),
        findsOneWidget,
      );
    });

    testWidgets('DY ausente no topo vem da seção, com a data dele', (
      tester,
    ) async {
      await open(
        tester,
        raioxFund,
        indicators: reading(const {FundamentalKey.pvp: .96}),
      );
      expect(cost('9,2%'), findsOneWidget);
      expect(cost('Referência: nov/2026'), findsOneWidget);
      expect(cost('Sem dado na fonte'), findsNothing);
      expect(
        tester
            .widget<CntDividendLadder>(find.byType(CntDividendLadder))
            .yieldPct,
        9.2,
      );
    });

    testWidgets('falha dos indicadores não nega a vacância da seção', (
      tester,
    ) async {
      await open(
        tester,
        raioxFund,
        indicators: Future.value(const Err(NetworkFailure())),
      );
      expect(cost('Vacância física'), findsOneWidget);
      expect(find.textContaining('Não foi possível carregar'), findsNothing);
    });

    testWidgets('sem a seção, o topo mostra só o que a leitura traz', (
      tester,
    ) async {
      answer = () => const Err(NetworkFailure());
      await open(
        tester,
        raioxFund,
        indicators: reading(const {FundamentalKey.pvp: .96}),
      );
      expect(cost('Sem dado na fonte'), findsNWidgets(2));
    });

    testWidgets('ação não pede nem mostra a leitura de FII', (tester) async {
      await open(tester, raioxStock);
      expect(find.byType(FiiInsightSection), findsNothing);
      expect(reads, 0);
    });

    testWidgets('Tentar de novo refaz só esta leitura', (tester) async {
      answer = () => const Err(NetworkFailure());
      await open(tester, raioxFund);
      answer = () => Success(ReadingReady(catalogFii(FiiPreviewKind.paper)));
      await tester.tap(find.text('Tentar de novo'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Alocação'), findsOneWidget);
      expect(reads, 2);
    });
  });
}
