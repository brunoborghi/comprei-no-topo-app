import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_issues.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/pages/portfolio_issues_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/portfolio_issue_details.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Portfolio extends Mock implements PortfolioBloc {}

final snapshot = PortfolioSnapshot(
  returnReport: decodeReturnReport({
    'revision': 'demo',
    'through': '2026-12-24',
    'dailyTwr': {
      'method': 'daily_twr',
      'scope': 'portfolio_including_rdb',
      'managementOnly': true,
      'lastQuoteDate': '2026-12-22',
      'lastCdiDate': '2026-12-22',
      'months': [
        {
          'month': '2026-12',
          'returnPct': 0,
          'linkedPct': 0,
          'quality': 'estimated',
          'estimates': {
            'missing_cdi': 5,
            'carried_price': 10,
            'known_payments_only': 1,
          },
          'missingCdiDates': ['2026-12-23', '2026-12-24', '2026-12-24'],
          'paymentComparison': {
            'matched': 1,
            'referenceOnly': 1,
            'bookOnly': 0,
            'differentAmount': 0,
          },
        },
      ],
    },
  }),
  dividendsSummary: DividendsConsolidatedSummaryEntity(
    totalAllTimeBrl: 0,
    total12mBrl: 0,
    monthlyAverage12mBrl: 0,
    yoyGrowthPct: 0,
    projectedAnnualBrl: 0,
    monthlySeries: [],
    byTicker: [],
    entries: [],
    incomeBook: decodeIncomeBook({
      'complete': false,
      'rights': [
        {'ticker': 'X', 'status': 'paid'},
        {'ticker': 'Y', 'status': 'upcoming'},
        {
          'ticker': 'ABC1',
          'status': 'missing_payment',
          'recordDate': '2026-12-10',
        },
        {'ticker': 'TEST3', 'status': 'review', 'paymentDate': '2026-12-09'},
      ],
    }),
  ),
);
void main() {
  test('Separa conferência e fonte, sem multiplicar CDI por produto ou tratar zero como ausência', () {
    final groups = PortfolioIssues(snapshot).groups;
    expect(groups[IssueKind.cdi]!.map((i) => i.label), [
      '23/12/2026',
      '24/12/2026',
    ]);
    expect(groups[IssueKind.quoteDate]!.single.label, contains('22/12/2026'));
    expect(groups[IssueKind.incomeDate]!.single.label, contains('ABC1'));
    expect(groups[IssueKind.paymentReview]!.single.month, '2026-12');
    expect(
      groups[IssueKind.payments]!.single.label,
      contains('arquivo importado'),
    );
    expect(groups.containsKey(IssueKind.returnGap), isFalse);
    expect(groups.length, 5);
    expect(PortfolioIssues(const PortfolioSnapshot()).groups, isEmpty);
  });
  for (final width in [320.0, 390.0, 1200.0]) {
    testWidgets('Conferência visível e avisos sob demanda em $width', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 940);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: width == 390 ? CntTheme.light() : CntTheme.dark(),
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(
                size: Size(width, 940),
                textScaler: TextScaler.linear(width == 320 ? 2 : 1),
              ),
              child: IssuesView(data: snapshot),
            ),
          ),
        ),
      );
      expect(find.text('A conferir'), findsOneWidget);
      expect(tester.widget<CntCount>(find.byType(CntCount)).count, 1);
      expect(find.textContaining('TEST3'), findsOneWidget);
      expect(find.text('Conferência'), findsOneWidget);
      expect(find.text('Ver extrato do mês'), findsOneWidget);
      expect(find.text('Ver proventos'), findsNothing);
      final automatic = find.text('Atualizações automáticas');
      final scroll = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(automatic, 350, scrollable: scroll);
      await tester.pumpAndSettle();
      final label = find.text(IssueKind.incomeDate.title);
      await tester.ensureVisible(label);
      await tester.pumpAndSettle();
      await tester.tap(label);
      await tester.pumpAndSettle();
      expect(find.text(IssueKind.incomeDate.step), findsOneWidget);
      expect(find.text('Ver proventos'), findsOneWidget);
      await tester.tap(label);
      await tester.pumpAndSettle();
      expect(find.text('Ver proventos'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'Extrato do crédito usa o mês e o pagador. Data de referência abre o mapa por ativo',
    (tester) async {
      final router = GoRouter(
        initialLocation: '/pendencias',
        routes: [
          GoRoute(
            path: '/pendencias',
            builder: (_, _) => Scaffold(body: IssuesView(data: snapshot)),
          ),
          for (final path in ['/extrato', '/proventos'])
            GoRoute(path: path, builder: (_, _) => const SizedBox()),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(theme: CntTheme.dark(), routerConfig: router),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ver extrato do mês'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/extrato');
      expect(router.state.uri.queryParameters, {
        'month': '2026-12',
        'ticker': 'TEST3',
      });
      router.go('/pendencias');
      await tester.pumpAndSettle();
      for (final text in [IssueKind.incomeDate.title, 'Ver proventos']) {
        final finder = find.text(text);
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }
      expect(router.state.uri.path, '/proventos');
      expect(router.state.uri.queryParameters, {
        'tab': 'mapa',
        'ticker': 'ABC1',
      });
    },
  );

  testWidgets('Resgate de RDB abre todas as operações do produto no mês', (
    tester,
  ) async {
    final data = PortfolioSnapshot(
      returnReport: decodeReturnReport({
        'revision': 'demo',
        'through': '2022-10-31',
        'dailyTwr': {
          'method': 'daily_twr',
          'scope': 'portfolio_including_rdb',
          'managementOnly': true,
          'months': [
            {
              'month': '2022-10',
              'returnPct': 0,
              'linkedPct': 0,
              'quality': 'estimated',
              'estimates': {'rdb_excess_redemption': 1},
            },
          ],
        },
      }),
    );
    final router = GoRouter(
      initialLocation: '/pendencias',
      routes: [
        GoRoute(
          path: '/pendencias',
          builder: (_, _) => Scaffold(body: IssuesView(data: data)),
        ),
        GoRoute(path: '/extrato', builder: (_, _) => const SizedBox()),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(theme: CntTheme.dark(), routerConfig: router),
    );
    await tester.pumpAndSettle();
    expect(find.text('RDB · out/2022'), findsOneWidget);
    expect(
      find.textContaining('resgates aparecem como vendas'),
      findsOneWidget,
    );
    await tester.tap(find.text('Ver extrato do mês'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/extrato');
    expect(router.state.uri.queryParameters, {'month': '2022-10', 'q': 'RDB'});
  });

  testWidgets(
    'Sem ação, sem carteira, falha e gravação incerta não se confundem',
    (tester) async {
      Future<void> show(IssuesView page) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: CntTheme.dark(),
            home: Scaffold(body: page),
          ),
        );
        await tester.pumpAndSettle();
      }

      await show(const IssuesView(data: PortfolioSnapshot()));
      expect(find.text('Ir para Meus ativos'), findsOneWidget);
      await show(const IssuesView(data: PortfolioSnapshot(), failed: true));
      expect(find.text('Tentar de novo'), findsOneWidget);
      expect(find.text('Ir para Meus ativos'), findsNothing);
      expect(find.text('Tudo em dia'), findsNothing);
      await show(const IssuesView(data: PortfolioSnapshot(), uncertain: true));
      expect(find.text('Confirme a última movimentação'), findsOneWidget);
      expect(find.text('Abrir extrato'), findsOneWidget);
      expect(find.textContaining('não envie de novo'), findsOneWidget);
      await show(
        IssuesView(
          data: PortfolioSnapshot(returnReport: snapshot.returnReport),
        ),
      );
      expect(find.text('Tudo em dia'), findsOneWidget);
      expect(find.text('A conferir'), findsNothing);
      expect(find.text('Atualizações automáticas'), findsOneWidget);
      final history = find.text('Histórico de rentabilidade');
      await tester.ensureVisible(history);
      await tester.pumpAndSettle();
      await tester.tap(history);
      await tester.pumpAndSettle();
      expect(find.text('Mensal').hitTestable(), findsOneWidget);
      expect(find.text('Anual'), findsOneWidget);
    },
  );

  testWidgets('Busca por ativo e data e navegação em listas longas', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 840);
    addTearDown(tester.view.reset);
    final entries = [
      for (int i = 10; i < 23; i++)
        (label: 'FUND$i · $i/12/2026', ticker: 'FUND$i', month: null),
    ];
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.light(),
        home: Scaffold(
          body: ListView(
            children: [
              IssueDetails(kind: IssueKind.incomeDate, items: entries),
            ],
          ),
        ),
      ),
    );
    expect(find.textContaining('FUND10'), findsOneWidget);
    expect(find.textContaining('FUND16'), findsNothing);
    expect(find.text('Ver proventos'), findsNothing);
    expect(find.byType(IssueLink), findsNWidgets(6));
    await tester.tap(find.byTooltip('Próxima página'));
    await tester.pumpAndSettle();
    expect(find.textContaining('FUND16'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'fund22');
    await tester.pumpAndSettle();
    expect(find.textContaining('FUND22'), findsOneWidget);
    expect(find.byTooltip('Próxima página'), findsNothing);
    await tester.enterText(find.byType(TextField), '15/12');
    await tester.pumpAndSettle();
    expect(find.textContaining('FUND15'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'nada');
    await tester.pumpAndSettle();
    expect(find.textContaining('Nenhum resultado'), findsOneWidget);
    await tester.tap(find.byTooltip('Limpar busca'));
    await tester.pumpAndSettle();
    expect(find.textContaining('FUND10'), findsOneWidget);
  });

  testWidgets('Privacidade mantém a estrutura e não expõe valores', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    SharedPreferences.setMockInitialValues({
      'comprei_no_topo_privacy_masked': true,
    });
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    tester.view
      ..physicalSize = const Size(1440, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final portfolio = _Portfolio();
    when(() => portfolio.state).thenReturn(
      PortfolioState(
        isAuthenticated: true,
        status: PortfolioLoadStatus.ready,
        snapshot: snapshot,
      ),
    );
    when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          AppPortfolioScope.value(value: portfolio),
          BlocProvider(create: (_) => PrivacyCubit(prefs)),
        ],
        child: MaterialApp(
          theme: CntTheme.dark(),
          home: const Scaffold(body: PortfolioIssuesPage()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(IssuesView), findsOneWidget);
    expect(find.text('A conferir'), findsOneWidget);
    expect(find.textContaining('TEST3'), findsOneWidget);
    // O histórico, aberto, mostra os percentuais e nenhum dinheiro.
    final history = find.text('Histórico de rentabilidade');
    await tester.ensureVisible(history);
    await tester.tap(history);
    await tester.pumpAndSettle();
    expect(find.text('Rentabilidade oculta'), findsNothing);
    expect(find.text('Metodologia'), findsOneWidget);
    expect(find.text('dez/2026'), findsOneWidget);
    // Rentabilidade em `CntDelta` e acumulado em texto.
    expect(find.text('0,00%', findRichText: true), findsNWidgets(2));
    await tester.tap(find.text('dez/2026'));
    await tester.pumpAndSettle();
    expect(find.text('Detalhes do cálculo'), findsOneWidget);
    final row = find.bySemanticsLabel(RegExp('^dez/2026, Rentabilidade 0,00%'));
    expect(row, findsOneWidget);
    // Dinheiro, em qualquer das duas moedas, e quantidade de papéis.
    final secret = RegExp(
      r'R\$|US\$|\d\s+(reais|dólares|cotas?|unidades?|ações|papéis)',
      caseSensitive: false,
    );
    expect(find.textContaining(secret, findRichText: true), findsNothing);
    expect(find.bySemanticsLabel(secret), findsNothing);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });
}
