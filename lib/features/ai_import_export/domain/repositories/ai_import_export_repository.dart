import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';

final class ParsedFileOutcome {
  const ParsedFileOutcome({
    required this.fileName,
    required this.fileType,
    required this.sheets,
    this.nativeBackupSnapshot,
  });

  final String fileName;
  final String fileType;
  final List<ParsedSheetData> sheets;
  final PortfolioSnapshot? nativeBackupSnapshot;

  bool get isNativeBackup => nativeBackupSnapshot != null;
}

abstract interface class AiImportExportRepository {
  Future<Result<AiStatusEntity>> fetchAiStatus({Future<void>? cancelled});

  Future<Result<AiAssetAnalysisEntity>> analyzeAsset({
    required PortfolioAssetEntity asset,
    Map<String, dynamic>? valuation,
    bool forceRefresh = false,
    Future<void>? cancelled,
  });

  Future<Result<AiMarketBriefingEntity>> generateMarketBriefing({
    required List<String> portfolioTickers,
    required Map<String, double> allocationSummary,
    required List<String> headlines,
    required List<Map<String, dynamic>> focus,
    bool forceRefresh = false,
    Future<void>? cancelled,
  });

  Future<Result<ParsedFileOutcome>> parseLocalFile({
    required String fileName,
    required Uint8List bytes,
  });

  Future<Result<ImportProposalEntity>> analyzeImportWithAi({
    required String fileName,
    required String fileType,
    required List<ParsedSheetData> sheets,
    Future<void>? cancelled,
  });

  Future<Result<String>> exportPortfolio({
    required PortfolioSnapshot snapshot,
    required ExportFormat format,
  });
}
