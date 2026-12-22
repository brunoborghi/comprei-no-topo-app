import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:equatable/equatable.dart';

final class MonthlyTaxSummary extends Equatable {
  const MonthlyTaxSummary({
    required this.monthKey,
    required this.assetClass,
    required this.grossSalesBrl,
    required this.realizedProfitBrl,
    required this.compensatedLossBrl,
    required this.taxableBaseBrl,
    required this.taxRatePct,
    required this.darfDueBrl,
    required this.statusLabel,
  });

  /// `YYYY-MM`
  final String monthKey;
  final AssetClass assetClass;
  final double grossSalesBrl;
  final double realizedProfitBrl;
  final double compensatedLossBrl;
  final double taxableBaseBrl;
  final double taxRatePct;
  final double darfDueBrl;

  /// `'Isento'`, `'DARF a pagar'`, `'Prejuízo acumulado'`, `'Compensado'`
  final String statusLabel;

  @override
  List<Object?> get props => [
        monthKey,
        assetClass,
        grossSalesBrl,
        realizedProfitBrl,
        compensatedLossBrl,
        taxableBaseBrl,
        taxRatePct,
        darfDueBrl,
        statusLabel,
      ];
}

final class BensEDireitosEntry extends Equatable {
  const BensEDireitosEntry({
    required this.ticker,
    required this.name,
    required this.assetClass,
    required this.quantity,
    required this.avgPrice,
    required this.totalCostBrl,
  });

  final String ticker;
  final String name;
  final AssetClass assetClass;
  final double quantity;
  final double avgPrice;
  final double totalCostBrl;

  @override
  List<Object?> get props => [
        ticker,
        name,
        assetClass,
        quantity,
        avgPrice,
        totalCostBrl,
      ];
}

final class TaxReportResult extends Equatable {
  const TaxReportResult({
    required this.monthlyRows,
    required this.totalDarfYearBrl,
    required this.accumulatedLossByClass,
    required this.bensEDireitos,
  });

  final List<MonthlyTaxSummary> monthlyRows;
  final double totalDarfYearBrl;
  final Map<AssetClass, double> accumulatedLossByClass;
  final List<BensEDireitosEntry> bensEDireitos;

  @override
  List<Object?> get props => [
        monthlyRows,
        totalDarfYearBrl,
        accumulatedLossByClass,
        bensEDireitos,
      ];
}

/// Pure Dart Brazilian Tax & DARF Calculator per
/// `openspec/specs/explore-fire-and-tax/spec.md`.
///
/// Rules implemented:
/// - `Ações BR` swing trade: monthly gross sales <= R$ 20.000,00 -> `Isento` (DARF R$ 0,00).
/// - `Ações BR` swing trade (> R$ 20k): 15% over taxable profit after loss compensation.
/// - `FIIs`: 20% over taxable profit after loss compensation (no R$ 20k exemption).
/// - `Stocks EUA`: 15% over realized gain after loss compensation.
final class TaxCalculatorService {
  const TaxCalculatorService();

  static const double brStocksExemptionLimitBrl = 20000.0;

