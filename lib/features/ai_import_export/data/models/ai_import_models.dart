import 'package:comprei_no_topo_app/core/contracts/journey_digest.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/ai_journey_note_check.dart';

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
        cacheEntries: (json['cacheEntries'] is num)
            ? (json['cacheEntries'] as num).toInt()
            : 0,
      ),
    );
  }
}

// Older clients received a flat result. A present envelope must be valid
// on its own, even if other fields exist at the top level.
Map<String, dynamic> _content(Map<String, dynamic> json, String key) {
  if (!json.containsKey(key)) return json;
  final body = json[key];
  if (body is Map<String, dynamic>) return body;
  throw FormatException(key);
}

String _text(Object? raw) {
  if (raw is String && raw.trim().isNotEmpty) return raw;
  throw const FormatException('Texto de IA inválido');
}

List<String> _items(Object? raw) {
  if (raw is! List) throw const FormatException('Lista de IA inválida');
  return List<String>.unmodifiable(raw.map((item) => _text(item).trim()));
}

bool _flag(Map<String, dynamic> json, String key) {
  if (!json.containsKey(key)) return false;
  final value = json[key];
  if (value is bool) return value;
  throw FormatException(key);
}

final class AiAssetAnalysisModel {
  const AiAssetAnalysisModel({required this.entity});

  final AiAssetAnalysisEntity entity;

  factory AiAssetAnalysisModel.fromJson(Map<String, dynamic> json) {
    final body = _content(json, 'analysis');
    final summary = _text(body['summary']);
    return AiAssetAnalysisModel(
      entity: AiAssetAnalysisEntity(
        summary: _flag(json, 'insufficientData')
            ? 'DRE insuficiente para análise histórica. $summary'
            : summary,
        strengths: _items(body['strengths']),
        risks: _items(body['risks']),
        valuationRead: _text(body['valuationRead']),
        dividendRead: _text(body['dividendRead']),
        verdictLabel: _text(body['verdictLabel']),
        generatedAt: json.containsKey('generatedAt')
            ? DateTime.parse(_text(json['generatedAt'])).toUtc()
            : _parseDate(null),
        model: json.containsKey('model')
            ? _text(json['model'])
            : 'gemini-4-hydrogen',
        usedFallback: _flag(json, 'usedFallback'),
        cached: _flag(json, 'cached'),
      ),
    );
  }
}

/// `journey` do pedido do boletim. O que não se sabe não vai.
Map<String, dynamic> journeyDigestJson(JourneyDigest digest) => {
  'pins': [
    for (final pin in digest.pins)
      {
        'kind': pin.kind,
        'date': pin.date.toIso8601String().substring(0, 10),
        'ticker': ?pin.ticker,
        'pct': ?pin.pct,
        'count': ?pin.count,
      },
  ],
  'crossing': ?digest.crossing,
  'overcome': ?digest.overcome,
  'streakMonths': ?digest.streakMonths,
  'nextStepPct': ?digest.nextStepPct,
  'playful': digest.playful,
};

final class AiMarketBriefingModel {
  const AiMarketBriefingModel({required this.entity, this.noteIssue});

  final AiMarketBriefingEntity entity;

  /// Por que a nota recebida foi descartada. O boletim continua válido.
  final AiJourneyNoteIssue? noteIssue;

  factory AiMarketBriefingModel.fromJson(Map<String, dynamic> json) {
    final body = _content(json, 'briefing');
    final sentiment = _text(body['sentiment']);
    if (!const {
      'Construtivo',
      'Neutro',
      'Cauteloso',
      'Volátil',
    }.contains(sentiment)) {
      throw const FormatException('Sentimento de mercado inválido');
    }
    final metadata = identical(body, json) ? body : {...json, ...body};
    final (:note, :issue) = checkAiJourneyNote(body['journeyNote']);
    return AiMarketBriefingModel(
      noteIssue: issue,
      entity: AiMarketBriefingEntity(
        headline: _text(body['headline']),
        summary: _text(body['summary']),
        sentiment: sentiment,
        macroHighlights: _items(body['macroHighlights']),
        portfolioImpact: _text(body['portfolioImpact']),
        watchToday: _items(body['watchToday']),
        generatedAt: DateTime.parse(_text(metadata['generatedAt'])).toUtc(),
        model: _text(metadata['model']),
        usedFallback: _flag(metadata, 'usedFallback'),
        cached: _flag(metadata, 'cached'),
        journeyNote: note,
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
    final sheets = rawSheets
        .whereType<Map<String, dynamic>>()
        .map((s) {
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
            defaultAssetClass:
                (s['defaultAssetClass'] as String?) ?? 'Ações BR',
            defaultTransactionType:
                (s['defaultTransactionType'] as String?) ?? 'Compra',
            columnMap: colMap,
          );
        })
        .toList(growable: false);

    return ImportProposalModel(
      entity: ImportProposalEntity(
        detectedSource:
            (prop['detectedSource'] as String?) ?? 'Arquivo Externo',
        summary: (prop['summary'] as String?) ?? '',
        sheets: sheets,
        model: (json['model'] as String?) ?? 'gemini-4-hydrogen',
        usedFallback: (json['usedFallback'] as bool?) ?? false,
        generatedAt: _parseDate(json['generatedAt']),
      ),
    );
  }
}

DateTime _parseDate(Object? raw) {
  if (raw is String) {
    return DateTime.tryParse(raw)?.toUtc() ?? DateTime.now().toUtc();
  }
  return DateTime.now().toUtc();
}
