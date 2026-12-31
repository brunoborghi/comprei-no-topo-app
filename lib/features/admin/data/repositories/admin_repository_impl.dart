import 'package:comprei_no_topo_app/core/copy/cnt_failures.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/network/dio_client.dart';
import 'package:comprei_no_topo_app/core/network/json_values.dart';
import 'package:comprei_no_topo_app/features/admin/data/datasources/admin_api.dart';
import 'package:comprei_no_topo_app/features/admin/data/models/admin_models.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/access_lists.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_settings.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/platform_usage.dart';
import 'package:comprei_no_topo_app/features/admin/domain/repositories/admin_repository.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AdminRepository)
class AdminRepositoryImpl implements AdminRepository {
  const AdminRepositoryImpl(this._api);
  final AdminApi _api;

  @override
  Future<Result<AdminSettings>> loadSettings() =>
      _run(_api.settings, adminSettingsFromJson);

  @override
  Future<Result<AdminSettings>> saveSettings({
    required int baseRevision,
    required Map<String, Object?> changes,
  }) => _run(
    () => _api.saveSettings({'baseRevision': baseRevision, 'changes': changes}),
    adminSettingsFromJson,
  );

  @override
  Future<Result<List<SettingsRevision>>> loadHistory({required int limit}) =>
      _run(() => _api.history(limit), settingsHistoryFromJson);

  @override
  Future<Result<BrapiUsage>> loadBrapiUsage({required int days}) =>
      _run(() => _api.brapiUsage(days), brapiUsageFromJson);

  @override
  Future<Result<AiUsage>> loadAiUsage({required int days}) =>
      _run(() => _api.aiUsage(days), aiUsageFromJson);

  @override
  Future<Result<AccessLists>> loadAccess() =>
      _run(_api.access, accessListsFromJson);

  @override
  Future<Result<AccessLists>> saveAccess({
    required int baseRevision,
    required List<String> allowed,
    required List<String> admins,
  }) => _run(
    () => _api.saveAccess({
      'baseRevision': baseRevision,
      'allowed': allowed,
      'admins': admins,
    }),
    accessListsFromJson,
  );

  Future<Result<T>> _run<T>(
    Future<Map<String, Object?>> Function() send,
    T Function(Map<String, Object?>) parse,
  ) async {
    try {
      return Success(parse(await send()));
    } on DioException catch (e) {
      return Err(_failure(e));
    } on FormatException {
      return const Err(
        ServerFailure(
          message: CntFailureCopy.unavailable,
          code: 'invalid_format',
        ),
      );
    }
  }

  static Failure _failure(DioException e) {
    final failure = DioClientFactory.mapDioException(e);
    final body = jsonMap(e.response?.data);
    return switch (e.response?.statusCode) {
      409 => ConflictFailure(
        message: failure.message,
        code: jsonText(body['code']),
        revision: jsonCount(body['revision']),
      ),
      422 => RefusedFailure(
        message: failure.message,
        code: failure.code,
        fields: List.unmodifiable([
          for (final error in jsonRows(body['errors']))
            if (jsonText(error['key']) case final key?)
              RefusedField(
                key: key,
                code: jsonText(error['code']) ?? '',
                min: jsonNumber(error['min']),
                max: jsonNumber(error['max']),
              ),
        ]),
      ),
      _ => failure,
    };
  }
}
