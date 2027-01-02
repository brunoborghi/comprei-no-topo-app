@Tags(['golden'])
library;

import 'package:comprei_no_topo_app/core/copy/cnt_landing.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_trek_scene.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// A imagem de compartilhamento de `web/index.html`: a cena na Partida, com o
/// cartaz. Gerada no CI Linux, como as outras.
void main() {
  testWidgets('web/share.png é a cena na Partida', (tester) async {
    tester.view
      ..physicalSize = const Size(1200, 630)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: CntTheme.dark(),
        home: const _Share(),
      ),
    );
    await tester.pump();
    await expectLater(
      find.byType(_Share),
      matchesGoldenFile('../../web/share.png'),
    );
  });
}

class _Share extends StatelessWidget {
  const _Share();

  @override
  Widget build(BuildContext context) {
    final c = context.cnt.graphite;
    final t = context.cntText;
    const copy = CntLanding.partida;
    return Material(
      color: c.chrome,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const CntTrekScene(progress: AlwaysStoppedAnimation(0)),
          Padding(
            padding: const EdgeInsets.all(CntSpace.x12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  spacing: CntSpace.x3,
                  children: [
                    const CntBrandMark(size: CntSpace.x12),
                    Text(
                      'Comprei no Topo',
                      style: t.display.copyWith(color: c.chromeText),
                    ),
                  ],
                ),
                const SizedBox(height: CntSpace.x6),
                Text(
                  copy.title.replaceFirst('já ', 'já\n'),
                  style: t.poster.copyWith(color: c.chromeText),
                ),
                const SizedBox(height: CntSpace.x4),
                Text(
                  copy.lead!,
                  style: t.display.copyWith(color: c.chromeText),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
