import 'package:comprei_no_topo_app/core/copy/cnt_landing.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/models/landing_content.dart';
import 'package:material_ui/material_ui.dart';

/// De onde o painel de detalhe foi aberto.
enum LandingFeatureOrigin {
  stop('stop'),
  guide('index');

  const LandingFeatureOrigin(this.id);

  /// Identificador estável, para a medição.
  final String id;
}

/// Abre o detalhe de [feature]: painel lateral, ou folha no celular. É o único
/// caminho, tanto do índice quanto das paradas. Ao fechar, o foco volta a quem o
/// tinha.
///
/// A medição de produto ainda não existe no app. Quando existir, a camada é
/// `surface: landing_feature` e o evento sai daqui, com [feature] e [origin]
/// (tarefa 3.5 de `entrada-travessia`).
Future<void> showLandingFeature(
  BuildContext context, {
  required LandingFeature feature,
  required LandingFeatureOrigin origin,
  required LandingShowcase showcase,
}) => showCntRightDrawer<void>(
  context: context,
  title: feature.label,
  subtitle: feature.subtitle,
  body: LandingFeatureDetail(feature: feature, showcase: showcase),
);

/// O corpo do painel: o grupo, o que a área resolve e, quando há, a miniatura
/// grande. Segue o tema ativo.
class LandingFeatureDetail extends StatelessWidget {
  const LandingFeatureDetail({
    super.key,
    required this.feature,
    required this.showcase,
  });

  final LandingFeature feature;
  final LandingShowcase showcase;

  static CntLandingDetail copyOf(LandingFeature feature) => switch (feature) {
    LandingFeature.visaoGeral => CntLandingGuide.visaoGeral,
    LandingFeature.bussola => CntLandingGuide.bussola,
    LandingFeature.ativos => CntLandingGuide.ativos,
    LandingFeature.proventos => CntLandingGuide.proventos,
    LandingFeature.extrato => CntLandingGuide.extrato,
    LandingFeature.risco => CntLandingGuide.risco,
    LandingFeature.pendencias => CntLandingGuide.pendencias,
    LandingFeature.mercado => CntLandingGuide.mercado,
    LandingFeature.panorama => CntLandingGuide.panorama,
    LandingFeature.explorar => CntLandingGuide.explorar,
    LandingFeature.fire => CntLandingGuide.fire,
    LandingFeature.travessia => CntLandingGuide.travessia,
    LandingFeature.ir => CntLandingGuide.ir,
    LandingFeature.importar => CntLandingGuide.importar,
    LandingFeature.privacidade => CntLandingGuide.privacidade,
    LandingFeature.widget => CntLandingGuide.widget,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final copy = copyOf(feature);
    final miniature = showcase.miniature(context, feature, large: true);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: CntSpace.x1_5,
          children: [
            Icon(feature.icon, size: CntSize.iconXs, color: c.primary),
            Expanded(
              child: Text(
                feature.group,
                style: t.overline.copyWith(color: c.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: CntSpace.x3),
        Text(copy.body, style: t.body),
        const SizedBox(height: CntSpace.x4),
        for (final point in copy.points) ...[
          const CntDivider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: CntSpace.x3),
            child: Text(point, style: t.body.copyWith(color: c.textSecondary)),
          ),
        ],
        if (miniature != null) ...[
          const SizedBox(height: CntSpace.x3),
          RepaintBoundary(child: miniature),
        ],
      ],
    );
  }
}
