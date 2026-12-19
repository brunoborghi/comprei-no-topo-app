import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';

class SaveClassTargetsUseCase {
  const SaveClassTargetsUseCase(this._repository);

  final PortfolioRepository _repository;

  Future<Result<Map<AssetClass, double>>> call({
    required String ownerId,
    required bool isAuthenticated,
    required Map<AssetClass, double> targets,
  }) async {
    final total = targets.values.fold<double>(0.0, (sum, v) => sum + v);
    if ((total - 100.0).abs() > 0.05) {
      return Err(
        ValidationFailure(
          message:
              'As metas de alocação devem somar exatamente 100% (atual: ${total.toStringAsFixed(1)}%).',
        ),
      );
    }
    if (targets.values.any((v) => v < 0 || v > 100)) {
      return const Err(
        ValidationFailure(
          message: 'Cada meta de alocação deve estar entre 0% e 100%.',
        ),
      );
    }

    return _repository.saveClassTargets(
      ownerId: ownerId,
      isAuthenticated: isAuthenticated,
      targets: targets,
    );
  }
}
