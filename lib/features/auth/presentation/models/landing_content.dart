import 'package:comprei_no_topo_app/core/copy/cnt_landing.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// As 16 áreas apresentadas na entrada, na ordem do índice. Quem é destino da
/// navegação usa o nome, a descrição, o grupo e o ícone dela.
enum LandingFeature {
  visaoGeral.of(AppDestination.visaoGeral),
  bussola.of(AppDestination.bussola),
  ativos.of(AppDestination.ativos),
  proventos.of(AppDestination.proventos),
  extrato.of(AppDestination.extrato),
  risco.of(AppDestination.risco),
  pendencias.of(AppDestination.pendencias),
  mercado.of(AppDestination.mercado),
  panorama.of(AppDestination.noticias),
  explorar.of(AppDestination.explorar),
  fire.of(AppDestination.fire),
  travessia.of(AppDestination.travessia),
  ir.of(AppDestination.ir),
  importar.everywhere('importar', CntLanding.importar, LucideIcons.arrowDownUp),
  privacidade.everywhere(
    'privacidade',
    CntLanding.privacidade,
    LucideIcons.eyeOff,
  ),
  widget.everywhere('widget', CntLanding.widget, LucideIcons.smartphone);

  const LandingFeature.of(AppDestination this.destination)
    : _id = null,
      _copy = null,
      _icon = null;

  const LandingFeature.everywhere(
    String this._id,
    ({String name, String subtitle}) this._copy,
    IconData this._icon,
  ) : destination = null;

  /// Nulo no que vale para o app inteiro.
  final AppDestination? destination;
  final String? _id;
  final ({String name, String subtitle})? _copy;
  final IconData? _icon;

  /// Identificador estável, para a medição.
  String get id => destination?.id ?? _id!;
  String get label => destination?.label ?? _copy!.name;
  String get subtitle => destination?.subtitle ?? _copy!.subtitle;
  String get group => destination?.group.label ?? CntLanding.everywhere;
  IconData get icon => destination?.icon ?? _icon!;
}

/// As sete paradas, na ordem de `CntPinStory.stops`.
enum LandingStop {
  partida('partida', CntLanding.partida),
  euforia('euforia', CntLanding.euforia, [
    LandingFeature.mercado,
    LandingFeature.panorama,
    LandingFeature.explorar,
  ]),
  topo('topo', CntLanding.topo, [
    LandingFeature.ativos,
    LandingFeature.extrato,
    LandingFeature.importar,
  ]),
  arrependimento('arrependimento', CntLanding.arrependimento, [
    LandingFeature.risco,
    LandingFeature.bussola,
    LandingFeature.pendencias,
  ]),
  paciencia('paciencia', CntLanding.paciencia, [
    LandingFeature.proventos,
    LandingFeature.ir,
    LandingFeature.widget,
  ]),
  novoTopo('novo-topo', CntLanding.novoTopo, [
    LandingFeature.travessia,
    LandingFeature.fire,
    LandingFeature.visaoGeral,
  ]),
  chegada('chegada', CntLanding.chegada);

  const LandingStop(this.id, this.copy, [this._features = const []]);

  /// Identificador estável, para a medição.
  final String id;
  final CntLandingStop copy;
  final List<LandingFeature> _features;

  /// Os recursos da parada. O primeiro é o da miniatura. No iOS não há widget.
  List<LandingFeature> featuresOn(TargetPlatform platform) => [
    for (final feature in _features)
      feature == LandingFeature.widget && platform == TargetPlatform.iOS
          ? LandingFeature.privacidade
          : feature,
  ];
}

/// As miniaturas vivas da entrada. A implementação fica em `lib/app`, porque
/// esta área não importa as outras. Ela usa só dados fixos: nada de rede nem de
/// Firestore antes do acesso.
abstract interface class LandingShowcase {
  /// Nenhuma miniatura.
  const factory LandingShowcase.empty() = _EmptyShowcase;

  /// A miniatura de [feature], ou nulo quando não há uma. [large] é a do painel
  /// de detalhe; sem ele, a do palco.
  Widget? miniature(
    BuildContext context,
    LandingFeature feature, {
    required bool large,
  });
}

final class _EmptyShowcase implements LandingShowcase {
  const _EmptyShowcase();

  @override
  Widget? miniature(
    BuildContext context,
    LandingFeature feature, {
    required bool large,
  }) => null;
}
