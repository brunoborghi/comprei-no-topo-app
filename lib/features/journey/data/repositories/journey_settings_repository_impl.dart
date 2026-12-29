import 'dart:async';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:comprei_no_topo_app/features/journey/data/datasources/journey_settings_store.dart';
import 'package:comprei_no_topo_app/features/journey/data/models/journey_settings_model.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/income_step.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_settings.dart';
import 'package:comprei_no_topo_app/features/journey/domain/repositories/journey_settings_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';

/// Titular e geração da sessão.
typedef _Session = (String, int);

@LazySingleton(as: JourneySettingsRepository)
class JourneySettingsRepositoryImpl implements JourneySettingsRepository {
  JourneySettingsRepositoryImpl(this._store, this._auth);

  final JourneySettingsStore _store;
  final FirebaseAuth _auth;
  final _changes = StreamController<JourneySettings>.broadcast();

  /// A última resposta do servidor, só para a sessão que a pediu.
  (_Session, JourneySettings)? _confirmed;
  (_Session, Future<Result<JourneySettings>>)? _reading;

  /// Conta as gravações: uma leitura que começou antes delas chega velha.
  var _writes = 0;

  static const _denied = PermissionFailure(
    message: 'A sessão não permite acessar os degraus desta conta.',
  );

  SessionAccess get _access => SessionAccess.forAuth(_auth);

  bool _active(_Session session) {
    final (owner, generation) = session;
    return owner.isNotEmpty &&
        owner != 'guest' &&
        _auth.currentUser?.uid == owner &&
        _access.allows(owner, generation);
  }

  JourneySettings? _known(_Session session) => switch (_confirmed) {
    (final owner, final settings) when owner == session => settings,
    _ => null,
  };

  void _confirm(_Session session, JourneySettings settings) {
    _confirmed = (session, settings);
    _changes.add(settings);
  }

  static Failure _failure(Object error) => switch (error) {
    final Failure failure => failure,
    FormatException() => const ValidationFailure(
      message: 'Os dados desta conta são inválidos.',
    ),
    FirebaseException(code: 'permission-denied' || 'unauthenticated') =>
      _denied,
    FirebaseException(:final code)
        when code == 'unavailable' || code == 'deadline-exceeded' =>
      NetworkFailure(code: code),
    FirebaseException(:final code) => FirestoreFailure(
      message: 'Não foi possível confirmar os degraus da conta.',
      code: code,
    ),
    _ => const FirestoreFailure(
      message: 'Não foi possível confirmar os degraus da conta.',
    ),
  };

  @override
  Stream<JourneySettings> get changes => _changes.stream;

  @override
  Future<Result<JourneySettings>> read({bool refresh = false}) {
    final session = (_auth.currentUser?.uid ?? '', _access.generation);
    if (!_active(session)) return Future.value(const Err(_denied));
    final known = refresh ? null : _known(session);
    if (known != null) return Future.value(Success(known));
    // Duas telas pedindo juntas fazem uma leitura só.
    if (_reading case (final owner, final running) when owner == session) {
      return running;
    }
    final running = _load(session);
    _reading = (session, running);
    return running.whenComplete(() {
      if (identical(_reading?.$2, running)) _reading = null;
    });
  }

  Future<Result<JourneySettings>> _load(_Session session) async {
    final writes = _writes;
    try {
      final document = await _store.read(session.$1);
      if (!_active(session)) return const Err(_denied);
      if (writes != _writes) {
        if (_known(session) case final newer?) return Success(newer);
      }
      final settings = JourneySettingsModel.decode(document, session.$1);
      _confirm(session, settings);
      return Success(settings);
    } catch (error) {
      return Err(_active(session) ? _failure(error) : _denied);
    }
  }

  @override
  Future<Result<JourneySettings>> saveSteps(
    List<IncomeStep> steps, {
    required JourneySettings base,
  }) async {
    final session = (base.ownerId, _access.generation);
    if (!_active(session)) return const Err(_denied);
    final edited = List<IncomeStep>.unmodifiable(steps);
    if (!_valid(edited)) {
      return const Err(
        ValidationFailure(message: 'Confira o nome e o valor dos degraus.'),
      );
    }
    try {
      var saved = const <IncomeStep>[];
      await _store.writeSteps(
        session.$1,
        verifySession: () {
          if (!_active(session)) throw _denied;
        },
        decide: (document) {
          saved = IncomeStepRules.merge(
            base: base.incomeSteps,
            current: JourneySettingsModel.decode(
              document,
              session.$1,
            ).incomeSteps,
            edited: edited,
          );
          if (!_valid(saved)) {
            throw const ConflictFailure(
              message:
                  'Os degraus mudaram em outro aparelho e, juntos, passam de '
                  '12 ou repetem um nome. Feche e abra a edição para revisar.',
            );
          }
          return JourneySettingsModel.encode(saved);
        },
      );
      if (!_active(session)) return const Err(_denied);
      _writes++;
      final settings = JourneySettings(
        ownerId: session.$1,
        incomeSteps: List.unmodifiable(saved),
      );
      _confirm(session, settings);
      return Success(settings);
    } catch (error) {
      return Err(_active(session) ? _failure(error) : _denied);
    }
  }

  static bool _valid(List<IncomeStep> steps) =>
      IncomeStepRules.withinLimit(steps) &&
      steps.every((step) => step.isValidOwn) &&
      IncomeStepRules.check(steps).isEmpty;
}
