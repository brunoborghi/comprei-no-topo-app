import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/widgets/payment_reconciliation_card.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/payment_reconciliation.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';

void main() {
  final now = DateTime(2026, 8);
  const day = '2026-04-15';
  PortfolioTransactionEntity tx(
    String id, {
    String date = day,
    double net = 10,
    bool trade = false,
    AssetClass asset = AssetClass.fiis,
  }) => PortfolioTransactionEntity(
    id: id,
    ownerId: 'A',
    date: date,
    group: trade ? TransactionGroup.negociacao : TransactionGroup.renda,
    type: trade ? TransactionType.compra : TransactionType.rendimento,
    assetClass: asset,
    ticker: 'XYZ11',
    totalBrl: net,
    feesBrl: 0,
    status: 'Confirmado',
    notes: '',
    createdAt: now,
    updatedAt: now,
  );
  final buy = tx('buy', trade: true, date: '2024-01-01');
  const p = {
    'ticker': 'XYZ11',
    'date': day,
    'netBrl': 10,
    'count': 2,
    'blocked': false,
    'dated': true,
  };
  PaymentReport check(
    List<PortfolioTransactionEntity> entries, {
    List<Map> days = const [p],
    String? cutoff,
    Set<String> automatic = const {},
    bool equity = false,
  }) => reconcileIncome(
    [
      if (equity) tx('buy', trade: true, asset: AssetClass.acoesBr) else buy,
      ...entries,
    ],
    decodeIncomeEvidence({
      'managementOnly': true,
      'paymentHistory': {
        'symbols': ['XYZ11'],
        'from': '2025-01-01',
        'through': '2026-06-30',
        'days': days,
      },
    }),
    null,
    now,
    truncatedAt: cutoff,
    automaticIds: automatic,
  );
  test(
    'restores installments only for corroborated automated equity payments',
    () {
      final item = {
        ...p,
        'installments': [6, 4],
      };
      final a = tx('a', net: 4, asset: AssetClass.acoesBr);
      final adjusted = check([a], days: [item], automatic: {'a'}, equity: true);
      expect(adjusted.lines.single.result, PaymentResult.adjusted);
      expect(adjusted.ledger.last.totalBrl, 10);
      expect(adjusted.ledger, hasLength(2));
      expect(
        check([a], days: [item], equity: true).lines.single.result,
        PaymentResult.different,
      );
      for (final other in [
        {...item, 'dated': false},
        {
          ...item,
          'installments': [6, 3],
        },
        {...item, 'blocked': true},
      ]) {
        expect(
          check(
            [a],
            days: [other],
            automatic: {'a'},
            equity: true,
          ).ledger.last.totalBrl,
          4,
        );
      }
    },
  );
  test('keeps one adjacent installment on its own date and never doubles the total', () {
    final a = tx('a', net: 4, asset: AssetClass.acoesBr),
        b = tx('b', date: '2026-04-16', net: 2, asset: AssetClass.acoesBr);
    final result = check(
      [a, b],
      days: [
        {
          ...p,
          'installments': [2, 3, 5],
          'count': 3,
        },
      ],
      automatic: {'a', 'b'},
      equity: true,
    );
    expect(
      result.lines.map((e) => e.result),
      containsAll([PaymentResult.paired, PaymentResult.adjusted]),
    );
    expect(result.ledger.last.totalBrl, 8);
    expect(
      result.ledger
          .where((e) => e.type.isIncome)
          .fold<double>(0, (s, e) => s + e.totalBrl),
      10,
    );
  });
  test(
    'exact date pair counted once, confirmed principal excluded from income',
    () {
      final item = {
        ...p,
        'installments': [10],
        'count': 1,
      };
      final pair = check(
        [tx('a', date: '2026-04-14')],
        days: [item],
        automatic: {'a'},
      );
      expect(pair.lines.every((e) => e.result == PaymentResult.paired), isTrue);
      expect(pair.ledger, hasLength(2));
      final hold = check(
        [],
        days: [
          {...item, 'principal': true, 'blocked': true},
        ],
      );
      expect(hold.lines.single.result, PaymentResult.principal);
      expect(hold.ledger, hasLength(1));
    },
  );
  test('sums installments by day, keeps wallet on conflicts', () {
    final match = check([tx('1', net: 6), tx('2', net: 4.01)]);
    expect(match.lines.single.result, PaymentResult.matched);
    expect(match.ledger, hasLength(3));
    final conflict = check([tx('1', net: 5)]);
    expect(conflict.lines.single.result, PaymentResult.different);
    expect(conflict.ledger.last.totalBrl, 5);
  });
  test(
    'reference is included once and marked outside the summary when truncated',
    () {
      final a = check([], cutoff: '2026-05-01');
      expect(a.lines.single.result, PaymentResult.outside);
      expect(a.ledger.last.assetClass, AssetClass.fiis);
      expect(a.ledger.last.totalBrl, 10);
      expect(check([a.ledger.last]).ledger, hasLength(2));
      expect(check([], days: [p, p]).ledger, hasLength(1));
    },
  );
  test(
    'ambiguous dates, invalid periods and principal do not create income',
    () {
      final shifted = check([tx('x', date: '2026-04-17')]);
      expect(
        shifted.lines.map((e) => e.result),
        containsAll([PaymentResult.nearby, PaymentResult.wallet]),
      );
      expect(shifted.ledger, hasLength(2));
      expect(
        check(
          [],
          days: [
            {...p, 'blocked': true},
            {...p, 'date': '2026-07-01'},
            {...p, 'date': '2026-02-30'},
          ],
        ).ledger,
        hasLength(1),
      );
    },
  );
  testWidgets('shows values by day and allows full history on narrow screens', (
    tester,
  ) async {
    final report = check(
      [tx('a', net: 3)],
      days: [
        p,
        {...p, 'date': '2025-11-02'},
      ],
    );
    Widget card(bool masked) => MaterialApp(
      theme: CntTheme.light(),
      home: Scaffold(
        body: SingleChildScrollView(
          child: SizedBox(
            width: 320,
            child: PaymentReconciliationCard(
              lines: report.lines,
              year: 2026,
              through: report.through,
              masked: masked,
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(card(false));
    await tester.tap(find.textContaining('Conferência com'));
    await tester.pumpAndSettle();
    expect(find.textContaining('XYZ11'), findsOneWidget);
    await tester.tap(find.text('Todo o histórico'));
    await tester.pumpAndSettle();
    expect(find.textContaining('2 grupos'), findsOneWidget);
    await tester.pumpWidget(card(true));
    await tester.pumpAndSettle();
    expect(find.textContaining('2 grupos'), findsOneWidget);
    expect(find.textContaining('XYZ11'), findsWidgets);
    expect(find.textContaining(r'Carteira R$ •••••'), findsWidgets);
    expect(
      find.textContaining(RegExp(r'R\$\s?\d+,\d\d (?!contam)')),
      findsNothing,
    );
  });
}
