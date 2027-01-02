import 'dart:async';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/network_reading.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_settings.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_state.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/network_reader.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/street_repository.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/unlock_gate.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_cubit.dart';
import 'package:mocktail/mocktail.dart';

import 'street_fixture.dart';

class _Repository extends Mock implements StreetRepository {}

/// O modo rua de verdade sobre conta, rede e biometria de mentira.
class StreetWorld implements NetworkReader, UnlockGate, PasskeyEnrollment {
  StreetWorld({StreetAccount? account, this.fails = false}) {
    registerFallbackValue(StreetAccount());
    now = account ?? _street;
    when(() => repository.copy(any())).thenReturn(null);
    when(() => repository.load(any())).thenAnswer((_) async {
      await loading?.future;
      return fails ? const Err(FirestoreFailure(message: 'x')) : Success(now);
    });
    when(() => repository.serverTime(any()))
        .thenAnswer((_) async => Success(server));
    when(() => repository.confirm(any(), any()))
        .thenAnswer((_) async => Success(now = now.confirmed('nova')));
  }

  static final _street = account();
  final StreetRepository repository = _Repository();
  late StreetAccount now;
  bool fails;
  Completer<void>? loading;
  DateTime server = DateTime.utc(2027, 1, 1, 12);

  NetworkReading network = awayReading;
  UnlockAvailability available = UnlockAvailability.ready;
  UnlockOutcome outcome = UnlockOutcome.ok;
  Completer<void>? prompt;

  /// A resposta do navegador ao pedido de criar a passkey.
  UnlockOutcome creation = UnlockOutcome.ok;
  var prompts = 0;
  final _system = StreamController<void>.broadcast(sync: true);

  void moveTo(NetworkReading next) {
    network = next;
    _system.add(null);
  }

  StreetCubit cubit([StreetPlatform platform = StreetPlatform.android]) =>
      StreetCubit(repository, this, this, platform);

  @override
  Stream<void> get changes => _system.stream;

  @override
  Future<Result<NetworkReading>> read() async => Success(network);

  @override
  Future<Result<bool>> requestPermission() async => const Success(true);

  @override
  Future<Result<UnlockAvailability>> availability() async => Success(available);

  @override
  Future<Result<UnlockOutcome>> create() async {
    if (creation == UnlockOutcome.ok) available = UnlockAvailability.ready;
    return Success(creation);
  }

  @override
  Future<Result<void>> remove() async => const Success(null);

  @override
  Future<Result<UnlockOutcome>> unlock(String reason) async {
    prompts++;
    await prompt?.future;
    return Success(outcome);
  }
}
