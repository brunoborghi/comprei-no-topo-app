import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/widgetbook/skeleton_preview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  for (final area in SkeletonArea.values) {
    for (final dark in [false, true]) {
      for (final width in [320.0, 390.0, 1200.0]) {
        testWidgets('Skeleton ${area.title} $width dark=$dark', (tester) async {
          tester.view.physicalSize = Size(width, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          Future<void> show(bool reduced) => tester.pumpWidget(
            MaterialApp(
              theme: dark ? CntTheme.dark() : CntTheme.light(),
              home: MediaQuery(
                data: MediaQueryData(
                  size: Size(width, 844),
                  disableAnimations: reduced,
                  textScaler: TextScaler.linear(width == 320 ? 2 : 1),
                ),
                child: SkeletonPreview(area: area),
              ),
            ),
          );
          await show(false);
          await tester.pump(const Duration(milliseconds: 500));
          expect(
            find.bySemanticsLabel('Carregando ${area.title}'),
            findsOneWidget,
          );
          final skeleton = find.byType(CntAreaSkeleton);
          final opacity = find.descendant(
            of: skeleton,
            matching: find.byType(Opacity),
          );
          final bone = find.descendant(
            of: skeleton,
            matching: find.byType(CntBone),
          );
          double alpha() =>
              ((tester
                              .widget<Container>(
                                find
                                    .descendant(
                                      of: bone.first,
                                      matching: find.byType(Container),
                                    )
                                    .first,
                              )
                              .decoration
                          as BoxDecoration)
                      .color!)
                  .a;
          final custom = tester.widget<CntAreaSkeleton>(skeleton).child != null;
          final faded = custom ? alpha() : 0.0;
          if (!custom) {
            expect(tester.widget<Opacity>(opacity).opacity, lessThan(1));
          }
          await tester.pump(const Duration(milliseconds: 4300));
          if (custom) {
            expect(alpha(), greaterThan(faded));
          } else {
            expect(tester.widget<Opacity>(opacity).opacity, 1);
          }
          await tester.tap(find.byTooltip('Pausar animação'));
          await tester.pumpAndSettle();
          final body = find.byType(SingleChildScrollView).first;
          double height() => tester
              .getSize(
                find.descendant(of: body, matching: find.byType(Column)).first,
              )
              .height;
          final before = height();
          await tester.tap(find.text('Conteúdo'));
          await tester.pumpAndSettle();
          expect(height(), before);
          expect(find.byType(CntAreaSkeleton), findsNothing);
          await tester.tap(find.text('Carregando'));
          await tester.pumpAndSettle();
          await tester.tap(find.byTooltip('Retomar animação'));
          await tester.pump();
          await show(true);
          await tester.pumpAndSettle();
          expect(find.byType(IconButton), findsNothing);
          expect(opacity, findsNothing);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
