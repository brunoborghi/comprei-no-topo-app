import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_settings.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/trusted_network.dart';

/// O modo rua da conta, no banco nomeado. Cada gravação devolve a conta como
/// ficou e renova a cópia deste aparelho. Sem rede, a gravação falha: nada fica
/// na fila.
abstract interface class StreetRepository {
  /// A última conta lida neste aparelho: o modo, o sal e os hashes, sem os
  /// apelidos, sem os nomes dos pontos e sem o pedido.
  StreetAccount? copy(String ownerId);

  Future<Result<StreetAccount>> load(String ownerId);

  /// A hora do servidor agora. O relógio do aparelho não serve para a espera.
  Future<Result<DateTime>> serverTime(String ownerId);

  /// Liga o modo. Com [mark], cadastra a rede na mesma gravação. [salt] vale só
  /// na primeira vez: depois ele não muda.
  Future<Result<StreetAccount>> enable(
    String ownerId,
    StreetAccount account, {
    required String salt,
    NetworkMark? mark,
    String? label,
  });

  Future<Result<StreetAccount>> disable(String ownerId, StreetAccount account);

  /// Grava o pedido com a hora do servidor. Substitui o anterior.
  Future<Result<StreetAccount>> requestDisable(
    String ownerId,
    StreetAccount account,
  );
  Future<Result<StreetAccount>> requestNetwork(
    String ownerId,
    StreetAccount account, {
    required NetworkMark mark,
    required String label,
    String? networkId,
  });

  /// Aplica o pedido de [account]. Recusa se ele mudou na conta.
  Future<Result<StreetAccount>> confirm(String ownerId, StreetAccount account);
  Future<Result<StreetAccount>> cancelRequest(
    String ownerId,
    StreetAccount account,
  );

  Future<Result<StreetAccount>> rename(
    String ownerId,
    StreetAccount account,
    String networkId,
    String label,
  );
  Future<Result<StreetAccount>> removeNetwork(
    String ownerId,
    StreetAccount account,
    String networkId,
  );

  /// Dá nome a um ponto de acesso. Em branco, ele volta a ficar sem nome.
  Future<Result<StreetAccount>> renamePoint(
    String ownerId,
    StreetAccount account,
    String networkId,
    String pointHash,
    String label,
  );

  /// O nome do ponto sai junto. Sem o último ponto, a rede também.
  Future<Result<StreetAccount>> removePoint(
    String ownerId,
    StreetAccount account,
    String networkId,
    String pointHash,
  );
}
