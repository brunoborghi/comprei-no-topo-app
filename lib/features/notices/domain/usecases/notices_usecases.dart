import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/notices/domain/entities/notice_entity.dart';
import 'package:comprei_no_topo_app/features/notices/domain/repositories/notices_repository.dart';
import 'package:comprei_no_topo_app/features/notices/domain/repositories/push_device_repository.dart';

const _noOwner = Err<Never>(
  ValidationFailure(
    code: 'owner_required',
    message: 'Entre na sua conta para ver os avisos.',
  ),
);

class WatchNotices {
  const WatchNotices(this._repository);
  final NoticesRepository _repository;

  Stream<Result<List<NoticeEntity>>> call(String ownerId) =>
      ownerId.trim().isEmpty
      ? Stream.value(_noOwner)
      : _repository.watch(ownerId);
}

/// Marca como lidos os avisos ainda não lidos de [notices].
class MarkNoticesRead {
  const MarkNoticesRead(this._repository);
  final NoticesRepository _repository;

  Future<Result<void>> call(
    String ownerId,
    Iterable<NoticeEntity> notices,
  ) async {
    if (ownerId.trim().isEmpty) return _noOwner;
    final unread = [
      for (final notice in notices)
        if (!notice.isRead) notice.id,
    ];
    return unread.isEmpty
        ? const Success(null)
        : _repository.markRead(ownerId, unread);
  }
}

class DeleteNotice {
  const DeleteNotice(this._repository);
  final NoticesRepository _repository;

  Future<Result<void>> call(String ownerId, String noticeId) async =>
      ownerId.trim().isEmpty ? _noOwner : _repository.delete(ownerId, noticeId);
}

class RegisterPushDevice {
  const RegisterPushDevice(this._repository);
  final PushDeviceRepository _repository;

  static const maxToken = 4096;

  Future<Result<void>> call(
    String ownerId, {
    required String token,
    required DevicePlatform platform,
  }) async {
    if (ownerId.trim().isEmpty) return _noOwner;
    if (token.isEmpty || token.length > maxToken) {
      return const Err(
        ValidationFailure(
          code: 'push_token',
          message: 'Este aparelho não pode receber avisos agora.',
        ),
      );
    }
    return _repository.register(ownerId, token: token, platform: platform);
  }
}

class UnregisterPushDevice {
  const UnregisterPushDevice(this._repository);
  final PushDeviceRepository _repository;

  Future<Result<void>> call(String ownerId) async =>
      ownerId.trim().isEmpty ? _noOwner : _repository.unregister(ownerId);
}

/// O titular que ligou os avisos neste aparelho. Nulo, ninguém ligou.
class PushDeviceOwner {
  const PushDeviceOwner(this._repository);
  final PushDeviceRepository _repository;

  String? call() => _repository.registeredOwner;
}
