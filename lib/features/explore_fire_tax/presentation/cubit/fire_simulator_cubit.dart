import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart';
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
  });

  final double currentBalanceBrl;
  final double monthlyContributionBrl;
  final double targetMonthlyIncomeBrl;
  final double expectedRealReturnPct;
  final double swrPct;
  final FireProjectionResult projection;

  @override
  List<Object?> get props => [
    currentBalanceBrl,
    monthlyContributionBrl,
    targetMonthlyIncomeBrl,
    expectedRealReturnPct,
    swrPct,
    projection,
  ];
}

@injectable
class FireSimulatorCubit extends Cubit<FireSimulatorState> {
  FireSimulatorCubit(this._service)
    : super(
        _buildState(
          service: _service,
          currentBalanceBrl: 0.0,
          monthlyContributionBrl: 3000.0,
          targetMonthlyIncomeBrl: FireTargetDefaults.monthlyIncomeBrl,
          expectedRealReturnPct: 6.5,
          swrPct: FireTargetDefaults.swrPct,
        ),
      );

  final FireProjectionService _service;

  static FireSimulatorState _buildState({
    required FireProjectionService service,
    required double currentBalanceBrl,
    required double monthlyContributionBrl,
    required double targetMonthlyIncomeBrl,
    required double expectedRealReturnPct,
    required double swrPct,
    int horizonYears = 30,
  }) {
    return FireSimulatorState(
      currentBalanceBrl: currentBalanceBrl,
      monthlyContributionBrl: monthlyContributionBrl,
      targetMonthlyIncomeBrl: targetMonthlyIncomeBrl,
      expectedRealReturnPct: expectedRealReturnPct,
      swrPct: swrPct,
      projection: service.project(
        horizonYears: horizonYears,
        currentBalanceBrl: currentBalanceBrl,
        monthlyContributionBrl: monthlyContributionBrl,
        targetMonthlyIncomeBrl: targetMonthlyIncomeBrl,
        expectedRealReturnPct: expectedRealReturnPct,
        swrPct: swrPct,
      ),
    );
  }

  void start(double balance, FireGoal goal) {
    emit(
      _buildState(
        service: _service,
        currentBalanceBrl: balance,
        monthlyContributionBrl: 3000,
        targetMonthlyIncomeBrl: goal.income,
        expectedRealReturnPct: 6.5,
        swrPct: goal.swr,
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
      ),
    );
  }
}
