import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/portfolio_questions.dart';
import 'package:comprei_no_topo_app/features/insights/domain/usecases/insights_usecases.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/questions_mapper.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/questions_reading.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/questions_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/benchmark_history.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/entities/portfolio_exposure.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/usecases/load_portfolio_exposure.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_read_status.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'question_state.dart';

/// As respostas calculadas e as explicações pedidas à IA. Vale para uma sessão:
/// outro titular tem outro cubit.
@injectable
final class QuestionCubit extends Cubit<QuestionState> {
  QuestionCubit() : super(const QuestionLoading());

  final _closing = CancellationSignal();
  StreamSubscription<PortfolioView>? _changes;
  late PortfolioView _portfolio;
  late DateTime Function() _now;
  LoadBenchmarkHistory? _loadBenchmarks;
  LoadPortfolioExposure? _loadExposure;
  LoadAiBudget? _loadBudget;

  BenchmarkHistory _benchmarks = const {};
  List<ExposureSlice> _sectors = const [];
  Object? _fields;
  int? _enrichedRevision;

  /// As explicações pedidas, da revisão [_explainedRevision].
  final _explanations = <QuestionId, QuestionAi>{};
  int? _explainedRevision;
  int? _remaining;
  DateTime? _limitedAt;
  _Reread? _reread;

  /// Quanto a explicação espera pela releitura da carteira.
  static const _rereadLimit = Duration(seconds: 30);

  /// Acompanha a carteira de [feed]. As respostas saem dela, sem rede. O
  /// Ibovespa e o setor não vêm na carteira: entram nas respostas quando as
  /// leituras chegam, e a falta deles não impede nada.
  void start(
    PortfolioFeed feed, {
    DateTime Function() now = DateTime.now,
    LoadBenchmarkHistory? loadBenchmarks,
    LoadPortfolioExposure? loadExposure,
    LoadAiBudget? loadBudget,
  }) {
    if (_changes != null) return;
    _now = now;
    _loadBenchmarks = loadBenchmarks;
    _loadExposure = loadExposure;
    _loadBudget = loadBudget;
    _portfolioChanged(feed.state);
    _changes = feed.stream.listen((view) {
      _portfolioChanged(view);
      _reread?.changed(view);
    });
    unawaited(_readBudget());
  }

  void _portfolioChanged(PortfolioView view) {
    if (isClosed) return;
    _portfolio = view;
    final known = view.isAuthenticated && view.summary != null;
    if (known && view.snapshot.revision != null) {
      final fields = questionsFields(view);
      if (fields == _fields && state is QuestionReady) {
        final ready = state as QuestionReady;
        if (ready.stale != view.unavailable) _solve();
        return;
      }
      _fields = fields;
      _solve();
      unawaited(_enrich(view));
      return;
    }
    // Uma nova leitura em curso não troca o que está na tela por um esqueleto.
    if (view.pending) return;
    if (known) {
      emit(const QuestionPartial());
    } else if (view.unavailable) {
      emit(const QuestionFailure());
    }
  }

  void _solve() {
    final input = questionsReading(
      _portfolio,
      now: _now(),
      benchmarks: _benchmarks,
      sectors: _sectors,
    );
    if (input == null || isClosed) return;
    _forgetOld();
    _show(PortfolioQuestions.solve(input));
  }

  void _show(List<SolvedQuestion> solved) => emit(
    QuestionReady(
      solved,
      explanations: Map.unmodifiable(_explanations),
      remaining: _remaining,
      stale: _portfolio.unavailable,
    ),
  );

