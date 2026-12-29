import 'dart:async';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/income_step.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_settings.dart';
import 'package:comprei_no_topo_app/features/journey/domain/repositories/journey_settings_repository.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_income_trail.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_income_reading.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'journey_income_state.dart';

/// A trilha da renda da carteira já carregada, com os degraus próprios da conta.
/// Serve à aba Renda e ao cartão de Proventos. Quem cria alimenta e encerra.
@injectable
final class JourneyIncomeCubit extends Cubit<JourneyIncomeState> {
  JourneyIncomeCubit(this._build, this._repository)
    : super(const JourneyIncomeLoading()) {
    // A outra tela pode ter gravado.
    _changes = _repository.changes.listen(_accept);
  }

  final BuildIncomeTrail _build;
  final JourneySettingsRepository _repository;
  late final StreamSubscription<JourneySettings> _changes;

  JourneyIncomeReading? _reading;
  JourneySettings? _settings;

  /// A primeira leitura dos degraus próprios terminou, bem ou mal.
  bool _settled = false;
  bool _retrying = false;

  /// Muda com a sessão: descarta a resposta da conta anterior.
  int _ticket = 0;

  void portfolioChanged(JourneyIncomeReading reading) {
    final last = _reading;
    _reading = reading;
    if (last == null ||
        last.ownerId != reading.ownerId ||
        last.authenticated != reading.authenticated) {
      _settings = null;
      _settled = false;
      _retrying = false;
      unawaited(_load(++_ticket));
    }
    _publish();
  }

  /// Lê de novo os degraus próprios.
  Future<void> retrySettings() async {
    if (_retrying || !_settled) return;
    _retrying = true;
    _publish();
    await _load(_ticket, refresh: true);
  }

  Future<void> _load(int ticket, {bool refresh = false}) async {
    final result = await _repository.read(refresh: refresh);
    if (isClosed || ticket != _ticket) return;
    // Uma nova tentativa que falha mantém o que já foi confirmado.
    if (result case Success(:final data)
        when data.ownerId == _reading?.ownerId) {
      _settings = data;
    }
    _settled = true;
    _retrying = false;
    _publish();
  }

  /// Grava a edição que partiu de [base]. Devolve a falha, ou nulo quando o
  /// servidor confirmou. Só então a trilha muda.
  Future<Failure?> saveSteps(
    List<IncomeStep> steps, {
    required JourneySettings base,
  }) async {
    final ticket = _ticket;
    final result = await _repository.saveSteps(steps, base: base);
    if (isClosed || ticket != _ticket) return result.failureOrNull;
    switch (result) {
      case Success(:final data):
        _accept(data);
        return null;
      case Err(:final failure):
        // A próxima edição parte do que está gravado agora.
        if (failure is ConflictFailure) unawaited(retrySettings());
        return failure;
    }
  }

  void _accept(JourneySettings settings) {
    if (isClosed || settings.ownerId != _reading?.ownerId) return;
    _settings = settings;
    _settled = true;
    _publish();
  }

  void _publish() {
    final reading = _reading;
    if (isClosed || reading == null) return;
    final input = reading.input;
    emit(switch (input) {
      null =>
        reading.unavailable
            ? const JourneyIncomeFailure()
            : const JourneyIncomeLoading(),
      _ when !input.complete => const JourneyIncomePartial(),
      _ when !_settled => const JourneyIncomeLoading(),
      _ => JourneyIncomeReady(
        _build(
          input,
          goal: reading.goal,
          own: _settings?.incomeSteps ?? const [],
          assets: reading.assets,
          incomeByTicker: reading.incomeByTicker,
        ),
        settings: _settings,
        retrying: _retrying,
        stale: reading.unavailable,
      ),
    });
  }

  @override
  Future<void> close() {
    unawaited(_changes.cancel());
    return super.close();
  }
}
