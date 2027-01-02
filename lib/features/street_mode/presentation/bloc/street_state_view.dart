import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_settings.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_state.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/trusted_network.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/unlock_gate.dart';
import 'package:equatable/equatable.dart';

/// O que o portão e a aba Segurança leem.
final class StreetStateView extends Equatable {
  const StreetStateView({
    this.street = StreetState.unknown,
    this.account,
    this.current,
    this.sameName,
    this.onWifi = false,
    this.availability,
    this.biometricsChanged = false,
    this.requestPhase,
    this.busy = false,
    this.loadFailed = false,
  });

  final StreetState street;

  /// A configuração e as redes. Nula antes da primeira leitura.
  final StreetAccount? account;

  /// A rede segura em que o aparelho está.
  final TrustedNetwork? current;

  /// A rede com este nome, quando o ponto de acesso é novo.
  final TrustedNetwork? sameName;

  /// Há um Wi-Fi legível, cadastrado ou não.
  final bool onWifi;

  /// Nula antes da primeira leitura. Com o modo desligado, não é lida.
  final UnlockAvailability? availability;

  /// A biometria do aparelho mudou. Em rede segura, a pessoa pode confirmá-la.
  final bool biometricsChanged;

  /// Nula sem pedido, ou sem a hora do servidor.
  final StreetRequestPhase? requestPhase;

  /// Uma ação em curso, inclusive a tela de biometria.
  final bool busy;

  /// A conta não pôde ser lida: vale a cópia deste aparelho, se houver.
  final bool loadFailed;

  StreetStatus get status => street.status;
  StreetReason? get reason => street.reason;
  StreetRequest? get request => account?.settings.pending;

  @override
  List<Object?> get props => [
    street,
    account,
    current,
    sameName,
    onWifi,
    availability,
    biometricsChanged,
    requestPhase,
    busy,
    loadFailed,
  ];
}
