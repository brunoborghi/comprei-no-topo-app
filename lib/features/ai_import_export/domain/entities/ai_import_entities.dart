import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';
import 'package:equatable/equatable.dart';

final class AiStatusEntity extends Equatable {
  const AiStatusEntity({
    required this.configured,
    required this.primaryModel,
    required this.fallbackModel,
    required this.primaryInCooldown,
    required this.tier,
    required this.cacheEntries,
  });

  final bool configured;
  final String primaryModel;
  final String fallbackModel;
  final bool primaryInCooldown;
  final String tier;
  final int cacheEntries;

  @override
  List<Object?> get props => [
    configured,
    primaryModel,
    fallbackModel,
    primaryInCooldown,
    tier,
    cacheEntries,
  ];
}

final class AiAssetAnalysisEntity extends Equatable {
  const AiAssetAnalysisEntity({
    required this.summary,
    required this.strengths,
    required this.risks,
    required this.valuationRead,
    required this.dividendRead,
    required this.verdictLabel,
    required this.generatedAt,
    required this.model,
    required this.usedFallback,
    required this.cached,
  });

  final String summary;
  final List<String> strengths;
  final List<String> risks;
  final String valuationRead;
  final String dividendRead;
  final String verdictLabel;
  final DateTime generatedAt;
  final String model;
  final bool usedFallback;
  final bool cached;

  @override
  List<Object?> get props => [
    summary,
    strengths,
    risks,
    valuationRead,
    dividendRead,
    verdictLabel,
    generatedAt,
    model,
    usedFallback,
    cached,
  ];
}

final class AiMarketBriefingEntity extends Equatable {
  const AiMarketBriefingEntity({
    required this.headline,
    required this.summary,
    required this.sentiment,
    required this.macroHighlights,
    required this.portfolioImpact,
    required this.watchToday,
    required this.generatedAt,
    required this.model,
    required this.usedFallback,
    required this.cached,
    this.journeyNote,
  });

  final String headline;
  final String summary;
  final String sentiment;
  final List<String> macroHighlights;
  final String portfolioImpact;
  final List<String> watchToday;
  final DateTime generatedAt;
  final String model;
  final bool usedFallback;
  final bool cached;

  /// A nota da Travessia, já conferida por `checkAiJourneyNote`. Nula sem nota:
  /// a API ainda não a envia.
  final String? journeyNote;

  @override
  List<Object?> get props => [
    headline,
    summary,
    sentiment,
    macroHighlights,
    portfolioImpact,
    watchToday,
    generatedAt,
    model,
    usedFallback,
    cached,
    journeyNote,
  ];
}

final class ParsedSheetData extends Equatable {
  const ParsedSheetData({
    required this.sheetName,
    required this.headers,
    required this.rows,
  });

  final String sheetName;
  final List<String> headers;
  final List<Map<String, dynamic>> rows;

  List<Map<String, dynamic>> get sampleRows =>
      rows.take(12).toList(growable: false);

  @override
  List<Object?> get props => [sheetName, headers, rows];
}

final class ImportSheetMappingEntity extends Equatable {
  const ImportSheetMappingEntity({
    required this.sheetName,
    required this.category,
    required this.confidence,
    required this.notes,
    required this.currency,
    required this.defaultAssetClass,
    required this.defaultTransactionType,
    required this.columnMap,
  });

  final String sheetName;

  /// `transactions`, `positions`, `dividends`, `custom_products`, `ignore`
  final String category;

  /// `alta`, `media`, `baixa`
  final String confidence;
  final String notes;
  final String currency;
  final String defaultAssetClass;
  final String defaultTransactionType;
  final Map<String, String> columnMap;

  @override
  List<Object?> get props => [
    sheetName,
    category,
    confidence,
    notes,
    currency,
    defaultAssetClass,
    defaultTransactionType,
    columnMap,
  ];
}

final class ImportProposalEntity extends Equatable {
  const ImportProposalEntity({
    required this.detectedSource,
    required this.summary,
    required this.sheets,
    required this.model,
    required this.usedFallback,
    required this.generatedAt,
  });

  final String detectedSource;
  final String summary;
  final List<ImportSheetMappingEntity> sheets;
  final String model;
  final bool usedFallback;
  final DateTime generatedAt;

  @override
  List<Object?> get props => [
    detectedSource,
    summary,
    sheets,
    model,
    usedFallback,
    generatedAt,
  ];
}

