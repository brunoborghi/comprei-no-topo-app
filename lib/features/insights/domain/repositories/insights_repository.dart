import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/journey_digest.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/ai_budget.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/earnings_note.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight_digest.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/letter.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/thesis.dart';

/// Um texto da IA. Com [stored], foi escrito em um pedido anterior, e os números
/// dele podem não ser os deste.
typedef AiAnswer<T> = ({T value, bool stored});

/// As rotas da Bússola, `/api/v1/ai/*`. Os textos saem daqui como a API os
/// mandou: quem os confere é o caso de uso, e a tela só fala com ele.
///
/// Todo pedido é da conta [ownerId] e da sessão em que começou. Se uma das duas
/// muda, a resposta é descartada e vem uma falha de código `cancelled`. A recusa
/// com motivo vem em `InsightFailure`.
abstract interface class InsightsRepository {
  Future<Result<AiBudget>> loadBudget(
    String ownerId, {
    CancellationSignal? signal,
  });

  Future<Result<Set<String>>> loadSeenFindings(
    String ownerId, {
    CancellationSignal? signal,
  });

  /// Devolve tudo o que a conta já viu.
  Future<Result<Set<String>>> markFindingsSeen(
    String ownerId,
    List<String> ids, {
    CancellationSignal? signal,
  });

  /// Da mais nova à mais antiga.
  Future<Result<List<Letter>>> loadLetters(
    String ownerId, {
    CancellationSignal? signal,
  });

  /// A carta é nula quando a API não achou o que dizer.
  Future<Result<AiAnswer<Letter?>>> writeLetter(
    String ownerId, {
    required List<InsightDigestItem> findings,
    required JourneyDigest? journey,
    required bool playful,
    CancellationSignal? signal,
  });

  /// [facts] vem de `questionFactsPayload`.
  Future<Result<AiAnswer<QuestionExplanation>>> explain(
    String ownerId, {
    required QuestionId question,
    required int revision,
    required Map<String, Object> facts,
    CancellationSignal? signal,
  });

  Future<Result<List<Thesis>>> loadTheses(
    String ownerId, {
    CancellationSignal? signal,
  });

  Future<Result<Thesis>> saveThesis(
    String ownerId,
    String ticker, {
    required String text,
    required int? baseVersion,
    CancellationSignal? signal,
  });

  Future<Result<void>> deleteThesis(
    String ownerId,
    String ticker, {
    CancellationSignal? signal,
  });

  Future<Result<Thesis>> checkThesis(
    String ownerId,
    String ticker, {
    required bool force,
    CancellationSignal? signal,
  });

  Future<Result<EarningsNote>> loadEarningsNote(
    String ownerId,
    String ticker, {
    CancellationSignal? signal,
  });
}
