import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';

double _toDouble(Object? raw, {double fallback = 0.0}) {
  if (raw is num && raw.isFinite) return raw.toDouble();
  if (raw is String) {
    final parsed = double.tryParse(raw.trim().replaceAll(',', '.'));
    if (parsed != null && parsed.isFinite) return parsed;
  }
  return fallback;
}

double? _toNullableDouble(Object? raw) {
  if (raw == null) return null;
  if (raw is num && raw.isFinite) return raw.toDouble();
  if (raw is String) {
    final parsed = double.tryParse(raw.trim().replaceAll(',', '.'));
    if (parsed != null && parsed.isFinite) return parsed;
  }
  return null;
}

int _toInt(Object? raw, {int fallback = 0}) {
  if (raw is int) return raw;
  if (raw is num && raw.isFinite) return raw.toInt();
  if (raw is String) return int.tryParse(raw.trim()) ?? fallback;
  return fallback;
}

int? _toNullableInt(Object? raw) {
  if (raw == null) return null;
  if (raw is int) return raw;
  if (raw is num && raw.isFinite) return raw.toInt();
  if (raw is String) return int.tryParse(raw.trim());
  return null;
}

String _toStr(Object? raw, {String fallback = ''}) {
  if (raw is String) return raw.trim();
  if (raw != null) return raw.toString().trim();
  return fallback;
}

String? _toNullableStr(Object? raw) {
  if (raw is String && raw.trim().isNotEmpty) return raw.trim();
  return null;
}

Map<String, dynamic> _asMap(Object? raw) {
  if (raw is Map<String, dynamic>) return raw;
  if (raw is Map) {
    return raw.map((k, v) => MapEntry(k.toString(), v));
  }
  return const <String, dynamic>{};
}

List<Map<String, dynamic>> _asMapList(Object? raw) {
  if (raw is! List) return const [];
  return raw.map(_asMap).toList(growable: false);
}

final class MacroSnapshotModel {
  const MacroSnapshotModel._();

  static MacroSnapshotEntity fromJson(Map<String, dynamic> json) {
    final rates = _asMap(json['currentRates']);
    final focusRows = _asMapList(json['focus'])
        .map((m) {
          return MacroFocusRowEntity(
            id: _toStr(m['id'], fallback: _toStr(m['indicator'])),
            indicator: _toStr(m['indicator']),
            unit: _toStr(m['unit'], fallback: '%'),
            y2026: _toNullableDouble(m['y2026']),
            y2027: _toNullableDouble(m['y2027']),
            y2028: _toNullableDouble(m['y2028']),
            y2029: _toNullableDouble(m['y2029']),
            weeklyDelta: _toNullableDouble(m['weeklyDelta']),
            trend4w: _toStr(m['trend4w'], fallback: 'Estável'),
          );
        })
        .toList(growable: false);

    final curves = _asMapList(json['yieldCurves'])
        .map((m) {
          return YieldCurvePointEntity(
            maturityMonths: _toInt(m['maturityMonths']),
            label: _toStr(m['label']),
            preRatePct: _toDouble(m['preRatePct']),
            ipcaRealRatePct: _toDouble(m['ipcaRealRatePct']),
            provenance: _asMap(m['provenance']),
            impliedInflationPct: _toDouble(m['impliedInflationPct']),
          );
        })
        .toList(growable: false);

    final history = _asMapList(json['history8w'])
        .map((m) {
          return MacroHistoryPointEntity(
            week: _toStr(m['week']),
            ipca2026: _toDouble(m['ipca2026']),
            ipca2027: _toDouble(m['ipca2027']),
            selic2026: _toDouble(m['selic2026']),
            selic2027: _toDouble(m['selic2027']),
            pib2026: _toDouble(m['pib2026']),
            pib2027: _toDouble(m['pib2027']),
            cambio2026: _toDouble(m['cambio2026']),
            cambio2027: _toDouble(m['cambio2027']),
          );
        })
        .toList(growable: false);

    return MacroSnapshotEntity(
      source: _toStr(json['source'], fallback: 'reference'),
      updatedAt: _toStr(json['updatedAt'], fallback: ''),
      referenceDate: _toStr(json['referenceDate']),
      rateSources: _asMap(json['rateSources']),
      currentRates: MacroCurrentRatesEntity(
        selicPct: _toNullableDouble(rates['selicPct']),
        cdiPct: _toNullableDouble(rates['cdiPct']),
        ipca12mPct: _toNullableDouble(rates['ipca12mPct']),
        usdBrl: _toNullableDouble(rates['usdBrl']),
      ),
      focus: focusRows,
      yieldCurves: curves,
      history8w: history,
    );
  }
}

