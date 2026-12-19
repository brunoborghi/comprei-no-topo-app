import 'package:comprei_no_topo_app/features/assets/domain/services/security_valuation_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = SecurityValuationService();

  group('SecurityValuationService (Graham & Bazin)', () {
    test('computes exact Graham price and margin when lpa > 0 and vpa > 0', () {
      // sqrt(22.5 * 4 * 25) = sqrt(2250) = 47.43416...
      final res = service.compute(
        currentPrice: 35.0,
        lpa: 4.0,
        vpa: 25.0,
        avgDps5y: 2.40,
        desiredDyPct: 6.0,
      );

      expect(res.grahamPrice, closeTo(47.43, 0.01));
      expect(res.grahamMarginPct, closeTo(35.53, 0.01));
      expect(res.bazinPrice, closeTo(40.00, 0.01));
      expect(res.bazinMarginPct, closeTo(14.29, 0.01));
    });

    test('returns null Graham and Bazin when inputs are non-positive', () {
      final res = service.compute(
        currentPrice: 20.0,
        lpa: -1.0,
        vpa: 10.0,
        avgDps5y: 0.0,
      );

      expect(res.grahamPrice, isNull);
      expect(res.grahamMarginPct, isNull);
      expect(res.bazinPrice, isNull);
      expect(res.bazinMarginPct, isNull);
    });
  });
}
