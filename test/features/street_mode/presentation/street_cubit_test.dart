import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:clock/clock.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/network_reading.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_settings.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_state.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/trusted_network.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/network_reader.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/street_device.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/street_repository.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/unlock_gate.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_cubit.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_state_view.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../street_fakes.dart';
import '../street_fixture.dart';

class _Repository extends Mock implements StreetRepository {}

class _Reader implements NetworkReader {
  NetworkReading? now = awayReading;
  Completer<Result<NetworkReading>>? slow;
  var reads = 0;
  final system = StreamController<void>.broadcast(sync: true);

  @override
  Stream<void> get changes => system.stream;

  @override
  Future<Result<NetworkReading>> read() {
    reads++;
    if (slow case final slow?) return slow.future;
    return Future.value(
      now == null ? const Err(PermissionFailure(message: '')) : Success(now!),
    );
  }

  @override
  Future<Result<bool>> requestPermission() async => const Success(true);
}

class _Gate implements UnlockGate {
  UnlockAvailability available = UnlockAvailability.ready;
  UnlockOutcome outcome = UnlockOutcome.ok;
  Completer<void>? open;
  var checks = 0, prompts = 0;

  @override
  Future<Result<UnlockAvailability>> availability() async {
    checks++;
    return Success(available);
  }

  @override
  Future<Result<UnlockOutcome>> unlock(String reason) async {
    prompts++;
    await open?.future;
    return Success(outcome);
  }
}

class _PasskeyGate extends _Gate implements PasskeyEnrollment {
  var creations = 0;

  @override
  Future<Result<UnlockOutcome>> create() async {
    creations++;
    await open?.future;
    if (outcome == UnlockOutcome.ok) available = UnlockAvailability.ready;
    return Success(outcome);
  }

  @override
  Future<Result<void>> remove() async {
    available = UnlockAvailability.noneEnrolled;
    return const Success(null);
  }
}

