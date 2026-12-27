import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_issues.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/pages/portfolio_issues_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const snapshot = PortfolioSnapshot(
  returnReport: {
    'revision': 'demo',
    'through': '2026-12-24',
    'dailyTwr': {
      'method': 'daily_twr',
      'scope': 'portfolio_including_rdb',
      'managementOnly': true,
      'lastQuoteDate': '2026-12-22',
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
          'missingCdiDates': ['2026-12-24', '2026-12-24'],
          'paymentComparison': {
            'matched': 1,
            'referenceOnly': 1,
            'bookOnly': 0,
            'differentAmount': 0,
          },
        },
      ],
    },
  },
  dividendsSummary: DividendsConsolidatedSummaryEntity(
    totalAllTimeBrl: 0,
    total12mBrl: 0,
    monthlyAverage12mBrl: 0,
    yoyGrowthPct: 0,
    projectedAnnualBrl: 0,
    monthlySeries: [],
    byTicker: [],
    entries: [],
    incomeBook: {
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
    },
  ),
);
void main() {
  test('Separa conferência e fonte, sem multiplicar CDI por produto ou tratar zero como ausência', () {
    final groups = PortfolioIssues(snapshot).groups;
    expect(groups[IssueKind.cdi]!.single.label, '24/12/2026');
    expect(groups[IssueKind.quoteDate]!.single.label, contains('22/12/2026'));
    expect(groups[IssueKind.incomeDate]!.single.label, contains('ABC1'));
    expect(groups[IssueKind.paymentReview]!.single.month, '2026-12');
    expect(groups[IssueKind.payments]!.single.label, contains('Investidor 10'));
    expect(groups.containsKey(IssueKind.returnGap), isFalse);
    expect(groups.length, 5);
    expect(PortfolioIssues(const PortfolioSnapshot()).groups, isEmpty);
  });
  for (final width in [320.0, 1200.0]) {
    testWidgets('Detalhes progressivos em $width', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 960);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          theme: width < 600 ? CntTheme.dark() : CntTheme.light(),
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(
                size: Size(width, 960),
                textScaler: TextScaler.linear(width < 600 ? 2 : 1),
              ),
              child: const IssuesView(data: snapshot),
            ),
          ),
        ),
      );
      expect(find.text('Para você conferir'), findsOneWidget);
      expect(find.textContaining('TEST3'), findsNothing);
      final details = find.text('Ver detalhes (1)').first;
      await tester.ensureVisible(details);
      await tester.pumpAndSettle();
      await tester.tap(details);
      await tester.pumpAndSettle();
      expect(find.textContaining('TEST3'), findsOneWidget);
      expect(find.text('Ver proventos'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('Privacidade não monta a carteira nem expõe detalhes', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({PrivacyCubit.storageKey: true});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: Scaffold(
          body: BlocProvider(
            create: (_) => PrivacyCubit(prefs),
            child: const PortfolioIssuesPage(),
          ),
        ),
      ),
    );
    expect(find.textContaining('ocultas'), findsOneWidget);
    expect(find.byType(IssuesView), findsNothing);
  });
}
