import 'package:comprei_no_topo_app/core/config/remote_defaults/platform_defaults.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/magic_number_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

final class FireSimulatorState extends Equatable {
  const FireSimulatorState({
    required this.currentBalanceBrl,
    required this.monthlyContributionBrl,
    required this.targetMonthlyIncomeBrl,
    required this.expectedRealReturnPct,
    required this.swrPct,
    required this.projection,
    required this.summary,
    this.magicNumbers = const [],
  });

  final double currentBalanceBrl;
  final double monthlyContributionBrl;
  final double targetMonthlyIncomeBrl;
  final double expectedRealReturnPct;
  final double swrPct;
  final FireProjectionResult projection;
  final FireOutcomeSummary summary;

  /// Os ativos da carteira com proventos. Não dependem das premissas.
  final List<MagicNumberPosition> magicNumbers;

  @override
  List<Object?> get props => [
    currentBalanceBrl,
    monthlyContributionBrl,
    targetMonthlyIncomeBrl,
    expectedRealReturnPct,
    swrPct,
    projection,
    summary,
    magicNumbers,
  ];
}

@injectable
class FireSimulatorCubit extends Cubit<FireSimulatorState> {
  FireSimulatorCubit(this._service)
    : super(
        _buildState(
          service: _service,
          currentBalanceBrl: 0.0,
          monthlyContributionBrl: PlatformDefaults.fireContribution,
          targetMonthlyIncomeBrl: FireTargetDefaults.monthlyIncomeBrl,
          expectedRealReturnPct: PlatformDefaults.fireRealReturnPct,
          swrPct: FireTargetDefaults.swrPct,
        ),
      );

  final FireProjectionService _service;
  static const _magic = MagicNumberService();

  static FireSimulatorState _buildState({
    required FireProjectionService service,
    required double currentBalanceBrl,
    required double monthlyContributionBrl,
    required double targetMonthlyIncomeBrl,
    required double expectedRealReturnPct,
    required double swrPct,
    int horizonYears = 30,
    List<MagicNumberPosition> magicNumbers = const [],
  }) {
    final projection = service.project(
      horizonYears: horizonYears,
      currentBalanceBrl: currentBalanceBrl,
      monthlyContributionBrl: monthlyContributionBrl,
      targetMonthlyIncomeBrl: targetMonthlyIncomeBrl,
      expectedRealReturnPct: expectedRealReturnPct,
      swrPct: swrPct,
    );
    return FireSimulatorState(
      currentBalanceBrl: currentBalanceBrl,
      monthlyContributionBrl: monthlyContributionBrl,
      targetMonthlyIncomeBrl: targetMonthlyIncomeBrl,
      expectedRealReturnPct: expectedRealReturnPct,
      swrPct: swrPct,
      projection: projection,
      summary: service.summarize(
        projection,
        currentBalanceBrl: currentBalanceBrl,
        monthlyContributionBrl: monthlyContributionBrl,
        expectedRealReturnPct: expectedRealReturnPct,
        swrPct: swrPct,
      ),
      magicNumbers: magicNumbers,
    );
  }

  static List<MagicNumberPosition> _magicOf(PortfolioSnapshot wallet) =>
      _magic.positions(wallet.assets, wallet.transactions);

  void start(
    double balance,
    FireGoal goal, {
    PortfolioSnapshot wallet = const PortfolioSnapshot(),
    double contribution = PlatformDefaults.fireContribution,
    double realReturnPct = PlatformDefaults.fireRealReturnPct,
  }) {
    emit(
      _buildState(
        service: _service,
        currentBalanceBrl: balance,
        monthlyContributionBrl: contribution,
        targetMonthlyIncomeBrl: goal.income,
        expectedRealReturnPct: realReturnPct,
        swrPct: goal.swr,
        magicNumbers: _magicOf(wallet),
      ),
    );
  }

  void update({
    double? currentBalanceBrl,
    double? monthlyContributionBrl,
    double? targetMonthlyIncomeBrl,
    double? expectedRealReturnPct,
    double? swrPct,
    int? horizonYears,
    PortfolioSnapshot? wallet,
  }) {
    emit(
      _buildState(
        service: _service,
        horizonYears: horizonYears ?? state.projection.trajectory.last.year,
        currentBalanceBrl: currentBalanceBrl ?? state.currentBalanceBrl,
        monthlyContributionBrl:
            monthlyContributionBrl ?? state.monthlyContributionBrl,
        targetMonthlyIncomeBrl:
            targetMonthlyIncomeBrl ?? state.targetMonthlyIncomeBrl,
        expectedRealReturnPct:
            expectedRealReturnPct ?? state.expectedRealReturnPct,
        swrPct: swrPct ?? state.swrPct,
        magicNumbers: wallet == null ? state.magicNumbers : _magicOf(wallet),
      ),
    );
  }
}
