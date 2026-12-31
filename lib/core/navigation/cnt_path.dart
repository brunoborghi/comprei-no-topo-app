import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/presentation/settings_context.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';

/// Para onde um caminho leva. O núcleo só diz o destino: quem abre é o
/// [CntPathOpener] que `lib/app` fornece.
sealed class CntPathTarget extends Equatable {
  const CntPathTarget();

  /// Outra tela, com a aba do endereço em [tab].
  const factory CntPathTarget.destination(
    AppDestination destination, {
    String? tab,
  }) = CntDestinationTarget;

  /// O Raio-X de um ativo da carteira.
  const factory CntPathTarget.asset(String ticker) = CntAssetTarget;

  /// Outro ponto da tela em que o caminho está. Não depende do
  /// [CntPathOpener].
  const factory CntPathTarget.here(VoidCallback onOpen) = CntHereTarget;

  /// A aba Topos da Travessia.
  static const tops = CntPathTarget.destination(
    AppDestination.travessia,
    tab: 'topos',
  );

  /// A aba Renda da Travessia.
  static const income = CntPathTarget.destination(
    AppDestination.travessia,
    tab: 'renda',
  );

  /// A aba Metas de Risco e metas.
  static const goals = CntPathTarget.destination(
    AppDestination.risco,
    tab: 'metas',
  );

  /// Os pagamentos a receber do Extrato.
  static const receivables = CntPathTarget.destination(
    AppDestination.extrato,
    tab: 'a-receber',
  );
}

final class CntDestinationTarget extends CntPathTarget {
  const CntDestinationTarget(this.destination, {this.tab});

  final AppDestination destination;
  final String? tab;

  /// O endereço no roteador: "/travessia?tab=topos".
  String get location => Uri(
    path: destination.path,
    queryParameters: tab == null ? null : {'tab': tab},
  ).toString();

  @override
  List<Object?> get props => [destination, tab];
}

final class CntAssetTarget extends CntPathTarget {
  const CntAssetTarget(this.ticker);

  final String ticker;

  @override
  List<Object?> get props => [ticker];
}

final class CntHereTarget extends CntPathTarget {
  const CntHereTarget(this.onOpen);

  final VoidCallback onOpen;

  @override
  List<Object?> get props => [onOpen];
}

/// Um caminho: o texto e para onde ele leva.
typedef CntPath = ({String text, CntPathTarget target});

/// Abre os destinos dos caminhos. Fornecido uma vez, em `lib/app`, acima do
/// navegador: o Raio-X abre em painel, fora da moldura. Sem ele, um caminho para
/// outra tela não aparece.
class CntPathOpener extends InheritedWidget {
  const CntPathOpener({super.key, required this.onOpen, required super.child});

  final ValueChanged<CntPathTarget> onOpen;

  static CntPathOpener? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CntPathOpener>();

  /// A ação de tocar em [target]. Nula quando não há como abrir, inclusive com a
  /// tela desligada pelo administrador: sem ela, não mostre o caminho.
  static VoidCallback? actionOf(BuildContext context, CntPathTarget target) {
    if (target is CntHereTarget) return target.onOpen;
    if (target is CntDestinationTarget &&
        !target.destination.enabledIn(context.settingsNow)) {
      return null;
    }
    final opener = maybeOf(context);
    return opener == null ? null : () => opener.open(target);
  }

  void open(CntPathTarget target) =>
      target is CntHereTarget ? target.onOpen() : onOpen(target);

  @override
  bool updateShouldNotify(CntPathOpener oldWidget) =>
      onOpen != oldWidget.onOpen;
}
