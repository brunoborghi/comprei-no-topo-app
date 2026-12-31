import 'package:comprei_no_topo_app/core/error/failure.dart'
    show ConflictFailure, RefusedFailure;
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/access_lists.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_settings.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/platform_usage.dart';

/// Por que uma gravação encontrou conflito ([ConflictFailure.code]).
abstract final class AdminConflict {
  /// Outra pessoa gravou antes. Ler de novo e revisar.
  static const revision = 'revision_conflict';

  /// O deploy ignora a configuração da plataforma.
  static const settingsFromDeploy = 'config_from_deploy';

  /// As listas de acesso são só as do deploy.
  static const accessFromDeploy = 'access_from_deploy';
}

/// As duas gravações são tudo ou nada: revisão diferente da atual é
/// [ConflictFailure], valor recusado é [RefusedFailure].
abstract interface class AdminRepository {
  Future<Result<AdminSettings>> loadSettings();

  /// Valor nulo em [changes] volta a chave ao padrão.
  Future<Result<AdminSettings>> saveSettings({
    required int baseRevision,
    required Map<String, Object?> changes,
  });

  /// Da mais recente para a mais antiga.
  Future<Result<List<SettingsRevision>>> loadHistory({required int limit});

  Future<Result<BrapiUsage>> loadBrapiUsage({required int days});

  Future<Result<AiUsage>> loadAiUsage({required int days});

  Future<Result<AccessLists>> loadAccess();

  Future<Result<AccessLists>> saveAccess({
    required int baseRevision,
    required List<String> allowed,
    required List<String> admins,
  });
}
