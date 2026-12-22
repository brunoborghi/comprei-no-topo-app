import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/magic_number_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/tax_calculator_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/fire_simulator_cubit.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FireProjectionService (explore-fire-and-tax spec)', () {
    const service = FireProjectionService();

    test('computes exact FIRE number and orders scenarios (opt < base < cons)', () {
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
    });

    test('FireSimulatorCubit recalculates instantaneously on slider update', () {
      final cubit = FireSimulatorCubit(service);
      addTearDown(cubit.close);

      cubit.update(targetMonthlyIncomeBrl: 10000.0, swrPct: 4.0);
      expect(cubit.state.projection.fireNumberBrl, closeTo(3000000.0, 0.01));
    });
  });

  group('TaxCalculatorService (explore-fire-and-tax spec)', () {
    const taxService = TaxCalculatorService();
    final now = DateTime.utc(2026, 12, 18);

    final assets = [
      PortfolioAssetEntity(
        id: 'a1',
        ownerId: 'u',
        ticker: 'ITUB4',
        name: 'Itaú',
        assetClass: AssetClass.acoesBr,
        sector: 'Bancos',
        currency: CurrencyCode.brl,
        quantity: 1000,
        avgPrice: 30.0,
        currentPrice: 36.0,
        fxRate: 1.0,
        balanceBrl: 36000.0,
        investedBrl: 30000.0,
        createdAt: now,
        updatedAt: now,
      ),
      PortfolioAssetEntity(
        id: 'a2',
        ownerId: 'u',
        ticker: 'HGLG11',
        name: 'CSHG Logística',
        assetClass: AssetClass.fiis,
        sector: 'Logística',
        currency: CurrencyCode.brl,
        quantity: 100,
        avgPrice: 150.0,
        currentPrice: 170.0,
        fxRate: 1.0,
        balanceBrl: 17000.0,
        investedBrl: 15000.0,
        createdAt: now,
        updatedAt: now,
      ),
    ];

    test('applies R\$ 20k exemption for Ações BR (DARF = 0.00 Isento)', () {
      final report = taxService.compute(
        assets: assets,
        transactions: [
          PortfolioTransactionEntity(
            id: 'tx_sale_exempt',
            ownerId: 'u',
            date: '2026-05-10',
            group: TransactionGroup.negociacao,
            type: TransactionType.venda,
            ticker: 'ITUB4',
            assetClass: AssetClass.acoesBr,
            quantity: 500,
            unitPrice: 36.0,
            totalBrl: 18000.0, // <= R$ 20.000
            feesBrl: 0.0,
            status: 'Confirmado',
            notes: 'Venda isenta',
            createdAt: now,
            updatedAt: now,
          ),
        ],
      );

      expect(report.monthlyRows.length, 1);
      expect(report.monthlyRows.first.statusLabel, 'Isento');
      expect(report.monthlyRows.first.darfDueBrl, closeTo(0.0, 0.01));
      expect(report.totalDarfYearBrl, closeTo(0.0, 0.01));
    });

    test('applies 15% on Ações BR > 20k with loss compensation and 20% on FIIs', () {
      final report = taxService.compute(
        assets: assets,
        transactions: [
          // Month 1: Loss of R$ 1.000 on Ações BR (sold 200 @ 25 vs avg 30)
          PortfolioTransactionEntity(
            id: 'tx_loss',
            ownerId: 'u',
            date: '2026-03-10',
            group: TransactionGroup.negociacao,
            type: TransactionType.venda,
            ticker: 'ITUB4',
            assetClass: AssetClass.acoesBr,
            quantity: 200,
            unitPrice: 25.0,
            totalBrl: 5000.0,
            feesBrl: 0.0,
            status: 'Confirmado',
            notes: 'Prejuízo',
            createdAt: now,
            updatedAt: now,
          ),
          // Month 2: Profit of R$ 4.000 on Ações BR > 20k (sold 700 @ 35.714 = 25.000 vs cost 21.000)
          PortfolioTransactionEntity(
            id: 'tx_gain_br',
            ownerId: 'u',
            date: '2026-04-10',
            group: TransactionGroup.negociacao,
            type: TransactionType.venda,
            ticker: 'ITUB4',
            assetClass: AssetClass.acoesBr,
            quantity: 700,
            unitPrice: 25000.0 / 700.0,
            totalBrl: 25000.0,
            feesBrl: 0.0,
            status: 'Confirmado',
            notes: 'Venda tributável',
            createdAt: now,
            updatedAt: now,
          ),
          // Month 2: FIIs profit of R$ 1.000 (sold 50 @ 170 = 8.500 vs cost 7.500) -> 20% = R$ 200
          PortfolioTransactionEntity(
            id: 'tx_gain_fii',
            ownerId: 'u',
            date: '2026-04-15',
            group: TransactionGroup.negociacao,
            type: TransactionType.venda,
            ticker: 'HGLG11',
            assetClass: AssetClass.fiis,
            quantity: 50,
            unitPrice: 170.0,
            totalBrl: 8500.0,
            feesBrl: 0.0,
            status: 'Confirmado',
            notes: 'Venda FII',
            createdAt: now,
            updatedAt: now,
          ),
        ],
      );

      final brRow = report.monthlyRows.firstWhere(
        (r) => r.monthKey == '2026-04' && r.assetClass == AssetClass.acoesBr,
      );
      // Profit 4000 - 1000 compensated = 3000 * 15% = 450.00
      expect(brRow.compensatedLossBrl, closeTo(1000.0, 0.01));
      expect(brRow.darfDueBrl, closeTo(450.0, 0.01));

      final fiiRow = report.monthlyRows.firstWhere(
        (r) => r.monthKey == '2026-04' && r.assetClass == AssetClass.fiis,
      );
      expect(fiiRow.darfDueBrl, closeTo(200.0, 0.01));
      expect(report.totalDarfYearBrl, closeTo(650.0, 0.01));
      expect(report.bensEDireitos.length, 2);
    });

    test('ano 2025 não mistura vendas de 2026', () {
      final report2025 = taxService.compute(
        assets: assets,
        year: 2025,
        transactions: [
          PortfolioTransactionEntity(
            id: 'tx_2025',
            ownerId: 'u',
            date: '2025-06-10',
            group: TransactionGroup.negociacao,
            type: TransactionType.venda,
            ticker: 'ITUB4',
            assetClass: AssetClass.acoesBr,
            quantity: 100,
            unitPrice: 40.0,
            totalBrl: 4000.0,
            feesBrl: 0.0,
            status: 'Confirmado',
            notes: 'Venda 2025',
            createdAt: now,
            updatedAt: now,
          ),
          PortfolioTransactionEntity(
            id: 'tx_2026',
            ownerId: 'u',
            date: '2026-06-10',
            group: TransactionGroup.negociacao,
            type: TransactionType.venda,
            ticker: 'ITUB4',
            assetClass: AssetClass.acoesBr,
            quantity: 700,
            unitPrice: 25000.0 / 700.0,
            totalBrl: 25000.0,
            feesBrl: 0.0,
            status: 'Confirmado',
            notes: 'Venda 2026',
            createdAt: now,
            updatedAt: now,
          ),
        ],
      );

      expect(report2025.monthlyRows, isNotEmpty);
      expect(
        report2025.monthlyRows.every((r) => r.monthKey.startsWith('2025')),
        isTrue,
      );
      expect(
        report2025.monthlyRows.any((r) => r.monthKey.startsWith('2026')),
        isFalse,
      );
    });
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
      expect(magic.magicUnits(fii, const []), greaterThan(0));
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
