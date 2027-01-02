import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/network_reading.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_settings.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_state.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/trusted_network.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/network_reader.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/street_repository.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/unlock_gate.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/services/network_fingerprint.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_cubit.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_state_view.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/pages/street_lock_page.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/widgets/street_points.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/widgets/street_settings.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Modo rua: a tela de bloqueio, a aba Segurança e os pontos de acesso. Redes,
/// pontos e horas são inventados.
const modoRuaScreens = <ScreenStory>[
  ScreenStory('Modo rua: bloqueio', [
    ScreenState('Fora de rede segura', _lockStreet),
    ScreenState('Ponto de acesso novo', _lockNewPoint),
    ScreenState('Sem permissão de localização', _lockNoPermission),
    ScreenState('Localização desligada', _lockLocationOff),
    ScreenState('Sem biometria cadastrada', _lockNoBiometrics),
    ScreenState('Biometria travada', _lockBiometricsLocked),
    ScreenState('Biometria mudou', _lockBiometricsChanged),
    ScreenState('Web, com passkey', _lockWeb),
    ScreenState('Web, sem passkey', _lockWebNew),
    ScreenState('Pedido pronto', _lockReady),
    ScreenState('Conta não lida', _lockUnread),
  ]),
  ScreenStory('Modo rua: Segurança', [
    ScreenState('Em casa', _tabHome),
    ScreenState('Desligado', _tabOff),
    ScreenState('Na rua', _tabStreet),
    ScreenState('Ponto de acesso novo', _tabNewPoint),
    ScreenState('Pedido em espera', _tabWaiting),
    ScreenState('Pedido pronto', _tabReady),
    ScreenState('Web', _tabWeb),
    ScreenState('iPhone', _tabPhone),
  ]),
  ScreenStory('Modo rua: pontos de acesso', [
    ScreenState('Com nome', _pointsNamed),
    ScreenState('Sem nome', _pointsNumbered),
    ScreenState('Ponto único', _pointsSingle),
  ]),
];

const _salt = '00112233445566778899aabbccddeeff';
final _at = DateTime.utc(2027, 1, 2, 12);

NetworkReading _read(String name, int point) => NetworkReading(
  name: name,
  point: '0a:00:00:00:00:0$point',
  allowed: true,
  locationOn: true,
);

NetworkMark _mark(String name, int point) =>
    NetworkFingerprint.mark(_salt, _read(name, point))!;

TrustedNetwork _network(
  String label,
  List<int> points, {
  List<String> names = const [],
}) {
  final marks = [for (final point in points) _mark(label, point)];
  return TrustedNetwork(
    id: label,
    label: label,
    nameHash: marks.first.nameHash,
    points: [for (final mark in marks) mark.pointHash],
    pointLabels: {
      for (final (i, name) in names.indexed) marks[i].pointHash: name,
    },
  );
}

final _home = _network('Casa', [1, 2, 3], names: ['Sala', 'Escritório']);
final _work = _network('Trabalho', [4]);

StreetAccount _account({bool enabled = true, StreetRequest? pending}) =>
    StreetAccount(
      settings: StreetSettings(enabled: enabled, salt: _salt, pending: pending),
      networks: [_home, _work],
    );

final _request = StreetRequest.network(
  at: _at,
  mark: _mark('Academia', 5),
  label: 'Academia',
);

// Tela de bloqueio

Widget _lockStreet(BuildContext _) => const _Lock(StreetReason.street);
Widget _lockNewPoint(BuildContext _) => const _Lock(StreetReason.newPoint);
Widget _lockNoPermission(BuildContext _) =>
    const _Lock(StreetReason.noPermission);
Widget _lockLocationOff(BuildContext _) =>
    const _Lock(StreetReason.locationOff);
Widget _lockNoBiometrics(BuildContext _) => const _Lock(
  StreetReason.noBiometrics,
  availability: UnlockAvailability.noneEnrolled,
);
Widget _lockBiometricsLocked(BuildContext _) =>
    const _Lock(StreetReason.biometricsLocked);
Widget _lockBiometricsChanged(BuildContext _) =>
    const _Lock(StreetReason.biometricsChanged);
Widget _lockWeb(BuildContext _) => const _Lock(StreetReason.web, web: true);
Widget _lockWebNew(BuildContext _) => const _Lock(
  StreetReason.web,
  web: true,
  availability: UnlockAvailability.noneEnrolled,
);
Widget _lockReady(BuildContext _) =>
    const _Lock(StreetReason.street, ready: true);
Widget _lockUnread(BuildContext _) => const _Lock(null);

class _Lock extends StatelessWidget {
  const _Lock(
    this.reason, {
    this.web = false,
    this.ready = false,
    this.availability = UnlockAvailability.ready,
  });

  final StreetReason? reason;
  final bool web, ready;
  final UnlockAvailability availability;

