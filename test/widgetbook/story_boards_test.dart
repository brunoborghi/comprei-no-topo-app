import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_scope.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_settings.dart';
import 'package:comprei_no_topo_app/widgetbook/foundations.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/stories.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> show(
    WidgetTester tester,
    Widget child, {
    required double width,
    double scale = 1,
    bool compact = false,
    bool masked = false,
    double height = 900,
  }) async {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.light(highContrast: compact),
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(width, height),
            textScaler: TextScaler.linear(scale),
            disableAnimations: true,
          ),
          child: CatalogSettings(
            compact: compact,
            masked: masked,
            child: CatalogScope(
              child: Material(type: MaterialType.transparency, child: child),
            ),
          ),
        ),
      ),
    );
    for (var i = 0; i < 4; i++) {
      await tester.pump(CntMotion.regular.deliberate);
    }
  }

  for (final (label, width, scale, compact) in [
    ('390, texto 200%', 390.0, 2.0, false),
    ('1200, compacta e alto contraste', 1200.0, 1.0, true),
  ]) {
    for (final story in catalogStories) {
      testWidgets('${story.component} · $label', (tester) async {
        await show(
          tester,
          StoryPage(story),
          width: width,
          scale: scale,
          compact: compact,
          masked: compact,
        );
        expect(tester.takeException(), isNull);
        expect(find.text(story.component), findsWidgets);
      });
    }
  }

  for (final page in FoundationPage.values) {
    for (final (width, scale) in [(390.0, 2.0), (1200.0, 1.0)]) {
      testWidgets('${page.title} · $width, texto $scale', (tester) async {
        await show(
          tester,
          Foundations(page),
          width: width,
          scale: scale,
          height: 12000,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('Os controles globais mudam a história aberta', (tester) async {
    late BuildContext inner;
    Future<void> open({required bool on}) => show(
      tester,
      Builder(
        builder: (context) {
          inner = context;
          return const CntMaskedValue('R\$ 10,00');
        },
      ),
      width: 800,
      compact: on,
      masked: on,
    );
    await open(on: false);
    expect(find.text('R\$ 10,00'), findsOneWidget);
    expect(inner.cntDensity.compact, isFalse);
    await open(on: true);
    expect(find.text('R\$ 10,00'), findsNothing);
    expect(inner.cntDensity.compact, isTrue);
    await open(on: false);
    expect(find.text('R\$ 10,00'), findsOneWidget);
    expect(inner.cntDensity.compact, isFalse);
  });
}