final class TreasurySnapshotModel {
  const TreasurySnapshotModel._();

  static TreasurySnapshotEntity fromJson(Map<String, dynamic> json) {
    final bonds = _asMapList(json['bonds'])
        .map((m) {
          return TreasuryBondEntity(
            id: _toStr(m['id'], fallback: _toStr(m['name'])),
            name: _toStr(m['name']),
            category: _toStr(m['category']),
            provenance: _asMap(m['provenance']),
            maturityDate: _toStr(m['maturityDate']),
            annualRateLabel: _toStr(m['annualRateLabel']),
            annualRatePct: _toDouble(m['annualRatePct']),
            unitPriceBrl: _toDouble(m['unitPriceBrl']),
            minInvestmentBrl: _toDouble(m['minInvestmentBrl']),
            liquidity: _toStr(m['liquidity']),
            priceKind: _toStr(m['priceKind'], fallback: 'reference'),
            indexer: _toStr(m['indexer'], fallback: 'IPCA'),
          );
        })
        .toList(growable: false);

    return TreasurySnapshotEntity(
      source: _toStr(json['source'], fallback: 'reference'),
      updatedAt: _toStr(json['updatedAt'], fallback: ''),
      bonds: bonds,
    );
  }
}

final class InvestorFlowModel {
  const InvestorFlowModel._();

  static InvestorFlowEntity fromJson(Map<String, dynamic> json) {
    final totals = _asMap(json['totalsMn']);
    final series = _asMapList(json['series'])
        .map((m) {
          return InvestorFlowPointEntity(
            date: _toStr(m['date']),
            foreignMn: _toDouble(m['foreignMn']),
            institutionalMn: _toDouble(m['institutionalMn']),
            individualMn: _toDouble(m['individualMn']),
            othersMn: _toDouble(m['othersMn']),
          );
        })
        .toList(growable: false);

    return InvestorFlowEntity(
      source: _toStr(json['source'], fallback: 'reference'),
      range: _toStr(json['range'], fallback: '30d'),
      updatedAt: _toStr(json['updatedAt'], fallback: ''),
      retained: json['retained'] == true,
      complete: json['complete'] == true,
      frequency: _toStr(json['frequency'], fallback: 'unknown'),
      referenceDate: _toStr(json['referenceDate']),
      sessionCount: _toInt(json['sessionCount']),
      totalsMn: InvestorFlowTotalsEntity(
        foreignMn: _toDouble(totals['foreignMn']),
        institutionalMn: _toDouble(totals['institutionalMn']),
        individualMn: _toDouble(totals['individualMn']),
        othersMn: _toDouble(totals['othersMn']),
      ),
      series: series,
    );
  }
}

final class CvmFinancialsModel {
  const CvmFinancialsModel._();

  static CvmFinancialsEntity fromJson(Map<String, dynamic> json) {
    final r = _asMap(json['ratios']);
    final incomes = _asMapList(json['incomes'])
        .map((m) {
          return CvmIncomeRowEntity(
            year: _toInt(m['year']),
            period: _toStr(m['period'], fallback: '${_toInt(m['year'])}'),
            revenueBn: _toDouble(m['revenueBn']),
            grossProfitBn: _toNullableDouble(m['grossProfitBn']),
            ebitdaBn: _toNullableDouble(m['ebitdaBn']),
            ebitBn: _toNullableDouble(m['ebitBn']),
            netIncomeBn: _toDouble(m['netIncomeBn']),
            netMarginPct: _toNullableDouble(m['netMarginPct']),
          );
        })
        .toList(growable: false);

    final balances = _asMapList(json['balances'])
        .map((m) {
          return CvmBalanceRowEntity(
            year: _toInt(m['year']),
            totalAssetsBn: _toNullableDouble(m['totalAssetsBn']),
            cashAndEquivalentsBn: _toNullableDouble(m['cashAndEquivalentsBn']),
            grossDebtBn: _toNullableDouble(m['grossDebtBn']),
            netDebtBn: _toNullableDouble(m['netDebtBn']),
            equityBn: _toNullableDouble(m['equityBn']),
          );
        })
        .toList(growable: false);

    final cashFlows = _asMapList(json['cashFlows'])
        .map((m) {
          return CvmCashFlowRowEntity(
            year: _toInt(m['year']),
            operatingCfBn: _toDouble(m['operatingCfBn']),
            investingCfBn: _toDouble(m['investingCfBn']),
            financingCfBn: _toDouble(m['financingCfBn']),
            freeCashFlowBn: _toDouble(m['freeCashFlowBn']),
          );
        })
        .toList(growable: false);

    final docs = _asMapList(json['documents'])
        .map((m) {
          return CvmDocumentItemEntity(
            id: _toStr(m['id']),
            date: _toStr(m['date']),
            category: _toStr(m['category']),
            title: _toStr(m['title']),
            url: _toNullableStr(m['url']),
          );
        })
        .toList(growable: false);

    return CvmFinancialsEntity(
      ticker: _toStr(json['ticker']).toUpperCase(),
      companyName: _toStr(json['companyName']),
      cvmCode: _toNullableInt(json['cvmCode']),
      source: _toStr(json['source'], fallback: 'reference'),
      updatedAt: _toStr(
        json['updatedAt'],
        fallback: DateTime.now().toUtc().toIso8601String(),
      ),
      ratios: CvmRatiosEntity(
        fiscalYear: _toNullableInt(json['fiscalYear']),
        reasons: Map<String, String>.from(json['reasons'] as Map? ?? const {}),
        roePct: _toNullableDouble(r['roePct']),
        roicPct: _toNullableDouble(r['roicPct']),
        netMarginPct: _toNullableDouble(r['netMarginPct']),
        ebitdaMarginPct: _toNullableDouble(r['ebitdaMarginPct']),
        netDebtToEbitda: _toNullableDouble(r['netDebtToEbitda']),
        currentLiquidity: _toNullableDouble(r['currentLiquidity']),
        cagrRevenue5yPct: _toNullableDouble(r['cagrRevenue5yPct']),
        cagrNetIncome5yPct: _toNullableDouble(r['cagrNetIncome5yPct']),
      ),
      incomes: incomes,
      balances: balances,
      cashFlows: cashFlows,
      documents: docs,
    );
  }
}

