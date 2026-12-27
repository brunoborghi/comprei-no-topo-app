import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/repositories/cerrado_notes_repository.dart';

class FakeCerradoNotesRepository implements CerradoNotesRepository {
  @override
  LocalCerradoNotes readLocalNotes({required String ownerId}) =>
      (notes: const {}, legacy: false);
  @override
  Future<Result<Map<String, int>>> readConfirmed(String owner) async =>
      const Success({});
  @override
  Future<Result<Map<String, int>>> saveNotes({
    required String ownerId,
    required bool isAuthenticated,
    required Map<String, int> baseline,
    required Map<String, int> changes,
  }) async => Success({...baseline, ...changes});
}
