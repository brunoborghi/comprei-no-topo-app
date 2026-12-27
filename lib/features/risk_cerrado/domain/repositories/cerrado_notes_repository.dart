import 'package:comprei_no_topo_app/core/error/result.dart';

typedef LocalCerradoNotes = ({Map<String, int> notes, bool legacy});

abstract interface class CerradoNotesRepository {
  LocalCerradoNotes readLocalNotes({required String ownerId});
  Future<Result<Map<String, int>>> readConfirmed(String owner);
  Future<Result<Map<String, int>>> saveNotes({
    required String ownerId,
    required bool isAuthenticated,
    required Map<String, int> baseline,
    required Map<String, int> changes,
  });
}
