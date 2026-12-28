import 'package:comprei_no_topo_app/app/overview_income.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividend_ledger_service.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/overview_lens_fixture.dart';

void main() {
  final now = DateTime(2026, 12, 28);

  test('são os números da tela Proventos', () {
    final snapshot = overviewLensSnapshot();
    final income = OverviewIncomeReader().read(snapshot, 'uid', now: now)!;
    final summary = const DividendLedgerService(DividendsAnalyticsService())
        .calculate(snapshot: snapshot, ownerId: 'uid', asOf: now)
        .summary;
    expect(income.year, 2026);
    expect(income.receivedByMonth[0], 418);
    expect(income.announcedByMonth[11], 640);
    expect(income.received12mBrl, summary.total12mBrl);
    expect(income.average12mBrl, closeTo(income.received12mBrl / 12, .001));
    expect(income.yieldOnCostPct, summary.averageYocPct);
    expect(income.averageYearBrl, summary.averagePerMonthBrl);
    expect(income.currentMonth, 11);
    expect(income.partial, isFalse);
  });

  test('uma cotação nova não refaz a conta', () {
    final reader = OverviewIncomeReader();
    final snapshot = overviewLensSnapshot();
    final first = reader.read(snapshot, 'uid', now: now);
    final quoted = snapshot.copyWith(
      assets: [
        for (final a in snapshot.assets)
          a.copyWith(balanceBrl: a.balanceBrl + 1),
      ],
    );
    expect(identical(reader.read(quoted, 'uid', now: now), first), isTrue);
    final bought = snapshot.copyWith(
      assets: [
        for (final a in snapshot.assets)
          a.copyWith(investedBrl: a.investedBrl + 1),
      ],
    );
    expect(identical(reader.read(bought, 'uid', now: now), first), isFalse);
  });

  test('sem o consolidado, a conta depende dos eventos e não é mostrada', () {
    final snapshot = overviewLensSnapshot();
    expect(
      OverviewIncomeReader().read(
        PortfolioSnapshot(assets: snapshot.assets),
        'uid',
        now: now,
      ),
      isNull,
    );
  });
}
