import 'package:comprei_no_topo_app/features/portfolio/domain/entities/asset_display_profile_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';
import 'package:equatable/equatable.dart';

/// Domain representation of `/users/{userId}/assets/{assetId}` from
/// `openspec/contracts/firestore-contract.json`.
final class PortfolioAssetEntity extends Equatable {
  const PortfolioAssetEntity({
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
    required this.balanceBrl,
    required this.investedBrl,
    required this.createdAt,
    required this.updatedAt,
    this.fxCoverage = FxCoverage.confirmado,
    this.priceChangePct = 0,
    this.personalReturnPct,
    this.personalReturnStatus = 'Ativo',
    this.weightPct = 0,
    this.targetPct = 0,
    this.dy12m,
    this.yoc12m,
    this.lastQuoteLabel = 'Local',
    this.brandBg = '#241C3B',
    this.brandFg = '#F7F5FF',
    this.brandCode = '',
    this.sparkline = const [],
    this.customProductId,
    this.yieldCurve,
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
    this.profitabilityQuality,
    this.profitabilityBlocker,
  });

  final String id;
  final String ownerId;
  final String ticker;
  final String name;
  final AssetClass assetClass;
  final String sector;
  final CurrencyCode currency;
  final double quantity;
  final double avgPrice;
  final double currentPrice;
  final double fxRate;
  final FxCoverage fxCoverage;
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
  bool get lacksValuation => pricing != null && pricing!['valueBrl'] == null;
  final String? profitabilityMethod;

  /// `verified`, `estimated` or `unavailable`, as declared by the API.
  final String? profitabilityQuality;

  /// Reason code for a missing return, when the API gives one.
  final String? profitabilityBlocker;
  bool get estimatedReturn =>
      observedReturn != null && profitabilityQuality == 'estimated';
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Simple Variation over remaining cost basis (from BFF or computed fallback).
  double get effectiveVariationPct => variationPct ?? profitPct;

  /// Cumulative return from the BFF. The cost variation is another measure and
  /// must never stand in for a missing return, whatever the method.
  double? get observedReturn =>
      profitabilityPct?.isFinite == true ? profitabilityPct : null;

  /// Effective BFF display profile (with deterministic fallback for cached docs).
  AssetDisplayProfileEntity get effectiveDisplayProfile =>
      displayProfile ??
      AssetDisplayProfileEntity.fallbackForAssetClass(assetClass);

  /// Effective daily change percentage from BFF or live quote.
  double get effectiveDailyChangePct => dailyChangePct ?? priceChangePct;

  /// True for custom-curve / non-exchange assets (never overwritten by exchange quotes).
  bool get isCustomCurveAsset =>
      assetClass == AssetClass.previdenciaOutros ||
      yieldCurve != null ||
      (customProductId != null && customProductId!.isNotEmpty);

  bool get hasPricingGap =>
      pricing != null &&
      (pricing!['valueBrl'] == null || pricing!['costBrl'] == null);
  bool get estimatedCost =>
      pricing?['costSource'] == 'ptax' || pricing?['costEstimate'] == 'ptax';
  bool get estimatedValuation =>
      !hasPricingGap &&
      const {'curve', 'monthly_close'}.contains(pricing?['method']);

  /// O saldo vem das cotas oficiais do plano de previdência.
  bool get pricedByPlan => pricing?['method'] == 'plan_quote';

  /// O plano está em cotas, com ou sem a cota do mês.
  bool get controlledByPlan =>
      pricedByPlan || pricing?['reason'] == 'missing_quote';

  /// A cota tem mais de dois meses e está sendo repetida.
  bool get planQuoteOutdated =>
      pricedByPlan && !hasPricingGap && pricing?['estimatedAfter'] is String;

  /// `aaaa-mm` da cota, que fecha no último dia do mês.
  String? get planQuoteMonth {
    final day = pricing?['asOf'];
    return pricedByPlan &&
            !hasPricingGap &&
            day is String &&
            RegExp(r'^\d{4}-\d{2}-\d{2}').hasMatch(day)
        ? day.substring(0, 7)
        : null;
  }

  String get pricingLabel {
    final p = pricing;
    if (p == null) return '';
    final method = switch (p['method']) {
      'manual' => 'Saldo informado',
      'curve' when p['estimatedAfter'] is String =>
        'Taxa estimada após ${(p['estimatedAfter'] as String).split('-').reversed.join('/')}',
      'curve' => 'Estimativa por curva',
      'redemption' => 'PU de resgate',
      'market' => 'Preço de mercado',
      'monthly_close' => 'Fechamento mensal',
      'plan_quote' when p['estimatedAfter'] is String =>
        'Cota do plano desatualizada',
      'plan_quote' => 'Cota do plano',
      'bank_statement' => 'Saldo do extrato do banco',
      _ => 'Última cotação',
    };
    final reason = switch (p['reason']) {
      'contract_conflict' => 'Código usado por mais de um contrato',
      'missing_cost_fx' => 'Câmbio da compra ausente',
      'missing_price' => 'Preço indisponível',
      'missing_pu' => 'PU indisponível',
      'missing_quote' => 'Cota do plano ausente',
      'missing_curve' => 'Informe saldo ou curva',
      'missing_rate' => 'Série de taxas incompleta',
      'missing_fx' => 'Câmbio indisponível',
      'matured' => 'Vencido. Confira o resgate',
      _ => method,
    };
    final raw = p['asOf']?.toString() ?? '';
    final parsed = DateTime.tryParse(raw);
    final date = parsed?.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return [
      reason,
      if (estimatedCost) 'Custo estimado pelo dólar oficial de venda',
      if (date != null)
        '${two(date.day)}/${two(date.month)}/${date.year}${raw.contains('T') ? ' às ${two(date.hour)}:${two(date.minute)} (local)' : ''}',
      'BRL',
    ].join(' · ');
  }

