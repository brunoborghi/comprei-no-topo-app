import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_lens_data.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/overview_lens_fixture.dart';

void main() {
  OverviewLensData data(PortfolioSnapshot snapshot) => OverviewLensData.of(
    snapshot,
    const PortfolioValuationService().computeSummary(snapshot),
  );

  test('os meses levam o CDI, e o mês em andamento fica aberto', () {
    final months = data(overviewLensSnapshot()).months!;
    expect(months.length, 24);
    expect((months.first.year, months.first.month), (2025, 1));
    expect(months.first.cdiPct, .9);
    expect(months.first.open, isFalse);
    // O relatório vai até 28/12/2026.
    expect(months.last.open, isTrue);
  });

  test('um mês indisponível fica sem retorno', () {
    final months = data(overviewLensSnapshot(blocked: '2026-03')).months!;
    expect(months.singleWhere((m) => m.year == 2026 && m.month == 3).pct, null);
  });

  test('sem a série mensal não há tabela', () {
    expect(data(const PortfolioSnapshot()).months, isNull);
    expect(data(const PortfolioSnapshot()).risk, isNull);
  });

  test('risco e retorno usam os mesmos 12 meses fechados', () {
    final risk = data(overviewLensSnapshot()).risk!;
    final stocks = risk.classes.firstWhere(
      (p) => p.label == AssetClass.acoesBr.label,
    );
    expect(stocks.volatilityPct, 18);
    expect(stocks.months, 23);
    // 1% ao mês, de dezembro de 2025 a novembro de 2026.
    expect(stocks.returnPct, closeTo(12.68, .01));
    expect(risk.portfolio.volatilityPct, 11);
    expect(risk.portfolio.returnPct, isNotNull);
  });

  test('classe com menos de 12 meses fica sem retorno e diz quantos tem', () {
    final risk = data(overviewLensSnapshot()).risk!;
    final crypto = risk.classes.firstWhere(
      (p) => p.label == AssetClass.cripto.label,
    );
    expect(crypto.returnPct, isNull);
    expect(crypto.months, 5);
  });

  test('a contribuição por classe soma o mesmo resultado da faixa', () {
    final snapshot = overviewLensSnapshot();
    final summary = const PortfolioValuationService().computeSummary(snapshot);
    final parts = data(snapshot).contribution;
    expect(
      parts.fold(0.0, (sum, p) => sum + p.resultBrl!),
      closeTo(summary.totalProfitBrl, .001),
    );
    expect(parts.map((p) => p.label).toSet().length, parts.length);
  });

  test('sem preço entra nula e sem custo fica fora', () {
    PortfolioAssetEntity asset(String name, double? price, double? cost) =>
        PortfolioAssetEntity(
          id: name,
          ownerId: 'uid',
          ticker: name,
          name: name,
          assetClass: AssetClass.acoesBr,
          sector: '',
          currency: CurrencyCode.brl,
          quantity: 1,
          avgPrice: cost ?? 0,
          currentPrice: price ?? 0,
          fxRate: 1,
          balanceBrl: price ?? 0,
          investedBrl: cost ?? 0,
          pricing: {'valueBrl': price, 'costBrl': cost},
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
        );
    final parts = data(
      PortfolioSnapshot(
        assets: [
          asset('A', 110, 100),
          asset('B', null, 100),
          asset('C', 50, null),
        ],
      ),
    ).contribution;
    expect(parts.map((p) => (p.label, p.resultBrl)), [
      (AssetClass.acoesBr.label, 10),
      ('B', null),
    ]);
  });

  test('sem oscilação observada vale a estimativa, como em Saúde e risco', () {
    final observed = overviewLensSnapshot();
    final report = observed.returnReport!;
    final result = data(
      observed.copyWith(
        returnReport: ReturnReport(
          through: report.through,
          management: report.management,
          legacy: false,
        ),
      ),
    ).volatility;
    expect(result.pct, isNotNull);
    expect(result.caption, startsWith('Estimado'));
    expect(ManagementReport.monthIndex('2026-12'), isNotNull);
  });
}
