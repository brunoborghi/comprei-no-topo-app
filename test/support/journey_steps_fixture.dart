import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';

import 'journey_fixture.dart';
import 'journey_tops_fixture.dart';

/// Ainda 3% abaixo do preço pago.
const nearTopCloses = {
  '2025-06-02': 80.0,
  '2025-07-09': 100.0,
  '2025-07-10': 100.0,
  '2026-12-28': 97.0,
};

/// A carteira de sempre, com uma compra de WEGE3 no topo e dezembro sem aporte.
/// A renda média é de R$ 227,48.
PortfolioSnapshot journeyStepsSnapshot() {
  final base = journeySnapshot(), report = base.returnReport!;
  return PortfolioSnapshot(
    revision: 7,
    transactions: [journeyTx('2023-03-15'), topsBuy('2025-07-10')],
    assets: [topsAsset('WEGE3', price: 97)],
    consolidatedHistory: base.consolidatedHistory,
    returnReport: ReturnReport(
      revision: report.revision,
      through: report.through,
      legacy: false,
      management: report.management,
      portfolio: ReturnSeries(
        scope: 'portfolio',
        points: [
          for (final point in report.portfolio!.points)
            point.input.month == '2026-12'
                ? ReturnPoint(
                    input: ReturnInput(
                      month: point.input.month,
                      balance: point.input.balance,
                      capital: point.input.capital,
                      flow: 0,
                    ),
                  )
                : point,
        ],
      ),
    ),
    dividendsSummary: base.dividendsSummary,
  );
}
