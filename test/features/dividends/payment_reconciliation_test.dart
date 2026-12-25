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
  }) => PortfolioTransactionEntity(
    id: id,
    ownerId: 'A',
    date: date,
    group: trade ? TransactionGroup.negociacao : TransactionGroup.renda,
    type: trade ? TransactionType.compra : TransactionType.rendimento,
    assetClass: AssetClass.fiis,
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
  }) => reconcileIncome(
    [buy, ...entries],
    {
      'managementOnly': true,
      'paymentHistory': {
        'symbols': ['XYZ11'],
        'from': '2025-01-01',
        'through': '2026-06-30',
        'days': days,
      },
    },
    null,
    now,
    truncatedAt: cutoff,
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
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: SizedBox(
              width: 320,
              child: PaymentReconciliationCard(
                lines: report.lines,
                year: 2026,
                through: report.through,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.textContaining('Conciliação com'));
    await tester.pumpAndSettle();
    expect(find.textContaining('XYZ11'), findsOneWidget);
    await tester.tap(find.text('Todo o histórico'));
    await tester.pumpAndSettle();
    expect(find.textContaining('2 grupos'), findsOneWidget);
  });
}
