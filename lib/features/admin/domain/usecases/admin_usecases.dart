import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/access_lists.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_settings.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/platform_usage.dart';
import 'package:comprei_no_topo_app/features/admin/domain/repositories/admin_repository.dart';

class LoadAdminSettings {
  const LoadAdminSettings(this._repository);
  final AdminRepository _repository;

  Future<Result<AdminSettings>> call() => _repository.loadSettings();
}

class SaveAdminSettings {
  const SaveAdminSettings(this._repository);
  final AdminRepository _repository;

  /// Valor nulo em [changes] volta a chave ao padrão.
  Future<Result<AdminSettings>> call({
    required int baseRevision,
    required Map<String, Object?> changes,
  }) => _repository.saveSettings(baseRevision: baseRevision, changes: changes);
}

class LoadSettingsHistory {
  const LoadSettingsHistory(this._repository);
  final AdminRepository _repository;

  /// A API não pagina: "carregar mais" pede um [limit] maior, até 100.
  Future<Result<List<SettingsRevision>>> call({int limit = 20}) =>
      _repository.loadHistory(limit: limit.clamp(1, 100));
}

class LoadBrapiUsage {
  const LoadBrapiUsage(this._repository);
  final AdminRepository _repository;

  Future<Result<BrapiUsage>> call({int days = 30}) =>
      _repository.loadBrapiUsage(days: days.clamp(1, 90));
}

class LoadAiUsage {
  const LoadAiUsage(this._repository);
  final AdminRepository _repository;

  Future<Result<AiUsage>> call({int days = 30}) =>
      _repository.loadAiUsage(days: days.clamp(1, 90));
}

class LoadAccessLists {
  const LoadAccessLists(this._repository);
  final AdminRepository _repository;

  Future<Result<AccessLists>> call() => _repository.loadAccess();
}

class SaveAccessLists {
  const SaveAccessLists(this._repository);
  final AdminRepository _repository;

  /// As listas inteiras da plataforma, sem os e-mails do deploy. Vão em
  /// minúsculas, sem espaços e sem repetição.
  Future<Result<AccessLists>> call({
    required int baseRevision,
    required List<String> allowed,
    required List<String> admins,
  }) => _repository.saveAccess(
    baseRevision: baseRevision,
    allowed: _clean(allowed),
    admins: _clean(admins),
  );

  static List<String> _clean(List<String> emails) => {
    for (final email in emails)
      if (email.trim().isNotEmpty) email.trim().toLowerCase(),
  }.toList();
}
