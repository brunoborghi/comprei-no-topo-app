import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/investidor10_preset_detector.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';

/// Result of attempting deterministic preset detection on parsed CSV/XLSX sheets.
sealed class PresetDetectionOutcome {
  const PresetDetectionOutcome();
}

/// A registered preset matched the file and produced canonical preview rows.
final class PresetMatched extends PresetDetectionOutcome {
  const PresetMatched({
    required this.presetId,
    required this.sourceLabel,
    required this.rows,
  });

  final String presetId;
  final String sourceLabel;
  final List<ImportPreviewRowEntity> rows;
}

/// A registered preset recognized the file as an unsupported export type
/// (e.g., positions-only or dividends-only CSV, violating Movimentações-Only).
final class PresetRejectedFile extends PresetDetectionOutcome {
  const PresetRejectedFile({
    required this.presetId,
    required this.reason,
  });

  final String presetId;
  final String reason;
}

/// Pluggable contract for deterministic CSV/XLSX format presets (Level 1).
/// Any file not matched by registered detectors automatically falls through
/// to Gemini AI + local heuristic mapping (Level 2).
abstract interface class ImportPresetDetector {
  String get id;
  String get displayName;

  bool canHandle(List<ParsedSheetData> sheets);

  PresetDetectionOutcome parse({
    required List<ParsedSheetData> sheets,
    required PortfolioSnapshot existingSnapshot,
  });
}

/// Extensible registry of deterministic import format detectors.
final class ImportPresetRegistry {
  const ImportPresetRegistry({
    this.detectors = const [Investidor10PresetDetector()],
  });

  final List<ImportPresetDetector> detectors;

  PresetDetectionOutcome? tryDetect({
    required List<ParsedSheetData> sheets,
    required PortfolioSnapshot existingSnapshot,
  }) {
    for (final detector in detectors) {
      if (detector.canHandle(sheets)) {
        return detector.parse(
          sheets: sheets,
          existingSnapshot: existingSnapshot,
        );
      }
    }
    return null;
  }
}
