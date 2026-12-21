import 'dart:convert';

import 'package:comprei_no_topo_app/features/portfolio/domain/entities/asset_display_profile_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/custom_product_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

final class PortfolioImportApiResponse {
  const PortfolioImportApiResponse({
    required this.importedCount,
    required this.skippedDuplicatesCount,
    required this.consolidatedAssetsCount,
    required this.importedAt,
  });

  final int importedCount;
  final int skippedDuplicatesCount;
  final int consolidatedAssetsCount;
  final String importedAt;
}

final class PortfolioResetApiResponse {
  const PortfolioResetApiResponse({
    required this.cleared,
    required this.deletedCounts,
    required this.backupJson,
    required this.resetAt,
  });

  final bool cleared;
  final Map<String, int> deletedCounts;
  final String backupJson;
  final String resetAt;
}

abstract interface class PortfolioApiDataSource {
  Future<PortfolioSnapshot> fetchPortfolio();
  Future<void> addTransaction(PortfolioTransactionEntity transaction);
  Future<void> deleteTransaction(String transactionId);
  Future<void> updateClassTargets(Map<AssetClass, double> targets);
  Future<PortfolioImportApiResponse> importTransactions(
    List<PortfolioTransactionEntity> transactions,
  );
  Future<String> exportPortfolio({String format = 'json'});
  Future<PortfolioResetApiResponse> resetPortfolio({
    required String confirmPhrase,
  });
  Future<void> reconcilePortfolio();
  Future<void> updateAssetValuation({
    required String ticker,
    double? manualBalanceBrl,
    YieldCurveConfig? yieldCurve,
    String? name,
    bool clearManualBalance = false,
  });
}

@LazySingleton(as: PortfolioApiDataSource)
class PortfolioApiDataSourceImpl implements PortfolioApiDataSource {
  PortfolioApiDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<PortfolioSnapshot> fetchPortfolio() async {
    final res = await _dio.get<Map<String, dynamic>>('/api/v1/portfolio');
    final data = res.data ?? const <String, dynamic>{};
    return _parseSnapshot(data);
  }

  @override
  Future<void> addTransaction(PortfolioTransactionEntity tx) async {
    await _dio.post<Map<String, dynamic>>(
      '/api/v1/portfolio/transactions',
      data: _toTransactionPayload(tx),
    );
  }

  @override
  Future<void> deleteTransaction(String transactionId) async {
    await _dio.delete<Map<String, dynamic>>(
      '/api/v1/portfolio/transactions/${Uri.encodeComponent(transactionId)}',
    );
  }

  @override
  Future<void> updateClassTargets(Map<AssetClass, double> targets) async {
    await _dio.put<Map<String, dynamic>>(
      '/api/v1/portfolio/targets',
      data: {
        'classTargets': {
          for (final entry in targets.entries) entry.key.label: entry.value,
        },
      },
    );
  }

