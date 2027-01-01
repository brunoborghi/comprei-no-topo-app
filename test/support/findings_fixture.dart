import 'package:comprei_no_topo_app/features/insights/domain/entities/insight.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/bussola_achados.dart';

import 'journey_fixture.dart';
import 'journey_income_fixture.dart';

/// Hoje, nas carteiras dos achados.
final findingsNow = DateTime.utc(2027, 1, 15, 15);

/// Os achados do catálogo: o motor cobre os treze tipos.
List<Insight> everyFinding() => [
  for (final item in catalogEngineFindings.findings) item.insight,
];

/// Uma carteira só de fundos imobiliários, sem metas: o único achado que nasce
/// dela é o de peso. [balances] são os saldos, por código.
PortfolioState findingsPortfolio(
  Map<String, double> balances, {
  int? revision = 7,
  String ownerId = 'uid',
}) => journeyPortfolio(
  PortfolioSnapshot(
    revision: revision,
    classTargets: const {},
    assets: [
      for (final MapEntry(key: ticker, value: balance) in balances.entries)
        incomeAsset(ticker, balance: balance),
    ],
  ),
  ownerId: ownerId,
);
