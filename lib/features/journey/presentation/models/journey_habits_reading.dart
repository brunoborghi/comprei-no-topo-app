import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_input.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/prepare_month_closing.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_reading.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show mapEquals;

/// O que a aba Hábitos lê da carteira aberta. Sem [input], ela ainda não chegou.
final class JourneyHabitsReading extends Equatable {
  const JourneyHabitsReading({
    required this.ownerId,
    required this.authenticated,
    required this.input,
    this.portfolio = const ClosingPortfolio(),
    this.unavailable = false,
  });

  factory JourneyHabitsReading.of(PortfolioView view, {DateTime? now}) {
    final base = journeyReading(view, now: now), snapshot = view.snapshot;
    final summary = view.summary;
    // Sem o preço de um ativo, o peso de todas as classes muda.
    final weighed =
        summary != null &&
        summary.totalBalanceBrl > 0 &&
        !snapshot.assets.any((asset) => asset.lacksValuation);
    return JourneyHabitsReading(
      ownerId: base.ownerId,
      authenticated: base.authenticated,
      input: base.input,
      portfolio: ClosingPortfolio(
        assets: snapshot.assets,
        allocations: weighed ? summary.allocations : null,
        hasTargets: _hasTargets(snapshot),
        incomeKnown:
            snapshot.dividendsSummary != null || snapshot.transactions.isEmpty,
      ),
      unavailable: base.unavailable,
    );
  }

  /// Quem nunca gravou metas recebe as sugeridas, que não são dela.
  static bool _hasTargets(PortfolioSnapshot snapshot) =>
      snapshot.classTargets.values.any((target) => target > 0) &&
      (snapshot.targetRevision > 0 ||
          !mapEquals(
            snapshot.classTargets,
            PortfolioSnapshot.defaultClassTargets,
          ));

  final String ownerId;
  final bool authenticated;
  final JourneyInput? input;
  final ClosingPortfolio portfolio;

  /// A última leitura da carteira falhou.
  final bool unavailable;

  @override
  List<Object?> get props => [
    ownerId,
    authenticated,
    input,
    portfolio,
    unavailable,
  ];
}

/// Os campos que alimentam a aba.
Object journeyHabitsFields(PortfolioView view) => (
  journeyFields(view),
  view.snapshot.assets,
  view.snapshot.classTargets,
  view.snapshot.targetRevision,
);
