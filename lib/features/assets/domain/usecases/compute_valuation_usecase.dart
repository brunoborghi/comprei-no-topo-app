import 'package:comprei_no_topo_app/features/assets/domain/services/security_valuation_service.dart';

class ComputeValuationUseCase {
  const ComputeValuationUseCase(this._service);

  final SecurityValuationService _service;

  SecurityValuationResult call({
    required double currentPrice,
    double? lpa,
    double? vpa,
    double? avgDps5y,
    double desiredDyPct = 6.0,
  }) {
    return _service.compute(
      currentPrice: currentPrice,
      lpa: lpa,
      vpa: vpa,
      avgDps5y: avgDps5y,
      desiredDyPct: desiredDyPct,
    );
  }
}