  @override
  Future<PortfolioImportApiResponse> importTransactions(
    List<PortfolioTransactionEntity> transactions,
  ) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/api/v1/portfolio/import',
      data: {
        'transactions': transactions.map(_toTransactionPayload).toList(),
      },
    );
    final data = res.data ?? const <String, dynamic>{};
    return PortfolioImportApiResponse(
      importedCount: _toInt(data['importedCount']),
      skippedDuplicatesCount: _toInt(data['skippedDuplicatesCount']),
      consolidatedAssetsCount: _toInt(data['consolidatedAssetsCount']),
      importedAt: (data['importedAt'] ?? '').toString(),
    );
  }

  @override
  Future<String> exportPortfolio({String format = 'json'}) async {
    final res = await _dio.get<String>(
      '/api/v1/portfolio/export',
      queryParameters: {'format': format},
      options: Options(responseType: ResponseType.plain),
    );
    return res.data ?? '';
  }

  @override
  Future<PortfolioResetApiResponse> resetPortfolio({
    required String confirmPhrase,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/api/v1/portfolio/reset',
      data: {'confirmPhrase': confirmPhrase},
    );
    final data = res.data ?? const <String, dynamic>{};
    final rawCounts = data['deletedCounts'];
    final counts = <String, int>{};
    if (rawCounts is Map) {
      for (final entry in rawCounts.entries) {
        counts[entry.key.toString()] = _toInt(entry.value);
      }
    }
    final backupRaw = data['backup'];
    final backupJson = backupRaw != null
        ? const JsonEncoder.withIndent('  ').convert(backupRaw)
        : '{}';

    return PortfolioResetApiResponse(
      cleared: data['cleared'] == true,
      deletedCounts: counts,
      backupJson: backupJson,
      resetAt: (data['resetAt'] ?? '').toString(),
    );
  }

  @override
  Future<void> reconcilePortfolio() async {
    await _dio.post<Map<String, dynamic>>(
      '/api/v1/portfolio/reconcile',
      options: Options(receiveTimeout: const Duration(seconds: 45)),
    );
  }

  @override
  Future<void> updateAssetValuation({
    required String ticker,
    double? manualBalanceBrl,
    YieldCurveConfig? yieldCurve,
    String? name,
    bool clearManualBalance = false,
  }) async {
    await _dio.put<Map<String, dynamic>>(
      '/api/v1/portfolio/assets/${Uri.encodeComponent(ticker.trim().toUpperCase())}/valuation',
      data: {
        'manualBalanceBrl': ?manualBalanceBrl,
        if (clearManualBalance) 'clearManualBalance': true,
        if (yieldCurve != null)
          'yieldCurve': {
            'curveType': yieldCurve.curveType.contractValue,
            'rateValue': yieldCurve.rateValue,
          },
        if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
      },
    );
  }

  Map<String, dynamic> _toTransactionPayload(PortfolioTransactionEntity tx) => {
        'date': tx.date,
        'group': tx.group.label,
        'type': tx.type.label,
        'ticker': tx.ticker,
        'assetClass': tx.assetClass.label,
        'quantity': tx.quantity,
        'unitPrice': tx.unitPrice,
        'totalBrl': tx.totalBrl,
        'feesBrl': tx.feesBrl,
        'status': tx.status,
        'notes': tx.notes,
        'currency': tx.currency.code,
        if (tx.externalId != null && tx.externalId!.isNotEmpty)
          'externalId': tx.externalId,
        if (tx.eventFactor != null) 'eventFactor': tx.eventFactor,
        if (tx.customProductId != null) 'customProductId': tx.customProductId,
        if (tx.yieldCurve != null)
          'yieldCurve': {
            'curveType': tx.yieldCurve!.curveType.contractValue,
            'rateValue': tx.yieldCurve!.rateValue,
          },
      };

  PortfolioSnapshot _parseSnapshot(Map<String, dynamic> data) {
    final ownerId = (data['ownerId'] ?? '').toString();
    final rawAssets = data['assets'];
    final assets = <PortfolioAssetEntity>[];
    if (rawAssets is List) {
      for (final item in rawAssets) {
        if (item is Map<String, dynamic>) {
          assets.add(_parseAsset(item, ownerId));
        }
      }
    }

    final rawTxs = data['transactions'];
    final transactions = <PortfolioTransactionEntity>[];
    if (rawTxs is List) {
      for (final item in rawTxs) {
        if (item is Map<String, dynamic>) {
          transactions.add(_parseTransaction(item, ownerId));
        }
      }
    }

    final rawProducts = data['customProducts'];
    final customProducts = <CustomProductEntity>[];
    if (rawProducts is List) {
      for (final item in rawProducts) {
        if (item is Map<String, dynamic>) {
          customProducts.add(_parseCustomProduct(item, ownerId));
        }
      }
    }

    final rawTargets = data['classTargets'];
    final classTargets = <AssetClass, double>{
      ...PortfolioSnapshot.defaultClassTargets,
    };
    if (rawTargets is Map) {
      for (final entry in rawTargets.entries) {
        final ac = AssetClass.fromContract(entry.key.toString());
        classTargets[ac] = _toDouble(entry.value);
      }
    }

    final consolidatedHistory = <MonthlyWealthPointEntity>[];
    final classSummaries = <AssetClassPerformanceSummaryEntity>[];
    final monthlyProfitability = <MonthlyProfitabilityPointEntity>[];
    double? totalVariationPct;
    double? totalProfitabilityPct;
    final rawSummary = data['consolidatedSummary'];
    if (rawSummary is Map) {
      totalVariationPct = _toNullableDouble(rawSummary['totalVariationPct']);
      totalProfitabilityPct = _toNullableDouble(
        rawSummary['totalProfitabilityPct'],
      );
      if (rawSummary['monthlyHistory'] is List) {
        for (final item in rawSummary['monthlyHistory'] as List) {
          if (item is Map) {
            final month = (item['month'] ?? '').toString();
            if (month.isEmpty) continue;
            final label = (item['label'] ?? month).toString();
            consolidatedHistory.add(
              MonthlyWealthPointEntity(
                month: month,
                label: label,
                wealthBrl: _toDouble(item['wealthBrl']),
                investedBrl: _toDouble(item['investedBrl']),
              ),
            );
          }
        }
      }
      if (rawSummary['classSummaries'] is List) {
        for (final item in rawSummary['classSummaries'] as List) {
          if (item is Map) {
            classSummaries.add(
              AssetClassPerformanceSummaryEntity(
                assetClass: AssetClass.fromContract(
                  (item['assetClass'] ?? '').toString(),
                ),
                assetCount: _toInt(item['assetCount']),
                balanceBrl: _toDouble(item['balanceBrl']),
                investedBrl: _toDouble(item['investedBrl']),
                weightPct: _toDouble(item['weightPct']),
                variationPct: _toDouble(item['variationPct']),
                profitabilityPct: _toDouble(item['profitabilityPct']),
              ),
            );
          }
        }
      }
      if (rawSummary['monthlyProfitability'] is List) {
        for (final item in rawSummary['monthlyProfitability'] as List) {
          if (item is Map) {
            final month = (item['month'] ?? '').toString();
            if (month.isEmpty) continue;
            final label = (item['label'] ?? month).toString();
            monthlyProfitability.add(
              MonthlyProfitabilityPointEntity(
                month: month,
                label: label,
                portfolioTwrPct: _toDouble(item['portfolioTwrPct']),
                cdiTwrPct: _toDouble(item['cdiTwrPct']),
              ),
            );
          }
        }
      }
    }

    DividendsConsolidatedSummaryEntity? dividendsSummary;
    if (rawSummary is Map && rawSummary['dividendsSummary'] is Map) {
      final rawDiv = rawSummary['dividendsSummary'] as Map;
      final monthlySeries = <ConsolidatedMonthlyDividendEntity>[];
      if (rawDiv['monthlySeries'] is List) {
        for (final item in rawDiv['monthlySeries'] as List) {
          if (item is Map) {
            final month = (item['month'] ?? '').toString();
            if (month.isEmpty) continue;
            final byClass = <AssetClass, double>{};
            if (item['byClass'] is Map) {
              for (final e in (item['byClass'] as Map).entries) {
                byClass[AssetClass.fromContract(e.key.toString())] =
                    _toDouble(e.value);
              }
            }
            monthlySeries.add(
              ConsolidatedMonthlyDividendEntity(
                month: month,
                totalBrl: _toDouble(item['totalBrl']),
                byClass: byClass,
              ),
            );
          }
        }
      }

      final byTicker = <ConsolidatedDividendsByTickerEntity>[];
      if (rawDiv['byTicker'] is List) {
        for (final item in rawDiv['byTicker'] as List) {
          if (item is Map) {
            final ticker = (item['ticker'] ?? '').toString().toUpperCase();
            if (ticker.isEmpty) continue;
            byTicker.add(
              ConsolidatedDividendsByTickerEntity(
                ticker: ticker,
                assetClass: AssetClass.fromContract(
                  (item['assetClass'] ?? '').toString(),
                ),
                totalAllTimeBrl: _toDouble(item['totalAllTimeBrl']),
                total12mBrl: _toDouble(item['total12mBrl']),
                sharePct: _toDouble(item['sharePct']),
                eventsCount: _toInt(item['eventsCount']),
              ),
            );
          }
        }
      }

      final entries = <ConsolidatedDividendEntryEntity>[];
      if (rawDiv['entries'] is List) {
        for (final item in rawDiv['entries'] as List) {
          if (item is Map) {
            final ticker = (item['ticker'] ?? '').toString().toUpperCase();
            if (ticker.isEmpty) continue;
            entries.add(
              ConsolidatedDividendEntryEntity(
                id: (item['id'] ?? '').toString(),
                date: (item['date'] ?? '').toString(),
                exDate: (item['exDate'] ?? '').toString(),
                ticker: ticker,
                assetClass: AssetClass.fromContract(
                  (item['assetClass'] ?? '').toString(),
                ),
                type: (item['type'] ?? 'Dividendo').toString(),
                quantity: _toDouble(item['quantity']),
                unitAmountNative: _toDouble(item['unitAmountNative']),
                currency: (item['currency'] ?? 'BRL').toString(),
                fxRate: _toDouble(item['fxRate'], fallback: 1.0),
                netTotalBrl: _toDouble(item['netTotalBrl']),
                source: (item['source'] ?? 'market').toString(),
                label: (item['label'] ?? '').toString(),
                status: (item['status'] ?? 'Pago').toString(),
              ),
            );
          }
        }
      }

      dividendsSummary = DividendsConsolidatedSummaryEntity(
        totalAllTimeBrl: _toDouble(rawDiv['totalAllTimeBrl']),
        total12mBrl: _toDouble(rawDiv['total12mBrl']),
        monthlyAverage12mBrl: _toDouble(rawDiv['monthlyAverage12mBrl']),
        yoyGrowthPct: _toDouble(rawDiv['yoyGrowthPct']),
        projectedAnnualBrl: _toDouble(rawDiv['projectedAnnualBrl']),
        monthlySeries: monthlySeries,
        byTicker: byTicker,
        entries: entries,
        upcomingTotalBrl: _toDouble(rawDiv['upcomingTotalBrl']),
      );
    }

    return PortfolioSnapshot(
      assets: assets,
      transactions: transactions,
      customProducts: customProducts,
      classTargets: classTargets,
      consolidatedHistory: consolidatedHistory,
      totalVariationPct: totalVariationPct,
      totalProfitabilityPct: totalProfitabilityPct,
      classSummaries: classSummaries,
      monthlyProfitability: monthlyProfitability,
      dividendsSummary: dividendsSummary,
    );
  }

  PortfolioAssetEntity _parseAsset(Map<String, dynamic> m, String fallbackUid) {
    final ticker = (m['ticker'] ?? '').toString().toUpperCase();
    final balance = _toDouble(m['balanceBrl']);
    final invested = _toDouble(m['investedBrl']);
    final rawCurve = m['yieldCurve'];
    YieldCurveConfig? curve;
    if (rawCurve is Map) {
      curve = YieldCurveConfig(
        curveType: YieldCurveType.fromContract(
          (rawCurve['curveType'] ?? 'pct_cdi').toString(),
        ),
        rateValue: _toDouble(rawCurve['rateValue']),
      );
    }

    final personalReturnPct = invested > 0
        ? ((balance - invested) / invested) * 100.0
        : 0.0;

    final assetClass = AssetClass.fromContract(
      (m['assetClass'] ?? 'Ações BR').toString(),
    );
    final rawProfile = m['displayProfile'];
    final displayProfile = rawProfile is Map<String, dynamic>
        ? AssetDisplayProfileEntity.fromJson(
            rawProfile,
            fallbackClass: assetClass,
          )
        : AssetDisplayProfileEntity.fallbackForAssetClass(assetClass);
    final dailyChange = _toNullableDouble(m['dailyChangePct']);

    return PortfolioAssetEntity(
      id: (m['id'] ?? ticker).toString(),
      ownerId: (m['ownerId'] ?? fallbackUid).toString(),
      ticker: ticker,
      name: (m['name'] ?? ticker).toString(),
      assetClass: assetClass,
      sector: (m['sector'] ?? 'Outros').toString(),
      currency: CurrencyCode.fromContract((m['currency'] ?? 'BRL').toString()),
      quantity: _toDouble(m['quantity']),
      avgPrice: _toDouble(m['avgPrice']),
      currentPrice: _toDouble(m['currentPrice']),
      fxRate: _toDouble(m['fxRate'], fallback: 1.0),
      balanceBrl: balance,
      investedBrl: invested,
      priceChangePct: dailyChange ?? _toDouble(m['priceChangePct']),
      personalReturnPct: personalReturnPct,
      targetPct: _toDouble(m['targetPct']),
      customProductId: m['customProductId']?.toString(),
      yieldCurve: curve,
      manualBalanceBrl: _toNullableDouble(m['manualBalanceBrl']),
      displayProfile: displayProfile,
      dailyChangePct: dailyChange,
      investedNative: _toNullableDouble(m['investedNative']),
      balanceNative: _toNullableDouble(m['balanceNative']),
      grossProfitBrl: _toNullableDouble(m['grossProfitBrl']),
      grossProfitPct: _toNullableDouble(m['grossProfitPct']),
      estimatedIrRatePct: _toNullableDouble(m['estimatedIrRatePct']),
      estimatedIrBrl: _toNullableDouble(m['estimatedIrBrl']),
      netBalanceBrl: _toNullableDouble(m['netBalanceBrl']),
      netProfitBrl: _toNullableDouble(m['netProfitBrl']),
      netProfitPct: _toNullableDouble(m['netProfitPct']),
      variationPct: _toNullableDouble(m['variationPct']),
      profitabilityPct: _toNullableDouble(m['profitabilityPct']),
      totalDividendsBrl: _toNullableDouble(m['totalDividendsBrl']),
      profitabilityMethod: m['profitabilityMethod']?.toString(),
      createdAt: _parseDate(m['createdAt']),
      updatedAt: _parseDate(m['updatedAt']),
    );
  }

  double? _toNullableDouble(Object? raw) {
    if (raw == null) return null;
    if (raw is num) return raw.toDouble();
    return double.tryParse(raw.toString().replaceAll(',', '.'));
  }

  PortfolioTransactionEntity _parseTransaction(
    Map<String, dynamic> m,
    String fallbackUid,
  ) {
    return PortfolioTransactionEntity(
      id: (m['id'] ?? '').toString(),
      ownerId: (m['ownerId'] ?? fallbackUid).toString(),
      date: (m['date'] ?? '').toString(),
      group: TransactionGroup.fromContract((m['group'] ?? 'Negociação').toString()),
      type: TransactionType.fromContract((m['type'] ?? 'Compra').toString()),
      ticker: m['ticker']?.toString(),
      assetClass: AssetClass.fromContract((m['assetClass'] ?? 'Ações BR').toString()),
      quantity: m['quantity'] != null ? _toDouble(m['quantity']) : null,
      unitPrice: m['unitPrice'] != null ? _toDouble(m['unitPrice']) : null,
      totalBrl: _toDouble(m['totalBrl']),
      feesBrl: _toDouble(m['feesBrl']),
      status: (m['status'] ?? 'Confirmado').toString(),
      notes: (m['notes'] ?? '').toString(),
      customProductId: m['customProductId']?.toString(),
      currency: CurrencyCode.fromContract((m['currency'] ?? 'BRL').toString()),
      externalId: m['externalId']?.toString(),
      eventFactor:
          m['eventFactor'] != null ? _toDouble(m['eventFactor']) : null,
      createdAt: _parseDate(m['createdAt']),
      updatedAt: _parseDate(m['updatedAt']),
    );
  }

  CustomProductEntity _parseCustomProduct(
    Map<String, dynamic> m,
    String fallbackUid,
  ) {
    return CustomProductEntity(
      id: (m['id'] ?? '').toString(),
      ownerId: (m['ownerId'] ?? fallbackUid).toString(),
      code: (m['code'] ?? '').toString(),
      name: (m['name'] ?? '').toString(),
      category: (m['category'] ?? 'Renda Fixa').toString(),
      institution: (m['institution'] ?? '').toString(),
      taxRegime: (m['taxRegime'] ?? '').toString(),
      curveType: YieldCurveType.fromContract(
        (m['curveType'] ?? 'pct_cdi').toString(),
      ),
      rateValue: _toDouble(m['rateValue']),
      notes: (m['notes'] ?? '').toString(),
      createdAt: _parseDate(m['createdAt']),
      updatedAt: _parseDate(m['updatedAt']),
    );
  }

  static DateTime _parseDate(Object? v) {
    if (v is DateTime) return v;
    if (v is String && v.isNotEmpty) {
      return DateTime.tryParse(v) ?? DateTime.now().toUtc();
    }
    return DateTime.now().toUtc();
  }

  static double _toDouble(Object? v, {double fallback = 0.0}) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? fallback;
    return fallback;
  }

  static int _toInt(Object? v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }
}
