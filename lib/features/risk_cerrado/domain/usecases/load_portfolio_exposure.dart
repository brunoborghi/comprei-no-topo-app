import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/entities/portfolio_exposure.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/repositories/portfolio_exposure_repository.dart';

/// Exposição por empresa, setor e país, com os fundos abertos.
class LoadPortfolioExposure {
  const LoadPortfolioExposure(this._repository);
  final PortfolioExposureRepository _repository;

  Future<Result<Reading<PortfolioExposure>>> call(
    String ownerId, {
    CancellationSignal? read,
  }) async => ownerId.trim().isEmpty
      ? const Err(
          ValidationFailure(
            code: 'owner_required',
            message: 'Entre na sua conta para ver a carteira.',
          ),
        )
      : _repository.getExposure(ownerId, read: read);
}
