import 'dart:async';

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
import 'package:comprei_no_topo_app/features/street_mode/domain/services/network_fingerprint.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/services/street_policy.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_state_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// O modo rua da sessão. Com o modo desligado na conta, não lê a rede nem a
/// biometria. O desbloqueio vive só aqui, em memória.
class StreetCubit extends Cubit<StreetStateView> {
  StreetCubit(
    this._repository,
    this._reader,
    this._gate,
    this._platform, {
    this._device = const NoStreetDevice(),
  }) : super(const StreetStateView());

  final StreetRepository _repository;
  final NetworkReader _reader;
  final UnlockGate _gate;
  final StreetPlatform _platform;
  final StreetDevice _device;
  static const _policy = StreetPolicy();

  String? _owner;

  /// Distingue duas entradas seguidas do mesmo titular.
  int _session = 0;

  StreetAccount? _account;

  /// [_account] veio da conta, e não da cópia deste aparelho.
  bool _confirmed = false;
  bool _loadFailed = false;
  int _loads = 0;

  NetworkReading? _reading;
  UnlockAvailability? _availability;
  bool _biometricsChanged = false;
  bool _sensed = false;
  int _senses = 0;
  StreamSubscription<void>? _changes;

  StreetPass? _pass;
  DateTime? _leftAt;
  bool _lockedOut = false;
  bool _busy = false;

  /// A hora do servidor na última leitura e o tempo desde ela.
  ({DateTime at, Stopwatch since})? _server;

  bool get _active =>
      (_account?.settings.enabled ?? false) &&
      _platform != StreetPlatform.other;

  // Sessão

  /// Depois de `/api/auth/me` aprovar e do perfil lido.
  Future<void> sessionStarted(String ownerId) async {
    _reset();
    _owner = ownerId;
    emit(const StreetStateView());
    // Uma cópia ligada já decide. A desligada espera a conta: o modo pode ter
    // sido ligado em outro aparelho.
    final copy = _repository.copy(ownerId);
    if (copy != null && copy.settings.enabled) {
      _account = copy;
      if (_active) unawaited(_sense());
    }
    await _load();
  }

  void sessionEnded() {
    _reset();
    emit(const StreetStateView());
  }

  void _reset() {
    _session++;
    _owner = null;
    _account = null;
    _confirmed = _loadFailed = _sensed = _lockedOut = _busy = false;
    _biometricsChanged = false;
    _reading = null;
    _availability = null;
    _pass = null;
    _server = null;
    _unfollow();
  }

  /// "Tentar de novo", quando a conta não pôde ser lida.
  Future<void> retry() async {
    if (_owner != null) await _load();
  }

  Future<void> _load() async {
    final owner = _owner!, session = _session, load = ++_loads;
    final result = await _repository.load(owner);
    if (!_isCurrent(session) || load != _loads) return;
    switch (result) {
      case Success(:final data):
        _account = data;
        _confirmed = true;
        _loadFailed = false;
      case Err():
        _loadFailed = true;
        _account ??= _repository.copy(owner);
    }
    if (_active) {
      await _sense();
    } else {
      _evaluate();
    }
    if (_isCurrent(session) && _confirmed && _pending != null) {
      await _syncServer();
    }
  }

  // Rede e biometria do aparelho

  Future<void> _sense() async {
    final session = _session, sense = ++_senses;
    final (reading, availability, changed) = await (
      _readNetwork(),
      _readGate(),
      _readChanged(),
    ).wait;
    // Uma leitura mais nova já começou.
    if (!_isCurrent(session) || sense != _senses) return;
    _reading = reading;
    _availability = availability;
    _biometricsChanged = changed;
    _sensed = true;
    _evaluate();
    _adopt();
  }

  /// O aparelho que ativou o modo antes da chave existir, ou que o recebeu de
  /// outro, passa a reconhecer a biometria de agora quando está em rede segura.
  /// Sem nenhuma, a que for cadastrada depois terá de ser confirmada.
  void _adopt() {
    final binding = _binding;
    if (binding == null || !_active) return;
    if (_availability == UnlockAvailability.noneEnrolled ||
        _confirmed && state.status == StreetStatus.home) {
      unawaited(binding.adopt().then((_) {}, onError: (Object _) {}));
    }
  }

  BiometricBinding? get _binding => switch (_gate) {
    final BiometricBinding binding => binding,
    _ => null,
  };

