import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/portfolio_questions.dart';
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

  BenchmarkHistory _benchmarks = const {};
  List<ExposureSlice> _sectors = const [];
  Object? _fields;
  int? _enrichedRevision;

  /// Acompanha a carteira de [feed]. As respostas saem dela, sem rede. O
  /// Ibovespa e o setor não vêm na carteira: entram nas respostas quando as
  /// leituras chegam, e a falta deles não impede nada.
  void start(
    PortfolioFeed feed, {
    DateTime Function() now = DateTime.now,
    LoadBenchmarkHistory? loadBenchmarks,
    LoadPortfolioExposure? loadExposure,
  }) {
    if (_changes != null) return;
    _now = now;
    _loadBenchmarks = loadBenchmarks;
    _loadExposure = loadExposure;
    _portfolioChanged(feed.state);
    _changes = feed.stream.listen(_portfolioChanged);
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
    emit(
      QuestionReady(
        PortfolioQuestions.solve(input),
        stale: _portfolio.unavailable,
      ),
    );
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
    unawaited(_changes?.cancel());
    return super.close();
  }
}
