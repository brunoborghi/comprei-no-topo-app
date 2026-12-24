import 'package:comprei_no_topo_app/core/error/result.dart';

abstract interface class CerradoNotesRepository {
  Map<String, int> readLocalNotes({required String ownerId});

  Future<Result<Map<String, int>>> saveNotes({
    required String ownerId,
    required bool isAuthenticated,
    required Map<String, int> notes,
  });
}

abstract interface class RemoteCerradoNotes {
  Future<Map<String, int>> readConfirmed(String owner);
}