  @override
  Widget build(BuildContext context) => BlocProvider<StreetCubit>(
    key: ValueKey((reason, web, ready, availability)),
    create: (_) => _StillStreet(
      StreetStateView(
        street: switch (reason) {
          final reason? => StreetState.locked(reason),
          null => StreetState.unknown,
        },
        account: reason == null
            ? null
            : _account(pending: ready ? _request : null),
        availability: availability,
        loadFailed: reason == null,
      ),
      requestPhase: ready ? StreetRequestPhase.ready : null,
    ),
    child: StreetLockPage(
      web: web,
      onAllowLocation: () async {},
      onSignOut: storyNoop,
      onCreatePasskey: () async => const Success(null),
    ),
  );
}

// Aba Segurança

Widget _tabHome(BuildContext _) => _Tab(
  StreetStateView(
    street: StreetState.home,
    account: _account(),
    current: _home,
    onWifi: true,
  ),
  reading: _read('Casa', 1),
);
Widget _tabOff(BuildContext _) =>
    _Tab(StreetStateView(street: StreetState.off, account: StreetAccount()));
Widget _tabStreet(BuildContext _) => _Tab(
  StreetStateView(
    street: StreetState.unlocked,
    account: _account(),
    onWifi: true,
  ),
  reading: _read('Academia', 5),
);
Widget _tabNewPoint(BuildContext _) => _Tab(
  StreetStateView(
    street: StreetState.unlocked,
    account: _account(),
    sameName: _home,
    onWifi: true,
  ),
  reading: _read('Casa', 6),
);
Widget _tabWaiting(BuildContext _) => _pending(StreetRequestPhase.waiting);
Widget _tabReady(BuildContext _) => _pending(StreetRequestPhase.ready);
Widget _pending(StreetRequestPhase phase) => _Tab(
  StreetStateView(
    street: StreetState.unlocked,
    account: _account(pending: _request),
    onWifi: true,
  ),
  reading: _read('Academia', 5),
  phase: phase,
);
Widget _tabWeb(BuildContext _) => _Tab(
  StreetStateView(street: StreetState.unlocked, account: _account()),
  platform: StreetPlatform.web,
);
Widget _tabPhone(BuildContext _) => _Tab(
  StreetStateView(street: StreetState.off, account: _account()),
  platform: StreetPlatform.other,
);

class _Tab extends StatelessWidget {
  const _Tab(
    this.view, {
    this.reading = const NetworkReading.none(),
    this.platform = StreetPlatform.android,
    this.phase,
  });

  final StreetStateView view;
  final NetworkReading reading;
  final StreetPlatform platform;
  final StreetRequestPhase? phase;

  @override
  Widget build(BuildContext context) => BlocProvider<StreetCubit>(
    key: ValueKey((view, reading, platform, phase)),
    create: (_) => _StillStreet(
      view,
      requestPhase: phase,
      requestRemaining: phase == null ? null : const Duration(minutes: 42),
    ),
    child: _Panel(
      StreetSettingsPanel(
        reader: _Wifi(reading),
        gate: const _Gate(),
        platform: platform,
        onRenamePoint: (_, _, _) async => const Success(null),
      ),
    ),
  );
}

// Pontos de acesso

Widget _pointsNamed(BuildContext _) => _points(_home);
Widget _pointsNumbered(BuildContext _) => _points(_network('Casa', [1, 2, 3]));
Widget _pointsSingle(BuildContext _) => _points(_network('Casa', [1]));
Widget _points(TrustedNetwork network) => _Panel(
  StreetPoints(
    network: network,
    current: network.points.first,
    onRename: storyNoop,
    onRemove: storyNoop,
  ),
);

/// A largura da gaveta da conta.
class _Panel extends StatelessWidget {
  const _Panel(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.cnt.surface,
    body: Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: CntPanelSize.sm.width),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(CntSpace.x4),
          child: child,
        ),
      ),
    ),
  );
}

class _StillStreet extends StreetCubit {
  _StillStreet(this.state, {this.requestPhase, this.requestRemaining})
    : super(
        const _NoRepository(),
        const _Wifi(NetworkReading.none()),
        const _Gate(),
        StreetPlatform.android,
      );

  @override
  final StreetStateView state;
  @override
  final StreetRequestPhase? requestPhase;
  @override
  final Duration? requestRemaining;
}

/// Sem sessão, o cubit não chega a ler nem a gravar.
class _NoRepository implements StreetRepository {
  const _NoRepository();

  @override
  Object? noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Wifi implements NetworkReader {
  const _Wifi(this.reading);

  final NetworkReading reading;

  @override
  Stream<void> get changes => const Stream.empty();
  @override
  Future<Result<NetworkReading>> read() async => Success(reading);
  @override
  Future<Result<bool>> requestPermission() async => const Success(true);
}

class _Gate implements UnlockGate {
  const _Gate();

  @override
  Future<Result<UnlockAvailability>> availability() async =>
      const Success(UnlockAvailability.ready);
  @override
  Future<Result<UnlockOutcome>> unlock(String reason) async =>
      const Err(NetworkFailure());
}
