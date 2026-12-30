import 'dart:async';
import 'dart:typed_data';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/tax_report.dart';
import '../../domain/usecases/query_tax_report.dart';

sealed class TaxReportEvent {
  const TaxReportEvent();
}

sealed class TaxQuery extends TaxReportEvent {
  const TaxQuery();
}

final class _SessionEnded extends TaxQuery {
  const _SessionEnded();
}

final class TaxReportRequested extends TaxQuery {
  const TaxReportRequested({this.year, this.revision});
  final int? year, revision;
}

final class TaxReconciliationRequested extends TaxQuery {
  TaxReconciliationRequested(this.basis, List<int> file)
    : bytes = Uint8List.fromList(file).asUnmodifiableView();
  final TaxReport basis;
  final List<int> bytes;
}

final class TaxReportState extends Equatable {
  const TaxReportState({
    this.selectedYear,
    this.report,
    this.failure,
    this.refreshing = false,
    this._years = const [],
  });
  final int? selectedYear;

  /// Há uma consulta do mesmo ano em andamento. [report] é o anterior: serve
  /// para ler, e não como base de comando ou de arquivo.
  final bool refreshing;

  final List<int> _years;

  /// Os anos que se pode consultar, pela última resposta. Continuam na falha.
  List<int> get years => report?.years ?? _years;
  final TaxReport? report;
  final Failure? failure;
  bool get failed => failure != null;
  @override
  List<Object?> get props => [selectedYear, report, failure, refreshing, years];
}

// Dialogs await only their own command. An invalidated command cannot confirm
// success in a new report, even if the server has already accepted the write.
sealed class _Command<T> extends TaxReportEvent {
  _Command(this.basis);
  final TaxReport basis;
  final reply = Completer<Result<T>>();
  void invalidate() {
    if (!reply.isCompleted) reply.complete(const Err(QueryTaxReport.changed));
  }
}

final class _SaveInputs extends _Command<TaxReport> {
  _SaveInputs(super.basis, TaxFields changes)
    : inputs = freezeTaxFields(changes);
  final TaxFields inputs;
}

final class _Simulate extends _Command<TaxIllustration> {
  _Simulate(super.basis, this.scenario);
  final TaxScenario scenario;
}

final class TaxReportBloc extends Bloc<TaxReportEvent, TaxReportState> {
  TaxReportBloc(this._query, {Stream<void>? sessionEnded})
    : super(const TaxReportState()) {
    // A year change supersedes reconciliation as well as a regular read.
    on<TaxQuery>(
      _load,
      transformer: (events, mapper) {
        // A stale drawer must not cancel an in-flight read of a different year.
        return restartable<TaxQuery>()(
          events.where(
            (event) =>
                event is! TaxReconciliationRequested || isCurrent(event.basis),
          ),
          mapper,
        );
      },
    );
    on<_SaveInputs>(_save);
    on<_Simulate>(_simulate);
    _session = sessionEnded?.listen((_) {
      if (!_closing) add(const _SessionEnded());
    });
  }

  final QueryTaxReport _query;
  late final StreamSubscription<void>? _session;
  _SaveInputs? _writing;
  _Simulate? _scenario;
  bool _closing = false;

  bool isCurrent(TaxReport report) =>
      !_closing &&
      _query.isCurrent &&
      !state.refreshing &&
      identical(state.report, report);

  /// O começo de uma consulta. Só o relatório do mesmo ano continua à vista.
  TaxReportState _reading(int? year) {
    final report = state.report?.year == year ? state.report : null;
    return TaxReportState(
      selectedYear: year,
      report: report,
      refreshing: report != null,
      years: state.years,
    );
  }

  void _invalidate() {
    _writing?.invalidate();
    _scenario?.invalidate();
    _scenario = null;
  }

  Future<void> _load(TaxQuery event, Emitter<TaxReportState> emit) async {
    if (_closing) return;
    _query.cancelRead();
    _invalidate();
    final int? year;
    final Result<TaxReport> result;
    switch (event) {
      case _SessionEnded():
        _query.dispose();
        emit(const TaxReportState(failure: QueryTaxReport.ended));
        return;
      case TaxReportRequested():
        year = event.year ?? state.selectedYear;
        emit(_reading(year));
        result = await _query.read(year, event.revision);
      case TaxReconciliationRequested():
        year = event.basis.year;
        emit(_reading(year));
        result = await _query.reconcile(event.basis, event.bytes);
    }
    if (_closing || emit.isDone) return;
    final report = result.dataOrNull;
    emit(
      TaxReportState(
        selectedYear: report?.year ?? year,
        report: report,
        failure: result.failureOrNull,
        years: state.years,
      ),
    );
  }

  Future<Result<TaxReport>> save(TaxReport basis, TaxFields changes) {
    if (!isCurrent(basis) || _writing != null) {
      return Future.value(const Err(QueryTaxReport.changed));
    }
    final command = _SaveInputs(basis, changes);
    _writing = command;
    add(command);
    return command.reply.future;
  }

  Future<void> _save(_SaveInputs event, Emitter<TaxReportState> emit) async {
    try {
      if (event.reply.isCompleted || !isCurrent(event.basis)) return;
      final result = await _query.save(event.basis, event.inputs);
      if (event.reply.isCompleted || !isCurrent(event.basis) || emit.isDone) {
        return;
      }
      if (result case Success<TaxReport>(:final data)) {
        _scenario?.invalidate();
        emit(TaxReportState(selectedYear: data.year, report: data));
      }
      event.reply.complete(result);
    } finally {
      event.invalidate();
      _writing = null;
    }
  }

  Future<Result<TaxIllustration>> simulate(
    TaxReport basis,
    TaxScenario scenario,
  ) {
    if (!isCurrent(basis)) {
      return Future.value(const Err(QueryTaxReport.changed));
    }
    _scenario?.invalidate();
    final command = _Simulate(basis, scenario);
    _scenario = command;
    add(command);
    return command.reply.future;
  }

  Future<void> _simulate(_Simulate event, Emitter<TaxReportState> emit) async {
    try {
      if (event.reply.isCompleted || !isCurrent(event.basis)) return;
      final result = await _query.simulate(event.basis, event.scenario);
      if (event.reply.isCompleted || !isCurrent(event.basis)) return;
      event.reply.complete(result);
    } finally {
      event.invalidate();
      if (identical(_scenario, event)) _scenario = null;
    }
  }

  @override
  Future<void> close() {
    _closing = true;
    unawaited(_session?.cancel());
    _invalidate();
    _query.dispose();
    return super.close();
  }
}
