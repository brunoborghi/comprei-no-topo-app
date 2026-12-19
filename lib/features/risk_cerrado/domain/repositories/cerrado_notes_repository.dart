import 'package:comprei_no_topo_app/core/error/result.dart';

abstract interface class CerradoNotesRepository {
  Map<String, int> readLocalNotes();

  Future<Result<Map<String, int>>> saveNotes({
    required String ownerId,
    required bool isAuthenticated,
    required Map<String, int> notes,
  });
}
