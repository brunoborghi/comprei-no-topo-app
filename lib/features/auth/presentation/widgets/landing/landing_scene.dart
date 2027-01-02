import 'package:comprei_no_topo_app/core/widgets/cnt_pin_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_trek_scene.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

/// A cena atrás dos painéis, na janela inteira. Para o leitor de tela, é uma
/// ilustração com uma descrição só.
class LandingScene extends StatelessWidget {
  const LandingScene({
    super.key,
    required this.progress,
    required this.pointer,
  });

  /// De 0, na Partida, a 6, na Chegada.
  final ValueListenable<double> progress;

  /// O mouse na largura da janela, de -1 a 1, para a paralaxe. Zero no toque e
  /// com movimento reduzido.
  final ValueListenable<double> pointer;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: CntPinChart.description,
    child: CntTrekScene(progress: progress, pointer: pointer),
  );
}
