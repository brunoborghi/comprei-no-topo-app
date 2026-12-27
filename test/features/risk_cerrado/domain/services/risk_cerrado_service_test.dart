import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = RiskCerradoService();
  final now = DateTime.utc(2026, 12, 18);

  PortfolioAssetEntity makeAsset(
    String ticker,
    AssetClass cls,
    double balance,
    double invested,
  ) {
    return PortfolioAssetEntity(
      id: 'asset_$ticker',
      ownerId: 'u',
      ticker: ticker,
      name: ticker,
      assetClass: cls,
      sector: 'Geral',
      currency: CurrencyCode.brl,
      quantity: 100,
      avgPrice: invested / 100,
      currentPrice: balance / 100,
      fxRate: 1.0,
      balanceBrl: balance,
      investedBrl: invested,
      createdAt: now,
      updatedAt: now,
    );
  }

  test('Choque de mercado e juros atingem apenas o bloco indicado', () {
    final rows = service.computeCerradoContribution(
      assets: [
        makeAsset('ITUB4', AssetClass.acoesBr, 600, 600),
        makeAsset('LFT', AssetClass.tesouro, 400, 400),
      ],
      cerradoNotes: const {},
      newContributionBrl: 0,
    );
    final market = RiskCerradoService.simulate(
      rows: rows,
      total: 1000,
      equityShock: -.2,
    );
    expect(market.exposed, 600);
    expect(market.projected, 880);
    final rates = RiskCerradoService.simulate(
      rows: rows,
      total: 1000,
      equityShock: 0,
      duration: 3,
    );
    expect(rates.exposed, 400);
    expect(rates.impact, -24);
    expect(rates.projected, 976);
  });
  test('não preenche pares sem amostra e separa cobertura de hipótese', () {
    final service = RiskCerradoService();
    final summary = service.compute(
      assets: [],
      cerradoNotes: {},
      report: decodeRiskReport({
        'portfolio': {
          'volatility': {'value': 0, 'n': 12},
          'beta': {'reason': 'constant_benchmark', 'n': 12},
        },
        'pairs': [
          {
            'scope': 'class',
            'left': 'FIIs',
            'right': 'Ações BR',
            'correlation': {'n': 11, 'value': null},
          },
        ],
      }),
    );
    expect(summary.weightedVolatilityPct, 0);
    expect(summary.caption('beta'), contains('sem variância'));
    expect(summary.correlationMatrix[0][1], isNull);
    expect(summary.pair(1, 0)?.n, 11);
    final result = RiskCerradoService.simulate(
      rows: [
        const CerradoAssetAllocation(
          ticker: 'T',
          name: 'T',
          assetClass: AssetClass.tesouro,
          score: 5,
          currentBalanceBrl: 1000,
          currentWeightPct: 100,
          idealWeightPct: 100,
          gapPp: 0,
          suggestedContributionBrl: 0,
        ),
      ],
      total: 1000,
      equityShock: 0,
      duration: 2,
      rates: [
        const RateExposure(balance: 600, impact200Bp: -36),
        const RateExposure(balance: 400),
      ],
    );
    expect(result.covered, 600);
    expect(result.impact, -52);
  });
  test('Rateio preserva centavos e não gera compras negativas', () {
    final rows = service.computeCerradoContribution(
      assets: [
        for (final ticker in ['A', 'B', 'C'])
          makeAsset(ticker, AssetClass.acoesBr, 100, 100),
      ],
      cerradoNotes: const {},
      newContributionBrl: 1000.01,
    );
    expect(
      rows.fold<int>(
        0,
        (a, b) => a + (b.suggestedContributionBrl * 100).round(),
      ),
      100001,
    );
    expect(rows.every((r) => r.suggestedContributionBrl >= 0), true);
  });
  group('RiskCerradoService (risk-and-cerrado spec)', () {
    test(
      'does not invent volatility, beta, or Sharpe without a price series',
      () {
        final assets = [
          makeAsset('ITUB4', AssetClass.acoesBr, 60000, 50000),
          makeAsset('LFT', AssetClass.tesouro, 40000, 38000),
        ];

        final summary = service.compute(
          assets: assets,
          cerradoNotes: const {'ITUB4': 8, 'LFT': 6},
        );

        expect(summary.weightedVolatilityPct, isNull);
        expect(summary.weightedBeta, isNull);
        expect(summary.estimatedSharpe, isNull);
        expect(summary.hhi, closeTo(5200, 0.001));
        expect(summary.correlationMatrix.length, AssetClass.values.length);
      },
    );

    test('ignora sparkline sem datas e Selic pontual', () {
      final stock = makeAsset(
        'ITUB4',
        AssetClass.acoesBr,
        60000,
        50000,
      ).copyWith(sparkline: const [30, 31, 29.5, 32, 31.2, 33]);
      final treasury = makeAsset(
        'LFT',
        AssetClass.tesouro,
        40000,
        38000,
      ).copyWith(sparkline: const [100, 100.1, 100.2, 100.15, 100.3, 100.4]);

      final summary = service.compute(
        assets: [stock, treasury],
        cerradoNotes: const {'ITUB4': 8, 'LFT': 6},
      );

      expect(summary.weightedVolatilityPct, isNull);
      expect(summary.weightedVolatilityPct, isNot(closeTo(15.0, 0.01)));
      expect(summary.estimatedSharpe, isNull);
      expect(
        service
            .compute(
              assets: [stock, treasury],
              cerradoNotes: const {},
              selicRefPct: 12,
            )
            .estimatedSharpe,
        isNull,
      );
      expect(summary.weightedBeta, isNull);
    });

    test('Diagrama do Cerrado allocates R\$ 5.000 to underweight assets without negative buys', () {
      final assets = [
        makeAsset('ITUB4', AssetClass.acoesBr, 8000, 7000), // 80% current
        makeAsset('WEGE3', AssetClass.acoesBr, 2000, 1800), // 20% current
      ];

      // Equal conviction (5 and 5 -> ideal 50% / 50%): WEGE3 is heavily underweight (-30 p.p.)
      final allocations = service.computeCerradoContribution(
        assets: assets,
        cerradoNotes: const {'ITUB4': 5, 'WEGE3': 5},
        newContributionBrl: 5000.0,
      );

      final wege = allocations.firstWhere((a) => a.ticker == 'WEGE3');
      final itub = allocations.firstWhere((a) => a.ticker == 'ITUB4');

      expect(allocations.first.ticker, 'WEGE3'); // largest negative gap first
      expect(wege.suggestedContributionBrl, closeTo(5000.0, 0.01));
      expect(itub.suggestedContributionBrl, closeTo(0.0, 0.01));
      expect(allocations.every((a) => a.suggestedContributionBrl >= 0), isTrue);
    });
  });
}
