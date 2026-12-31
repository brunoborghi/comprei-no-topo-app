import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/asset_display_profile_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';

/// Carteira fictícia para a bancada, de qualquer tamanho. Uma posição fica sem
/// preço, uma sem rendimento e uma é de renda fixa.
const _names = [
  ('ITUB4', 'Itaú Unibanco', AssetClass.acoesBr),
  ('HGLG11', 'Pátria Logística', AssetClass.fiis),
  ('WEGE3', 'WEG', AssetClass.acoesBr),
  ('TAEE11', 'Taesa', AssetClass.acoesBr),
  ('KNRI11', 'Kinea Renda Imobiliária', AssetClass.fiis),
  ('CDB BANCO 2029', 'CDB 110% do CDI', AssetClass.rendaFixa),
  ('PETR4', 'Petrobras', AssetClass.acoesBr),
  ('XPML11', 'XP Malls', AssetClass.fiis),
  ('EGIE3', 'Engie Brasil', AssetClass.acoesBr),
  ('BBAS3', 'Banco do Brasil', AssetClass.acoesBr),
  ('VALE3', 'Vale', AssetClass.acoesBr),
  ('MXRF11', 'Maxi Renda', AssetClass.fiis),
];

final _now = DateTime.utc(2026, 12, 28, 18);

/// Com [estimated], a volatilidade de quem tem preço usa meses estimados.
PortfolioState benchState([int count = 12, bool estimated = false]) {
  final assets = <PortfolioAssetEntity>[];
  final quotes = <String, LiveQuoteEntity>{};
  final instruments = <ReturnSeries>[];
  final risk = <RiskRow>[];
  for (var i = 0; i < count; i++) {
    final (code, name, kind) = _names[i % _names.length];
    final ticker = i < _names.length ? code : '$code-$i';
    final fixed = kind == AssetClass.rendaFixa;
    final units = 40.0 + (i * 37) % 900;
    final price = fixed ? 1.12 : 9 + (i * 53) % 140 + .37;
    final cost = price * (1 - math.sin(i * 1.7) * .28);
    final gap = i == 9;
    assets.add(
      PortfolioAssetEntity(
        id: ticker,
        ownerId: 'uid',
        ticker: ticker,
        name: name,
        assetClass: kind,
        sector: 'Teste',
        currency: CurrencyCode.brl,
        quantity: fixed ? 9000 : units,
        avgPrice: cost,
        currentPrice: price,
        fxRate: 1,
        balanceBrl: gap ? 0 : price * (fixed ? 9000 : units),
        investedBrl: cost * (fixed ? 9000 : units),
        weightPct: 100 / count * (1 + math.sin(i.toDouble()) * .8),
        dailyChangePct: fixed || gap ? null : math.sin(i * 2.3) * 2.4,
        variationPct: (price / cost - 1) * 100,
        profitabilityPct: gap ? null : (price / cost - 1) * 100 + 3.4,
        totalDividendsBrl: kind == AssetClass.fiis ? 1480.0 + i : 310.0 + i,
        dy12m: fixed || i == 2 ? null : 4 + (i * 1.7) % 9,
        yoc12m: fixed || i == 2 ? null : 5 + (i * 1.9) % 9,
        displayProfile: AssetDisplayProfileEntity.fallbackForAssetClass(kind),
        pricing: gap
            ? const {
                'reason': 'missing_price',
                'valueBrl': null,
                'costBrl': 100,
              }
            : null,
        createdAt: _now,
        updatedAt: _now,
      ),
    );
    if (!fixed && !gap) {
      quotes[ticker] = LiveQuoteEntity(
        ticker: ticker,
        price: price,
        changePct: math.sin(i * 2.3) * 2.4,
        currency: 'BRL',
        source: 'brapi',
        updatedAt: _now,
        sparkline: [
          for (var d = 4; d >= 0; d--) price * (1 - math.sin(i + d) * .03),
        ],
      );
    }
    instruments.add(
      ReturnSeries(
        scope: 'instrument',
        key: ticker,
        points: [
          for (var m = 1; m <= 12; m++)
            ReturnPoint(
              returnPct: math.sin(i + m) * 4,
              input: ReturnInput(
                month: '2026-${'$m'.padLeft(2, '0')}',
                balance: price * units * (1 + math.sin(i + m * .6) * .18),
                capital: cost * units,
                cdiPct: 1.02,
              ),
            ),
        ],
      ),
    );
    risk.add(
      RiskRow(
        scope: 'instrument',
        key: ticker,
        volatility: RiskMetric(
          value: fixed ? null : 14 + (i * 3.1) % 22,
          n: 16,
          estimate: estimated && !fixed ? 'estimated_months' : null,
          estimatedN: estimated && !fixed ? 5 : null,
        ),
        beta: const RiskMetric(value: .8, n: 16),
        sharpe: const RiskMetric(value: null, n: 8),
      ),
    );
  }
  return PortfolioState(
    ownerId: 'uid',
    isAuthenticated: true,
    status: PortfolioLoadStatus.ready,
    liveQuotes: quotes,
    lastQuotesUpdatedAt: _now,
    quotesSettled: true,
    snapshot: PortfolioSnapshot(
      assets: assets,
      returnReport: ReturnReport(
        through: '2026-12-28',
        instruments: instruments,
        management: const ManagementReport.empty(),
        legacy: false,
        risk: RiskReport(rows: risk),
      ),
    ),
  );
}
