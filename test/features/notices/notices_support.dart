import 'dart:async';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/notifications/push_service.dart';
import 'package:comprei_no_topo_app/features/notices/domain/entities/notice_entity.dart';
import 'package:comprei_no_topo_app/features/notices/domain/repositories/notices_repository.dart';
import 'package:comprei_no_topo_app/features/notices/domain/repositories/push_device_repository.dart';
import 'package:comprei_no_topo_app/features/notices/domain/usecases/notices_usecases.dart';
import 'package:comprei_no_topo_app/features/notices/presentation/bloc/notices_bloc.dart';
import 'package:comprei_no_topo_app/features/notices/presentation/bloc/push_cubit.dart';

final noticeDay = DateTime(2026, 12, 30, 15);

NoticeEntity notice(
  String id, {
  String? ticker = 'CNTA3',
  bool read = false,
  DateTime? at,
  String kind = 'qualquer',
}) => NoticeEntity(
  id: id,
  ownerId: 'dono',
  kind: kind,
  title: 'Aviso $id',
  body: 'Corpo $id',
  ticker: ticker,
  createdAt: at ?? noticeDay,
  readAt: read ? noticeDay : null,
);

class FakeNotices implements NoticesRepository {
  final streams = <String, StreamController<Result<List<NoticeEntity>>>>{};
  final read = <List<String>>[];
  final deleted = <String>[];
  Result<void> answer = const Success(null);

  static const failure = FirestoreFailure(message: 'Falhou.');

  void send(String owner, List<NoticeEntity> notices) =>
      streams[owner]!.add(Success(notices));

  @override
  Stream<Result<List<NoticeEntity>>> watch(String ownerId) =>
      (streams[ownerId] = StreamController()).stream;

  @override
  Future<Result<void>> markRead(String ownerId, Iterable<String> ids) async {
    read.add(ids.toList());
    return answer;
  }

  @override
  Future<Result<void>> delete(String ownerId, String noticeId) async {
    deleted.add(noticeId);
    return answer;
  }

  NoticesBloc bloc() => NoticesBloc(
    WatchNotices(this),
    MarkNoticesRead(this),
    DeleteNotice(this),
  );
}

class FakePush implements PushService {
  FakePush({this.supported = true, this.now = PushPermission.undecided});

  bool supported;

  /// A permissão do sistema, e a resposta do titular ao pedido.
  PushPermission now;
  PushPermission reply = PushPermission.granted;
  String? nextToken = 't1';
  final calls = <String>[];
  final changes = StreamController<String>.broadcast();
  final opened = StreamController<void>.broadcast();

  @override
  bool isWeb = true;

  @override
  Future<bool> isSupported() async => supported;

  @override
  Future<PushPermission> permission() async => now;

  @override
  Future<PushPermission> request() async {
    calls.add('request');
    return now = reply;
  }

  @override
  Future<String?> token() async {
    calls.add('token');
    return nextToken;
  }

  @override
  Future<void> deleteToken() async => calls.add('deleteToken');

  @override
  Stream<String> get tokenChanges => changes.stream;

  @override
  Stream<void> get taps => opened.stream;
}

class FakeDevices implements PushDeviceRepository {
  FakeDevices([this.registeredOwner]);

  @override
  String? registeredOwner;
  final saved = <(String, String, DevicePlatform)>[];
  final removed = <String>[];
  Result<void> answer = const Success(null);

  @override
  Future<Result<void>> register(
    String ownerId, {
    required String token,
    required DevicePlatform platform,
  }) async {
    saved.add((ownerId, token, platform));
    if (answer.isSuccess) registeredOwner = ownerId;
    return answer;
  }

  @override
  Future<Result<void>> unregister(String ownerId) async {
    removed.add(ownerId);
    if (answer.isSuccess) registeredOwner = null;
    return answer;
  }
}

PushCubit pushCubit(FakePush push, FakeDevices devices) => PushCubit(
  push,
  PushDeviceOwner(devices),
  RegisterPushDevice(devices),
  UnregisterPushDevice(devices),
);
