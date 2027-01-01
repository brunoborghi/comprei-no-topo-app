import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/journey_digest.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_failures.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/network/dio_client.dart';
import 'package:comprei_no_topo_app/features/insights/data/datasources/insights_api.dart';
import 'package:comprei_no_topo_app/features/insights/data/models/insights_models.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/ai_budget.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/earnings_note.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight_digest.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/letter.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/thesis.dart';
import 'package:comprei_no_topo_app/features/insights/domain/repositories/insights_repository.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: InsightsRepository)
class InsightsRepositoryImpl implements InsightsRepository {
  const InsightsRepositoryImpl(this._api);
  final InsightsApi _api;

  @override
  Future<Result<AiBudget>> loadBudget(
    String ownerId, {
    CancellationSignal? signal,
  }) => _read(ownerId, () => _api.budget(ownerId, signal), aiBudgetFromJson);

  @override
  Future<Result<Set<String>>> loadSeenFindings(
    String ownerId, {
    CancellationSignal? signal,
  }) => _read(
    ownerId,
    () => _api.seenFindings(ownerId, signal),
    seenFindingsFromJson,
  );

  @override
  Future<Result<Set<String>>> markFindingsSeen(
    String ownerId,
    List<String> ids, {
    CancellationSignal? signal,
  }) => _read(
    ownerId,
    () => _api.markFindingsSeen(ownerId, ids, signal),
    seenFindingsFromJson,
  );

  @override
  Future<Result<List<Letter>>> loadLetters(
    String ownerId, {
    CancellationSignal? signal,
  }) => _read(ownerId, () => _api.letters(ownerId, signal), lettersFromJson);

  @override
  Future<Result<AiAnswer<Letter?>>> writeLetter(
    String ownerId, {
    required List<InsightDigestItem> findings,
    required JourneyDigest? journey,
    required bool playful,
    CancellationSignal? signal,
  }) => _read(
    ownerId,
    () => _api.writeLetter(
      ownerId,
      letterRequestJson(findings: findings, journey: journey, playful: playful),
      signal,
    ),
    letterAnswerFromJson,
    asksModel: true,
  );

  @override
  Future<Result<AiAnswer<QuestionExplanation>>> explain(
    String ownerId, {
    required QuestionId question,
    required int revision,
    required Map<String, Object> facts,
    CancellationSignal? signal,
  }) => _read(
    ownerId,
    () => _api.explain(ownerId, {
      'question': question.id,
      'revision': revision,
      'facts': facts,
    }, signal),
    (body) => explanationFromJson(body, question),
    asksModel: true,
  );

  @override
  Future<Result<List<Thesis>>> loadTheses(
    String ownerId, {
    CancellationSignal? signal,
  }) => _read(ownerId, () => _api.theses(ownerId, signal), thesesFromJson);

  @override
  Future<Result<Thesis>> saveThesis(
    String ownerId,
    String ticker, {
    required String text,
    required int? baseVersion,
    CancellationSignal? signal,
  }) => _read(
    ownerId,
    () => _api.saveThesis(ownerId, ticker, {
      'text': text,
      'baseVersion': ?baseVersion,
    }, signal),
    thesisFromJson,
  );

  @override
  Future<Result<void>> deleteThesis(
    String ownerId,
    String ticker, {
    CancellationSignal? signal,
  }) => _read<void>(
    ownerId,
    () => _api.deleteThesis(ownerId, ticker, signal),
    (_) {},
  );

  @override
  Future<Result<Thesis>> checkThesis(
    String ownerId,
    String ticker, {
    required bool force,
    CancellationSignal? signal,
  }) => _read(
    ownerId,
    () => _api.checkThesis(ownerId, ticker, force, signal),
    thesisFromJson,
    asksModel: true,
  );

  @override
  Future<Result<EarningsNote>> loadEarningsNote(
    String ownerId,
    String ticker, {
    CancellationSignal? signal,
  }) => _read(
    ownerId,
    () => _api.earningsNote(ownerId, ticker, signal),
    earningsNoteFromJson,
    asksModel: true,
  );

  Future<Result<T>> _read<T>(
    String ownerId,
    Future<Object?> Function() send,
    T Function(Object?) parse, {
    bool asksModel = false,
  }) async {
    if (ownerId.trim().isEmpty) {
      return const Err(
        ValidationFailure(
          message: CntFailureCopy.sessionEnded,
          code: 'owner_missing',
        ),
      );
    }
    try {
      return Success(parse(await send()));
    } on DioException catch (error) {
      final refusal = insightRefusalOf(
        error.response?.statusCode,
        error.response?.data,
      );
      return Err(
        refusal == null
            ? DioClientFactory.mapDioException(error, isAiRoute: asksModel)
            : InsightFailure(refusal),
      );
    } on FormatException {
      return const Err(
        ServerFailure(
          message: CntFailureCopy.unavailable,
          code: 'invalid_format',
        ),
      );
    }
  }
}

/// A recusa que a API explicou, pelo código e por `reason`. Nula no que é falha
/// comum: sessão, permissão, rede ou um motivo que este app ainda não conhece.
InsightRefusal? insightRefusalOf(int? status, Object? body) {
  final reason = body is Map ? body['reason'] : null;
  return switch ((status, reason)) {
    (404, 'no_thesis') => InsightRefusal.noThesis,
    (404, 'not_owned') => InsightRefusal.notOwned,
    (404, 'not_available') => InsightRefusal.notAvailable,
    (404, 'not_applicable') => InsightRefusal.notApplicable,
    (404, 'unsupported') => InsightRefusal.unsupported,
    (409, 'stale_revision') => InsightRefusal.staleRevision,
    (409, 'stale_version') => InsightRefusal.staleVersion,
    (409, 'portfolio_conflict') => InsightRefusal.portfolioConflict,
    (422, 'unknown_question') => InsightRefusal.unknownQuestion,
    (422, 'no_facts') => InsightRefusal.noFacts,
    (422, 'invalid_ticker') => InsightRefusal.invalidTicker,
    (422, 'invalid_text') => InsightRefusal.invalidText,
    (422, 'too_many') => InsightRefusal.tooMany,
    (429, 'daily_limit') => InsightRefusal.dailyLimit,
    (429, _) => InsightRefusal.rateLimited,
    (502, 'text_rejected') => InsightRefusal.textRejected,
    (502, _) => InsightRefusal.invalidAnswer,
    (503, _) => InsightRefusal.unavailable,
    _ => null,
  };
}
