import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:equatable/equatable.dart';

/// BFF-driven display contract per asset class.
/// Mirrors `AssetDisplayProfile` from the `.NET 10` API.
final class AssetDisplayProfileEntity extends Equatable {
  const AssetDisplayProfileEntity({
    required this.profileKind,
    required this.hasUnitPrice,
    required this.hasQuantity,
    required this.hasAvgPrice,
    required this.hasDailyChange,
    required this.hasGrossAndNetYield,
    required this.hasScore,
    required this.hasValuation,
    required this.hasMultiples,
    required this.hasDividends,
    required this.hasAiAnalysis,
    required this.hasLiveChart,
    required this.tabs,
  });

  final String profileKind;
  final bool hasUnitPrice;
  final bool hasQuantity;
  final bool hasAvgPrice;
  final bool hasDailyChange;
  final bool hasGrossAndNetYield;
  final bool hasScore;
  final bool hasValuation;
  final bool hasMultiples;
  final bool hasDividends;
  final bool hasAiAnalysis;
  final bool hasLiveChart;
  final List<String> tabs;

  bool get isFixedIncome => profileKind == 'fixed_income';
  bool get isTreasury => profileKind == 'treasury';
  bool get isCrypto => profileKind == 'crypto';
  bool get isEtf => profileKind == 'etf';
  bool get isFii => profileKind == 'fii';

