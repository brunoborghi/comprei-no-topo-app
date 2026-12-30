import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/plan_statement.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/plan_statement_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_command_coordinator.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

sealed class PlanRevertEvent extends Equatable {
  const PlanRevertEvent();
  @override
  List<Object?> get props => [];
}

/// Procurar no aparelho as migrações deste titular.
final class PlanMigrationsRequested extends PlanRevertEvent {
  const PlanMigrationsRequested(this.ownerId);
  final String ownerId;
  @override
  List<Object?> get props => [ownerId];
}

/// A pessoa confirmou. Sem resposta, o mesmo evento repete com a mesma chave.
final class PlanRevertConfirmed extends PlanRevertEvent {
  const PlanRevertConfirmed({
    required this.ownerId,
    required this.migration,
    required this.revision,
  });
  final String ownerId;
  final PlanMigration migration;
  final int revision;
  @override
  List<Object?> get props => [ownerId, migration, revision];
}

sealed class PlanRevertState extends Equatable {
  const PlanRevertState();
  @override
  List<Object?> get props => [];
}

/// Sem identificador conhecido, a reversão não é oferecida.
final class PlanRevertUnavailable extends PlanRevertState {
  const PlanRevertUnavailable();
}

final class PlanRevertAvailable extends PlanRevertState {
  const PlanRevertAvailable(this.migrations, {this.failure});
  final List<PlanMigration> migrations;
  final Failure? failure;

  /// O último envio não teve confirmação.
  bool get unconfirmed => failure != null && PlanFailure.isUncertain(failure!);
  @override
  List<Object?> get props => [migrations, failure];
}

final class PlanReverting extends PlanRevertState {
  const PlanReverting(this.migration);
  final PlanMigration migration;
  @override
  List<Object?> get props => [migration];
}

final class PlanReverted extends PlanRevertState {
  const PlanReverted(this.receipt);
  final PlanRevertReceipt receipt;
  @override
  List<Object?> get props => [receipt];
}

/// A API diz que não há o que desfazer.
final class PlanRevertGone extends PlanRevertState {
  const PlanRevertGone(this.failure);
  final Failure failure;
  @override
  List<Object?> get props => [failure];
}

/// Desfaz uma migração. A gravação é `droppable` e passa pela fila do titular.
@injectable
class PlanRevertBloc extends Bloc<PlanRevertEvent, PlanRevertState> {
  PlanRevertBloc(this._plans, this._commands)
    : super(const PlanRevertUnavailable()) {
    on<PlanMigrationsRequested>(_load, transformer: restartable());
    on<PlanRevertConfirmed>(_revert, transformer: droppable());
  }

  final PlanStatementRepository _plans;
  final PortfolioCommandCoordinator _commands;
  PlanRevertAttempt? _attempt;

  Future<void> _load(
    PlanMigrationsRequested event,
    Emitter<PlanRevertState> emit,
  ) async {
    if (state is PlanReverting || _attempt != null) return;
    final result = await _plans.migrations(event.ownerId);
    final known = result.dataOrNull ?? const <PlanMigration>[];
    if (isClosed || emit.isDone || state is PlanReverting) return;
    emit(
      known.isEmpty
          ? const PlanRevertUnavailable()
          : PlanRevertAvailable(known),
    );
  }

  Future<void> _revert(
    PlanRevertConfirmed event,
    Emitter<PlanRevertState> emit,
  ) async {
    final current = state;
    if (isClosed ||
        current is! PlanRevertAvailable ||
        !current.migrations.contains(event.migration)) {
      return;
    }
    final waiting = _attempt;
    // Enquanto uma reversão não se confirma, só ela pode ser repetida.
    if (waiting != null && waiting.migration != event.migration) return;
    final attempt = _attempt ??= PlanRevertAttempt(
      operationId: _plans.newOperation(),
      ownerId: event.ownerId,
      revision: event.revision,
      migration: event.migration,
    );
    emit(PlanReverting(event.migration));
    final result = await _commands.run(
      attempt.ownerId,
      () => _plans.revert(attempt),
    );
    if (isClosed || emit.isDone) return;
    result.fold(
      onSuccess: (receipt) {
        _attempt = null;
        emit(PlanReverted(receipt));
      },
      onFailure: (failure) {
        if (!PlanFailure.isUncertain(failure)) _attempt = null;
        emit(
          failure.code == PlanFailure.gone
              ? PlanRevertGone(failure)
              : PlanRevertAvailable(current.migrations, failure: failure),
        );
      },
    );
  }
}
