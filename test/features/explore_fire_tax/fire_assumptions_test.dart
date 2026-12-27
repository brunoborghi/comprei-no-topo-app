import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/fire_simulator_cubit.dart';

void main() {
  const service = FireProjectionService();
  test('poder de compra, aporte final e sem data inventada', () {
    expect(FireProjectionService.realRate(5, 5), 0);
    expect(FireProjectionService.realRate(15.5, 5), closeTo(10, 1e-10));
    FireProjectionResult project(
      double balance,
      double contribution, {
      double real = 0,
    }) => service.project(
      currentBalanceBrl: balance,
      monthlyContributionBrl: contribution,
      targetMonthlyIncomeBrl: 4,
      expectedRealReturnPct: real,
    );
    expect(project(0, 100).yearsToFireBase, 1);
    expect(project(0, 100).trajectory[1].baseBrl, 1200);
    expect(project(100, 0).yearsToFireBase, isNull);
    expect(project(1200, 0).yearsToFireBase, 0);
    expect(
      project(1000, 0, real: 10).trajectory[1].baseBrl,
      closeTo(1100, 1e-8),
    );
    expect(() => project(0, 0, real: double.nan), throwsArgumentError);
  });
  test('meta confirmada é somente leitura e reset recupera a referência', () {
    const raw = {
      'goal': {'revision': 7, 'monthlyIncomeBrl': 5000, 'swrPct': 5},
    };
    final goal = decodeFireReference(raw).effectiveGoal;
    final cubit = FireSimulatorCubit(service)..start(0, goal);
    addTearDown(cubit.close);
    expect(cubit.state.projection.fireNumberBrl, 1200000);
    cubit.update(targetMonthlyIncomeBrl: 8000, swrPct: 4);
    expect(cubit.state.projection.fireNumberBrl, 2400000);
    expect(decodeFireReference(raw).effectiveGoal.capital, 1200000);
    cubit.start(0, goal);
    expect(cubit.state.targetMonthlyIncomeBrl, 5000);
    expect(decodeFireReference(null).effectiveGoal.revision, isNull);
  });
}
