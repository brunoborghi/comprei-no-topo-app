import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/asset_display_profile_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';

/// Firestore + JSON DTO for `/users/{userId}/assets/{assetId}` aligned 1:1 with
/// `openspec/contracts/firestore-contract.json`.
final class PortfolioAssetModel {
  const PortfolioAssetModel({
    required this.id,
    required this.ownerId,
    required this.ticker,
    required this.name,
    required this.assetClass,
    required this.sector,
    required this.currency,
    required this.quantity,
    required this.avgPrice,
    required this.currentPrice,
    required this.fxRate,
    required this.fxCoverage,
    required this.balanceBrl,
    required this.investedBrl,
    required this.priceChangePct,
    required this.personalReturnPct,
    required this.personalReturnStatus,
    required this.weightPct,
    required this.targetPct,
    required this.dy12m,
    required this.yoc12m,
    required this.lastQuoteLabel,
    required this.brandBg,
    required this.brandFg,
    required this.brandCode,
    required this.sparkline,
    required this.customProductId,
    required this.yieldCurve,
    this.manualBalanceBrl,
    this.displayProfile,
    this.dailyChangePct,
    this.investedNative,
    this.balanceNative,
    this.grossProfitBrl,
    this.grossProfitPct,
    this.estimatedIrRatePct,
    this.estimatedIrBrl,
    this.netBalanceBrl,
    this.netProfitBrl,
    this.netProfitPct,
    this.variationPct,
    this.profitabilityPct,
    this.totalDividendsBrl,
    this.pricing,
    this.profitabilityMethod,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String ownerId;
  final String ticker;
  final String name;
  final String assetClass;
  final String sector;
  final String currency;
  final double quantity;
  final double avgPrice;
  final double currentPrice;
  final double fxRate;
  final String fxCoverage;
  final double balanceBrl;
  final double investedBrl;
  final double priceChangePct;
  final double? personalReturnPct;
  final String personalReturnStatus;
  final double weightPct;
  final double targetPct;
  final double? dy12m;
  final double? yoc12m;
  final String lastQuoteLabel;
  final String brandBg;
  final String brandFg;
  final String brandCode;
  final List<double> sparkline;
  final String? customProductId;
  final YieldCurveConfig? yieldCurve;
  final double? manualBalanceBrl;
  final AssetDisplayProfileEntity? displayProfile;
  final double? dailyChangePct;
  final double? investedNative;
  final double? balanceNative;
  final double? grossProfitBrl;
  final double? grossProfitPct;
  final double? estimatedIrRatePct;
  final double? estimatedIrBrl;
  final double? netBalanceBrl;
  final double? netProfitBrl;
  final double? netProfitPct;
  final double? variationPct;
  final double? profitabilityPct;
  final double? totalDividendsBrl;
  final Map<String, dynamic>? pricing;
  final String? profitabilityMethod;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory PortfolioAssetModel.fromEntity(PortfolioAssetEntity e) {
    return PortfolioAssetModel(
      id: e.id,
      ownerId: _clamp(e.ownerId, 128),
      ticker: _clamp(e.ticker, 24),
      name: _clamp(e.name, 120),
      assetClass: e.assetClass.label,
      sector: _clamp(e.sector, 80),
      currency: e.currency.code,
      quantity: e.quantity,
      avgPrice: e.avgPrice,
      currentPrice: e.currentPrice,
      fxRate: e.fxRate,
      fxCoverage: e.fxCoverage.label,
      balanceBrl: e.balanceBrl,
      investedBrl: e.investedBrl,
      priceChangePct: e.priceChangePct,
      personalReturnPct: e.personalReturnPct,
      personalReturnStatus: _clamp(e.personalReturnStatus, 24),
      weightPct: e.weightPct,
      targetPct: e.targetPct,
      dy12m: e.dy12m,
      yoc12m: e.yoc12m,
      lastQuoteLabel: _clamp(e.lastQuoteLabel, 80),
      brandBg: _clamp(e.brandBg, 20),
      brandFg: _clamp(e.brandFg, 20),
      brandCode: _clamp(e.brandCode, 6),
      sparkline: e.sparkline.take(30).toList(growable: false),
      customProductId: e.customProductId != null
          ? _clamp(e.customProductId!, 64)
          : null,
      yieldCurve: e.yieldCurve,
      manualBalanceBrl: e.manualBalanceBrl,
      displayProfile: e.displayProfile,
      dailyChangePct: e.dailyChangePct,
      investedNative: e.investedNative,
      balanceNative: e.balanceNative,
      grossProfitBrl: e.grossProfitBrl,
      grossProfitPct: e.grossProfitPct,
      estimatedIrRatePct: e.estimatedIrRatePct,
      estimatedIrBrl: e.estimatedIrBrl,
      netBalanceBrl: e.netBalanceBrl,
      netProfitBrl: e.netProfitBrl,
      netProfitPct: e.netProfitPct,
      variationPct: e.variationPct,
      profitabilityPct: e.profitabilityPct,
      totalDividendsBrl: e.totalDividendsBrl,
      pricing: e.pricing,
      profitabilityMethod: e.profitabilityMethod,
      createdAt: e.createdAt,
      updatedAt: e.updatedAt,
    );
  }

  factory PortfolioAssetModel.fromFirestore(
    Map<String, dynamic> map, {
    required String documentId,
  }) {
    return PortfolioAssetModel._fromMap(map, id: documentId);
  }

  factory PortfolioAssetModel.fromJson(Map<String, dynamic> map) {
    return PortfolioAssetModel._fromMap(
      map,
      id: _readString(
        map['id'],
        fallback: _readString(map['ticker'], fallback: 'asset'),
      ),
    );
  }

  factory PortfolioAssetModel._fromMap(
    Map<String, dynamic> map, {
    required String id,
  }) {
    final ticker = _clamp(_readString(map['ticker'], fallback: id), 24);
    final qty = _readDouble(map['quantity'], fallback: 0);
    final avg = _readDouble(map['avgPrice'], fallback: 0);
    final curr = _readDouble(map['currentPrice'], fallback: avg);
    final fx = _readDouble(map['fxRate'], fallback: 1.0);
    final bal = _readDouble(map['balanceBrl'], fallback: qty * curr * fx);
    final inv = _readDouble(map['investedBrl'], fallback: qty * avg * fx);

    return PortfolioAssetModel(
      id: id,
      ownerId: _clamp(_readString(map['ownerId'], fallback: 'guest'), 128),
      ticker: ticker,
      name: _clamp(_readString(map['name'], fallback: ticker), 120),
      assetClass: AssetClass.fromContract(map['assetClass'] as String?).label,
      sector: _clamp(_readString(map['sector'], fallback: 'Geral'), 80),
      currency: CurrencyCode.fromContract(map['currency'] as String?).code,
      quantity: qty,
      avgPrice: avg,
      currentPrice: curr,
      fxRate: fx <= 0 ? 1.0 : fx,
      fxCoverage: FxCoverage.fromContract(map['fxCoverage'] as String?).label,
      balanceBrl: bal,
      investedBrl: inv,
      priceChangePct: _readDouble(map['priceChangePct'], fallback: 0),
      personalReturnPct: _readNullableDouble(map['personalReturnPct']),
      personalReturnStatus: _clamp(
        _readString(map['personalReturnStatus'], fallback: 'Ativo'),
        24,
      ),
      weightPct: _readDouble(map['weightPct'], fallback: 0),
      targetPct: _readDouble(map['targetPct'], fallback: 0),
      dy12m: _readNullableDouble(map['dy12m']),
      yoc12m: _readNullableDouble(map['yoc12m']),
      lastQuoteLabel: _clamp(
        _readString(map['lastQuoteLabel'], fallback: 'Local'),
        80,
      ),
      brandBg: _clamp(_readString(map['brandBg'], fallback: '#241C3B'), 20),
      brandFg: _clamp(_readString(map['brandFg'], fallback: '#F7F5FF'), 20),
      brandCode: _clamp(
        _readString(
          map['brandCode'],
          fallback: ticker.length > 4 ? ticker.substring(0, 4) : ticker,
        ),
        6,
      ),
      sparkline: _parseSparkline(map['sparkline']),
      customProductId: map['customProductId'] is String
          ? _clamp(map['customProductId'] as String, 64)
          : null,
      yieldCurve: _parseYieldCurve(map['yieldCurve']),
      manualBalanceBrl: _readNullableDouble(map['manualBalanceBrl']),
      displayProfile: map['displayProfile'] is Map<String, dynamic>
          ? AssetDisplayProfileEntity.fromJson(
              map['displayProfile'] as Map<String, dynamic>,
              fallbackClass: AssetClass.fromContract(
                map['assetClass'] as String?,
              ),
            )
          : null,
      dailyChangePct: _readNullableDouble(map['dailyChangePct']),
      investedNative: _readNullableDouble(map['investedNative']),
      balanceNative: _readNullableDouble(map['balanceNative']),
      grossProfitBrl: _readNullableDouble(map['grossProfitBrl']),
      grossProfitPct: _readNullableDouble(map['grossProfitPct']),
      estimatedIrRatePct: _readNullableDouble(map['estimatedIrRatePct']),
      estimatedIrBrl: _readNullableDouble(map['estimatedIrBrl']),
      netBalanceBrl: _readNullableDouble(map['netBalanceBrl']),
      netProfitBrl: _readNullableDouble(map['netProfitBrl']),
      netProfitPct: _readNullableDouble(map['netProfitPct']),
      variationPct: _readNullableDouble(map['variationPct']),
      profitabilityPct: _readNullableDouble(map['profitabilityPct']),
      totalDividendsBrl: _readNullableDouble(map['totalDividendsBrl']),
      pricing: map['pricingJson'] is String
          ? jsonDecode(map['pricingJson'] as String) as Map<String, dynamic>
          : (map['pricing'] as Map?)?.cast<String, dynamic>(),
      profitabilityMethod: map['profitabilityMethod'] is String
          ? (map['profitabilityMethod'] as String).trim()
          : null,
      createdAt: _parseDate(map['createdAt']),
      updatedAt: _parseDate(map['updatedAt']),
    );
  }

  Map<String, dynamic> toFirestore({required bool isCreate}) {
    return <String, dynamic>{
      'ownerId': _clamp(ownerId, 128),
      'ticker': _clamp(ticker, 24),
      'name': _clamp(name, 120),
      'assetClass': assetClass,
      'sector': _clamp(sector, 80),
      'currency': currency,
      'quantity': quantity,
      'avgPrice': avgPrice,
      'currentPrice': currentPrice,
      'fxRate': fxRate,
      'fxCoverage': fxCoverage,
      'balanceBrl': balanceBrl,
      'investedBrl': investedBrl,
      'priceChangePct': priceChangePct,
      'personalReturnPct': ?personalReturnPct,
      'personalReturnStatus': _clamp(personalReturnStatus, 24),
      'weightPct': weightPct,
      'targetPct': targetPct,
      'dy12m': ?dy12m,
      'yoc12m': ?yoc12m,
      'lastQuoteLabel': _clamp(lastQuoteLabel, 80),
      'brandBg': _clamp(brandBg, 20),
      'brandFg': _clamp(brandFg, 20),
      'brandCode': _clamp(brandCode, 6),
      if (sparkline.isNotEmpty)
        'sparkline': sparkline.take(30).toList(growable: false),
      if (customProductId != null && customProductId!.isNotEmpty)
        'customProductId': _clamp(customProductId!, 64),
      if (yieldCurve != null) 'yieldCurve': yieldCurveToMap(yieldCurve!),
      if (isCreate) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'ownerId': ownerId,
    'ticker': ticker,
    'name': name,
    'assetClass': assetClass,
    'sector': sector,
    'currency': currency,
    'quantity': quantity,
    'avgPrice': avgPrice,
    'currentPrice': currentPrice,
    'fxRate': fxRate,
    'fxCoverage': fxCoverage,
    'balanceBrl': balanceBrl,
    'investedBrl': investedBrl,
    'priceChangePct': priceChangePct,
    'personalReturnPct': personalReturnPct,
    'personalReturnStatus': personalReturnStatus,
    'weightPct': weightPct,
    'targetPct': targetPct,
    'dy12m': dy12m,
    'yoc12m': yoc12m,
    'lastQuoteLabel': lastQuoteLabel,
    'brandBg': brandBg,
    'brandFg': brandFg,
    'brandCode': brandCode,
    'sparkline': sparkline,
    'customProductId': customProductId,
    'yieldCurve': yieldCurve != null ? yieldCurveToMap(yieldCurve!) : null,
    'manualBalanceBrl': manualBalanceBrl,
    'displayProfile': displayProfile?.toJson(),
    'dailyChangePct': dailyChangePct,
    'investedNative': investedNative,
    'balanceNative': balanceNative,
    'grossProfitBrl': grossProfitBrl,
    'grossProfitPct': grossProfitPct,
    'estimatedIrRatePct': estimatedIrRatePct,
    'estimatedIrBrl': estimatedIrBrl,
    'netBalanceBrl': netBalanceBrl,
    'netProfitBrl': netProfitBrl,
    'netProfitPct': netProfitPct,
    'variationPct': variationPct,
    'profitabilityPct': profitabilityPct,
    'totalDividendsBrl': totalDividendsBrl,
    if (pricing != null) 'pricingJson': jsonEncode(pricing),
    'profitabilityMethod': profitabilityMethod,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  PortfolioAssetEntity toEntity() {
    return PortfolioAssetEntity(
      id: id,
      ownerId: ownerId,
      ticker: ticker,
      name: name,
      assetClass: AssetClass.fromContract(assetClass),
      sector: sector,
      currency: CurrencyCode.fromContract(currency),
      quantity: quantity,
      avgPrice: avgPrice,
      currentPrice: currentPrice,
      fxRate: fxRate,
      fxCoverage: FxCoverage.fromContract(fxCoverage),
      balanceBrl: balanceBrl,
      investedBrl: investedBrl,
      priceChangePct: priceChangePct,
      personalReturnPct: personalReturnPct,
      personalReturnStatus: personalReturnStatus,
      weightPct: weightPct,
      targetPct: targetPct,
      dy12m: dy12m,
      yoc12m: yoc12m,
      lastQuoteLabel: lastQuoteLabel,
      brandBg: brandBg,
      brandFg: brandFg,
      brandCode: brandCode,
      sparkline: sparkline,
      customProductId: customProductId,
      yieldCurve: yieldCurve,
      manualBalanceBrl: manualBalanceBrl,
      displayProfile: displayProfile,
      dailyChangePct: dailyChangePct,
      investedNative: investedNative,
      balanceNative: balanceNative,
      grossProfitBrl: grossProfitBrl,
      grossProfitPct: grossProfitPct,
      estimatedIrRatePct: estimatedIrRatePct,
      estimatedIrBrl: estimatedIrBrl,
      netBalanceBrl: netBalanceBrl,
      netProfitBrl: netProfitBrl,
      netProfitPct: netProfitPct,
      variationPct: variationPct,
      profitabilityPct: profitabilityPct,
      totalDividendsBrl: totalDividendsBrl,
      pricing: pricing,
      profitabilityMethod: profitabilityMethod,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  static Map<String, dynamic> yieldCurveToMap(YieldCurveConfig curve) => {
    'curveType': curve.curveType.contractValue,
    'rateValue': curve.rateValue,
    'cdiReferencePct': curve.cdiReferencePct,
    'ipcaReferencePct': curve.ipcaReferencePct,
  };

  static YieldCurveConfig? _parseYieldCurve(Object? raw) {
    if (raw is! Map) return null;
    final curveTypeRaw = raw['curveType'] as String?;
    final rateRaw = raw['rateValue'];
    if (curveTypeRaw == null || rateRaw is! num) return null;
    return YieldCurveConfig(
      curveType: YieldCurveType.fromContract(curveTypeRaw),
      rateValue: rateRaw.toDouble(),
      cdiReferencePct: (raw['cdiReferencePct'] is num)
          ? (raw['cdiReferencePct'] as num).toDouble()
          : 11.25,
      ipcaReferencePct: (raw['ipcaReferencePct'] is num)
          ? (raw['ipcaReferencePct'] as num).toDouble()
          : 4.50,
    );
  }

  static List<double> _parseSparkline(Object? raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<num>()
        .map((e) => e.toDouble())
        .take(30)
        .toList(growable: false);
  }

  static String _clamp(String value, int maxLen) {
    final t = value.trim();
    return t.length > maxLen ? t.substring(0, maxLen) : t;
  }

  static String _readString(Object? raw, {required String fallback}) {
    if (raw is String && raw.trim().isNotEmpty) return raw.trim();
    return fallback;
  }

  static double _readDouble(Object? raw, {required double fallback}) {
    if (raw is num) return raw.toDouble();
    return fallback;
  }

  static double? _readNullableDouble(Object? raw) {
    if (raw is num) return raw.toDouble();
    return null;
  }

  static DateTime _parseDate(Object? raw) {
    if (raw is Timestamp) return raw.toDate().toUtc();
    if (raw is DateTime) return raw.toUtc();
    if (raw is String) {
      return DateTime.tryParse(raw)?.toUtc() ?? DateTime.now().toUtc();
    }
    return DateTime.now().toUtc();
  }
}
