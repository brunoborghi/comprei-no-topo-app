import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/journey_digest.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/ai_budget.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/earnings_note.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight_digest.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/letter.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/thesis.dart';
import 'package:comprei_no_topo_app/features/insights/domain/repositories/insights_repository.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/ai_text_check.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/question_facts.dart';

Err<T> _refused<T>(InsightRefusal refusal) => Err(InsightFailure(refusal));

String _code(String ticker) => ticker.trim().toUpperCase();

/// As chamadas de IA que restam hoje.
class LoadAiBudget {
  const LoadAiBudget(this._repository);
  final InsightsRepository _repository;

  Future<Result<AiBudget>> call(String ownerId, {CancellationSignal? signal}) =>
      _repository.loadBudget(ownerId, signal: signal);
}

/// Os achados que a conta já viu, em qualquer aparelho.
class LoadSeenFindings {
  const LoadSeenFindings(this._repository);
  final InsightsRepository _repository;

  Future<Result<Set<String>>> call(
    String ownerId, {
    CancellationSignal? signal,
  }) => _repository.loadSeenFindings(ownerId, signal: signal);
}

/// Marca os achados exibidos, em um pedido só.
class MarkFindingsSeen {
  const MarkFindingsSeen(this._repository);
  final InsightsRepository _repository;

  /// O que a API aceita por pedido.
  static const maxAtOnce = 50;

  Future<Result<Set<String>>> call(
    String ownerId,
    Iterable<String> ids, {
    CancellationSignal? signal,
  }) => _repository.markFindingsSeen(
    ownerId,
    ids.toSet().take(maxAtOnce).toList(),
    signal: signal,
  );
}

/// As cartas guardadas, da mais nova à mais antiga, já conferidas.
class LoadLetters {
  const LoadLetters(this._repository);
  final InsightsRepository _repository;

  Future<Result<List<Letter>>> call(
    String ownerId, {
    CancellationSignal? signal,
  }) async => switch (await _repository.loadLetters(ownerId, signal: signal)) {
    Success(:final data) => Success(
      List.unmodifiable(data.map(checkedLetter).nonNulls),
    ),
    Err(:final failure) => Err(failure),
  };
}

/// A carta desta semana: a guardada, ou uma nova. Nula quando não há o que dizer.
class WriteLetter {
  const WriteLetter(this._repository);
  final InsightsRepository _repository;

  /// O que a API lê por pedido.
  static const maxFindings = 8;

  Future<Result<Letter?>> call(
    String ownerId, {
    required List<InsightDigestItem> findings,
    JourneyDigest? journey,
    required bool playful,
    CancellationSignal? signal,
  }) async {
    final sent = findings.take(maxFindings).toList();
    if (sent.isEmpty && journey == null) return const Success(null);
    final result = await _repository.writeLetter(
      ownerId,
      findings: sent,
      journey: journey,
      playful: playful,
      signal: signal,
    );
    switch (result) {
      case Err(:final failure):
        return Err(failure);
      case Success(data: (:final value, :final stored)):
        if (value == null) return const Success(null);
        // A guardada pode ser de outro aparelho, com outros números: valem os
        // achados que ela mesma declara.
        final letter = stored
            ? checkedLetter(value)
            : checkedLetter(
                value,
                allowed: letterNumbers(sent, journey),
                sentIds: {for (final finding in sent) finding.id},
              );
        return letter == null
            ? _refused(InsightRefusal.textRejected)
            : Success(letter);
    }
  }
}

/// A explicação de uma resposta calculada. Só por toque da pessoa.
class ExplainAnswer {
  const ExplainAnswer(this._repository);
  final InsightsRepository _repository;

