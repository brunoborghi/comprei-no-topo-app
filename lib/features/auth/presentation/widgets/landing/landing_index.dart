import 'dart:async';

import 'package:comprei_no_topo_app/core/copy/cnt_landing.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/analytics/landing_action.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/models/landing_content.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_feature_panel.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_google_button.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_layout.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// "Tudo que o app faz", depois da travessia, em rolagem comum (`design.md` D7).
/// Grafite nos dois temas, como a cena. O painel de detalhe segue o tema ativo.
class LandingIndex extends StatelessWidget {
  const LandingIndex({
    super.key,
    required this.showcase,
    required this.busy,
    required this.onSignIn,
  });

  /// De onde vem a miniatura do painel de detalhe.
  final LandingShowcase showcase;

  /// O acesso em andamento, para o botão do rodapé.
  final bool busy;
  final VoidCallback onSignIn;

  /// Os grupos da navegação, na ordem dela, e o que vale para o app inteiro.
  static final List<(String, List<LandingFeature>)> groups = [
    for (final group in [
      for (final group in AppNavGroup.values) group.label,
      CntLanding.everywhere,
    ])
      if (LandingFeature.values.where((f) => f.group == group).toList()
          case final features when features.isNotEmpty)
        (group, features),
  ];

  @override
  Widget build(BuildContext context) {
    final layout = LandingLayout.of(context);
    return LandingGraphite(
      child: Builder(
        builder: (context) {
          final c = context.cnt;
          final t = context.cntText;
          return ColoredBox(
            color: c.canvas,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                layout.gutter + layout.safe.left,
                layout.phone ? CntSpace.x10 : CntSpace.x16,
                layout.gutter + layout.safe.right,
                CntSpace.x10 + layout.safe.bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      CntLandingGuide.title,
                      textScaler: CntTextStyles.displayScaler(context),
                      style: layout.phone ? t.hero : t.posterSm,
                    ),
                  ),
                  const SizedBox(height: CntSpace.x3),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: CntSize.readingMax,
                      ),
                      child: Text(
                        CntLandingGuide.support,
                        style: t.body.copyWith(color: c.textSecondary),
                      ),
                    ),
                  ),
                  const SizedBox(height: CntSpace.x8),
                  _Groups(
                    columns: layout.phone
                        ? 1
                        : layout.desktop
                        ? groups.length
                        : 2,
                    children: [
                      for (final (name, features) in groups)
                        _Group(
                          name: name,
                          features: features,
                          showcase: showcase,
                        ),
                    ],
                  ),
                  const CntDivider(gap: CntSpace.x8),
                  Wrap(
                    spacing: CntSpace.x6,
                    runSpacing: CntSpace.x4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        CntLandingGuide.footer,
                        style: t.body.copyWith(color: c.textSecondary),
                      ),
                      LandingGoogleButton(busy: busy, onPressed: onSignIn),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Os grupos em linhas de [columns] colunas iguais. A ordem do foco é a de
/// leitura de cada grupo.
class _Groups extends StatelessWidget {
  const _Groups({required this.columns, required this.children});

  final int columns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CntSpace.x8,
    children: [
      for (var start = 0; start < children.length; start += columns)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: CntSpace.x8,
          children: [
            for (var i = start; i < start + columns; i++)
              Expanded(
                child: i < children.length
                    ? children[i]
                    : const SizedBox.shrink(),
              ),
          ],
        ),
    ],
  );
}

class _Group extends StatelessWidget {
  const _Group({
    required this.name,
    required this.features,
    required this.showcase,
  });

  final String name;
  final List<LandingFeature> features;
  final LandingShowcase showcase;

  @override
  Widget build(BuildContext context) => FocusTraversalGroup(
    // A mesma regra da página: voltar do índice ao palco não pode rolar o
    // percurso.
    policy: FocusTraversalGroup.of(context),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: CntSpace.x2),
          child: Semantics(
            header: true,
            child: Text(name, style: context.cntText.sectionTitle),
          ),
        ),
        for (final feature in features) ...[
          const CntDivider(),
          LandingIndexItem(feature: feature, showcase: showcase),
        ],
      ],
    ),
  );
}

/// Uma área do índice. Abre o painel de detalhe.
class LandingIndexItem extends StatefulWidget {
  const LandingIndexItem({
    super.key,
    required this.feature,
    required this.showcase,
  });

  final LandingFeature feature;
  final LandingShowcase showcase;

  @override
  State<LandingIndexItem> createState() => _LandingIndexItemState();
}

class _LandingIndexItemState extends State<LandingIndexItem> {
  late final _focus = FocusNode(debugLabel: widget.feature.id);

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _open() {
    // O toque e o mouse não dão foco. Sem isto, fechar o painel não teria a quem
    // devolvê-lo.
    _focus.requestFocus();
    unawaited(
      showLandingFeature(
        context,
        feature: widget.feature,
        origin: LandingFeatureOrigin.guide,
        showcase: widget.showcase,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: CntPressable(
          onTap: _open,
          focusNode: _focus,
          borderRadius: BorderRadius.zero,
          pressedScale: CntPressable.pressScale,
          bleed: const EdgeInsets.symmetric(horizontal: CntSpace.x3),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: CntSpace.x3),
            child: Row(
              spacing: CntSpace.x3,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: CntSpace.x0_5,
                    children: [
                      Text(widget.feature.label, style: t.bodyStrong),
                      Text(
                        widget.feature.subtitle,
                        style: t.body.copyWith(color: c.textSecondary),
                      ),
                    ],
                  ),
                ),
                Icon(
                  LucideIcons.arrowRight,
                  size: CntSize.iconMd,
                  color: c.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