  /// Sem resposta, vale "não mudou": o desbloqueio confere a chave de novo.
  Future<bool> _readChanged() async {
    final binding = _binding;
    if (binding == null) return false;
    try {
      final result = await binding.changed().timeout(StreetPolicy.readLimit);
      return result.dataOrNull ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<NetworkReading?> _readNetwork() async {
    try {
      return (await _reader.read().timeout(StreetPolicy.readLimit)).dataOrNull;
    } catch (_) {
      return null;
    }
  }

  Future<UnlockAvailability> _readGate() async {
    try {
      final result = await _gate.availability().timeout(StreetPolicy.readLimit);
      return result.dataOrNull ?? UnlockAvailability.noHardware;
    } catch (_) {
      return UnlockAvailability.noHardware;
    }
  }

  void _follow() => _changes ??= _reader.changes.listen(
    (_) => unawaited(_sense()),
    onError: (Object _) {},
  );

  void _unfollow() {
    unawaited(_changes?.cancel());
    _changes = null;
  }

  NetworkMark? get _mark =>
      NetworkFingerprint.mark(_account?.settings.salt ?? '', _reading);

  void _evaluate() {
    // Ligado e sem a primeira leitura da rede, o portão ainda espera.
    final waiting = _active && !_sensed;
    final street = waiting
        ? StreetState.unknown
        : _policy.decide(
            platform: _platform,
            account: _account,
            reading: _reading,
            availability: _availability ?? UnlockAvailability.noHardware,
            pass: _pass,
            lockedOut: _lockedOut,
            biometricsChanged: _biometricsChanged,
          );
    if (!waiting && street.status != StreetStatus.unlocked) _pass = null;
    _active ? _follow() : _unfollow();
    _publish(street);
  }

  void _publish(StreetState street) {
    if (isClosed) return;
    final mark = _active ? _mark : null;
    final match = NetworkFingerprint.match(
      _account?.networks ?? const [],
      mark,
    );
    emit(
      StreetStateView(
        street: street,
        account: _account,
        current: match.trusted,
        sameName: match.sameName,
        onWifi: mark != null,
        availability: _availability,
        biometricsChanged: _active && _biometricsChanged,
        requestPhase: requestPhase,
        busy: _busy,
        loadFailed: _loadFailed,
      ),
    );
  }

  // Ciclo de vida do app

  /// O app saiu da tela: começa a contar o minuto.
  void leftScreen() {
    if (_leftAt != null) return;
    _leftAt = clock.now();
    if (_pass != null) _pass = StreetPass(leftAt: _leftAt);
  }

  Future<void> returnedToScreen() async {
    if (_pass != null) {
      _pass = _policy.isValid(_pass) ? const StreetPass() : null;
    }
    _leftAt = null;
    _lockedOut = false;
    if (_owner == null) return;
    // Vencido, bloqueia antes de qualquer leitura.
    if (_active) _evaluate();
    if (_loadFailed) return _load();
    if (!_active) return;
    final session = _session;
    await _sense();
    if (_isCurrent(session) && _pending != null) await _syncServer();
  }

  // Desbloqueio

  /// Abre a tela de biometria do sistema, ou a passkey na Web. Cancelar não
  /// muda o motivo do bloqueio.
  Future<Result<void>> unlock() => _exclusive((session) async {
    if (state.status != StreetStatus.locked ||
        !(state.reason!.canUnlock ||
            state.reason == StreetReason.biometricsLocked)) {
      return const Err(_notNow);
    }
    final asked = await _ask('Abrir o Comprei no Topo', session);
    if (asked.isSuccess) {
      _pass = StreetPass(leftAt: _leftAt);
      _evaluate();
    }
    return asked;
  });

  /// "Confirmar nova biometria". Só em rede segura, e não desbloqueia nada.
  Future<Result<void>> confirmBiometrics() => _exclusive((session) async {
    if (state.status != StreetStatus.home || !_biometricsChanged) {
      return const Err(_notNow);
    }
    final asked = await _ask('Confirmar a nova biometria', session, bind: true);
    if (asked.isSuccess) await _sense();
    return asked;
  });

  /// Abre o ajuste do sistema que resolve o motivo do bloqueio. Ao voltar ao
  /// app, [returnedToScreen] lê tudo de novo.
  Future<Result<void>> openSettings() async => switch (state.reason) {
    StreetReason.noPermission => await _device.openSettings(
      StreetSettingsKind.app,
    ),
    StreetReason.locationOff => await _device.openSettings(
      StreetSettingsKind.location,
    ),
    StreetReason.noBiometrics => await _device.openSettings(
      StreetSettingsKind.biometrics,
    ),
    _ => const Err(_notNow),
  };

  /// Com [bind], a biometria aceita passa a ser a reconhecida neste aparelho.
  Future<Result<void>> _ask(
    String reason,
    int session, {
    bool bind = false,
  }) async {
    final binding = bind ? _binding : null;
    UnlockOutcome outcome;
    try {
      final result = await (binding?.bind(reason) ?? _gate.unlock(reason));
      outcome = result.dataOrNull ?? UnlockOutcome.failed;
    } catch (_) {
      outcome = UnlockOutcome.failed;
    }
    if (!_isCurrent(session)) return const Err(_sessionChanged);
    switch (outcome) {
      case UnlockOutcome.ok:
        _lockedOut = false;
        if (bind) _biometricsChanged = false;
        return const Success(null);
      case UnlockOutcome.changed:
        _biometricsChanged = true;
        _evaluate();
        return const Err(
          AuthFailure(
            message:
                'A biometria deste aparelho mudou. Confirme a nova em uma '
                'rede segura.',
          ),
        );
      case UnlockOutcome.canceled:
        return const Err(
          AuthFailure(message: 'Verificação cancelada.', isCancelled: true),
        );
      case UnlockOutcome.lockedTemporarily || UnlockOutcome.lockedPermanently:
        _lockedOut = true;
        _evaluate();
        return const Err(
          AuthFailure(message: 'A biometria está travada pelo sistema.'),
        );
      case UnlockOutcome.failed:
        return const Err(
          AuthFailure(message: 'Não foi possível verificar que é você.'),
        );
    }
  }

  // Passkey deste navegador

  /// Cria a passkey, com o modo ligado ou não. Não desbloqueia: o desbloqueio
  /// é pedido depois, por [unlock].
  Future<Result<void>> createPasskey() => _withPasskey((enrollment) async {
    UnlockOutcome outcome;
    try {
      final result = await enrollment.create();
      outcome = result.dataOrNull ?? UnlockOutcome.failed;
    } catch (_) {
      outcome = UnlockOutcome.failed;
    }
    return switch (outcome) {
      UnlockOutcome.ok => const Success(null),
      UnlockOutcome.canceled => const Err(
        AuthFailure(message: 'Criação cancelada.', isCancelled: true),
      ),
      _ => const Err(AuthFailure(message: 'Não foi possível criar a passkey.')),
    };
  });

  /// Esquece a passkey neste navegador. Não bloqueia o app já aberto.
  Future<Result<void>> removePasskey() =>
      _withPasskey((enrollment) => enrollment.remove());

  Future<Result<void>> _withPasskey(
    Future<Result<void>> Function(PasskeyEnrollment enrollment) body,
  ) => _exclusive((session) async {
    final gate = _gate;
    if (gate is! PasskeyEnrollment) return const Err(_noPasskey);
    final result = await body(gate as PasskeyEnrollment);
    if (!_isCurrent(session)) return const Err(_sessionChanged);
    if (result.isSuccess) await _sense();
    return result;
  });

  // Ligar e desligar

  /// Liga o modo. Sem rede cadastrada no Android, [label] nomeia a rede atual,
  /// que é cadastrada junto. Peça a permissão de localização antes.
  Future<Result<void>> enable({String? label}) => _exclusive((session) async {
    final account = _writable;
    if (account == null) return const Err(_notRead);
    if (account.settings.enabled) return const Err(_notNow);
    if (_platform == StreetPlatform.other) {
      return const Err(
        ValidationFailure(
          message: 'O modo rua ainda não funciona neste aparelho.',
        ),
      );
    }
    final (reading, availability) = await (_readNetwork(), _readGate()).wait;
    if (!_isCurrent(session)) return const Err(_sessionChanged);
    if (availability != UnlockAvailability.ready) return const Err(_noGate);
    final salt = account.settings.salt.isEmpty
        ? NetworkFingerprint.newSalt()
        : account.settings.salt;
    final first =
        _platform == StreetPlatform.android && account.networks.isEmpty;
    final mark = first ? NetworkFingerprint.mark(salt, reading) : null;
    if (first && mark == null) return Err(_unreadable(reading));
    final name = first ? _label(label) : null;
    if (first && name == null) return const Err(_badLabel);

    final asked = await _ask('Ligar o modo rua', session, bind: true);
    if (asked.isErr) return asked;
    // Antes de gravar: o modo liga já com a resposta, sem passar por bloqueado.
    _reading = reading;
    _availability = availability;
    _sensed = true;
    _pass = StreetPass(leftAt: _leftAt);
    final saved = await _save(
      session,
      (owner) => _repository.enable(
        owner,
        account,
        salt: salt,
        mark: mark,
        label: name,
      ),
    );
    if (saved.isErr && _isCurrent(session)) _pass = null;
    return saved;
  });

  /// Em rede segura, desliga depois da biometria. Na rua, grava o pedido, que
  /// espera 1 hora.
  Future<Result<void>> disable() => _exclusive((session) async {
    final account = _writable;
    if (account == null) return const Err(_notRead);
    if (!_openAndActive) return const Err(_notNow);
    final asked = await _ask('Desligar o modo rua', session);
    if (asked.isErr) return asked;
    // A rede pode ter mudado com a tela de biometria aberta.
    return switch (state.status) {
      StreetStatus.home => _save(
        session,
        (owner) => _repository.disable(owner, account),
      ),
      StreetStatus.unlocked => _saveRequest(
        session,
        (owner) => _repository.requestDisable(owner, account),
      ),
      _ => const Err(_notNow),
    };
  });

  // Redes

  /// Pede o cadastro da rede atual, na rua. Se o nome já é de uma rede segura,
  /// pede a inclusão do ponto nela e ignora [label].
  Future<Result<void>> requestNetwork({String? label}) => _exclusive((
    session,
  ) async {
    final account = _writable, mark = _mark;
    if (account == null) return const Err(_notRead);
    if (_platform != StreetPlatform.android ||
        state.status != StreetStatus.unlocked) {
      return const Err(_notNow);
    }
    if (mark == null) return Err(_unreadable(_reading));
    final existing = NetworkFingerprint.match(account.networks, mark).sameName;
    if (existing == null
        ? account.networks.length >= StreetAccount.maxNetworks
        : existing.points.length >= TrustedNetwork.maxPoints) {
      return Err(
        ValidationFailure(
          message: existing == null
              ? 'O limite é de ${StreetAccount.maxNetworks} redes. '
                    'Remova uma para cadastrar outra.'
              : 'O limite é de ${TrustedNetwork.maxPoints} pontos por '
                    'rede. Remova um para incluir outro.',
        ),
      );
    }
    final name = existing?.label ?? _label(label);
    if (name == null) return const Err(_badLabel);
    final asked = await _ask('Pedir o cadastro desta rede', session);
    if (asked.isErr) return asked;
    return _saveRequest(
      session,
      (owner) => _repository.requestNetwork(
        owner,
        account,
        mark: mark,
        label: name,
        networkId: existing?.id,
      ),
    );
  });

  Future<Result<void>> rename(String networkId, String label) =>
      _exclusive((session) async {
        final account = _writable, name = _label(label);
        if (account == null) return const Err(_notRead);
        if (!state.status.isOpen) return const Err(_notNow);
        if (name == null) return const Err(_badLabel);
        return _save(
          session,
          (owner) => _repository.rename(owner, account, networkId, name),
        );
      });

  /// Apertar é imediato: sem biometria e sem espera.
  Future<Result<void>> removeNetwork(String networkId) => _tighten(
    (owner, account) => _repository.removeNetwork(owner, account, networkId),
  );

  Future<Result<void>> removePoint(String networkId, String pointHash) =>
      _tighten(
        (owner, account) =>
            _repository.removePoint(owner, account, networkId, pointHash),
      );

  /// Em branco, tira o nome do ponto.
  Future<Result<void>> renamePoint(
    String networkId,
    String pointHash,
    String label,
  ) => _tighten(
    (owner, account) =>
        _repository.renamePoint(owner, account, networkId, pointHash, label),
  );

  Future<Result<void>> cancelRequest() => _tighten(_repository.cancelRequest);

  Future<Result<void>> _tighten(
    Future<Result<StreetAccount>> Function(String owner, StreetAccount account)
    write,
  ) => _exclusive((session) async {
    final account = _writable;
    if (account == null) return const Err(_notRead);
    return _save(session, (owner) => write(owner, account));
  });

  // Pedido com espera

  StreetRequest? get _pending => _account?.settings.pending;

  DateTime? get _serverNow => switch (_server) {
    (:final at, :final since) => at.add(since.elapsed),
    null => null,
  };

  /// A situação do pedido agora. Nula sem pedido ou sem a hora do servidor.
  StreetRequestPhase? get requestPhase => switch ((_pending, _serverNow)) {
    (final request?, final now?) => request.phaseAt(now),
    _ => null,
  };

  /// Quanto falta da espera, para a contagem na tela.
  Duration? get requestRemaining => switch ((_pending, _serverNow)) {
    (final request?, final now?) => request.remainingAt(now),
    _ => null,
  };

  /// Aplica o pedido pronto. Vale também na tela de bloqueio.
  Future<Result<void>> confirmRequest() => _exclusive((session) async {
    final account = _writable;
    if (account == null) return const Err(_notRead);
    if (account.settings.pending == null) return const Err(_notNow);
    // A contagem da tela pode estar velha: quem decide é o servidor, agora.
    if (!await _syncServer()) return const Err(_noServerTime);
    if (!_isCurrent(session)) return const Err(_sessionChanged);
    switch (requestPhase) {
      case StreetRequestPhase.ready:
        break;
      case StreetRequestPhase.expired:
        return const Err(
          ValidationFailure(message: 'O pedido venceu. Peça de novo.'),
        );
      case _:
        return const Err(
          ValidationFailure(message: 'O pedido ainda não está pronto.'),
        );
    }
    final asked = await _ask('Confirmar o pedido', session);
    if (asked.isErr) return asked;
    return _save(session, (owner) => _repository.confirm(owner, account));
  });

  Future<bool> _syncServer() async {
    final session = _session;
    final now = (await _repository.serverTime(_owner!)).dataOrNull;
    if (!_isCurrent(session) || now == null) return false;
    _setServer(now);
    return true;
  }

  void _setServer(DateTime now) {
    _server = (at: now, since: clock.stopwatch()..start());
    _publish(state.street);
  }

  // Gravação

  /// A conta como o servidor a tem. A cópia deste aparelho não serve de base.
  StreetAccount? get _writable => _confirmed ? _account : null;

  bool get _openAndActive => _active && state.status.isOpen;

  /// Uma ação por vez. Uma segunda, com a primeira em curso, é recusada.
  Future<Result<void>> _exclusive(
    Future<Result<void>> Function(int session) body,
  ) async {
    if (_owner == null || _busy) return const Err(_notNow);
    final session = _session;
    _busy = true;
    _publish(state.street);
    try {
      return await body(session);
    } finally {
      if (_isCurrent(session)) {
        _busy = false;
        _publish(state.street);
      }
    }
  }

  Future<Result<void>> _save(
    int session,
    Future<Result<StreetAccount>> Function(String owner) write,
  ) async {
    final result = await write(_owner!);
    if (!_isCurrent(session)) return const Err(_sessionChanged);
    switch (result) {
      case Err(:final failure):
        return Err(failure);
      case Success(:final data):
        // Uma leitura que começou antes desta gravação chega velha.
        _loads++;
        _account = data;
        _evaluate();
        return const Success(null);
    }
  }

  /// A hora do pedido, lida de volta, é a hora do servidor agora.
  Future<Result<void>> _saveRequest(
    int session,
    Future<Result<StreetAccount>> Function(String owner) write,
  ) async {
    final saved = await _save(session, write);
    final at = _pending?.at;
    if (saved.isSuccess && at != null) _setServer(at);
    return saved;
  }

  bool _isCurrent(int session) => !isClosed && session == _session;

  static String? _label(String? label) {
    final text = label?.trim() ?? '';
    return text.isEmpty || text.length > TrustedNetwork.maxLabel ? null : text;
  }

  static Failure _unreadable(NetworkReading? reading) => PermissionFailure(
    message: switch (reading) {
      NetworkReading(allowed: false) =>
        'Permita a localização para o app ler o Wi-Fi.',
      NetworkReading(locationOn: false) =>
        'Ligue a localização do aparelho para o app ler o Wi-Fi.',
      _ => 'Conecte-se ao Wi-Fi que quer cadastrar.',
    },
  );

  static const _notNow = ValidationFailure(
    message: 'Esta ação não está disponível agora.',
  );
  static const _notRead = ValidationFailure(
    message: 'O modo rua da conta ainda não foi lido. Tente de novo.',
  );
  static const _sessionChanged = PermissionFailure(
    message: 'A sessão mudou. Entre de novo.',
  );
  static const _noGate = ValidationFailure(
    message: 'Este aparelho não tem como verificar que é você.',
  );
  static const _noPasskey = ValidationFailure(
    message: 'A passkey está indisponível neste aparelho.',
  );
  static const _badLabel = ValidationFailure(
    message: 'Dê à rede um apelido de 1 a ${TrustedNetwork.maxLabel} letras.',
  );
  static const _noServerTime = NetworkFailure();

  @override
  Future<void> close() async {
    await _changes?.cancel();
    return super.close();
  }
}
