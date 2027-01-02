import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/street_mode/data/datasources/street_local_datasource.dart';
import 'package:comprei_no_topo_app/features/street_mode/data/datasources/street_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/street_mode/data/models/street_settings_model.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_settings.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/trusted_network.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/street_repository.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:injectable/injectable.dart';

/// Confere só o titular, e não a geração da sessão: ao bloquear, o app invalida
/// a geração, e a tela de bloqueio ainda precisa ler e confirmar aqui.
@LazySingleton(as: StreetRepository)
final class StreetRepositoryImpl implements StreetRepository {
  const StreetRepositoryImpl(this._remote, this._local, this._auth);

  final StreetRemoteDataSource _remote;
  final StreetLocalDataSource _local;
  final FirebaseAuth _auth;

  static const _readFailed = 'Não foi possível ler o modo rua da conta.';
  static const _writeFailed = 'Não foi possível salvar o modo rua na conta.';

  @override
  StreetAccount? copy(String ownerId) => _local.read(ownerId);

  @override
  Future<Result<StreetAccount>> load(String ownerId) =>
      _run(ownerId, _readFailed, () => _remote.read(ownerId));

  @override
  Future<Result<DateTime>> serverTime(String ownerId) => _guard(
    ownerId,
    'Não foi possível ler a hora do servidor.',
    () => _remote.serverTime(ownerId),
  );

  @override
  Future<Result<StreetAccount>> enable(
    String ownerId,
    StreetAccount account, {
    required String salt,
    NetworkMark? mark,
    String? label,
  }) => _run(ownerId, _writeFailed, () async {
    final id = mark == null ? null : _remote.newNetworkId(ownerId);
    await _remote.enable(
      ownerId,
      salt,
      mark: mark,
      label: label,
      networkId: id,
    );
    return StreetAccount(
      settings: StreetSettings(enabled: true, salt: salt),
      networks: [
        ...account.networks,
        if (mark != null)
          TrustedNetwork(
            id: id!,
            label: label!,
            nameHash: mark.nameHash,
            points: [mark.pointHash],
          ),
      ],
    );
  });

  @override
  Future<Result<StreetAccount>> disable(
    String ownerId,
    StreetAccount account,
  ) => _run(ownerId, _writeFailed, () async {
    await _remote.disable(ownerId);
    return account.disabled();
  });

  @override
  Future<Result<StreetAccount>> requestDisable(
    String ownerId,
    StreetAccount account,
  ) => _request(ownerId, account, StreetSettingsModel.pendingDisable());

  @override
  Future<Result<StreetAccount>> requestNetwork(
    String ownerId,
    StreetAccount account, {
    required NetworkMark mark,
    required String label,
    String? networkId,
  }) => _request(
    ownerId,
    account,
    StreetSettingsModel.pendingNetwork(mark, label, networkId),
  );

  /// A hora do pedido é a do servidor: só a leitura de volta a traz.
  Future<Result<StreetAccount>> _request(
    String ownerId,
    StreetAccount account,
    Map<String, Object> pending,
  ) => _run(ownerId, _writeFailed, () async {
    await _remote.request(ownerId, pending);
    return StreetAccount(
      settings: await _remote.readSettings(ownerId),
      networks: account.networks,
    );
  });

  @override
  Future<Result<StreetAccount>> confirm(
    String ownerId,
    StreetAccount account,
  ) => _run(ownerId, _writeFailed, () async {
    final request = account.settings.pending;
    if (request == null) {
      throw const StreetConflict('Não há pedido para confirmar.');
    }
    final id = _remote.newNetworkId(ownerId);
    await _remote.confirm(ownerId, request, id);
    return account.confirmed(id);
  });

  @override
  Future<Result<StreetAccount>> cancelRequest(
    String ownerId,
    StreetAccount account,
  ) => _run(ownerId, _writeFailed, () async {
    await _remote.cancelRequest(ownerId);
    return account.withPending(null);
  });

  @override
  Future<Result<StreetAccount>> rename(
    String ownerId,
    StreetAccount account,
    String networkId,
    String label,
  ) => _run(ownerId, _writeFailed, () async {
    await _remote.rename(ownerId, networkId, label);
    return account.withNetworks([
      for (final network in account.networks)
        network.id == networkId ? network.copyWith(label: label) : network,
    ]);
  });

  @override
  Future<Result<StreetAccount>> removeNetwork(
    String ownerId,
    StreetAccount account,
    String networkId,
  ) => _run(ownerId, _writeFailed, () async {
    await _remote.removeNetwork(ownerId, networkId);
    return account.withNetworks([
      for (final network in account.networks)
        if (network.id != networkId) network,
    ]);
  });

  @override
  Future<Result<StreetAccount>> renamePoint(
    String ownerId,
    StreetAccount account,
    String networkId,
    String pointHash,
    String label,
  ) async {
    final name = label.trim();
    if (name.length > TrustedNetwork.maxLabel) {
      return const Err(
        ValidationFailure(
          message: 'O nome do ponto tem até ${TrustedNetwork.maxLabel} letras.',
        ),
      );
    }
    return _run(ownerId, _writeFailed, () async {
      await _remote.renamePoint(ownerId, networkId, pointHash, name);
      return account.withNetworks([
        for (final network in account.networks)
          network.id == networkId
              ? network.withPointLabel(pointHash, name)
              : network,
      ]);
    });
  }

  @override
  Future<Result<StreetAccount>> removePoint(
    String ownerId,
    StreetAccount account,
    String networkId,
    String pointHash,
  ) => _run(ownerId, _writeFailed, () async {
    await _remote.removePoint(ownerId, networkId, pointHash);
    final changed = [
      for (final network in account.networks)
        network.id == networkId
            ? network.copyWith(points: [...network.points]..remove(pointHash))
            : network,
    ];
    return account.withNetworks([
      for (final network in changed)
        if (network.points.isNotEmpty) network,
    ]);
  });

  Future<Result<StreetAccount>> _run(
    String ownerId,
    String message,
    Future<StreetAccount> Function() body,
  ) => _guard(ownerId, message, () async {
    final account = await body();
    try {
      await _local.save(ownerId, account);
    } catch (_) {
      // A conta já está certa. A próxima leitura renova a cópia.
    }
    return account;
  });

  Future<Result<T>> _guard<T>(
    String ownerId,
    String message,
    Future<T> Function() body,
  ) async {
    if (ownerId.isEmpty || _auth.currentUser?.uid != ownerId) {
      return const Err(
        PermissionFailure(message: 'A sessão mudou. Entre de novo.'),
      );
    }
    try {
      return Success(await body());
    } on StreetConflict catch (conflict) {
      return Err(ConflictFailure(message: conflict.message));
    } catch (error) {
      return Err(
        FirestoreFailure(
          message: message,
          code: switch (error) {
            FirebaseException(:final code) => code,
            _ => null,
          },
        ),
      );
    }
  }
}
