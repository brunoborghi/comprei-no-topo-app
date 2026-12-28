import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final (name, theme) in [
    ('escuro', CntTheme.dark),
    ('claro', CntTheme.light),
  ]) {
    testWidgets('O esqueleto contrasta com o fundo em que está · $name', (
      tester,
    ) async {
      final fills = <Color>[];
      final probe = Builder(
        builder: (context) {
          fills.add(CntSkeleton.fill(context));
          return const SizedBox(height: 8);
        },
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: theme(),
          home: Scaffold(
            body: Column(
              children: [
                probe,
                CntCardSurface(child: probe),
                CntCardSurface(
                  child: CntGround(CntGroundTone.inset, child: probe),
                ),
              ],
            ),
          ),
        ),
      );
      final c = tester.element(find.byType(Column)).cnt;
      expect(fills, [c.overlay, c.elevated, c.overlay]);
    });
  }
}