void main() {
  late _Repository repository;
  late _Reader reader;
  late _Gate gate;
  final at = DateTime.utc(2027, 1, 1, 12);

  setUpAll(() {
    registerFallbackValue(StreetAccount());
    registerFallbackValue(homeMark);
  });

  setUp(() {
    repository = _Repository();
    reader = _Reader();
    gate = _Gate();
    when(() => repository.copy(any())).thenReturn(null);
    when(() => repository.load(any()))
        .thenAnswer((_) async => Success(account()));
    when(() => repository.serverTime(any()))
        .thenAnswer((_) async => Success(at));
  });

  StreetCubit build([StreetPlatform platform = StreetPlatform.android]) =>
      StreetCubit(repository, reader, gate, platform);

  void loads(StreetAccount account) =>
      when(() => repository.load(any()))
          .thenAnswer((_) async => Success(account));
  void serverNow(Duration after) =>
      when(() => repository.serverTime(any()))
          .thenAnswer((_) async => Success(at.add(after)));
  const failed = Err<StreetAccount>(FirestoreFailure(message: 'x'));

  TypeMatcher<StreetStateView> street(StreetState state) =>
      isA<StreetStateView>().having((view) => view.street, 'street', state);
  const onStreet = StreetState.locked(StreetReason.street);

  Future<StreetCubit> started([
    StreetPlatform platform = StreetPlatform.android,
  ]) async {
    final cubit = build(platform);
    addTearDown(cubit.close);
    await cubit.sessionStarted('A');
    return cubit;
  }

  group('leitura da conta', () {
    blocTest<StreetCubit, StreetStateView>(
      'modo desligado: abre sem ler a rede nem a biometria',
      setUp: () => loads(account(enabled: false)),
      build: build,
      act: (cubit) => cubit.sessionStarted('A'),
      expect: () => [street(StreetState.unknown), street(StreetState.off)],
      verify: (_) {
        expect(reader.reads, 0);
        expect(gate.checks, 0);
        expect(reader.system.hasListener, isFalse);
      },
    );

    blocTest<StreetCubit, StreetStateView>(
      'em rede segura: abre, com o apelido da rede',
      setUp: () => reader.now = reading(),
      build: build,
      act: (cubit) => cubit.sessionStarted('A'),
      expect: () => [
        street(StreetState.unknown),
        street(StreetState.home).having((v) => v.current, 'current', home),
      ],
      verify: (_) => expect(gate.prompts, 0),
    );

    blocTest<StreetCubit, StreetStateView>(
      'na rua: bloqueia, sem passar por aberto',
      build: build,
      act: (cubit) => cubit.sessionStarted('A'),
      expect: () => [street(StreetState.unknown), street(onStreet)],
    );

    blocTest<StreetCubit, StreetStateView>(
      'nome certo com ponto novo diz de qual rede é',
      setUp: () => reader.now = reading(point: otherPoint),
      build: build,
      act: (cubit) => cubit.sessionStarted('A'),
      skip: 1,
      expect: () => [
        street(const StreetState.locked(StreetReason.newPoint))
            .having((v) => v.sameName, 'sameName', home),
      ],
    );

    blocTest<StreetCubit, StreetStateView>(
      'sem conta e sem cópia, espera; "Tentar de novo" resolve',
      setUp: () =>
          when(() => repository.load(any())).thenAnswer((_) async => failed),
      build: build,
      act: (cubit) async {
        await cubit.sessionStarted('A');
        loads(account(enabled: false));
        await cubit.retry();
      },
      expect: () => [
        street(StreetState.unknown),
        street(StreetState.unknown)
            .having((v) => v.loadFailed, 'loadFailed', isTrue),
        street(StreetState.off)
            .having((v) => v.loadFailed, 'loadFailed', isFalse),
      ],
    );

    test('a cópia ligada decide antes da conta, e a conta a corrige', () async {
      final slow = Completer<Result<StreetAccount>>();
      when(() => repository.copy('A')).thenReturn(account());
      when(() => repository.load('A')).thenAnswer((_) => slow.future);
      final cubit = build();
      addTearDown(cubit.close);
      final start = cubit.sessionStarted('A');
      await pumpEventQueue();
      expect(cubit.state.street, onStreet);
      slow.complete(Success(account(enabled: false)));
      await start;
      expect(cubit.state.street, StreetState.off);
    });

    test('a cópia desligada não abre antes da conta', () async {
      final slow = Completer<Result<StreetAccount>>();
      when(() => repository.copy('A')).thenReturn(account(enabled: false));
      when(() => repository.load('A')).thenAnswer((_) => slow.future);
      final cubit = build();
      addTearDown(cubit.close);
      final start = cubit.sessionStarted('A');
      await pumpEventQueue();
      expect(cubit.state.street, StreetState.unknown);
      slow.complete(Success(account()));
      await start;
      expect(cubit.state.street, onStreet);
    });

    test('conta sem leitura: vale a cópia, e nada é gravado dela', () async {
      when(() => repository.load(any())).thenAnswer((_) async => failed);
      when(() => repository.copy('A')).thenReturn(account());
      final cubit = await started();
      expect(cubit.state.street, onStreet);
      expect(cubit.state.loadFailed, isTrue);
      expect((await cubit.removeNetwork('casa')).isErr, isTrue);
      expect((await cubit.unlock()).isSuccess, isTrue);
      expect(cubit.state.street, StreetState.unlocked);
      when(() => repository.copy('A')).thenReturn(account(enabled: false));
      await cubit.sessionStarted('A');
      expect(cubit.state.street, StreetState.off);
    });

    test(
      'a saída da conta apaga tudo, e a resposta atrasada não volta',
      () async {
        final slow = Completer<Result<StreetAccount>>();
        when(() => repository.load('A')).thenAnswer((_) => slow.future);
        final cubit = build();
        addTearDown(cubit.close);
        final start = cubit.sessionStarted('A');
        cubit.sessionEnded();
        slow.complete(Success(account()));
        await start;
        expect(cubit.state, const StreetStateView());
      },
    );

    test('o desbloqueio não passa de uma conta para outra', () async {
      final cubit = await started();
      await cubit.unlock();
      await cubit.sessionStarted('B');
      expect(cubit.state.street, onStreet);
    });

    test('o iPhone lê a conta e abre como hoje', () async {
      final cubit = await started(StreetPlatform.other);
      expect(cubit.state.street, StreetState.off);
      expect(cubit.state.account!.settings.enabled, isTrue);
      expect(reader.reads, 0);
    });
  });

  group('rede', () {
    test('a rede muda com o app aberto', () async {
      reader.now = reading();
      final cubit = await started();
      expect(cubit.state.street, StreetState.home);
      reader
        ..now = awayReading
        ..system.add(null);
      await pumpEventQueue();
      expect(cubit.state.street, onStreet);
      await cubit.unlock();
      expect(cubit.state.street, StreetState.unlocked);
      reader
        ..now = reading()
        ..system.add(null);
      await pumpEventQueue();
      expect(cubit.state.street, StreetState.home);
      // Passar por casa gasta o desbloqueio da rua.
      reader
        ..now = awayReading
        ..system.add(null);
      await pumpEventQueue();
      expect(cubit.state.street, onStreet);
    });

    test('leitura com falha é rua', () async {
      reader.now = null;
      expect((await started()).state.street, onStreet);
    });

    test('leitura com mais de 3 segundos é rua', () {
      fakeAsync((async) {
        reader.slow = Completer();
        final cubit = build();
        unawaited(cubit.sessionStarted('A'));
        async.elapse(const Duration(milliseconds: 2900));
        expect(cubit.state.street, StreetState.unknown);
        async.elapse(const Duration(milliseconds: 200));
        expect(cubit.state.street, onStreet);
        unawaited(cubit.close());
        async.flushMicrotasks();
      });
    });

    test('a leitura mais nova vence a atrasada', () async {
      reader.now = reading();
      final cubit = await started();
      final old = reader.slow = Completer();
      reader.system.add(null);
      reader
        ..slow = null
        ..now = awayReading
        ..system.add(null);
      await pumpEventQueue();
      old.complete(Success(reading()));
      await pumpEventQueue();
      expect(cubit.state.street, onStreet);
    });
  });

  group('desbloqueio', () {
    test('cancelar e falhar mantêm o motivo', () async {
      final cubit = await started();
      for (final outcome in [UnlockOutcome.canceled, UnlockOutcome.failed]) {
        gate.outcome = outcome;
        final result = await cubit.unlock();
        expect(
          (result.failureOrNull! as AuthFailure).isCancelled,
          outcome == UnlockOutcome.canceled,
        );
        expect(cubit.state.street, onStreet);
        expect(cubit.state.busy, isFalse);
      }
    });

    test(
      'o bloqueio do sistema vira motivo, e dá para tentar de novo',
      () async {
        final cubit = await started();
        for (final outcome in [
          UnlockOutcome.lockedTemporarily,
          UnlockOutcome.lockedPermanently,
          UnlockOutcome.canceled,
        ]) {
          gate.outcome = outcome;
          await cubit.unlock();
          expect(
            cubit.state.street,
            const StreetState.locked(StreetReason.biometricsLocked),
          );
        }
        gate.outcome = UnlockOutcome.ok;
        await cubit.unlock();
        expect(cubit.state.street, StreetState.unlocked);
      },
    );

    test('sem biometria, a tela do sistema nem abre', () async {
      gate.available = UnlockAvailability.noneEnrolled;
      final cubit = await started();
      expect(cubit.state.reason, StreetReason.noBiometrics);
      expect((await cubit.unlock()).isErr, isTrue);
      expect(gate.prompts, 0);
    });

    test('uma tela de biometria por vez', () async {
      final cubit = await started();
      gate.open = Completer();
      final first = cubit.unlock();
      expect(cubit.state.busy, isTrue);
      expect((await cubit.unlock()).isErr, isTrue);
      gate.open!.complete();
      expect((await first).isSuccess, isTrue);
      expect(gate.prompts, 1);
    });

    test('a biometria aceita depois da saída não abre outra sessão', () async {
      final cubit = await started();
      gate.open = Completer();
      final unlocking = cubit.unlock();
      await cubit.sessionStarted('B');
      gate.open!.complete();
      expect((await unlocking).isErr, isTrue);
      expect(cubit.state.street, onStreet);
      expect(cubit.state.busy, isFalse);
    });

    test('na Web, sem passkey, o app fica fechado', () async {
      gate.available = UnlockAvailability.noHardware;
      final cubit = await started(StreetPlatform.web);
      expect(cubit.state.reason, StreetReason.noBiometrics);
    });
  });

  group('biometria que mudou', () {
    const changed = StreetState.locked(StreetReason.biometricsChanged);

    Future<(StreetWorld, StreetCubit)> world(
      void Function(StreetWorld world) arrange,
    ) async {
      final world = StreetWorld();
      arrange(world);
      final cubit = world.cubit();
      addTearDown(cubit.close);
      await cubit.sessionStarted('A');
      return (world, cubit);
    }

    test('na rua, bloqueia e não oferece confirmar', () async {
      final (w, cubit) = await world((w) => w.fingerChanged = true);
      expect(cubit.state.street, changed);
      expect((await cubit.unlock()).isErr, isTrue);
      expect((await cubit.confirmBiometrics()).isErr, isTrue);
      expect(w.prompts, 0);
    });

    test('descoberta só ao desbloquear, também bloqueia', () async {
      final (w, cubit) = await world((_) {});
      w.fingerChanged = true;
      expect((await cubit.unlock()).failureOrNull, isA<AuthFailure>());
      expect(cubit.state.street, changed);
    });

    test('digital nova com o app desbloqueado fecha na volta', () async {
      final (w, cubit) = await world((_) {});
      await cubit.unlock();
      cubit.leftScreen();
      w.fingerChanged = true;
      await cubit.returnedToScreen();
      expect(cubit.state.street, changed);
    });

    test('em casa abre, e confirmar volta a valer na rua', () async {
      final (w, cubit) = await world(
        (w) => w
          ..fingerChanged = true
          ..network = reading(),
      );
      expect(cubit.state.street, StreetState.home);
      expect(cubit.state.biometricsChanged, isTrue);

      w.outcome = UnlockOutcome.canceled;
      expect((await cubit.confirmBiometrics()).isErr, isTrue);
      expect(cubit.state.biometricsChanged, isTrue);

      w.outcome = UnlockOutcome.ok;
      expect((await cubit.confirmBiometrics()).isSuccess, isTrue);
      expect(cubit.state.biometricsChanged, isFalse);
      expect(cubit.state.street, StreetState.home);
      expect((await cubit.confirmBiometrics()).isErr, isTrue);

      w.moveTo(awayReading);
      await pumpEventQueue();
      expect((await cubit.unlock()).isSuccess, isTrue);
    });

    test('em casa, desligar pede a confirmação antes', () async {
      final (w, cubit) = await world(
        (w) => w
          ..fingerChanged = true
          ..network = reading(),
      );
      expect((await cubit.disable()).isErr, isTrue);
      expect(cubit.state.street, StreetState.home);
      verifyNever(() => w.repository.disable(any(), any()));
    });

    test('ligar reconhece a biometria de agora', () async {
      final (w, cubit) = await world(
        (w) => w
          ..now = account(enabled: false)
          ..fingerChanged = true,
      );
      when(
        () => w.repository.enable(
          any(),
          any(),
          salt: any(named: 'salt'),
          mark: any(named: 'mark'),
          label: any(named: 'label'),
        ),
      ).thenAnswer((_) async => Success(account()));
      expect((await cubit.enable()).isSuccess, isTrue);
      expect(w.fingerChanged, isFalse);
      expect(cubit.state.street, StreetState.unlocked);
    });

    test('a chave nasce sem pedido só em rede segura', () async {
      final (street, _) = await world((_) {});
      expect(street.adoptions, 0);
      final (home, _) = await world((w) => w.network = reading());
      expect(home.adoptions, 1);
      final (off, _) = await world((w) => w.now = account(enabled: false));
      expect(off.adoptions, 0);
      // A conta não respondeu: a cópia pode ter uma rede já removida.
      final (copy, _) = await world((w) {
        w
          ..network = reading()
          ..fails = true;
        when(() => w.repository.copy(any())).thenReturn(account());
      });
      expect(copy.adoptions, 0);
    });

    test('sem biometria, a que vier depois terá de ser confirmada', () async {
      final (w, _) = await world(
        (w) => w.available = UnlockAvailability.noneEnrolled,
      );
      expect(w.adoptions, 1);
    });
  });

  test('os ajustes seguem o motivo do bloqueio', () async {
    for (final (arrange, kind) in <(void Function(StreetWorld), Object?)>[
      (
        (w) => w.network = reading(name: null, point: null, allowed: false),
        StreetSettingsKind.app,
      ),
      (
        (w) => w.network = reading(name: null, point: null, locationOn: false),
        StreetSettingsKind.location,
      ),
      (
        (w) => w.available = UnlockAvailability.noneEnrolled,
        StreetSettingsKind.biometrics,
      ),
      ((_) {}, null),
    ]) {
      final world = StreetWorld();
      arrange(world);
      final cubit = world.cubit();
      await cubit.sessionStarted('A');
      expect((await cubit.openSettings()).isSuccess, kind != null);
      expect(world.opened, [?kind]);
      await cubit.close();
    }
  });

  group('passkey deste navegador', () {
    late _PasskeyGate passkey;
    const onWeb = StreetState.locked(StreetReason.web);

    setUp(() {
      gate = passkey = _PasskeyGate()
        ..available = UnlockAvailability.noneEnrolled;
    });

    StreetCubit buildWeb() => build(StreetPlatform.web);

    TypeMatcher<StreetStateView> view(
      StreetState state,
      UnlockAvailability available, {
      required bool busy,
    }) => street(state)
        .having((v) => v.availability, 'availability', available)
        .having((v) => v.busy, 'busy', busy);

    blocTest<StreetCubit, StreetStateView>(
      'criar deixa a passkey pronta, sem desbloquear',
      build: buildWeb,
      act: (cubit) async {
        await cubit.sessionStarted('A');
        expect((await cubit.createPasskey()).isSuccess, isTrue);
      },
      skip: 2,
      expect: () => [
        view(onWeb, UnlockAvailability.noneEnrolled, busy: true),
        view(onWeb, UnlockAvailability.ready, busy: true),
        view(onWeb, UnlockAvailability.ready, busy: false),
      ],
      verify: (_) => expect(gate.prompts, 0),
    );

    blocTest<StreetCubit, StreetStateView>(
      'com o modo desligado, criar permite ligar',
      setUp: () => loads(account(enabled: false)),
      build: buildWeb,
      act: (cubit) async {
        await cubit.sessionStarted('A');
        await cubit.createPasskey();
      },
      skip: 3,
      expect: () => [
        view(StreetState.off, UnlockAvailability.ready, busy: true),
        view(StreetState.off, UnlockAvailability.ready, busy: false),
      ],
    );

    blocTest<StreetCubit, StreetStateView>(
      'remover não bloqueia o app já aberto',
      setUp: () => gate.available = UnlockAvailability.ready,
      build: buildWeb,
      act: (cubit) async {
        await cubit.sessionStarted('A');
        await cubit.unlock();
        expect((await cubit.removePasskey()).isSuccess, isTrue);
      },
      verify: (cubit) {
        expect(cubit.state.street, StreetState.unlocked);
        expect(cubit.state.availability, UnlockAvailability.noneEnrolled);
      },
    );

    test('cancelar e falhar ao criar mantêm o bloqueio', () async {
      final cubit = await started(StreetPlatform.web);
      for (final outcome in [UnlockOutcome.canceled, UnlockOutcome.failed]) {
        gate.outcome = outcome;
        final result = await cubit.createPasskey();
        expect(
          (result.failureOrNull! as AuthFailure).isCancelled,
          outcome == UnlockOutcome.canceled,
        );
        expect(cubit.state.street, onWeb);
        expect(cubit.state.availability, UnlockAvailability.noneEnrolled);
        expect(cubit.state.busy, isFalse);
      }
    });

    test('uma passkey criada depois da saída não muda a outra sessão', () async {
      final cubit = await started(StreetPlatform.web);
      gate.open = Completer();
      final creating = cubit.createPasskey();
      expect((await cubit.createPasskey()).isErr, isTrue);
      await cubit.sessionStarted('B');
      gate.open!.complete();
      expect((await creating).isErr, isTrue);
      expect(passkey.creations, 1);
      expect(cubit.state.availability, UnlockAvailability.noneEnrolled);
    });

    blocTest<StreetCubit, StreetStateView>(
      'sem passkey no portão, criar e remover devolvem indisponível',
      setUp: () => gate = _Gate(),
      build: build,
      act: (cubit) async {
        await cubit.sessionStarted('A');
        for (final result in [
          await cubit.createPasskey(),
          await cubit.removePasskey(),
        ]) {
          expect(result.failureOrNull, isA<ValidationFailure>());
        }
      },
      verify: (cubit) {
        expect(cubit.state.street, onStreet);
        expect(gate.checks, 1);
      },
    );
  });

  group('segundo plano', () {
    Future<StreetState> away(Duration time) async {
      var now = DateTime(2027, 1, 1, 12);
      return withClock(Clock(() => now), () async {
        final cubit = await started();
        await cubit.unlock();
        cubit.leftScreen();
        now = now.add(time);
        final returned = cubit.returnedToScreen();
        final first = cubit.state.street;
        await returned;
        expect(cubit.state.street, first, reason: 'decide antes de ler a rede');
        return first;
      });
    }

    test('até 1 minuto continua aberto', () async {
      expect(await away(const Duration(seconds: 40)), StreetState.unlocked);
      expect(await away(const Duration(minutes: 1)), StreetState.unlocked);
    });

    test('depois de 1 minuto bloqueia', () async {
      expect(await away(const Duration(seconds: 61)), onStreet);
    });

    test('a volta lê a rede de novo', () async {
      reader.now = reading();
      final cubit = await started();
      cubit.leftScreen();
      reader.now = awayReading;
      await cubit.returnedToScreen();
      expect(cubit.state.street, onStreet);
    });

    test('com o modo desligado, a volta não lê nada', () async {
      loads(account(enabled: false));
      final cubit = await started();
      cubit.leftScreen();
      await cubit.returnedToScreen();
      expect(reader.reads, 0);
      verify(() => repository.load(any())).called(1);
    });
  });

  group('ligar', () {
    setUp(() {
      loads(StreetAccount());
      reader.now = reading();
      when(
        () => repository.enable(
          any(),
          any(),
          salt: any(named: 'salt'),
          mark: any(named: 'mark'),
          label: any(named: 'label'),
        ),
      ).thenAnswer((call) async {
        final before = call.positionalArguments[1] as StreetAccount;
        final mark = call.namedArguments[#mark] as NetworkMark?;
        return Success(
          StreetAccount(
            settings: StreetSettings(
              enabled: true,
              salt: call.namedArguments[#salt] as String,
            ),
            networks: [
              ...before.networks,
              if (mark != null)
                TrustedNetwork(
                  id: 'nova',
                  label: call.namedArguments[#label] as String,
                  nameHash: mark.nameHash,
                  points: [mark.pointHash],
                ),
            ],
          ),
        );
      });
    });

    test('em casa: cadastra a rede e o app segue aberto', () async {
      final cubit = await started();
      final seen = <StreetStatus>{};
      final subscription = cubit.stream.listen((v) => seen.add(v.status));
      expect((await cubit.enable(label: ' Casa ')).isSuccess, isTrue);
      await pumpEventQueue();
      await subscription.cancel();
      expect(cubit.state.street, StreetState.home);
      expect(cubit.state.current!.label, 'Casa');
      expect(gate.prompts, 1);
      expect(seen, {StreetStatus.off, StreetStatus.home});
      expect(reader.system.hasListener, isTrue);
    });

    test('sem rede legível, sem apelido ou sem biometria não liga', () async {
      final cubit = await started();
      Future<void> refuses({String? label = 'Casa'}) async {
        expect((await cubit.enable(label: label)).isErr, isTrue);
        expect(cubit.state.street, StreetState.off);
      }

      await refuses(label: '  ');
      await refuses(label: 'a' * 41);
      reader.now = reading(allowed: false, name: null, point: null);
      await refuses();
      reader.now = reading();
      gate.available = UnlockAvailability.noneEnrolled;
      await refuses();
      expect(gate.prompts, 0);
      gate
        ..available = UnlockAvailability.ready
        ..outcome = UnlockOutcome.canceled;
      await refuses();
      verifyNever(
        () => repository.enable(
          any(),
          any(),
          salt: any(named: 'salt'),
          mark: any(named: 'mark'),
          label: any(named: 'label'),
        ),
      );
    });

    test('com rede já cadastrada, liga na rua com o mesmo sal', () async {
      loads(account(enabled: false));
      reader.now = awayReading;
      final cubit = await started();
      expect((await cubit.enable()).isSuccess, isTrue);
      expect(cubit.state.street, StreetState.unlocked);
      expect(cubit.state.account!.settings.salt, salt);
      expect(cubit.state.account!.networks, [home]);
    });

    test('no iPhone não liga', () async {
      final cubit = await started(StreetPlatform.other);
      expect((await cubit.enable(label: 'Casa')).isErr, isTrue);
    });
  });

  group('pedido com espera', () {
    final pending = account(pending: StreetRequest.disable(at: at));

    setUp(() {
      when(() => repository.requestDisable(any(), any()))
          .thenAnswer((_) async => Success(pending));
      when(() => repository.disable(any(), any()))
          .thenAnswer((_) async => Success(account(enabled: false)));
      when(() => repository.cancelRequest(any(), any()))
          .thenAnswer((_) async => Success(account()));
      when(() => repository.confirm(any(), any())).thenAnswer(
        (call) async => Success(
          (call.positionalArguments[1] as StreetAccount).confirmed('nova'),
        ),
      );
      when(
        () => repository.requestNetwork(
          any(),
          any(),
          mark: any(named: 'mark'),
          label: any(named: 'label'),
          networkId: any(named: 'networkId'),
        ),
      ).thenAnswer(
        (call) async => Success(
          (call.positionalArguments[1] as StreetAccount).withPending(
            StreetRequest.network(
              at: at,
              mark: call.namedArguments[#mark] as NetworkMark,
              label: call.namedArguments[#label] as String,
              networkId: call.namedArguments[#networkId] as String?,
            ),
          ),
        ),
      );
    });

    test('em casa, desligar é na hora, com biometria', () async {
      reader.now = reading();
      final cubit = await started();
      expect((await cubit.disable()).isSuccess, isTrue);
      expect(cubit.state.street, StreetState.off);
      expect(gate.prompts, 1);
      expect(reader.system.hasListener, isFalse);
      verifyNever(() => repository.requestDisable(any(), any()));
    });

    test('na rua, desligar vira pedido e o modo continua ligado', () async {
      final cubit = await started();
      expect((await cubit.disable()).isErr, isTrue, reason: 'bloqueado');
      await cubit.unlock();
      expect((await cubit.disable()).isSuccess, isTrue);
      expect(gate.prompts, 2);
      expect(cubit.state.street, StreetState.unlocked);
      expect(cubit.state.request!.kind, StreetRequestKind.disable);
      expect(cubit.state.requestPhase, StreetRequestPhase.waiting);
      verifyNever(() => repository.disable(any(), any()));
    });

    test('sair de casa com a biometria aberta não desliga na hora', () async {
      reader.now = reading();
      final cubit = await started();
      gate.open = Completer();
      final disabling = cubit.disable();
      reader
        ..now = awayReading
        ..system.add(null);
      await pumpEventQueue();
      gate.open!.complete();
      expect((await disabling).isErr, isTrue);
      verifyNever(() => repository.disable(any(), any()));
    });

    test('na Web, desligar sempre espera', () async {
      final cubit = await started(StreetPlatform.web);
      await cubit.unlock();
      await cubit.disable();
      expect(cubit.state.requestPhase, StreetRequestPhase.waiting);
    });

    test('cadastrar a rede da rua, e o ponto novo de uma rede', () async {
      final cubit = await started();
      await cubit.unlock();
      expect((await cubit.requestNetwork()).isErr, isTrue, reason: 'apelido');
      expect((await cubit.requestNetwork(label: 'Trabalho')).isSuccess, isTrue);
      expect(cubit.state.request!.mark, awayMark);
      expect(cubit.state.request!.networkId, isNull);
      expect(cubit.state.street, StreetState.unlocked);

      reader
        ..now = reading(point: otherPoint)
        ..system.add(null);
      await pumpEventQueue();
      expect((await cubit.requestNetwork()).isSuccess, isTrue);
      expect(cubit.state.request!.networkId, 'casa');
      expect(cubit.state.request!.label, 'Casa');
    });

    test('em casa não há o que cadastrar', () async {
      reader.now = reading();
      final cubit = await started();
      expect((await cubit.requestNetwork(label: 'x')).isErr, isTrue);
    });

    test('os limites de redes e de pontos', () async {
      TrustedNetwork full(int i) => TrustedNetwork(
        id: '$i',
        label: '$i',
        nameHash: i == 0 ? homeMark.nameHash : '$i',
        points: [for (var p = 0; p < 12; p++) '$i-$p'],
      );
      loads(account(networks: [for (var i = 0; i < 10; i++) full(i)]));
      final cubit = await started();
      await cubit.unlock();
      expect(
        (await cubit.requestNetwork(label: 'x')).failureOrNull!.message,
        contains('10 redes'),
      );
      reader
        ..now = reading()
        ..system.add(null);
      await pumpEventQueue();
      expect(cubit.state.sameName!.id, '0');
      expect(
        (await cubit.requestNetwork()).failureOrNull!.message,
        contains('12 pontos'),
      );
    });

    test('confirmar antes da hora ou vencido não pede biometria', () async {
      loads(pending);
      final cubit = await started();
      for (final age in [
        const Duration(minutes: 10),
        const Duration(hours: 25),
      ]) {
        serverNow(age);
        expect((await cubit.confirmRequest()).isErr, isTrue);
      }
      expect(gate.prompts, 0);
      verifyNever(() => repository.confirm(any(), any()));
    });

    test('o relógio do aparelho adiantado não apressa o pedido', () async {
      await withClock(
        Clock.fixed(at.add(const Duration(hours: 2, minutes: 10))),
        () async {
          loads(pending);
          serverNow(const Duration(minutes: 10));
          final cubit = await started();
          expect(cubit.state.requestPhase, StreetRequestPhase.waiting);
          expect(cubit.requestRemaining, const Duration(minutes: 50));
        },
      );
    });

    test('a contagem anda entre as leituras do servidor', () async {
      var now = at;
      await withClock(Clock(() => now), () async {
        loads(pending);
        serverNow(const Duration(minutes: 50));
        final cubit = await started();
        now = now.add(const Duration(minutes: 4));
        expect(cubit.requestRemaining, const Duration(minutes: 6));
        now = now.add(const Duration(minutes: 6));
        expect(cubit.requestPhase, StreetRequestPhase.ready);
      });
    });

    test('pronto: confirma com biometria, até na tela de bloqueio', () async {
      loads(pending);
      serverNow(const Duration(hours: 2));
      final cubit = await started();
      expect(cubit.state.street, onStreet);
      expect(cubit.state.requestPhase, StreetRequestPhase.ready);
      gate.outcome = UnlockOutcome.canceled;
      expect((await cubit.confirmRequest()).isErr, isTrue);
      verifyNever(() => repository.confirm(any(), any()));
      gate.outcome = UnlockOutcome.ok;
      expect((await cubit.confirmRequest()).isSuccess, isTrue);
      expect(cubit.state.street, StreetState.off);
    });

    test('confirmar a rede em que está abre como rede segura', () async {
      loads(
        account(
          pending: StreetRequest.network(
            at: at,
            mark: awayMark,
            label: 'Trabalho',
          ),
        ),
      );
      serverNow(const Duration(hours: 2));
      final cubit = await started();
      await cubit.confirmRequest();
      expect(cubit.state.street, StreetState.home);
      expect(cubit.state.current!.label, 'Trabalho');
    });

    test('sem a hora do servidor não confirma', () async {
      loads(pending);
      when(() => repository.serverTime(any()))
          .thenAnswer((_) async => const Err(NetworkFailure()));
      final cubit = await started();
      expect(cubit.state.requestPhase, isNull);
      expect(
        (await cubit.confirmRequest()).failureOrNull,
        isA<NetworkFailure>(),
      );
      expect(gate.prompts, 0);
    });

    test('cancelar é na hora, sem biometria', () async {
      loads(pending);
      final cubit = await started();
      expect((await cubit.cancelRequest()).isSuccess, isTrue);
      expect(cubit.state.request, isNull);
      expect(cubit.state.requestPhase, isNull);
      expect(gate.prompts, 0);
    });
  });

  group('redes da conta', () {
    test('remover é na hora e pode bloquear o app', () async {
      reader.now = reading();
      when(() => repository.removeNetwork(any(), any(), any()))
          .thenAnswer((_) async => Success(account(networks: const [])));
      final cubit = await started();
      expect((await cubit.removeNetwork('casa')).isSuccess, isTrue);
      expect(gate.prompts, 0);
      expect(cubit.state.street, onStreet);
    });

    test('renomear confere o apelido', () async {
      reader.now = reading();
      when(() => repository.rename(any(), any(), any(), any()))
          .thenAnswer((_) async => Success(account()));
      final cubit = await started();
      expect((await cubit.rename('casa', '')).isErr, isTrue);
      expect((await cubit.rename('casa', ' Lar ')).isSuccess, isTrue);
      verify(() => repository.rename('A', any(), 'casa', 'Lar')).called(1);
    });

    test('renomear um ponto grava na hora e atualiza a conta', () async {
      reader.now = reading();
      final casa = account().network('casa')!, point = casa.points.first;
      final named = account(networks: [casa.withPointLabel(point, 'Sala')]);
      when(() => repository.renamePoint(any(), any(), any(), any(), any()))
          .thenAnswer((_) async => Success(named));
      final cubit = await started();
      expect(
        (await cubit.renamePoint('casa', point, 'Sala')).isSuccess,
        isTrue,
      );
      verify(
        () => repository.renamePoint('A', account(), 'casa', point, 'Sala'),
      ).called(1);
      expect(cubit.state.account, named);
      expect(gate.prompts, 0);

      when(() => repository.renamePoint(any(), any(), any(), any(), any()))
          .thenAnswer((_) async => failed);
      expect((await cubit.renamePoint('casa', point, '')).isErr, isTrue);
      expect(cubit.state.account, named);
      expect(cubit.state.busy, isFalse);
    });

    test('a falha ao gravar mantém a conta como estava', () async {
      reader.now = reading();
      when(() => repository.removeNetwork(any(), any(), any()))
          .thenAnswer((_) async => failed);
      final cubit = await started();
      expect((await cubit.removeNetwork('casa')).isErr, isTrue);
      expect(cubit.state.account, account());
      expect(cubit.state.busy, isFalse);
    });
  });
}