enum ImportMatchStatus {
  novo('Novo'),
  duplicado('Duplicado'),
  conflito('Conflito');

  const ImportMatchStatus(this.label);
  final String label;
}

enum ImportRowAction {
  revisar('Escolha uma ação'),
  importar('Importar'),
  mesclar('Mesclar'),
  ignorar('Ignorar');

  const ImportRowAction(this.label);
  final String label;
}

final class ImportPreviewRowEntity extends Equatable {
  const ImportPreviewRowEntity({
    required this.rowId,
    required this.sheetName,
    required this.category,
    required this.ticker,
    required this.name,
    required this.date,
    required this.type,
    required this.assetClass,
    required this.quantity,
    required this.unitPrice,
    required this.totalBrl,
    required this.feesBrl,
    required this.notes,
    required this.matchStatus,
    required this.action,
    required this.reason,
    this.yieldCurve,
    this.currency = CurrencyCode.brl,
    this.externalId,
    this.eventFactor,
    this.isConversion = false,
  });

  final String rowId;
  final String sheetName;
  final String category;
  final String ticker;
  final String name;
  final String date;
  final TransactionType type;
  final AssetClass assetClass;
  final double quantity;
  final double unitPrice;
  final double totalBrl;
  final double feesBrl;
  final String notes;
  final YieldCurveConfig? yieldCurve;
  final CurrencyCode currency;
  final String? externalId;
  final double? eventFactor;
  final bool isConversion;
  PortfolioTransactionEntity toImportTransaction(
    String ownerId,
    DateTime now,
  ) => PortfolioTransactionEntity(
    id: rowId,
    ownerId: ownerId,
    date: date,
    group: importGroup,
    type: type,
    ticker: ticker,
    assetClass: assetClass,
    quantity: quantity,
    unitPrice: unitPrice,
    totalBrl: totalBrl,
    feesBrl: feesBrl,
    status: 'Confirmado',
    notes: notes,
    yieldCurve: yieldCurve,
    currency: currency,
    externalId: externalId,
    eventFactor: eventFactor,
    createdAt: now,
    updatedAt: now,
  );
  TransactionGroup get importGroup =>
      isConversion ? TransactionGroup.conversao : type.defaultGroup;
  final ImportMatchStatus matchStatus;
  final ImportRowAction action;
  final String reason;

  ImportPreviewRowEntity copyWith({
    String? ticker,
    String? name,
    String? date,
    TransactionType? type,
    AssetClass? assetClass,
    double? quantity,
    double? unitPrice,
    double? totalBrl,
    double? feesBrl,
    String? notes,
    YieldCurveConfig? yieldCurve,
    CurrencyCode? currency,
    String? externalId,
    double? eventFactor,
    ImportMatchStatus? matchStatus,
    ImportRowAction? action,
    String? reason,
  }) {
    return ImportPreviewRowEntity(
      rowId: rowId,
      sheetName: sheetName,
      category: category,
      ticker: ticker ?? this.ticker,
      name: name ?? this.name,
      date: date ?? this.date,
      type: type ?? this.type,
      assetClass: assetClass ?? this.assetClass,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      totalBrl: totalBrl ?? this.totalBrl,
      feesBrl: feesBrl ?? this.feesBrl,
      notes: notes ?? this.notes,
      yieldCurve: yieldCurve ?? this.yieldCurve,
      currency: currency ?? this.currency,
      externalId: externalId ?? this.externalId,
      eventFactor: eventFactor ?? this.eventFactor,
      isConversion: isConversion,
      matchStatus: matchStatus ?? this.matchStatus,
      action: action ?? this.action,
      reason: reason ?? this.reason,
    );
  }

  @override
  List<Object?> get props => [
    rowId,
    sheetName,
    category,
    ticker,
    name,
    date,
    type,
    assetClass,
    quantity,
    unitPrice,
    totalBrl,
    feesBrl,
    notes,
    yieldCurve,
    currency,
    externalId,
    eventFactor,
    isConversion,
    matchStatus,
    action,
    reason,
  ];
}

enum ExportFormat {
  xlsxMultiSheet('Planilha Excel (.xlsx)'),
  csvPosicoes('CSV PT-BR — Posições'),
  csvExtrato('CSV PT-BR — Extrato'),
  csvProventos('CSV PT-BR — Proventos'),
  jsonBackup('Backup da carteira (.json)');

  const ExportFormat(this.label);
  final String label;
}
