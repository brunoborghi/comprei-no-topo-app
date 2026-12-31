import 'package:comprei_no_topo_app/core/network/json_values.dart';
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
            ipcaRealRatePct: _toNullableDouble(m['ipcaRealRatePct']),
            provenance: _asMap(m['provenance']),
            impliedInflationPct: _toNullableDouble(m['impliedInflationPct']),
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
    final source = _toStr(json['source']);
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
      source: source,
      updatedAt: _toStr(json['updatedAt'], fallback: ''),
      // A tabela fixa de uma API anterior não é preço de ninguém.
      bonds: source == 'reference' ? const [] : bonds,
      reason: json['reason'] is String ? json['reason'] as String : null,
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
            revenueBn: _toNullableDouble(m['revenueBn']),
            grossProfitBn: _toNullableDouble(m['grossProfitBn']),
            ebitdaBn: _toNullableDouble(m['ebitdaBn']),
            ebitBn: _toNullableDouble(m['ebitBn']),
            netIncomeBn: _toNullableDouble(m['netIncomeBn']),
            netMarginPct: _toNullableDouble(m['netMarginPct']),
            epsBrl: _toNullableDouble(m['epsBrl']),
            endDate: jsonDate(m['endDate']),
            filingDate: jsonDate(m['filingDate']),
            consolidation: _toNullableStr(m['consolidation']),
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
            endDate: jsonDate(m['endDate']),
            filingDate: jsonDate(m['filingDate']),
            consolidation: _toNullableStr(m['consolidation']),
          );
        })
        .toList(growable: false);

    final cashFlows = _asMapList(json['cashFlows'])
        .map((m) {
          return CvmCashFlowRowEntity(
            year: _toInt(m['year']),
            operatingCfBn: _toNullableDouble(m['operatingCfBn']),
            investingCfBn: _toNullableDouble(m['investingCfBn']),
            financingCfBn: _toNullableDouble(m['financingCfBn']),
            freeCashFlowBn: _toNullableDouble(m['freeCashFlowBn']),
            endDate: jsonDate(m['endDate']),
            filingDate: jsonDate(m['filingDate']),
            consolidation: _toNullableStr(m['consolidation']),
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
        asOf: jsonDate(r['asOf']),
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
      method: _toNullableStr(json['method']),
      period: _toNullableStr(json['period']),
      fetchedAt: jsonDate(json['fetchedAt']),
      referenceDate: jsonDate(json['referenceDate']),
    );
  }
}