  TaxReportResult compute({
    required List<PortfolioAssetEntity> assets,
    required List<PortfolioTransactionEntity> transactions,
    Map<String, double> costBasisOverrideByTicker = const {},
    int? year,
  }) {
    final scopedTransactions = year == null
        ? transactions
        : transactions
            .where((tx) => tx.date.startsWith('$year'))
            .toList(growable: false);
    final avgPriceByTicker = <String, double>{
      for (final a in assets) a.ticker.toUpperCase(): a.avgPrice * a.fxRate,
      ...costBasisOverrideByTicker.map(
        (k, v) => MapEntry(k.toUpperCase(), v),
      ),
    };

    // Group sales chronologically by (YYYY-MM, AssetClass)
    final sales = scopedTransactions
        .where((tx) => tx.type == TransactionType.venda)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    final bucketOrder = <String>[];
    final bucketGrossSales = <String, double>{};
    final bucketProfit = <String, double>{};
    final bucketClass = <String, AssetClass>{};
    final bucketMonth = <String, String>{};

    for (final tx in sales) {
      final monthKey = tx.date.length >= 7 ? tx.date.substring(0, 7) : tx.date;
      final key = '${monthKey}_${tx.assetClass.label}';
      if (!bucketGrossSales.containsKey(key)) {
        bucketOrder.add(key);
        bucketGrossSales[key] = 0.0;
        bucketProfit[key] = 0.0;
        bucketClass[key] = tx.assetClass;
        bucketMonth[key] = monthKey;
      }

      final gross = tx.totalBrl;
      final qty = tx.quantity ?? 0.0;
      final tickerKey = (tx.ticker ?? '').toUpperCase();
      final avgCostBrl = avgPriceByTicker[tickerKey] ?? (tx.unitPrice ?? 0.0);
      final costBasis = qty > 0 ? qty * avgCostBrl : gross;
      final realizedProfit = (gross - tx.feesBrl) - costBasis;

      bucketGrossSales[key] = bucketGrossSales[key]! + gross;
      bucketProfit[key] = bucketProfit[key]! + realizedProfit;
    }

    final lossPool = <AssetClass, double>{};
    final rows = <MonthlyTaxSummary>[];
    var totalDarf = 0.0;

    for (final key in bucketOrder) {
      final assetClass = bucketClass[key]!;
      final monthKey = bucketMonth[key]!;
      final grossSales = bucketGrossSales[key]!;
      final profit = bucketProfit[key]!;
      final ratePct = _taxRatePct(assetClass);

      if (profit < 0) {
        lossPool[assetClass] = (lossPool[assetClass] ?? 0.0) + (-profit);
        rows.add(
          MonthlyTaxSummary(
            monthKey: monthKey,
            assetClass: assetClass,
            grossSalesBrl: grossSales,
            realizedProfitBrl: profit,
            compensatedLossBrl: 0.0,
            taxableBaseBrl: 0.0,
            taxRatePct: ratePct,
            darfDueBrl: 0.0,
            statusLabel: 'Prejuízo acumulado',
          ),
        );
        continue;
      }

      // Brazilian stocks <= R$ 20.000/month swing-trade exemption
      if (assetClass == AssetClass.acoesBr &&
          grossSales <= brStocksExemptionLimitBrl) {
        rows.add(
          MonthlyTaxSummary(
            monthKey: monthKey,
            assetClass: assetClass,
            grossSalesBrl: grossSales,
            realizedProfitBrl: profit,
            compensatedLossBrl: 0.0,
            taxableBaseBrl: 0.0,
            taxRatePct: 0.0,
            darfDueBrl: 0.0,
            statusLabel: 'Isento',
          ),
        );
        continue;
      }

      final availableLoss = lossPool[assetClass] ?? 0.0;
      final compensated = availableLoss >= profit ? profit : availableLoss;
      lossPool[assetClass] = availableLoss - compensated;

      final taxableBase = profit - compensated;
      final darf = taxableBase > 0 ? taxableBase * (ratePct / 100.0) : 0.0;
      totalDarf += darf;

      rows.add(
        MonthlyTaxSummary(
          monthKey: monthKey,
          assetClass: assetClass,
          grossSalesBrl: grossSales,
          realizedProfitBrl: profit,
          compensatedLossBrl: compensated,
          taxableBaseBrl: taxableBase,
          taxRatePct: ratePct,
          darfDueBrl: darf,
          statusLabel: darf > 0 ? 'DARF a pagar' : 'Compensado',
        ),
      );
    }

    final bens = year == null
        ? (assets
            .map(
              (a) => BensEDireitosEntry(
                ticker: a.ticker,
                name: a.name,
                assetClass: a.assetClass,
                quantity: a.quantity,
                avgPrice: a.avgPrice,
                totalCostBrl: a.investedBrl,
              ),
            )
            .toList()
          ..sort((a, b) => b.totalCostBrl.compareTo(a.totalCostBrl)))
        : _bensForYear(assets, transactions, year);

    return TaxReportResult(
      monthlyRows: rows.reversed.toList(growable: false),
      totalDarfYearBrl: totalDarf,
      accumulatedLossByClass: lossPool,
      bensEDireitos: bens,
    );
  }

