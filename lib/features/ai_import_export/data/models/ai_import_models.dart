import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';

/// DTOs aligned 1:1 with `openspec/contracts/openapi.yaml` (`/api/ai/*`).
final class AiStatusModel {
  const AiStatusModel({required this.entity});

  final AiStatusEntity entity;

  factory AiStatusModel.fromJson(Map<String, dynamic> json) {
    return AiStatusModel(
      entity: AiStatusEntity(
        configured: (json['configured'] as bool?) ?? false,
        primaryModel: (json['primaryModel'] as String?) ?? 'gemini-4-hydrogen',
        fallbackModel:
            (json['fallbackModel'] as String?) ?? 'gemini-3.5-flash-lite',
        primaryInCooldown: (json['primaryInCooldown'] as bool?) ?? false,
        tier: (json['tier'] as String?) ?? 'free',
        cacheEntries:
            (json['cacheEntries'] is num) ? (json['cacheEntries'] as num).toInt() : 0,
      ),
    );
  }
}

final class AiAssetAnalysisModel {
  const AiAssetAnalysisModel({required this.entity});

  final AiAssetAnalysisEntity entity;

  factory AiAssetAnalysisModel.fromJson(Map<String, dynamic> json) {
    final body = (json['analysis'] is Map<String, dynamic>)
        ? json['analysis'] as Map<String, dynamic>
        : json;

    return AiAssetAnalysisModel(
      entity: AiAssetAnalysisEntity(
        summary: json['insufficientData'] == true
            ? 'DRE insuficiente para análise histórica. ${body['summary'] ?? ''}'
            : (body['summary'] as String?) ?? '',
        strengths: _strList(body['strengths']),
        risks: _strList(body['risks']),
        valuationRead: (body['valuationRead'] as String?) ?? '',
        dividendRead: (body['dividendRead'] as String?) ?? '',
        verdictLabel: (body['verdictLabel'] as String?) ?? 'Análise concluída',
        generatedAt: _parseDate(json['generatedAt']),
        model: (json['model'] as String?) ?? 'gemini-4-hydrogen',
        usedFallback: (json['usedFallback'] as bool?) ?? false,
        cached: (json['cached'] as bool?) ?? false,
      ),
    );
  }
}

final class AiMarketBriefingModel {
  const AiMarketBriefingModel({required this.entity});

  final AiMarketBriefingEntity entity;

  factory AiMarketBriefingModel.fromJson(Map<String, dynamic> json) {
    final body = (json['briefing'] is Map<String, dynamic>)
        ? json['briefing'] as Map<String, dynamic>
        : json;

    return AiMarketBriefingModel(
      entity: AiMarketBriefingEntity(
        headline: (body['headline'] as String?) ?? 'Resumo de Mercado',
        summary: (body['summary'] as String?) ?? '',
        sentiment: (body['sentiment'] as String?) ?? 'Neutro',
        macroHighlights: _strList(body['macroHighlights']),
        portfolioImpact: (body['portfolioImpact'] as String?) ?? '',
        watchToday: _strList(body['watchToday']),
        generatedAt: _parseDate(body['generatedAt'] ?? json['generatedAt']),
        model: (body['model'] as String?) ??
            (json['model'] as String?) ??
            'gemini-4-hydrogen',
        usedFallback:
            (body['usedFallback'] as bool?) ?? (json['usedFallback'] as bool?) ?? false,
        cached: (body['cached'] as bool?) ?? (json['cached'] as bool?) ?? false,
      ),
    );
  }
}

final class ImportProposalModel {
  const ImportProposalModel({required this.entity});

  final ImportProposalEntity entity;

  factory ImportProposalModel.fromJson(Map<String, dynamic> json) {
    final prop = (json['proposal'] is Map<String, dynamic>)
        ? json['proposal'] as Map<String, dynamic>
        : json;

    final rawSheets = prop['sheets'] as List<dynamic>? ?? const [];
    final sheets = rawSheets.whereType<Map<String, dynamic>>().map((s) {
      final rawColMap = s['columnMap'] as Map<String, dynamic>? ?? const {};
      final colMap = <String, String>{
        for (final e in rawColMap.entries)
          if (e.value != null && e.value.toString().trim().isNotEmpty)
            e.key: e.value.toString().trim(),
      };
      return ImportSheetMappingEntity(
        sheetName: (s['sheetName'] as String?) ?? 'Planilha',
        category: (s['category'] as String?) ?? 'transactions',
        confidence: (s['confidence'] as String?) ?? 'media',
        notes: (s['notes'] as String?) ?? '',
        currency: (s['currency'] as String?) ?? 'BRL',
        defaultAssetClass: (s['defaultAssetClass'] as String?) ?? 'Ações BR',
        defaultTransactionType: (s['defaultTransactionType'] as String?) ?? 'Compra',
        columnMap: colMap,
      );
    }).toList(growable: false);

    return ImportProposalModel(
      entity: ImportProposalEntity(
        detectedSource: (prop['detectedSource'] as String?) ?? 'Arquivo Externo',
        summary: (prop['summary'] as String?) ?? '',
        sheets: sheets,
        model: (json['model'] as String?) ?? 'gemini-4-hydrogen',
        usedFallback: (json['usedFallback'] as bool?) ?? false,
        generatedAt: _parseDate(json['generatedAt']),
      ),
    );
  }
}

List<String> _strList(Object? raw) {
  if (raw is! List) return const [];
  return raw
      .map((e) => e.toString().trim())
      .where((e) => e.isNotEmpty)
      .toList(growable: false);
}

DateTime _parseDate(Object? raw) {
  if (raw is String) {
    return DateTime.tryParse(raw)?.toUtc() ?? DateTime.now().toUtc();
  }
  return DateTime.now().toUtc();
}
