import 'package:comprei_no_topo_app/features/portfolio/domain/entities/target_precision.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';

class SaveClassTargetsUseCase {
  const SaveClassTargetsUseCase(this._repository);

  final PortfolioRepository _repository;

  Future<Result<Map<AssetClass, double>>> call({
    required String ownerId,
    int targetRevision = 0,
    required bool isAuthenticated,
    required Map<AssetClass, double> targets,
  }) async {
    final normalized = normalizeTargets(targets);
    if (normalized == null) {
      return const Err(
        ValidationFailure(
          message: 'Meta de 100%. Após arredondar cada classe a duas casas, a soma deve estar entre 99,95% e 100,05%.',
        ),
      );
    }
    return _repository.saveClassTargets(
      ownerId: ownerId,
      isAuthenticated: isAuthenticated,
      targets: normalized,
      targetRevision: targetRevision,
    );
  }
}
