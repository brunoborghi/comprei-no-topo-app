import 'package:comprei_no_topo_app/app/landing/miniatures.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/models/landing_content.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_layout.dart';
import 'package:comprei_no_topo_app/shared/showcase/showcase_scope.dart';
import 'package:material_ui/material_ui.dart';

/// As miniaturas da entrada: seções reais do app com a carteira de exemplo. Nada
/// aqui lê a conta, o aparelho nem a rede.
final class AppLandingShowcase implements LandingShowcase {
  const AppLandingShowcase();

  /// Nestas, o toque abriria um registro, uma notícia ou outra tela.
  static const _inert = {
    LandingFeature.extrato,
    LandingFeature.pendencias,
    LandingFeature.panorama,
    LandingFeature.importar,
  };

  @override
  Widget? miniature(
    BuildContext context,
    LandingFeature feature, {
    required bool large,
  }) {
    // No palco a miniatura cabe inteira no painel: o desenho fica com a altura
    // que sobra da moldura e dos textos dela.
    final room = large
        ? null
        : LandingLayout.of(context).miniatureRoom -
              _Frame.chrome * MediaQuery.textScalerOf(context).scale(1);
    final section = switch (feature) {
      LandingFeature.visaoGeral => OverviewMiniature(large: large),
      LandingFeature.bussola => CompassMiniature(large: large),
      LandingFeature.ativos => AssetsMiniature(room: room),
      LandingFeature.proventos => DividendsMiniature(room: room),
      LandingFeature.extrato => StatementMiniature(large: large),
      LandingFeature.risco => RiskMiniature(room: room),
      LandingFeature.pendencias => const IssuesMiniature(),
      LandingFeature.mercado => MarketMiniature(room: room),
      LandingFeature.panorama => const NewsMiniature(),
      LandingFeature.explorar => const ExploreMiniature(),
      LandingFeature.fire => FireMiniature(large: large),
      LandingFeature.travessia => JourneyMiniature(room: room),
      LandingFeature.importar => const ImportMiniature(),
      // Sem seção que se mostre sozinha: o painel fica só com o texto. No
      // Imposto de Renda e em Privacidade as seções são partes internas da
      // página, e o widget do Android não é feito em Flutter.
      LandingFeature.ir ||
      LandingFeature.privacidade ||
      LandingFeature.widget => null,
    };
    if (section == null) return null;
    return _Frame(
      label: feature.label,
      large: large,
      inert: _inert.contains(feature),
      child: section,
    );
  }
}

/// A moldura de uma miniatura: o fundo do app no tema ativo, o selo e a seção. A
/// seção escolhe a forma pela largura da moldura, e não pela da janela.
class _Frame extends StatelessWidget {
  const _Frame({
    required this.label,
    required this.large,
    required this.inert,
    required this.child,
  });

  static const _badge = 'Carteira de exemplo';

  /// O que a moldura do palco ocupa na altura: as folgas e o selo.
  static const chrome = 62.0;

  final String label;
  final bool large, inert;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final still = inert || !large;
    final gap = large ? CntSpace.x4 : CntSpace.x3;
    final frame = DecoratedBox(
      decoration: CntShape.box(
        color: c.canvas,
        radius: CntRadius.cards,
        side: BorderSide(color: c.borderSubtle),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: EdgeInsets.all(gap),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: gap,
            children: [
              const Align(
                alignment: Alignment.centerRight,
                child: CntBadge(_badge),
              ),
              IgnorePointer(
                ignoring: still,
                child: ExcludeFocus(
                  excluding: still,
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final media = MediaQuery.of(context);
                      return MediaQuery(
                        data: media.copyWith(
                          size: Size(box.maxWidth, media.size.height),
                          padding: EdgeInsets.zero,
                        ),
                        child: ShowcaseScope(child: child),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (large) return frame;
    // No palco, a miniatura é uma imagem: o leitor ouve o que ela é, e não cada
    // número de uma carteira que não existe.
    return Semantics(
      image: true,
      label: '$label, $_badge',
      excludeSemantics: true,
      child: frame,
    );
  }
}