  List<BensEDireitosEntry> _bensForYear(
    List<PortfolioAssetEntity> assets,
    List<PortfolioTransactionEntity> transactions,
    int year,
  ) {
    final cutoff = '$year-12-31';
    final qty = <String, double>{};
    final cost = <String, double>{};
    final meta = <String, PortfolioAssetEntity>{
      for (final a in assets) a.ticker.toUpperCase(): a,
    };
    final ordered = [...transactions]..sort((a, b) => a.date.compareTo(b.date));
    for (final tx in ordered) {
      if (tx.date.compareTo(cutoff) > 0) continue;
      final ticker = (tx.ticker ?? '').toUpperCase();
      if (ticker.isEmpty) continue;
      final q = tx.quantity ?? 0;
      if (tx.type == TransactionType.compra || tx.type == TransactionType.aporte) {
        qty[ticker] = (qty[ticker] ?? 0) + q;
        cost[ticker] = (cost[ticker] ?? 0) + tx.totalBrl;
      } else if (tx.type == TransactionType.venda && q > 0) {
        final currentQty = qty[ticker] ?? 0;
        if (currentQty <= 0) continue;
        final ratio = (q / currentQty).clamp(0.0, 1.0);
        cost[ticker] = (cost[ticker] ?? 0) * (1 - ratio);
        qty[ticker] = currentQty - q;
      }
    }
    if (qty.values.every((v) => v <= 0) && year == DateTime.now().year) {
      return assets
          .map(
            (a) => BensEDireitosEntry(
              ticker: a.ticker,
              name: a.name,
              assetClass: a.assetClass,
              quantity: a.quantity,
              avgPrice: a.avgPrice,
              totalCostBrl: a.investedBrl,
            ),
          )
          .toList()
        ..sort((a, b) => b.totalCostBrl.compareTo(a.totalCostBrl));
    }
    return [
      for (final entry in qty.entries)
        if (entry.value > 0)
          BensEDireitosEntry(
            ticker: entry.key,
            name: meta[entry.key]?.name ?? entry.key,
            assetClass: meta[entry.key]?.assetClass ?? AssetClass.acoesBr,
            quantity: entry.value,
            avgPrice: entry.value > 0 ? (cost[entry.key] ?? 0) / entry.value : 0,
            totalCostBrl: cost[entry.key] ?? 0,
          ),
    ]..sort((a, b) => b.totalCostBrl.compareTo(a.totalCostBrl));
  }

  double _taxRatePct(AssetClass assetClass) => switch (assetClass) {
        AssetClass.fiis => 20.0,
        AssetClass.acoesBr => 15.0,
        AssetClass.bdrs => 15.0,
        AssetClass.stocksEua => 15.0,
        AssetClass.cripto => 15.0,
        AssetClass.tesouro => 15.0,
        AssetClass.rendaFixa => 15.0,
        AssetClass.previdenciaOutros => 10.0,
      };
}

class ComputeTaxReportUseCase {
  const ComputeTaxReportUseCase(this._service);

  final TaxCalculatorService _service;

  TaxReportResult call({
    required List<PortfolioAssetEntity> assets,
    required List<PortfolioTransactionEntity> transactions,
    Map<String, double> costBasisOverrideByTicker = const {},
    int? year,
  }) {
    return _service.compute(
      assets: assets,
      transactions: transactions,
      costBasisOverrideByTicker: costBasisOverrideByTicker,
      year: year,
    );
  }
}
