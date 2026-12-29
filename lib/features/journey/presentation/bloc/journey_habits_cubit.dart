import 'dart:async';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_settings.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';
import 'package:comprei_no_topo_app/features/journey/domain/repositories/journey_settings_repository.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_habits.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/prepare_month_closing.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_habits_reading.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'journey_habits_state.dart';

/// A constância da carteira já carregada e os fechamentos gravados na conta.
/// Quem cria alimenta e encerra.
@injectable
final class JourneyHabitsCubit extends Cubit<JourneyHabitsState> {
  JourneyHabitsCubit(this._build, this._repository, this._preferences)
    : super(const JourneyHabitsLoading()) {
    // A outra tela pode ter gravado.
    _changes = _repository.changes.listen(_accept);
  }

  final BuildHabits _build;
  final JourneySettingsRepository _repository;
  final DevicePreferences _preferences;
  late final StreamSubscription<JourneySettings> _changes;

  JourneyHabitsReading? _reading;
  JourneySettings? _settings;

  /// A primeira leitura dos fechamentos terminou, bem ou mal.
  bool _settled = false;
  bool _retrying = false;

  /// Muda com a sessão: descarta a resposta da conta anterior.
  int _ticket = 0;

  /// O fim de sequência mostrado nesta visita. Continua até a pessoa sair.
  String? _announced;

  void portfolioChanged(JourneyHabitsReading reading) {
    final last = _reading;
    _reading = reading;
    if (last == null ||
        last.ownerId != reading.ownerId ||
        last.authenticated != reading.authenticated) {
      _settings = null;
      _settled = false;
      _retrying = false;
      _announced = null;
      unawaited(_load(++_ticket));
    }
    _publish();
  }

  /// Lê de novo os fechamentos.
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

  /// Fecha o mês de [draft]. Devolve a falha, ou nulo quando o servidor
  /// confirmou. Só então o mês aparece fechado. Um mês que outro aparelho já
  /// fechou é lido de novo antes da resposta.
  Future<Failure?> closeMonth(
    MonthClosingDraft draft,
    ClosingTax? tax, {
    required JourneySettings base,
  }) async {
    final ticket = _ticket;
    final result = await _repository.closeMonth(
      draft.month,
      draft.record(tax),
      base: base,
    );
    if (isClosed || ticket != _ticket) return result.failureOrNull;
    switch (result) {
      case Success(:final data):
        _accept(data);
        return null;
      case Err(:final failure):
        if (failure is ConflictFailure) await _load(ticket, refresh: true);
        return failure;
    }
  }

  /// O fim da sequência apareceu na tela: não volta em outra visita.
  void endShown() {
    final owner = _reading?.ownerId, id = _announced;
    if (owner == null || id == null) return;
    unawaited(_preferences.markJourneySeen(owner, id));
  }

  void _accept(JourneySettings settings) {
    if (isClosed || settings.ownerId != _reading?.ownerId) return;
    _settings = settings;
    _settled = true;
    _publish();
  }

  /// Um mês só não chega a ser uma sequência.
  bool _announces(JourneyHabits habits, String owner) {
    final ended = habits.contributions.ended;
    if (ended == null || ended.length < 2) return false;
    final id = 'streak-ended/${ClosingMonths.key(ended.start)}';
    if (_announced == id) return true;
    if (_preferences.journeySeen(owner).contains(id)) return false;
    _announced = id;
    return true;
  }

  void _publish() {
    final reading = _reading;
    if (isClosed || reading == null) return;
    final input = reading.input, settings = _settings;
    if (input == null) {
      return emit(
        reading.unavailable
            ? const JourneyHabitsFailure()
            : const JourneyHabitsLoading(),
      );
    }
    if (!input.complete) return emit(const JourneyHabitsPartial());
    if (!_settled) return emit(const JourneyHabitsLoading());
    final habits = _build(
      input.withClosings(settings?.closings ?? const []),
      reading.portfolio,
      closingsKnown: settings != null,
    );
    emit(
      JourneyHabitsReady(
        habits,
        settings: settings,
        retrying: _retrying,
        announceEnd: _announces(habits, reading.ownerId),
      ),
    );
  }

  @override
  Future<void> close() {
    unawaited(_changes.cancel());
    return super.close();
  }
}
