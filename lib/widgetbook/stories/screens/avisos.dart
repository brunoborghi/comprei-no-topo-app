import 'dart:async';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/notifications/push_service.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/features/notices/domain/entities/notice_entity.dart';
import 'package:comprei_no_topo_app/features/notices/domain/repositories/notices_repository.dart';
import 'package:comprei_no_topo_app/features/notices/domain/repositories/push_device_repository.dart';
import 'package:comprei_no_topo_app/features/notices/domain/usecases/notices_usecases.dart';
import 'package:comprei_no_topo_app/features/notices/presentation/bloc/notices_bloc.dart';
import 'package:comprei_no_topo_app/features/notices/presentation/bloc/push_cubit.dart';
import 'package:comprei_no_topo_app/features/notices/presentation/widgets/notices_inbox.dart';
import 'package:comprei_no_topo_app/features/notices/presentation/widgets/push_card.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Caixa de avisos, o sino e as notificações do aparelho.
const avisosScreens = <ScreenStory>[
  ScreenStory('Avisos', [
    ScreenState('Pronto', _ready),
    ScreenState('Carregando', _loading),
    ScreenState('Vazio', _empty),
    ScreenState('Falha', _failed),
    ScreenState('Dado antigo', _stale),
    ScreenState('Valores ocultos', _ready, masked: true),
  ]),
  ScreenStory('Avisos: sino', [
    ScreenState('Sem novidade', _bellQuiet),
    ScreenState('Não lidos', _bellUnread),
  ]),
  ScreenStory('Avisos: notificações do aparelho', [
    ScreenState('Ativar', _pushOff),
    ScreenState('Ativadas', _pushOn),
    ScreenState('Bloqueadas no navegador', _pushDenied),
    ScreenState('Bloqueadas no Android', _pushDeniedAndroid),
    ScreenState('Sem suporte', _pushUnsupported),
  ]),
];

enum _Feed { ready, loading, empty, failed, stale }

Widget _ready(BuildContext _) => const _Inbox(_Feed.ready);
Widget _loading(BuildContext _) => const _Inbox(_Feed.loading);
Widget _empty(BuildContext _) => const _Inbox(_Feed.empty);
Widget _failed(BuildContext _) => const _Inbox(_Feed.failed);
Widget _stale(BuildContext _) => const _Inbox(_Feed.stale);

Widget _bellQuiet(BuildContext _) => _bell(0);
Widget _bellUnread(BuildContext _) => _bell(3);
Widget _bell(int unread) => AppShell(
  currentIndex: 0,
  onSelectDestination: (_) {},
  onOpenComposer: () {},
  onOpenCommandSearch: () {},
  onRefreshQuotes: () {},
  unreadNotices: unread,
  onOpenNotices: () {},
  body: const SizedBox.expand(),
);

Widget _pushOff(BuildContext _) => const _Push(PushPermission.undecided);
Widget _pushOn(BuildContext _) =>
    const _Push(PushPermission.granted, registered: true);
Widget _pushDenied(BuildContext _) => const _Push(PushPermission.denied);
Widget _pushDeniedAndroid(BuildContext _) =>
    const _Push(PushPermission.denied, web: false);
Widget _pushUnsupported(BuildContext _) =>
    const _Push(PushPermission.denied, supported: false);

const _owner = 'catalogo';
final _now = DateTime(2026, 12, 30, 15);

/// O miolo do painel, como ele aparece na lateral ou na folha do celular.
class _Inbox extends StatelessWidget {
  const _Inbox(this.feed);
  final _Feed feed;

  @override
  Widget build(BuildContext context) {
    final repository = _Notices(feed);
    return BlocProvider(
      create: (_) => NoticesBloc(
        WatchNotices(repository),
        MarkNoticesRead(repository),
        DeleteNotice(repository),
      )..add(const NoticesRequested(_owner)),
      child: Scaffold(
        backgroundColor: context.cnt.surface,
        body: Padding(
          padding: const EdgeInsets.all(CntSpace.x3),
          child: NoticesInbox(now: () => _now),
        ),
      ),
    );
  }
}

