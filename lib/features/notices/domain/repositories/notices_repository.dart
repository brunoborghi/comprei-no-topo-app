import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/notices/domain/entities/notice_entity.dart';

/// Avisos do titular no banco nomeado. Só o servidor cria.
abstract interface class NoticesRepository {
  /// Do mais novo ao mais antigo, até 200. Uma falha chega como `Err`.
  Stream<Result<List<NoticeEntity>>> watch(String ownerId);

  /// Grava só `readAt`, com a hora do servidor.
  Future<Result<void>> markRead(String ownerId, Iterable<String> noticeIds);

  Future<Result<void>> delete(String ownerId, String noticeId);
}
