import 'package:comprei_no_topo_app/features/portfolio/domain/services/custom_curve_engine.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const engine = CustomCurveEngine();

  group('CustomCurveEngine (assets-and-custom-curves spec)', () {
    test('ipca_plus 6.5% computes exact effective annual rate and daily compounding', () {
      const curve = YieldCurveConfig(
        curveType: YieldCurveType.ipcaPlus,
        rateValue: 6.5,
        ipcaReferencePct: 4.5,
        cdiReferencePct: 11.25,
      );

      // ((1 + 0.045) * (1 + 0.065) - 1) = 0.112925 -> 11.2925%
      expect(
        engine.effectiveAnnualRateDecimal(curve),
        closeTo(0.112925, 0.000001),
      );

      // 252 business days between 2025-01-01 and 2025-12-19 (approx 1 year)
      final start = DateTime.utc(2025, 1, 1);
      // Find exact date 252 business days after start
      var cursor = start;
      var counted = 0;
      while (counted < 252) {
        cursor = cursor.add(const Duration(days: 1));
        if (cursor.weekday != DateTime.saturday &&
            cursor.weekday != DateTime.sunday) {
          counted++;
        }
      }

      final result = engine.accrue(
        principalBrl: 10000.0,
        contributionDate: start,
        curve: curve,
        asOfDate: cursor,
        sparklinePoints: 12,
      );

      expect(result.businessDays, 252);
      expect(result.accruedBalanceBrl, closeTo(11129.25, 0.01));
      expect(result.profitBrl, closeTo(1129.25, 0.01));
      expect(result.returnPct, closeTo(11.29, 0.01));
      expect(result.sparkline.length, 12);
      expect(result.sparkline.first, closeTo(10000.0, 0.01));
      expect(result.sparkline.last, closeTo(11129.25, 0.01));
    });

    test('computes effective rates for prefixado, pct_cdi, and cdi_plus', () {
      expect(
        engine.effectiveAnnualRateDecimal(
          const YieldCurveConfig(
            curveType: YieldCurveType.prefixado,
            rateValue: 12.0,
            cdiReferencePct: 11.25,
            ipcaReferencePct: 4.5,
          ),
        ),
        closeTo(0.12, 0.000001),
      );

      expect(
        engine.effectiveAnnualRateDecimal(
          const YieldCurveConfig(
            curveType: YieldCurveType.pctCdi,
            rateValue: 110.0,
            cdiReferencePct: 10.0,
            ipcaReferencePct: 4.5,
          ),
        ),
        closeTo(0.11, 0.000001),
      );

      expect(
        engine.effectiveAnnualRateDecimal(
          const YieldCurveConfig(
            curveType: YieldCurveType.cdiPlus,
            rateValue: 2.0,
            cdiReferencePct: 10.0,
            ipcaReferencePct: 4.5,
          ),
        ),
        closeTo(0.122, 0.000001),
      );
    });
  });
}
