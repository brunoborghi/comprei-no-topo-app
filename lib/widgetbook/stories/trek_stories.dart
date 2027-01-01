import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_hiker.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_trek_scene.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:material_ui/material_ui.dart';

final trekStories = <CatalogStory>[
  CatalogStory(
    'CntHiker',
    StoryFamily.brand,
    'O caminhante da entrada, com o alfinete como cajado. Só na entrada.\n'
        'Fica sobre grafite nos dois temas. A pose vem da rolagem, nunca do '
        'relógio.',
    (context) => [
      for (final (label, pose) in const [
        ('Parado, com o cajado', CntHikerPose(staff: true)),
        ('Com o cajado', CntHikerPose(phase: 1.2, staff: true)),
        ('Sem o cajado', CntHikerPose(phase: 1.2)),
        ('Sentado', CntHikerPose(sit: 1)),
        ('Cabisbaixo', CntHikerPose(sit: 1, droop: 1)),
        ('Feliz', CntHikerPose(joy: 1)),
      ])
        (
          label,
          ColoredBox(
            color: context.cnt.graphite.chrome,
            child: Padding(
              padding: const EdgeInsets.all(CntSpace.x4),
              child: storyRow([
                CntHiker(pose: pose, height: CntHiker.small),
                CntHiker(pose: pose),
                CntHiker(pose: pose, height: CntHiker.tall * 2),
              ]),
            ),
          ),
        ),
    ],
  ),
  CatalogStory(
    'CntTrekScene',
    StoryFamily.brand,
    'A cena da entrada: a linha, o caminhante e o céu, pela rolagem.\n'
        'A mesma nos dois temas. Sem eixo, sem código, sem número.',
    (context) => [
      for (final (label, progress) in const [
        ('Partida', 0.0),
        ('Euforia', 1.0),
        ('Entre Euforia e Topo', 1.5),
        ('Topo', 2.0),
        ('Entre Topo e Arrependimento', 2.5),
        ('Arrependimento', 3.0),
        ('Paciência', 4.0),
        ('Entre Paciência e Novo topo', 4.5),
        ('Novo topo', 5.0),
        ('Chegada', 6.0),
      ])
        (label, _TrekFrame(progress, size: const Size(1200, 750))),
      (
        'No celular: Topo e Chegada',
        storyRow(const [
          _TrekFrame(2, size: Size(390, 844), width: 280),
          _TrekFrame(6, size: Size(390, 844), width: 280),
        ]),
      ),
    ],
  ),
];

/// A cena parada em um ponto da rolagem, numa janela de [size].
class _TrekFrame extends StatefulWidget {
  const _TrekFrame(this.progress, {required this.size, this.width});

  final double progress;
  final Size size;
  final double? width;

  @override
  State<_TrekFrame> createState() => _TrekFrameState();
}

class _TrekFrameState extends State<_TrekFrame> {
  late final _progress = ValueNotifier(widget.progress);

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: widget.width,
    child: FittedBox(
      // Nada aqui é animação. Com a preferência de movimento reduzido, que a
      // imagem de referência liga, o passo do meio do trecho não apareceria.
      child: MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(size: widget.size, disableAnimations: false),
        child: SizedBox.fromSize(
          size: widget.size,
          child: CntTrekScene(progress: _progress),
        ),
      ),
    ),
  );
}