  /// O texto de outra revisão fala de outra carteira. O pedido em curso fica:
  /// ele mesmo percebe a mudança. O teto vale até o dia virar.
  void _forgetOld() {
    final revision = _portfolio.snapshot.revision, limitedAt = _limitedAt;
    final changed = revision != _explainedRevision;
    final renewed = limitedAt != null && !_sameDay(limitedAt, _now());
    _explainedRevision = revision;
    if (renewed) _limitedAt = null;
    _explanations.removeWhere(
      (_, item) => switch (item.ai.status) {
        InsightAiStatus.loading => false,
        InsightAiStatus.dailyLimit => renewed,
        _ => changed,
      },
    );
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  void _mark(QuestionId id, QuestionAi? item) {
    final ready = state;
    if (isClosed) return;
    if (item == null) {
      _explanations.remove(id);
    } else {
      _explanations[id] = item;
    }
    if (ready is QuestionReady) _show(ready.solved);
  }

  /// Explica a resposta de [id]. Só por toque da pessoa. Se a carteira mudou, no
  /// servidor ou aqui, [reload] a relê, e o pedido se repete uma vez.
  Future<void> explain(
    QuestionId id, {
    required ExplainAnswer ask,
    required void Function() reload,
  }) async {
    final current = _explanations[id];
    if (_answered(id) == null ||
        current?.explanation != null ||
        !(current?.ai.canAsk ?? true)) {
      return;
    }
    _mark(id, _waiting);
    final result = await _ask(id, ask, reload);
    if (isClosed) return;
    final item = switch (result) {
      null => null,
      Success(:final data) => (ai: const InsightAi(), explanation: data),
      Err(:final failure) when failure.code == _cancelled => null,
      Err(failure: InsightFailure(refusal: InsightRefusal.dailyLimit)) => (
        ai: const InsightAi(status: InsightAiStatus.dailyLimit),
        explanation: null,
      ),
      Err() => (
        ai: const InsightAi(status: InsightAiStatus.failed),
        explanation: null,
      ),
    };
    if (item?.ai.status == InsightAiStatus.dailyLimit) _limitedAt = _now();
    _mark(id, item);
    unawaited(_readBudget());
  }

  static const _cancelled = 'cancelled';
  static const QuestionAi _waiting = (
    ai: InsightAi(status: InsightAiStatus.loading),
    explanation: null,
  );

  Question? _answered(QuestionId id) => switch (state) {
    QuestionReady(:final solved) =>
      solved
          .map((item) => item.question)
          .where((question) => question.id == id && question.gap == null)
          .firstOrNull,
    _ => null,
  };

  /// Nulo quando a pergunta deixou de ter resposta.
  Future<Result<QuestionExplanation>?> _ask(
    QuestionId id,
    ExplainAnswer ask,
    void Function() reload,
  ) async {
    Result<QuestionExplanation>? result;
    for (var attempt = 0; attempt < 2; attempt++) {
      final question = _answered(id), revision = _portfolio.snapshot.revision;
      if (question == null || revision == null) return null;
      result = await ask(
        _portfolio.ownerId,
        question,
        revision: revision,
        signal: _closing,
      );
      if (isClosed) return null;
      if (_portfolio.snapshot.revision != revision) {
        // O texto é de uma carteira que já não está na tela.
        if (result is Success) result = Err(_stale);
        continue;
      }
      final refused = result.failureOrNull;
      if (refused is! InsightFailure ||
          refused.refusal != InsightRefusal.staleRevision ||
          attempt > 0) {
        return result;
      }
      final reread = _reread ??= _Reread(revision, began: _portfolio.pending);
      reload();
      await reread.done.future.timeout(_rereadLimit, onTimeout: () {});
      if (_reread == reread) _reread = null;
      if (isClosed) return null;
      if (_portfolio.unavailable) return result;
    }
    return result;
  }

  static final _stale = InsightFailure(InsightRefusal.staleRevision);

  /// As chamadas que restam hoje. Sem a leitura, a tela só não avisa.
  Future<void> _readBudget() async {
    final load = _loadBudget;
    if (load == null || !_portfolio.isAuthenticated) return;
    final result = await load(_portfolio.ownerId, signal: _closing);
    final remaining = result.dataOrNull?.remaining;
    if (isClosed || remaining == null || remaining == _remaining) return;
    _remaining = remaining;
    if (state case QuestionReady(:final solved)) _show(solved);
  }

  /// Uma vez por revisão. Os índices, só até chegarem.
  Future<void> _enrich(PortfolioView view) async {
    final revision = view.snapshot.revision;
    if (revision == _enrichedRevision || view.snapshot.assets.isEmpty) return;
    _enrichedRevision = revision;
    await Future.wait([
      if (_benchmarks.isEmpty) _readBenchmarks(view.ownerId),
      _readSectors(view.ownerId, revision),
    ]);
  }

  Future<void> _readBenchmarks(String owner) async {
    final load = _loadBenchmarks;
    if (load == null) return;
    try {
      final history = await load(owner);
      if (isClosed || history.isEmpty) return;
      _benchmarks = history;
      _solve();
    } on Exception {
      // A resposta já diz que falta o índice.
    }
  }

  Future<void> _readSectors(String owner, int? revision) async {
    final result = await _loadExposure?.call(owner, read: _closing);
    if (isClosed || revision != _enrichedRevision) return;
    final sectors = switch (result?.dataOrNull) {
      ReadingReady(:final data) => data.sectors,
      _ => const <ExposureSlice>[],
    };
    // Um setor da carteira de antes não vale para a de agora.
    if (sectors.isEmpty && _sectors.isEmpty) return;
    _sectors = sectors;
    _solve();
  }

  @override
  Future<void> close() {
    _closing.cancel();
    _reread?.finish();
    unawaited(_changes?.cancel());
    return super.close();
  }
}

/// A releitura da carteira pedida por uma explicação.
final class _Reread {
  _Reread(this.revision, {required bool began}) : _began = began;

  /// A revisão recusada.
  final int revision;
  final done = Completer<void>();
  bool _began;

  void changed(PortfolioView view) {
    if (view.pending) {
      _began = true;
    } else if (_began || view.snapshot.revision != revision) {
      finish();
    }
  }

  void finish() {
    if (!done.isCompleted) done.complete();
  }
}