  double get profitBrl => hasPricingGap ? 0 : balanceBrl - investedBrl;

  double get profitPct => !hasPricingGap && investedBrl > 0
      ? ((balanceBrl - investedBrl) / investedBrl) * 100
      : 0;

  PortfolioAssetEntity copyWith({
    String? id,
    String? ownerId,
    String? ticker,
    String? name,
    AssetClass? assetClass,
    String? sector,
    CurrencyCode? currency,
    double? quantity,
    double? avgPrice,
    double? currentPrice,
    double? fxRate,
    FxCoverage? fxCoverage,
    double? balanceBrl,
    double? investedBrl,
    double? priceChangePct,
    double? personalReturnPct,
    String? personalReturnStatus,
    double? weightPct,
    double? targetPct,
    double? dy12m,
    double? yoc12m,
    String? lastQuoteLabel,
    String? brandBg,
    String? brandFg,
    String? brandCode,
    List<double>? sparkline,
    String? customProductId,
    YieldCurveConfig? yieldCurve,
    double? manualBalanceBrl,
    AssetDisplayProfileEntity? displayProfile,
    double? dailyChangePct,
    bool clearDailyChange = false,
    double? investedNative,
    double? balanceNative,
    double? grossProfitBrl,
    double? grossProfitPct,
    double? estimatedIrRatePct,
    double? estimatedIrBrl,
    double? netBalanceBrl,
    double? netProfitBrl,
    double? netProfitPct,
    double? variationPct,
    double? profitabilityPct,
    double? totalDividendsBrl,
    String? profitabilityMethod,
    String? profitabilityQuality,
    String? profitabilityBlocker,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PortfolioAssetEntity(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      ticker: ticker ?? this.ticker,
      name: name ?? this.name,
      assetClass: assetClass ?? this.assetClass,
      sector: sector ?? this.sector,
      currency: currency ?? this.currency,
      quantity: quantity ?? this.quantity,
      avgPrice: avgPrice ?? this.avgPrice,
      currentPrice: currentPrice ?? this.currentPrice,
      fxRate: fxRate ?? this.fxRate,
      fxCoverage: fxCoverage ?? this.fxCoverage,
      balanceBrl: balanceBrl ?? this.balanceBrl,
      investedBrl: investedBrl ?? this.investedBrl,
      priceChangePct: priceChangePct ?? this.priceChangePct,
      personalReturnPct: personalReturnPct ?? this.personalReturnPct,
      personalReturnStatus: personalReturnStatus ?? this.personalReturnStatus,
      weightPct: weightPct ?? this.weightPct,
      targetPct: targetPct ?? this.targetPct,
      dy12m: dy12m ?? this.dy12m,
      yoc12m: yoc12m ?? this.yoc12m,
      lastQuoteLabel: lastQuoteLabel ?? this.lastQuoteLabel,
      brandBg: brandBg ?? this.brandBg,
      brandFg: brandFg ?? this.brandFg,
      brandCode: brandCode ?? this.brandCode,
      sparkline: sparkline ?? this.sparkline,
      customProductId: customProductId ?? this.customProductId,
      yieldCurve: yieldCurve ?? this.yieldCurve,
      manualBalanceBrl: manualBalanceBrl ?? this.manualBalanceBrl,
      displayProfile: displayProfile ?? this.displayProfile,
      dailyChangePct: clearDailyChange
          ? null
          : dailyChangePct ?? this.dailyChangePct,
      investedNative: investedNative ?? this.investedNative,
      balanceNative: balanceNative ?? this.balanceNative,
      grossProfitBrl: grossProfitBrl ?? this.grossProfitBrl,
      grossProfitPct: grossProfitPct ?? this.grossProfitPct,
      estimatedIrRatePct: estimatedIrRatePct ?? this.estimatedIrRatePct,
      estimatedIrBrl: estimatedIrBrl ?? this.estimatedIrBrl,
      netBalanceBrl: netBalanceBrl ?? this.netBalanceBrl,
      netProfitBrl: netProfitBrl ?? this.netProfitBrl,
      netProfitPct: netProfitPct ?? this.netProfitPct,
      variationPct: variationPct ?? this.variationPct,
      profitabilityPct: profitabilityPct ?? this.profitabilityPct,
      totalDividendsBrl: totalDividendsBrl ?? this.totalDividendsBrl,
      pricing: pricing,
      profitabilityMethod: profitabilityMethod ?? this.profitabilityMethod,
      profitabilityQuality: profitabilityQuality ?? this.profitabilityQuality,
      profitabilityBlocker: profitabilityBlocker ?? this.profitabilityBlocker,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    pricing,
    id,
    ownerId,
    ticker,
    name,
    assetClass,
    sector,
    currency,
    quantity,
    avgPrice,
    currentPrice,
    fxRate,
    fxCoverage,
    balanceBrl,
    investedBrl,
    priceChangePct,
    dailyChangePct,
    personalReturnPct,
    personalReturnStatus,
    weightPct,
    targetPct,
    dy12m,
    yoc12m,
    lastQuoteLabel,
    brandBg,
    brandFg,
    brandCode,
    sparkline,
    customProductId,
    yieldCurve,
    profitabilityPct,
    profitabilityMethod,
    profitabilityQuality,
    profitabilityBlocker,
    createdAt,
    updatedAt,
  ];
}
