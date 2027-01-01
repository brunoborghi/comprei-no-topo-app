import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_path_list.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividend_ledger_service.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/bloc/dividends_ledger_bloc.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/models/dividends_opening.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/pages/dividends_ledger_page.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/widgets/payment_reconciliation_card.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/widgets/statement_widgets.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/proventos_extrato.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../support/cnt_app.dart';
import '../../support/cume_widths.dart';

const _service = DividendLedgerService(DividendsAnalyticsService());

PortfolioTransactionEntity _tx(
  String date, {
  double total = 100,
  AssetClass assetClass = AssetClass.fiis,
  TransactionType type = TransactionType.rendimento,
  TransactionGroup? group,
  String status = 'Confirmado',
}) => PortfolioTransactionEntity(
  id: '$date $type $assetClass $total',
  ownerId: 'x',
  date: date,
  group: group ?? type.defaultGroup,
  type: type,
  ticker: 'ABCD11',
  assetClass: assetClass,
  totalBrl: total,
  feesBrl: 0,
  status: status,
  notes: '',
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

DividendLedgerReport _report(
  List<PortfolioTransactionEntity> transactions, {
  DateTime? asOf,
  int? year,
  int? compareYear,
}) => _service.calculate(
  snapshot: PortfolioSnapshot(transactions: transactions),
  ownerId: 'x',
  asOf: asOf ?? DateTime.utc(2026, 12, 30),
  year: year,
  compareYear: compareYear,
);

String _month(int year, int month) =>
    '$year-${month.toString().padLeft(2, '0')}-10';

List<PortfolioTransactionEntity> _year(int year, double total, [int to = 12]) =>
    [for (var m = 1; m <= to; m++) _tx(_month(year, m), total: total)];

/// Uma compra antiga: sem ela, os registros começam tarde para comparar.
final _old = _tx('2024-01-02', type: TransactionType.compra);

class _Feed extends Cubit<PortfolioView> {
  _Feed(super.initialState);
}

void main() {
  group('frase de Proventos', () {
    String lead(DividendLedgerReport? report, {bool complete = true}) =>
        incomeOpening(report, complete: complete).text;

    test('todos os meses e a variação', () {
      expect(
        lead(_report([_old, ..._year(2025, 100), ..._year(2026, 123.5)])),
        'Renda em todos os meses de 2026, 23,5% acima de 2025.',
      );
    });

    test('meses sem pagamento, num ano aberto', () {
      expect(
        lead(_report(_year(2026, 100, 5), asOf: DateTime.utc(2026, 7, 20))),
        'Renda em 5 de 7 meses de 2026.',
      );
    });

    test('sem comparação que a tela mostre, só os meses', () {
      final both = [_old, ..._year(2025, 100), ..._year(2026, 120)];
      expect(
        lead(_report(both), complete: false),
        'Renda em todos os meses de 2026.',
      );
      // Comparado com um ano que não é o anterior.
      expect(
        lead(_report([...both, ..._year(2024, 50)], compareYear: 2024)),
        'Renda em todos os meses de 2026.',
      );
      expect(
        lead(_report(_year(2026, 100))),
        'Renda em todos os meses de 2026.',
      );
    });

    test('em janeiro, um mês pago não são todos', () {
      expect(
        lead(
          _report([
            _old,
            ..._year(2026, 100),
            _tx('2027-01-10', total: 110),
          ], asOf: DateTime.utc(2027, 1, 20)),
        ),
        'Renda em 1 mês de 2027, 10,0% acima de 2026.',
      );
    });

    test('ano sem renda, nos dois tons, só com a leitura completa', () {
      final report = _report([_old]);
      expect(lead(report), 'A trilha começa no primeiro provento.');
      expect(
        incomeOpening(
          report,
          complete: true,
          voice: const CntVoiceCopy(playful: true),
        ).text,
        'Nenhum provento ainda. Paciência.',
      );
      expect(lead(report, complete: false), isEmpty);
      expect(lead(null), isEmpty);
    });

    test('ano sem renda de quem já recebeu em outro', () {
      final paid = [_old, ..._year(2025, 100)];
      expect(lead(_report(paid)), 'Nenhum provento em 2026 até agora.');
      expect(lead(_report(paid, year: 2024)), 'Nenhum provento em 2024.');
      // O que ainda vai ser pago não conta como recebido.
      expect(
        lead(_report([_old, _tx('2027-01-05', status: 'A Receber')])),
        'A trilha começa no primeiro provento.',
      );
    });
  });

  test('caminhos de Proventos: a classe a partir de 50%, sem a data', () {
    List<String> texts(DividendLedgerReport? report) => [
      for (final path in incomePaths(report, onClasses: () {})) path.text,
    ];
    final next = _tx('2027-01-05', status: 'A Receber');
    expect(
      texts(
        _report([
          _tx('2026-03-10', total: 58),
          _tx('2026-03-10', total: 42, assetClass: AssetClass.acoesBr),
          next,
        ]),
      ),
      // O próximo pagamento já está no indicador A receber.
      ['FIIs pagam 58% da renda'],
    );
    expect(
      texts(
        _report([
          _tx('2026-03-10', total: 40),
          _tx('2026-03-10', total: 35, assetClass: AssetClass.acoesBr),
          _tx('2026-03-10', total: 25, assetClass: AssetClass.stocksEua),
        ]),
      ),
      isEmpty,
    );
    expect(texts(null), isEmpty);
  });

  test('frase do Extrato: por tipo, sem zero, e com filtro', () {
    final totals = StatementTotals.calculate([
      _tx('2026-01-02', type: TransactionType.compra),
      _tx('2026-01-03', type: TransactionType.compra),
      _tx('2026-02-10'),
      _tx('2026-02-11', type: TransactionType.aporte),
      _tx('2027-01-05', status: 'A Receber'),
    ], DateTime.utc(2026, 12, 30));
    expect(
      statementOpening(totals, filtered: false).text,
      '5 movimentações: 2 compras, 1 provento, 1 aporte e 1 a receber.',
    );
    expect(
      statementOpening(totals, filtered: true).text,
      '5 movimentações neste filtro.',
    );
    expect(
      statementOpening(const StatementTotals(), filtered: true).isEmpty,
      isTrue,
    );
  });

  test('frase do Extrato: as partes somam o total, com todo tipo', () {
    int sum(String text) => [
      for (final part in text.split(': ').last.split(RegExp(', | e ')))
        int.parse(part.split(' ').first),
    ].fold(0, (a, b) => a + b);
    final all = [
      for (final type in TransactionType.values) _tx('2026-03-10', type: type),
    ];
    for (final (items, text) in [
      (
        [...all, _tx('2027-01-05', status: 'A Receber')],
        '13 movimentações: 1 compra, 1 venda, 3 proventos, 1 aporte, '
            '1 retirada, 1 a receber e 5 outras.',
      ),
      // Renda de tipo desconhecido: a leitura a traz como compra.
      (
        [
          all.first,
          _tx(
            '2026-03-10',
            type: TransactionType.compra,
            group: TransactionGroup.renda,
          ),
          _tx('2026-03-10', type: TransactionType.bonificacao),
        ],
        '3 movimentações: 1 compra, 1 provento e 1 outra.',
      ),
    ]) {
      final lead = statementOpening(
        StatementTotals.calculate(items, DateTime.utc(2026, 12, 30)),
        filtered: false,
      ).text;
      expect(lead, text);
      expect(sum(lead), items.length);
    }
  });

  group('na tela', () {
    Future<void> show(
      WidgetTester tester,
      DividendsSample page, {
      double width = 1440,
      double height = 900,
      bool masked = false,
      void Function(CntPathTarget)? onOpen,
    }) async {
      await showCume(
        tester,
        onOpen == null ? page : CntPathOpener(onOpen: onOpen, child: page),
        (width: width, scale: 1, dark: true, masked: masked),
        height: height,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    final lead = find.byType(CntLeadLine);
    String text(WidgetTester tester) =>
        tester.widget<CntLeadLine>(lead).readout.text;

    for (final width in [390.0, 1440.0]) {
      testWidgets('Proventos em $width: frase, recebido, a receber', (
        tester,
      ) async {
        await show(
          tester,
          const DividendsSample(DividendsSampleView.analysis),
          width: width,
          height: 2000,
        );
        final year = DateTime.now().year;
        final phrase = tester.getRect(lead);
        final received = tester.getRect(find.text('Recebido em $year'));
        final expected = tester.getRect(find.text('A receber em $year'));
        expect(phrase.bottom, lessThan(received.top));
        expect(
          expected.top > received.top || expected.left > received.left,
          isTrue,
        );
      });
    }

    testWidgets('ocultos, frase e caminhos são os mesmos, sem dinheiro', (
      tester,
    ) async {
      for (final view in [
        DividendsSampleView.analysis,
        DividendsSampleView.statement,
      ]) {
        final seen = <String>{};
        for (final masked in [false, true]) {
          await show(
            tester,
            DividendsSample(view),
            height: 2000,
            masked: masked,
            onOpen: (_) {},
          );
          seen.add(
            [
              text(tester),
              for (final list in tester.widgetList<CntPathList>(
                find.byType(CntPathList),
              ))
                for (final path in list.paths) path.text,
            ].join('|'),
          );
          await tester.pumpWidget(const SizedBox());
        }
        expect(seen, hasLength(1));
        expect(seen.single, isNot(contains(r'R$')));
      }
    });

    testWidgets('sem frase carregando, vazio e com falha', (tester) async {
      for (final view in [
        DividendsSampleView.analysis,
        DividendsSampleView.statement,
      ]) {
        for (final state in [
          DividendsSampleState.loading,
          DividendsSampleState.empty,
          DividendsSampleState.failed,
        ]) {
          await showCume(tester, DividendsSample(view, state), (
            width: 1440,
            scale: 1,
            dark: true,
            masked: false,
          ));
          await tester.pump(const Duration(seconds: 2));
          expect(
            find.descendant(of: lead, matching: find.byType(Text)),
            findsNothing,
            reason: '$view $state',
          );
          expect(find.byType(CntPathList), findsNothing);
          await tester.pumpWidget(const SizedBox());
        }
      }
    });

    testWidgets('o caminho leva ao bloco por classe', (tester) async {
      await show(
        tester,
        const DividendsSample(DividendsSampleView.analysis),
        width: 390,
        height: 800,
        onOpen: (_) {},
      );
      expect(find.textContaining('Próximo pagamento em'), findsNothing);
      final classes = find.text('Proventos por classe');
      expect(classes.hitTestable(), findsNothing);
      final share = find.textContaining('% da renda');
      await tester.scrollUntilVisible(
        share,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        tester.getSize(find.byType(CntPathList)).width,
        lessThanOrEqualTo(CntSize.readingMax),
      );
      await tester.ensureVisible(share);
      await tester.pumpAndSettle();
      await tester.tap(share);
      await tester.pumpAndSettle();
      expect(classes.hitTestable(), findsOneWidget);
      expect(tester.getTopLeft(classes).dy, lessThan(400));
    });

    testWidgets(
      'no Extrato, a soma fecha sem caminho; com filtro, a frase muda',
      (tester) async {
        await show(
          tester,
          const DividendsSample(DividendsSampleView.statement),
          width: 390,
          height: 700,
        );
        expect(text(tester), contains('8 compras'));
        expect(text(tester), endsWith(' e 2 a receber.'));
        expect(text(tester), isNot(contains('venda')));
        expect(find.textContaining('Todos os períodos'), findsNothing);
        // A seção já está na tela.
        expect(find.byType(StatementForecasts), findsOneWidget);
        expect(find.byType(CntPathList), findsNothing);
        await tester.pumpWidget(const SizedBox());
        await show(
          tester,
          const DividendsSample(
            DividendsSampleView.statement,
            DividendsSampleState.ready,
            'ITUB4',
          ),
        );
        expect(text(tester), endsWith('movimentações neste filtro.'));
      },
    );
  });

  testWidgets('/extrato?tab=a-receber mostra a seção, sem filtro, toda vez', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 700)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    if (getIt.isRegistered<DividendsLedgerBloc>()) {
      await getIt.unregister<DividendsLedgerBloc>();
    }
    getIt.registerFactory(() => DividendsLedgerBloc.withoutMarket(_service));
    addTearDown(() => getIt.unregister<DividendsLedgerBloc>());
    final now = DateTime.now();
    String day(int days) =>
        now.add(Duration(days: days)).toIso8601String().substring(0, 10);
    final feed = _Feed(
      PortfolioState(
        ownerId: 'x',
        isAuthenticated: true,
        status: PortfolioLoadStatus.ready,
        snapshot: PortfolioSnapshot(
          transactions: [
            for (var i = 1; i < 30; i++)
              _tx(day(-i), type: TransactionType.compra),
            _tx(day(-3), type: TransactionType.aporte),
            _tx(day(5), status: 'A Receber'),
          ],
        ),
      ),
    );
    addTearDown(feed.close);
    final privacy = await testPrivacy();
    addTearDown(privacy.close);
    final router = GoRouter(
      initialLocation: '/extrato?tab=a-receber',
      routes: [
        GoRoute(
          path: '/extrato',
          builder: (_, state) => Scaffold(
            body: DividendsLedgerPage(
              history: () => null,
              openLedger: true,
              openReceivables: state.uri.queryParameters['tab'] == 'a-receber',
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<PortfolioFeed>.value(value: PortfolioFeed(feed)),
          BlocProvider<PrivacyCubit>.value(value: privacy),
        ],
        child: MaterialApp.router(theme: CntTheme.dark(), routerConfig: router),
      ),
    );
    final list = find.descendant(
      of: find.byType(StatementForecasts),
      matching: find.byType(StatementList),
    );
    void shown() {
      expect(tester.takeException(), isNull);
      expect(list, findsOneWidget);
      expect(
        tester.getTopLeft(find.byType(StatementForecasts)).dy,
        lessThan(80),
      );
      expect(router.state.uri.toString(), '/extrato');
    }

    await tester.pumpAndSettle();
    shown();

    // De volta ao alto, com uma busca que esconde a seção.
    tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .jumpTo(0);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(CntSearchField), 'compra');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.byType(StatementForecasts), findsNothing);
    router.go('/extrato?tab=a-receber');
    await tester.pumpAndSettle();
    shown();
  });

  // Uma leitura nova muda a classe que mais paga. O que está abaixo não recomeça.
  testWidgets('o caminho entra e sai sem fechar a conferência', (tester) async {
    tester.view
      ..physicalSize = const Size(390, 4000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    if (getIt.isRegistered<DividendsLedgerBloc>()) {
      await getIt.unregister<DividendsLedgerBloc>();
    }
    getIt.registerFactory(() => DividendsLedgerBloc.withoutMarket(_service));
    addTearDown(() => getIt.unregister<DividendsLedgerBloc>());
    final now = DateTime.now();
    String day(int days) =>
        now.add(Duration(days: days)).toIso8601String().substring(0, 10);
    PortfolioState read({required bool expected}) => PortfolioState(
      ownerId: 'x',
      isAuthenticated: true,
      status: PortfolioLoadStatus.ready,
      snapshot: PortfolioSnapshot(
        revision: 1,
        transactions: [
          _tx('2024-01-02', type: TransactionType.compra),
          _tx(day(0), total: 40),
          _tx(
            day(0),
            total: 35,
            assetClass: expected ? AssetClass.fiis : AssetClass.acoesBr,
          ),
          _tx(day(0), total: 25, assetClass: AssetClass.stocksEua),
        ],
        returnReport: ReturnReport(
          management: const ManagementReport.empty(),
          legacy: false,
          incomeEvidence: IncomeEvidence(
            revision: 1,
            managementOnly: true,
            evidence: const [],
            paymentHistory: PaymentHistory(
              from: day(-30),
              through: day(0),
              symbols: const ['ABCD11'],
              days: [
                PaymentDay(
                  ticker: 'ABCD11',
                  date: day(0),
                  netBrl: 100,
                  count: 3,
                  dated: true,
                  blocked: false,
                  principal: false,
                  installments: const [40, 35, 25],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final feed = _Feed(read(expected: false));
    addTearDown(feed.close);
    final privacy = await testPrivacy();
    addTearDown(privacy.close);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<PortfolioFeed>.value(value: PortfolioFeed(feed)),
          BlocProvider<PrivacyCubit>.value(value: privacy),
        ],
        child: MaterialApp(
          theme: CntTheme.dark(),
          home: CntPathOpener(
            onOpen: (_) {},
            child: Scaffold(body: DividendsLedgerPage(history: () => null)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(CntPathList), findsNothing);
    final card = find.byType(PaymentReconciliationCard);
    await tester.tap(find.textContaining('Conferência com o arquivo'));
    await tester.pumpAndSettle();
    final open = find.textContaining('grupos por ativo e dia');
    expect(open, findsOneWidget);
    final state = tester.state(card);
    for (final expected in [true, false]) {
      feed.emit(read(expected: expected));
      await tester.pumpAndSettle();
      expect(
        find.byType(CntPathList),
        expected ? findsOneWidget : findsNothing,
      );
      expect(tester.state(card), same(state));
      expect(open, findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });
}
