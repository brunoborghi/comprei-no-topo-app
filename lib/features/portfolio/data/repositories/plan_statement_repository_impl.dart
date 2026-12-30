import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/copy/plan_statement_copy.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/network/dio_client.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/plan_statement_api.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_operations.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/plan_statement_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/plan_statement.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/plan_statement_repository.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: PlanStatementRepository)
class PlanStatementRepositoryImpl implements PlanStatementRepository {
  const PlanStatementRepositoryImpl(this._api);

  final PlanStatementApi _api;

  static const _guest = Err<Never>(
    AuthFailure(message: 'Conta não confirmada'),
  );

  static Failure _outdated(String message) =>
      ConflictFailure(message: message, code: PlanFailure.outdated);

  static Failure _uncertain(String message) =>
      NetworkFailure(message: message, code: PlanFailure.uncertain);

  @override
  String newOperation() => _api.operations.newId();

  @override
  Future<Result<PlanStatementPreview>> preview({
    required String ownerId,
    required PlanStatementFile file,
    required PlanStatementMode mode,
    CancellationSignal? cancellation,
  }) async {
    if (ownerId == 'guest') return _guest;
    try {
      return Success(
        decodePlanStatement(
          await _api.preview(ownerId, file, mode, cancellation: cancellation),
        ),
      );
    } on DioException catch (error) {
      return Err(switch (error.response?.statusCode) {
        400 => const ValidationFailure(message: PlanStatementCopy.invalidFile),
        409 => const ConflictFailure(message: PlanStatementCopy.bookNotReady),
        _ => DioClientFactory.mapDioException(error),
      });
    } catch (_) {
      return const Err(
        ServerFailure(message: PlanStatementCopy.unreadablePreview),
      );
    }
  }

  @override
  Future<Result<PlanImportOutcome>> import(PlanImportAttempt attempt) async {
    if (attempt.ownerId == 'guest') return _guest;
    var sent = false;
    try {
      final data = await _api.import(attempt, onSend: () => sent = true);
      return Success(
        PlanImportReceipt(
          imported: data['imported'] as int?,
          quotes: data['quotes'] as int?,
          removed: data['removed'] as int?,
          changed: data['receipt'] != null,
        ),
      );
    } on DioException catch (error) {
      final body = error.response?.data;
      if (error.response?.statusCode == 409 &&
          body is Map<String, dynamic> &&
          body['ok'] == false) {
        try {
          return Success(
            PlanImportBlocked(
              decodePlanStatement(body['preview'] as Map<String, dynamic>),
            ),
          );
        } catch (_) {
          return Err(_outdated(PlanStatementCopy.outdated));
        }
      }
      return Err(_writeFailure(error));
    } catch (error) {
      return Err(_localFailure(error, sent));
    }
  }

  @override
  Future<Result<PlanRevertReceipt>> revert(PlanRevertAttempt attempt) async {
    if (attempt.ownerId == 'guest') return _guest;
    var sent = false;
    try {
      final data = await _api.revert(attempt, onSend: () => sent = true);
      return Success(
        PlanRevertReceipt(
          restored: data['restored'] as int?,
          removed: data['removed'] as int?,
        ),
      );
    } on DioException catch (error) {
      final body = error.response?.data;
      final status = error.response?.statusCode;
      // A API usa o mesmo código para a revisão antiga e para a migração já
      // desfeita. Só a frase separa as duas.
      final undone =
          status == 409 &&
          body is Map &&
          '${body['error']}'.contains('já foi desfeita');
      if (status == 404 || undone) {
        await _api.operations.forgetMigration(
          attempt.ownerId,
          attempt.migration.id,
        );
        return Err(
          ConflictFailure(
            message: undone
                ? PlanStatementCopy.alreadyReverted
                : PlanStatementCopy.nothingToRevert,
            code: PlanFailure.gone,
          ),
        );
      }
      return Err(_writeFailure(error, revert: true));
    } catch (error) {
      return Err(_localFailure(error, sent, revert: true));
    }
  }

  @override
  Future<Result<List<PlanMigration>>> migrations(String ownerId) async {
    if (ownerId == 'guest') return const Success([]);
    try {
      final known = await _api.operations.planMigrations(ownerId);
      return Success([
        for (final MapEntry(key: id, value: ticker) in known.entries)
          PlanMigration(id: id, ticker: ticker),
      ]);
    } catch (_) {
      return const Err(
        PreferencesFailure(
          message: 'Falha ao ler as migrações deste aparelho.',
        ),
      );
    }
  }

  static Failure _writeFailure(
    DioException error, {
    bool revert = false,
  }) => switch (error.response?.statusCode) {
    400 when !revert => const ValidationFailure(
      message: PlanStatementCopy.invalidFile,
    ),
    400 || 401 || 403 || 413 || 422 => DioClientFactory.mapDioException(error),
    409 => _outdated(
      revert ? PlanStatementCopy.revertOutdated : PlanStatementCopy.outdated,
    ),
    410 => _outdated(PlanStatementCopy.expired),
    428 => _outdated(
      revert
          ? PlanStatementCopy.revertOutdated
          : PlanStatementCopy.precondition,
    ),
    503 => _uncertain(
      revert
          ? PlanStatementCopy.revertUnavailable
          : PlanStatementCopy.unavailable,
    ),
    _ => _uncertain(PlanStatementCopy.uncertain),
  };

  static Failure _localFailure(
    Object error,
    bool sent, {
    bool revert = false,
  }) => sent
      ? _uncertain(PlanStatementCopy.uncertain)
      : _outdated(
          revert
              ? PlanStatementCopy.revertOutdated
              : error is StaleOrderRevision
              ? PlanStatementCopy.outdated
              : PlanStatementCopy.earlierOperation,
        );
}
