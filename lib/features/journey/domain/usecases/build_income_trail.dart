import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/magic_number_service.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/income_step.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/income_trail_reading.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_input.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/income_snowball.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/income_trail.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/fire_goal.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:equatable/equatable.dart';

/// O que a aba Renda e o cartão de Proventos mostram.
final class JourneyIncome extends Equatable {
  const JourneyIncome({required this.trail, required this.snowball});
  final IncomeTrailReading trail;
  final List<SnowballReading> snowball;

  @override
  List<Object?> get props => [trail, snowball];
}

/// A trilha da renda e a bola de neve da carteira já carregada.
final class BuildIncomeTrail {
  BuildIncomeTrail(MagicNumberService magic)
    : _snowball = IncomeSnowball(magic);
  final IncomeSnowball _snowball;

  JourneyIncome call(
    JourneyInput input, {
    required FireGoal? goal,
    required List<IncomeStep> own,
    required List<PortfolioAssetEntity> assets,
    Map<String, double> incomeByTicker = const {},
  }) => JourneyIncome(
    trail: IncomeTrail(input).read(IncomeStep.trail(goal, own)),
    snowball: _snowball.read(
      input,
      assets: assets,
      incomeByTicker: incomeByTicker,
    ),
  );
}