  /// [revision] é a da carteira de onde saíram os números de [question]. Com
  /// `staleRevision`, releia a carteira e peça de novo, uma vez.
  Future<Result<QuestionExplanation>> call(
    String ownerId,
    Question question, {
    required int revision,
    CancellationSignal? signal,
  }) async {
    final facts = questionFactsPayload(question.id, question.facts);
    if (facts.isEmpty) return _refused(InsightRefusal.noFacts);
    final result = await _repository.explain(
      ownerId,
      question: question.id,
      revision: revision,
      facts: facts,
      signal: signal,
    );
    return switch (result) {
      Err(:final failure) => Err(failure),
      Success(data: (:final value, :final stored)) =>
        aiTextIssue(
                  value.text,
                  max: AiTextLimit.explanation,
                  // O preço muda os pesos sem mudar a revisão: a guardada pode
                  // citar o número de ontem, conferido quando foi escrita.
                  allowed: stored ? null : facts.values.whereType<num>(),
                ) ==
                null
            ? Success(value)
            : _refused(InsightRefusal.textRejected),
    };
  }
}

Result<Thesis> _checked(Result<Thesis> result) => switch (result) {
  Success(:final data) => Success(checkedThesis(data)),
  Err() => result,
};

/// As teses da conta.
class LoadTheses {
  const LoadTheses(this._repository);
  final InsightsRepository _repository;

  Future<Result<List<Thesis>>> call(
    String ownerId, {
    CancellationSignal? signal,
  }) async => switch (await _repository.loadTheses(ownerId, signal: signal)) {
    Success(:final data) => Success(List.unmodifiable(data.map(checkedThesis))),
    Err(:final failure) => Err(failure),
  };
}

class SaveThesis {
  const SaveThesis(this._repository);
  final InsightsRepository _repository;

  static final _control = RegExp(r'[\x00-\x1f\x7f-\x9f]');

  /// [baseVersion] é a versão editada. Nula só na primeira gravação.
  Future<Result<Thesis>> call(
    String ownerId,
    String ticker, {
    required String text,
    int? baseVersion,
    CancellationSignal? signal,
  }) async {
    final code = _code(ticker), clean = text.trim();
    if (code.isEmpty) return _refused(InsightRefusal.invalidTicker);
    if (clean.isEmpty ||
        clean.length > Thesis.maxLength ||
        clean.contains(_control)) {
      return _refused(InsightRefusal.invalidText);
    }
    return _checked(
      await _repository.saveThesis(
        ownerId,
        code,
        text: clean,
        baseVersion: baseVersion,
        signal: signal,
      ),
    );
  }
}

class DeleteThesis {
  const DeleteThesis(this._repository);
  final InsightsRepository _repository;

  Future<Result<void>> call(
    String ownerId,
    String ticker, {
    CancellationSignal? signal,
  }) async {
    final code = _code(ticker);
    return code.isEmpty
        ? _refused(InsightRefusal.invalidTicker)
        : _repository.deleteThesis(ownerId, code, signal: signal);
  }
}

/// A tese diante do último dado público. A API só chama o modelo quando há dado
/// mais novo que o da última conferência, ou com `force`.
class CheckThesis {
  const CheckThesis(this._repository);
  final InsightsRepository _repository;

  Future<Result<Thesis>> call(
    String ownerId,
    String ticker, {
    bool force = false,
    CancellationSignal? signal,
  }) async {
    final code = _code(ticker);
    if (code.isEmpty) return _refused(InsightRefusal.invalidTicker);
    return _checked(
      await _repository.checkThesis(
        ownerId,
        code,
        force: force,
        signal: signal,
      ),
    );
  }
}

/// O último balanço em linguagem simples.
class LoadEarningsNote {
  const LoadEarningsNote(this._repository);
  final InsightsRepository _repository;

  Future<Result<EarningsNote>> call(
    String ownerId,
    String ticker, {
    CancellationSignal? signal,
  }) async {
    final code = _code(ticker);
    if (code.isEmpty) return _refused(InsightRefusal.invalidTicker);
    final result = await _repository.loadEarningsNote(
      ownerId,
      code,
      signal: signal,
    );
    return switch (result) {
      Success(:final data) when !earningsNotePasses(data) => _refused(
        InsightRefusal.textRejected,
      ),
      _ => result,
    };
  }
}