class _Notices implements NoticesRepository {
  const _Notices(this.feed);
  final _Feed feed;

  /// Números fictícios.
  static final _saved = [
    _notice(
      'PETR4 caiu para R\$ 36,42',
      'Seu alerta era abaixo de R\$ 37,00.',
      'PETR4',
      _now.subtract(const Duration(hours: 1)),
    ),
    _notice(
      'WEGE3 sobe 2,14% no dia',
      'Seu alerta era alta acima de 2,00%.',
      'WEGE3',
      _now.subtract(const Duration(hours: 4)),
      read: true,
    ),
    _notice(
      'TAEE11 anunciou provento',
      'Dividendo de R\$ 0,85 por unit, com pagamento em 28/01/2027.',
      'TAEE11',
      _now.subtract(const Duration(days: 1)),
    ),
    _notice(
      'AAPL subiu para US\$ 251,30',
      'Seu alerta era acima de US\$ 250,00.',
      'AAPL',
      _now.subtract(const Duration(days: 6)),
      read: true,
    ),
  ];

  static NoticeEntity _notice(
    String title,
    String body,
    String ticker,
    DateTime at, {
    bool read = false,
  }) => NoticeEntity(
    id: ticker,
    ownerId: _owner,
    kind: '',
    title: title,
    body: body,
    ticker: ticker,
    createdAt: at,
    readAt: read ? at : null,
  );

  static const _broken = Err<Never>(
    FirestoreFailure(message: 'Não foi possível carregar os avisos.'),
  );

  @override
  Stream<Result<List<NoticeEntity>>> watch(String ownerId) async* {
    if (feed == _Feed.loading) await Completer<void>().future;
    if (feed != _Feed.failed) {
      yield Success(feed == _Feed.empty ? const [] : _saved);
    }
    if (feed == _Feed.failed || feed == _Feed.stale) yield _broken;
  }

  @override
  Future<Result<void>> markRead(String ownerId, Iterable<String> ids) async =>
      const Success(null);

  @override
  Future<Result<void>> delete(String ownerId, String noticeId) async =>
      const Success(null);
}

class _Push extends StatelessWidget {
  const _Push(
    this.permission, {
    this.supported = true,
    this.registered = false,
    this.web = true,
  });

  final PushPermission permission;
  final bool supported, registered, web;

  @override
  Widget build(BuildContext context) {
    final devices = _Devices(registered ? _owner : null);
    return BlocProvider(
      create: (_) {
        final cubit = PushCubit(
          _PushService(permission, supported: supported, isWeb: web),
          PushDeviceOwner(devices),
          RegisterPushDevice(devices),
          UnregisterPushDevice(devices),
        );
        unawaited(cubit.sessionStarted(_owner));
        return cubit;
      },
      child: Scaffold(
        backgroundColor: context.cnt.canvas,
        body: const SingleChildScrollView(
          padding: EdgeInsets.all(CntSpace.x4),
          child: PushCard(),
        ),
      ),
    );
  }
}

class _Devices implements PushDeviceRepository {
  _Devices(this.registeredOwner);

  @override
  String? registeredOwner;

  @override
  Future<Result<void>> register(
    String ownerId, {
    required String token,
    required DevicePlatform platform,
  }) async {
    registeredOwner = ownerId;
    return const Success(null);
  }

  @override
  Future<Result<void>> unregister(String ownerId) async {
    registeredOwner = null;
    return const Success(null);
  }
}

class _PushService implements PushService {
  const _PushService(
    this._permission, {
    required this.supported,
    required this.isWeb,
  });

  final PushPermission _permission;
  final bool supported;

  @override
  final bool isWeb;

  @override
  Future<bool> isSupported() async => supported;
  @override
  Future<PushPermission> permission() async => _permission;
  @override
  Future<PushPermission> request() async => PushPermission.granted;
  @override
  Future<String?> token() async => 'catalogo';
  @override
  Future<void> deleteToken() async {}
  @override
  Stream<String> get tokenChanges => const Stream.empty();
  @override
  Stream<void> get taps => const Stream.empty();
}
