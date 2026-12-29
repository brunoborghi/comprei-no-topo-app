import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/journey_digest.dart';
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
  Future<Result<AiStatusEntity>> fetchAiStatus();

  Future<Result<AiAssetAnalysisEntity>> analyzeAsset({
    required PortfolioAssetEntity asset,
    Map<String, dynamic>? valuation,
    CancellationSignal? cancellation,
    bool forceRefresh = false,
  });

  Future<Result<AiMarketBriefingEntity>> generateMarketBriefing({
    required List<String> portfolioTickers,
    required Map<String, double> allocationSummary,
    required List<String> headlines,
    required List<Map<String, dynamic>> focus,
    JourneyDigest? journey,
    CancellationSignal? cancellation,
    bool forceRefresh = false,
  });

  Future<Result<ParsedFileOutcome>> parseLocalFile({
    required String fileName,
    required Uint8List bytes,
  });

  Future<Result<ImportProposalEntity>> analyzeImportWithAi({
    required String fileName,
    required String fileType,
    CancellationSignal? cancellation,
    required List<ParsedSheetData> sheets,
  });
}
