import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/entities/portfolio_exposure.dart';

abstract interface class PortfolioExposureRepository {
  /// A exposição da carteira de [ownerId]. A conta é da API.
  Future<Result<Reading<PortfolioExposure>>> getExposure(
    String ownerId, {
    CancellationSignal? read,
  });
}
