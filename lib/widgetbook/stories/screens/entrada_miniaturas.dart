import 'package:comprei_no_topo_app/app/landing.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/models/landing_content.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:material_ui/material_ui.dart';

/// As miniaturas da entrada, todas, nos dois temas: a do palco e a do painel de
/// detalhe.
const entradaMiniaturasScreens = <ScreenStory>[
  ScreenStory('Miniaturas da entrada', [
    ScreenState('Palco, 440 px', _stage),
    ScreenState('Painel, 720 px', _panel),
  ]),
];

Widget _stage(BuildContext _) =>
    const LandingMiniatures(large: false, width: 440);
Widget _panel(BuildContext _) =>
    const LandingMiniatures(large: true, width: 720);

class LandingMiniatures extends StatelessWidget {
  const LandingMiniatures({
    super.key,
    required this.large,
    required this.width,
  });

  final bool large;
  final double width;

  @override
  Widget build(BuildContext context) => Material(
    color: context.cnt.canvas,
    child: ListView.separated(
      padding: EdgeInsets.all(context.cntDensity.cardPadding),
      itemCount: LandingFeature.values.length,
      separatorBuilder: (_, _) => SizedBox(height: context.cntDensity.listGap),
      itemBuilder: (context, i) {
        final feature = LandingFeature.values[i];
        final sample = const AppLandingShowcase().miniature(
          context,
          feature,
          large: large,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: CntSpace.x3,
          children: [
            Text(feature.label, style: context.cntText.sectionTitle),
            if (sample == null)
              Text('Só texto', style: context.cntText.body)
            else
              Wrap(
                spacing: CntSpace.x6,
                runSpacing: CntSpace.x4,
                children: [
                  for (final theme in [CntTheme.dark(), CntTheme.light()])
                    Theme(
                      data: theme,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: width),
                        child: sample,
                      ),
                    ),
                ],
              ),
          ],
        );
      },
    ),
  );
}
