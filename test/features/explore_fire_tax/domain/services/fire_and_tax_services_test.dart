import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/magic_number_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/fire_simulator_cubit.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FireProjectionService (explore-fire-and-tax spec)', () {
    const service = FireProjectionService();

    test(
      'computes exact FIRE number and orders scenarios (opt < base < cons)',
      () {
        final result = service.project(
          currentBalanceBrl: 200000.0,
          monthlyContributionBrl: 5000.0,
          targetMonthlyIncomeBrl: 8000.0,
          expectedRealReturnPct: 6.0,
          swrPct: 4.0,
        );

        // (8000 * 12) / 0.04 = 2.400.000,00
        expect(result.fireNumberBrl, closeTo(2400000.0, 0.01));
        expect(result.yearsToFireOptimistic, isNotNull);
        expect(result.yearsToFireBase, isNotNull);
        expect(result.yearsToFireConservative, isNotNull);
        expect(
          result.yearsToFireOptimistic!,
          lessThan(result.yearsToFireBase!),
        );
        expect(
          result.yearsToFireBase!,
          lessThan(result.yearsToFireConservative!),
        );
      },
    );

    test(
      'FireSimulatorCubit recalculates instantaneously on slider update',
      () {
        final cubit = FireSimulatorCubit(service);
        addTearDown(cubit.close);

        cubit.update(targetMonthlyIncomeBrl: 10000.0, swrPct: 4.0);
        expect(cubit.state.projection.fireNumberBrl, closeTo(3000000.0, 0.01));
      },
    );
  });

  test('resumo do prazo: aportes, rendimento, renda e cenários', () {
    const service = FireProjectionService();
    final result = service.project(
      currentBalanceBrl: 100000,
      monthlyContributionBrl: 1000,
      targetMonthlyIncomeBrl: 5000,
      expectedRealReturnPct: 6,
      swrPct: 4,
      horizonYears: 10,
    );
    final summary = service.summarize(
      result,
      currentBalanceBrl: 100000,
      monthlyContributionBrl: 1000,
      expectedRealReturnPct: 6,
      swrPct: 4,
    );
    final end = result.trajectory.last.baseBrl;
    expect(summary.investedBrl, 120000);
    expect(summary.yieldBrl, end - 220000);
    expect(summary.finalMonthlyIncomeBrl, closeTo(end * .04 / 12, 1e-9));
    expect(summary.conservativeRatePct, 4);
    expect(summary.optimisticRatePct, 8);
  });

  group('MagicNumberService', () {
    const magic = MagicNumberService();
    final now = DateTime.utc(2026, 12, 18);

    test('FII com histórico e DY nulo permanece elegível', () {
      final fii = PortfolioAssetEntity(
        id: 'fii',
        ownerId: 'u',
        ticker: 'HGLG11',
        name: 'CSHG Logística',
        assetClass: AssetClass.fiis,
        sector: 'Logística',
        currency: CurrencyCode.brl,
        quantity: 100,
        avgPrice: 150,
        currentPrice: 160,
        fxRate: 1,
        balanceBrl: 16000,
        investedBrl: 15000,
        totalDividendsBrl: 1200,
        createdAt: now,
        updatedAt: now,
      );

      expect(magic.isEligible(fii, const []), isTrue);
      expect(magic.magicUnits(fii, const []), 0);
    });

    test('posições: faltam cotas, alcançado, sem DY e fora da lista', () {
      PortfolioAssetEntity asset(
        String ticker,
        double quantity, {
        double? dy,
        double? received,
      }) => PortfolioAssetEntity(
        id: ticker,
        ownerId: 'u',
        ticker: ticker,
        name: ticker,
        assetClass: AssetClass.acoesBr,
        sector: 'Exemplo',
        currency: CurrencyCode.brl,
        quantity: quantity,
        avgPrice: 10,
        currentPrice: 10,
        fxRate: 1,
        balanceBrl: quantity * 10,
        investedBrl: quantity * 10,
        dy12m: dy,
        totalDividendsBrl: received,
        createdAt: now,
        updatedAt: now,
      );
      final positions = magic.positions([
        asset('FALTA3', 30, dy: 12),
        asset('CHEGA3', 100, dy: 12),
        asset('SEMDY3', 5, received: 10),
        asset('FORA3', 5),
      ], const []);
      expect(
        [
          for (final p in positions)
            (p.asset.ticker, p.units, p.missingUnits, p.known, p.reached),
        ],
        [
          ('FALTA3', 100, 70, true, false),
          ('CHEGA3', 100, 0, true, true),
          ('SEMDY3', 0, 0, false, false),
        ],
      );
      expect(positions.first.progress, .3);
      expect(positions.first.yearlyIncomeBrl, closeTo(36, 1e-9));
      expect(positions.last.yearlyIncomeBrl, 0);
    });

    test('sem DY e sem histórico fica de fora', () {
      final stock = PortfolioAssetEntity(
        id: 'stk',
        ownerId: 'u',
        ticker: 'VALE3',
        name: 'Vale',
        assetClass: AssetClass.acoesBr,
        sector: 'Mineração',
        currency: CurrencyCode.brl,
        quantity: 10,
        avgPrice: 60,
        currentPrice: 62,
        fxRate: 1,
        balanceBrl: 620,
        investedBrl: 600,
        createdAt: now,
        updatedAt: now,
      );

      expect(magic.isEligible(stock, const []), isFalse);
      expect(magic.magicUnits(stock, const []), 0);
    });
  });
}