final class DumpStatusSummaryModel {
  const DumpStatusSummaryModel._();

  /// Defensive parser aligned 1:1 with `normalizeDumpStatus` in
  /// `openspec/_web_ref/src/services/marketIntelligenceApi.ts`.
  static DumpStatusSummaryEntity fromJson(Map<String, dynamic> json) {
    final datasets = _asMapList(json['datasets'])
        .map((d) {
          final key = _toStr(d['key']);
          return DumpDatasetMetaEntity(
            key: key,
            label: _toStr(d['label'], fallback: key),
            description: _toStr(d['description']),
            expectedFilePrefix: _toStr(d['expectedFilePrefix'], fallback: key),
            loaded: d['loaded'] == true,
            fileName: _toNullableStr(d['fileName']),
            ingestedAt: _toNullableStr(d['ingestedAt']),
            recordCount: _toInt(d['recordCount']),
            tickersIndexed: _toInt(d['tickersIndexed']),
            bytesStored: _toInt(d['bytesStored']),
          );
        })
        .toList(growable: false);

    final computedLoaded = datasets.where((d) => d.loaded).length;
    final computedRecords = datasets.fold<int>(
      0,
      (sum, d) => sum + d.recordCount,
    );

    final loadedCount = _toInt(
      json['loadedCount'] ?? json['loadedDumpsCount'],
      fallback: computedLoaded,
    );
    final totalSupported = _toInt(
      json['totalSupported'] ?? json['totalDatasets'],
      fallback: datasets.length,
    );
    final totalRecordsIndexed = _toInt(
      json['totalRecordsIndexed'] ?? json['totalRecords'],
      fallback: computedRecords,
    );

    return DumpStatusSummaryEntity(
      dadosDeMercadoConfigured: json['dadosDeMercadoConfigured'] == true,
      loadedCount: loadedCount,
      totalSupported: totalSupported,
      totalRecordsIndexed: totalRecordsIndexed,
      updatedAt: _toStr(
        json['updatedAt'],
        fallback: DateTime.now().toUtc().toIso8601String(),
      ),
      datasets: datasets,
    );
  }
}

final class DumpIngestResultModel {
  const DumpIngestResultModel._();

  static DumpIngestResultEntity fromJson(
    Map<String, dynamic> json, {
    required String fallbackFileName,
    String? fallbackDatasetType,
  }) {
    return DumpIngestResultEntity(
      ok: json['ok'] == true,
      fileName: _toStr(json['fileName'], fallback: fallbackFileName),
      dataset: _toStr(
        json['dataset'] ?? json['datasetType'],
        fallback: fallbackDatasetType ?? '',
      ),
      recordCount: _toInt(json['recordCount']),
      tickersIndexed: _toInt(json['tickersIndexed']),
      bytesStored: _toInt(json['bytesStored']),
      status: DumpStatusSummaryModel.fromJson(_asMap(json['status'])),
    );
  }
}
