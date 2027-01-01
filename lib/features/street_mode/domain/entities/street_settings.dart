import 'package:comprei_no_topo_app/features/street_mode/domain/entities/trusted_network.dart';
import 'package:equatable/equatable.dart';

/// O nome é o valor do contrato.
enum StreetRequestKind { disable, network }

enum StreetRequestPhase { waiting, ready, expired }

/// Um pedido para afrouxar, feito na rua. [at] é a hora do servidor.
final class StreetRequest extends Equatable {
  const StreetRequest.disable({required this.at})
    : kind = StreetRequestKind.disable,
      mark = null,
      label = null,
      networkId = null;

  const StreetRequest.network({
    required this.at,
    required NetworkMark this.mark,
    required String this.label,
    this.networkId,
  }) : kind = StreetRequestKind.network;

  static const wait = Duration(hours: 1);
  static const validity = Duration(hours: 24);

  final StreetRequestKind kind;
  final DateTime at;
  final NetworkMark? mark;
  final String? label;

  /// A rede que ganha o ponto. Nula, a rede é nova.
  final String? networkId;

  /// [serverNow] é a hora do servidor, nunca a do aparelho.
  StreetRequestPhase phaseAt(DateTime serverNow) {
    final age = serverNow.difference(at);
    if (age < wait) return StreetRequestPhase.waiting;
    return age < wait + validity
        ? StreetRequestPhase.ready
        : StreetRequestPhase.expired;
  }

  Duration remainingAt(DateTime serverNow) {
    final left = wait - serverNow.difference(at);
    return left.isNegative ? Duration.zero : left;
  }

  @override
  List<Object?> get props => [kind, at, mark, label, networkId];
}

/// O documento `safety/street`. Sem documento, o modo está desligado e não há
/// sal.
final class StreetSettings extends Equatable {
  const StreetSettings({this.enabled = false, this.salt = '', this.pending});

  final bool enabled;
  final String salt;
  final StreetRequest? pending;

  @override
  List<Object?> get props => [enabled, salt, pending];
}

/// O modo rua da conta: a configuração e as redes seguras.
final class StreetAccount extends Equatable {
  StreetAccount({
    this.settings = const StreetSettings(),
    List<TrustedNetwork> networks = const [],
  }) : networks = List.unmodifiable(networks);

  static const maxNetworks = 10;

  final StreetSettings settings;
  final List<TrustedNetwork> networks;

  TrustedNetwork? network(String id) =>
      networks.where((network) => network.id == id).firstOrNull;

  StreetAccount withPending(StreetRequest? pending) => StreetAccount(
    settings: StreetSettings(
      enabled: settings.enabled,
      salt: settings.salt,
      pending: pending,
    ),
    networks: networks,
  );

  StreetAccount withNetworks(List<TrustedNetwork> networks) =>
      StreetAccount(settings: settings, networks: networks);

  StreetAccount withNetwork(TrustedNetwork changed) => withNetworks([
    for (final network in networks)
      network.id == changed.id ? changed : network,
  ]);

  /// O pedido pendente aplicado. [newId] é o documento da rede nova.
  StreetAccount confirmed(String newId) {
    final request = settings.pending;
    if (request == null) return this;
    if (request.kind == StreetRequestKind.disable) return disabled();
    final mark = request.mark!;
    final existing = switch (request.networkId) {
      final id? => network(id),
      null => null,
    };
    final done = withPending(null);
    if (existing != null) {
      return done.withNetwork(
        existing.copyWith(
          points: {...existing.points, mark.pointHash}.toList(),
        ),
      );
    }
    return done.withNetworks([
      ...networks,
      TrustedNetwork(
        id: newId,
        label: request.label!,
        nameHash: mark.nameHash,
        points: [mark.pointHash],
      ),
    ]);
  }

  StreetAccount disabled() => StreetAccount(
    settings: StreetSettings(salt: settings.salt),
    networks: networks,
  );

  @override
  List<Object?> get props => [settings, networks];
}
