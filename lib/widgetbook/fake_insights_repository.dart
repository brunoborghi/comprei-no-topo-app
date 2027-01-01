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

/// As rotas da Bússola em memória, para o catálogo e os testes. Guarda as teses e
/// os achados vistos como a API, e anota cada pedido. Nunca usa a rede.
class FakeInsightsRepository implements InsightsRepository {
  FakeInsightsRepository({
    this.budget = const AiBudget(used: 0, limit: 12),
    this.letters = const [],
    this.newLetter,
    this.letterStored = false,
    this.explanation,
    this.note,
    this.verdict,
    Iterable<Thesis> theses = const [],
    Iterable<String> seen = const [],
    DateTime Function()? now,
  }) : theses = {for (final thesis in theses) thesis.ticker: thesis},
       seen = {...seen},
       _now = now ?? DateTime.now;

  AiBudget budget;
  List<Letter> letters;

  /// O que o pedido da carta devolve. Nula: nada a dizer.
  Letter? newLetter;
  bool letterStored;

  /// Nulos, a API recusa.
  String? explanation;
  EarningsNote? note;

  /// A situação que a conferência grava. Nula: sem dado para conferir.
  ThesisCheck? verdict;
  final Map<String, Thesis> theses;
  final Set<String> seen;
  final DateTime Function() _now;

  /// Recusa todo pedido enquanto não for nula.
  Failure? failure;

  /// Segura as respostas até completar.
  Future<void>? hold;

  /// Os pedidos, em ordem: "writeLetter", "saveThesis PETR4".
  final calls = <String>[];
  List<InsightDigestItem>? sentFindings;
  JourneyDigest? sentJourney;
  bool? sentPlayful;
  Map<String, Object>? sentFacts;

  Future<Result<T>> _answer<T>(String call, Result<T> Function() read) async {
    calls.add(call);
    final refused = failure;
    await hold;
    return refused == null ? read() : Err(refused);
  }

  static Err<T> _refuse<T>(InsightRefusal refusal) =>
      Err(InsightFailure(refusal));

  @override
  Future<Result<AiBudget>> loadBudget(
    String ownerId, {
    CancellationSignal? signal,
  }) => _answer('loadBudget', () => Success(budget));

  @override
  Future<Result<Set<String>>> loadSeenFindings(
    String ownerId, {
    CancellationSignal? signal,
  }) => _answer('loadSeenFindings', () => Success({...seen}));

  @override
  Future<Result<Set<String>>> markFindingsSeen(
    String ownerId,
    List<String> ids, {
    CancellationSignal? signal,
  }) => _answer('markFindingsSeen', () {
    seen.addAll(ids);
    return Success({...seen});
  });

  @override
  Future<Result<List<Letter>>> loadLetters(
    String ownerId, {
    CancellationSignal? signal,
  }) => _answer('loadLetters', () => Success([...letters]));

  @override
  Future<Result<AiAnswer<Letter?>>> writeLetter(
    String ownerId, {
    required List<InsightDigestItem> findings,
    required JourneyDigest? journey,
    required bool playful,
    CancellationSignal? signal,
  }) {
    sentFindings = findings;
    sentJourney = journey;
    sentPlayful = playful;
    return _answer(
      'writeLetter',
      () => Success((value: newLetter, stored: letterStored)),
    );
  }

  @override
  Future<Result<AiAnswer<QuestionExplanation>>> explain(
    String ownerId, {
    required QuestionId question,
    required int revision,
    required Map<String, Object> facts,
    CancellationSignal? signal,
  }) {
    sentFacts = facts;
    return _answer('explain ${question.id}', () {
      final text = explanation;
      return text == null
          ? _refuse(InsightRefusal.unavailable)
          : Success((
              value: QuestionExplanation(
                question: question,
                text: text,
                generatedAt: _now(),
              ),
              stored: false,
            ));
    });
  }

  @override
  Future<Result<List<Thesis>>> loadTheses(
    String ownerId, {
    CancellationSignal? signal,
  }) => _answer('loadTheses', () => Success([...theses.values]));

  @override
  Future<Result<Thesis>> saveThesis(
    String ownerId,
    String ticker, {
    required String text,
    required int? baseVersion,
    CancellationSignal? signal,
  }) => _answer('saveThesis $ticker', () {
    final current = theses[ticker];
    if (current?.version != baseVersion) {
      return _refuse(InsightRefusal.staleVersion);
    }
    if (current != null && current.text == text) return Success(current);
    return Success(
      theses[ticker] = Thesis(
        ticker: ticker,
        text: text,
        version: (baseVersion ?? 0) + 1,
        updatedAt: _now(),
      ),
    );
  });

  @override
  Future<Result<void>> deleteThesis(
    String ownerId,
    String ticker, {
    CancellationSignal? signal,
  }) => _answer('deleteThesis $ticker', () {
    theses.remove(ticker);
    return const Success(null);
  });

  @override
  Future<Result<Thesis>> checkThesis(
    String ownerId,
    String ticker, {
    required bool force,
    CancellationSignal? signal,
  }) => _answer('checkThesis $ticker${force ? ' force' : ''}', () {
    final thesis = theses[ticker];
    if (thesis == null) return _refuse(InsightRefusal.noThesis);
    return Success(
      theses[ticker] = Thesis(
        ticker: ticker,
        text: thesis.text,
        version: thesis.version,
        updatedAt: thesis.updatedAt,
        check:
            verdict ??
            ThesisCheck(status: ThesisStatus.noData, checkedAt: _now()),
      ),
    );
  });

  @override
  Future<Result<EarningsNote>> loadEarningsNote(
    String ownerId,
    String ticker, {
    CancellationSignal? signal,
  }) => _answer('loadEarningsNote $ticker', () {
    final text = note;
    return text == null ? _refuse(InsightRefusal.notAvailable) : Success(text);
  });
}
