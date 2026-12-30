import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/plan_statement.dart';

/// O que fazer depois de uma falha, em `Failure.code`.
abstract final class PlanFailure {
  /// Nada foi gravado e a prévia não vale mais. Só uma nova prévia resolve.
  static const outdated = 'plan_outdated';

  /// Não se sabe se gravou. Repetir com a mesma chave é seguro.
  static const uncertain = 'plan_uncertain';

  /// A migração não existe mais para desfazer.
  static const gone = 'plan_migration_gone';

  static bool isOutdated(Failure failure) => failure.code == outdated;
  static bool isUncertain(Failure failure) => failure.code == uncertain;
}

/// O extrato do plano de previdência. O PDF nunca é guardado no aparelho.
abstract interface class PlanStatementRepository {
  /// Chave de uma gravação nova.
  String newOperation();

  Future<Result<PlanStatementPreview>> preview({
    required String ownerId,
    required PlanStatementFile file,
    required PlanStatementMode mode,
    CancellationSignal? cancellation,
  });

  Future<Result<PlanImportOutcome>> import(PlanImportAttempt attempt);

  Future<Result<PlanRevertReceipt>> revert(PlanRevertAttempt attempt);

  /// As migrações deste titular que este aparelho conhece.
  Future<Result<List<PlanMigration>>> migrations(String ownerId);
}
