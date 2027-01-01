import 'package:comprei_no_topo_app/features/insights/domain/entities/what_if.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/wealth_history.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_read_status.dart';
import 'package:equatable/equatable.dart';

/// A aba E se. Um cenário sem índice nenhum fica de fora.
final class WhatIfView extends Equatable {
  const WhatIfView(this.scenarios);

  final List<WhatIf> scenarios;

  @override
  List<Object?> get props => [scenarios];
}

/// Os campos da carteira que alimentam os cenários.
Object whatIfFields(PortfolioView view) => (
  view.ownerId,
  view.isAuthenticated,
  view.unavailable,
  view.snapshot.revision,
  view.snapshot.consolidatedHistory,
  view.snapshot.returnReport,
  view.snapshot.assets.any((asset) => asset.lacksValuation),
  view.summary?.totalBalanceBrl,
  view.summary?.totalInvestedBrl,
);

/// O que os cenários leem da carteira aberta.
final class WhatIfReading {
  const WhatIfReading({
    required this.ownerId,
    required this.authenticated,
    required this.balances,
    this.flows = const {},
    this.cdi = const {},
    this.complete = true,
    this.unavailable = false,
  });

  factory WhatIfReading.of(PortfolioView view, {DateTime? now}) {
    final snapshot = view.snapshot, summary = view.summary;
    final points =
        snapshot.returnReport?.portfolio?.points ?? const <ReturnPoint>[];
    return WhatIfReading(
      ownerId: view.ownerId,
      authenticated: view.isAuthenticated,
      balances: summary == null
          ? null
          : WealthHistory.ofSnapshot(
              snapshot,
              balance: summary.totalBalanceBrl,
              invested: summary.totalInvestedBrl,
              now: now,
            ),
      flows: {
        for (final point in points)
          if ((point.input.month, point.input.flow)
              case (final month?, final flow?) when flow.isFinite)
            month: flow,
      },
      cdi: {
        for (final point in points)
          if ((point.input.month, point.input.cdiPct)
              case (final month?, final rate?) when rate > -100)
            month: rate,
      },
      // Só há revisão quando a API confirma a cobertura da história.
      complete: snapshot.revision != null,
      unavailable: view.unavailable,
    );
  }

  final String ownerId;
  final bool authenticated;

  /// Nulos antes de a carteira chegar.
  final List<MonthBalance>? balances;

  /// De "AAAA-MM" aos aportes menos as retiradas do mês, em reais.
  final Map<String, double> flows;

  /// De "AAAA-MM" ao percentual do mês.
  final Map<String, double> cdi;
  final bool complete, unavailable;
}