  factory AssetDisplayProfileEntity.fromJson(
    Map<String, dynamic> map, {
    required AssetClass fallbackClass,
  }) {
    final fallback = AssetDisplayProfileEntity.fallbackForAssetClass(
      fallbackClass,
    );
    final rawTabs = map['tabs'];
    final tabs = rawTabs is List
        ? rawTabs.map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
        : fallback.tabs;

    return AssetDisplayProfileEntity(
      profileKind: (map['profileKind'] as String?)?.trim().isNotEmpty == true
          ? (map['profileKind'] as String).trim()
          : fallback.profileKind,
      hasUnitPrice: map['hasUnitPrice'] is bool
          ? map['hasUnitPrice'] as bool
          : fallback.hasUnitPrice,
      hasQuantity: map['hasQuantity'] is bool
          ? map['hasQuantity'] as bool
          : fallback.hasQuantity,
      hasAvgPrice: map['hasAvgPrice'] is bool
          ? map['hasAvgPrice'] as bool
          : fallback.hasAvgPrice,
      hasDailyChange: map['hasDailyChange'] is bool
          ? map['hasDailyChange'] as bool
          : fallback.hasDailyChange,
      hasGrossAndNetYield: map['hasGrossAndNetYield'] is bool
          ? map['hasGrossAndNetYield'] as bool
          : fallback.hasGrossAndNetYield,
      hasScore: map['hasScore'] is bool
          ? map['hasScore'] as bool
          : fallback.hasScore,
      hasValuation: map['hasValuation'] is bool
          ? map['hasValuation'] as bool
          : fallback.hasValuation,
      hasMultiples: map['hasMultiples'] is bool
          ? map['hasMultiples'] as bool
          : fallback.hasMultiples,
      hasDividends: map['hasDividends'] is bool
          ? map['hasDividends'] as bool
          : fallback.hasDividends,
      hasAiAnalysis: map['hasAiAnalysis'] is bool
          ? map['hasAiAnalysis'] as bool
          : fallback.hasAiAnalysis,
      hasLiveChart: map['hasLiveChart'] is bool
          ? map['hasLiveChart'] as bool
          : fallback.hasLiveChart,
      tabs: tabs.isEmpty ? fallback.tabs : tabs,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'profileKind': profileKind,
    'hasUnitPrice': hasUnitPrice,
    'hasQuantity': hasQuantity,
    'hasAvgPrice': hasAvgPrice,
    'hasDailyChange': hasDailyChange,
    'hasGrossAndNetYield': hasGrossAndNetYield,
    'hasScore': hasScore,
    'hasValuation': hasValuation,
    'hasMultiples': hasMultiples,
    'hasDividends': hasDividends,
    'hasAiAnalysis': hasAiAnalysis,
    'hasLiveChart': hasLiveChart,
    'tabs': tabs,
  };

  /// Deterministic fallback matching `.NET 10` `AssetDisplayProfileResolver`
  /// for cached/legacy snapshots before reconciliation.
  factory AssetDisplayProfileEntity.fallbackForAssetClass(AssetClass cls) {
    return switch (cls) {
      AssetClass.etfs => const AssetDisplayProfileEntity(
        profileKind: 'etf',
        hasUnitPrice: true,
        hasQuantity: true,
        hasAvgPrice: true,
        hasDailyChange: true,
        hasGrossAndNetYield: false,
        hasScore: false,
        hasValuation: false,
        hasMultiples: false,
        hasDividends: true,
        hasAiAnalysis: true,
        hasLiveChart: true,
        tabs: ['dividends_statement'],
      ),
      AssetClass.acoesBr => const AssetDisplayProfileEntity(
        profileKind: 'equities_br',
        hasUnitPrice: true,
        hasQuantity: true,
        hasAvgPrice: true,
        hasDailyChange: true,
        hasGrossAndNetYield: false,
        hasScore: true,
        hasValuation: true,
        hasMultiples: true,
        hasDividends: true,
        hasAiAnalysis: true,
        hasLiveChart: true,
        tabs: ['valuation', 'multiples', 'dividends_statement'],
      ),
      AssetClass.fiis => const AssetDisplayProfileEntity(
        profileKind: 'fii',
        hasUnitPrice: true,
        hasQuantity: true,
        hasAvgPrice: true,
        hasDailyChange: true,
        hasGrossAndNetYield: false,
        hasScore: true,
        hasValuation: true,
        hasMultiples: true,
        hasDividends: true,
        hasAiAnalysis: true,
        hasLiveChart: true,
        tabs: ['valuation', 'fii_raiox', 'dividends_statement'],
      ),
      // O perfil de FII sem a aba de vacância, imóveis e FFO.
      AssetClass.fundosListados => const AssetDisplayProfileEntity(
        profileKind: 'fii',
        hasUnitPrice: true,
        hasQuantity: true,
        hasAvgPrice: true,
        hasDailyChange: true,
        hasGrossAndNetYield: false,
        hasScore: true,
        hasValuation: true,
        hasMultiples: true,
        hasDividends: true,
        hasAiAnalysis: true,
        hasLiveChart: true,
        tabs: ['valuation', 'dividends_statement'],
      ),
      AssetClass.stocksEua ||
      AssetClass.bdrs => const AssetDisplayProfileEntity(
        profileKind: 'equities_intl',
        hasUnitPrice: true,
        hasQuantity: true,
        hasAvgPrice: true,
        hasDailyChange: true,
        hasGrossAndNetYield: false,
        hasScore: true,
        hasValuation: true,
        hasMultiples: true,
        hasDividends: true,
        hasAiAnalysis: true,
        hasLiveChart: true,
        tabs: ['valuation', 'multiples', 'dividends_statement'],
      ),
      AssetClass.rendaFixa ||
      AssetClass.previdenciaOutros => const AssetDisplayProfileEntity(
        profileKind: 'fixed_income',
        hasUnitPrice: false,
        hasQuantity: false,
        hasAvgPrice: false,
        hasDailyChange: false,
        hasGrossAndNetYield: true,
        hasScore: false,
        hasValuation: false,
        hasMultiples: false,
        hasDividends: false,
        hasAiAnalysis: false,
        hasLiveChart: false,
        tabs: ['statement'],
      ),
      AssetClass.tesouro => const AssetDisplayProfileEntity(
        profileKind: 'treasury',
        hasUnitPrice: true,
        hasQuantity: true,
        hasAvgPrice: true,
        hasDailyChange: false,
        hasGrossAndNetYield: true,
        hasScore: false,
        hasValuation: false,
        hasMultiples: false,
        hasDividends: false,
        hasAiAnalysis: false,
        hasLiveChart: false,
        tabs: ['statement'],
      ),
      AssetClass.cripto => const AssetDisplayProfileEntity(
        profileKind: 'crypto',
        hasUnitPrice: true,
        hasQuantity: true,
        hasAvgPrice: true,
        hasDailyChange: true,
        hasGrossAndNetYield: false,
        hasScore: false,
        hasValuation: false,
        hasMultiples: false,
        hasDividends: false,
        hasAiAnalysis: false,
        hasLiveChart: true,
        tabs: ['statement'],
      ),
    };
  }

  @override
  List<Object?> get props => [
    profileKind,
    hasUnitPrice,
    hasQuantity,
    hasAvgPrice,
    hasDailyChange,
    hasGrossAndNetYield,
    hasScore,
    hasValuation,
    hasMultiples,
    hasDividends,
    hasAiAnalysis,
    hasLiveChart,
    tabs,
  ];
}
