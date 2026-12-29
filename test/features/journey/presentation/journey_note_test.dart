import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_note_header.dart';
import 'package:comprei_no_topo_app/widgetbook/journey_habitos_prototype.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(1440, 900),
    double scale = 1,
    bool playful = false,
    bool dark = true,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      CntVoice(
        playful: playful,
        child: MaterialApp(
          theme: dark ? CntTheme.dark() : CntTheme.light(),
          builder: (_, app) => MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(scale),
              disableAnimations: true,
            ),
            child: app!,
          ),
          home: child,
        ),
      ),
    );
  }

  for (final width in [320.0, 390.0, 768.0, 1200.0, 1440.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('cabe em $width, texto $scale', (tester) async {
        for (final page in const [
          CatalogJourneyNote(),
          CatalogJourneyNote(withNote: false),
          CatalogJourneyNote(withSteps: false),
          CatalogBriefingJourneyNote(),
        ]) {
          await show(
            tester,
            page,
            size: Size(width, 2400),
            scale: scale,
            dark: scale == 1,
          );
          expect(tester.takeException(), isNull);
        }
      });
    }
  }

  testWidgets('a nota é identificada, e sem ela o selo não aparece', (
    tester,
  ) async {
    await show(tester, const CatalogJourneyNote());
    expect(find.text('Gerado por IA · 28/12/2026'), findsOneWidget);
    await show(tester, const CatalogJourneyNote(withNote: false));
    expect(find.textContaining('Gerado por IA'), findsNothing);
    expect(find.text('Próximos passos'), findsOneWidget);
    await show(tester, const CatalogJourneyNote(withSteps: false));
    expect(find.text('Próximos passos'), findsNothing);
    await show(tester, const CatalogBriefingJourneyNote());
    expect(find.text('Sua travessia'), findsOneWidget);
    expect(find.text('Gerado por IA'), findsOneWidget);
  });

  testWidgets('cada passo é um botão, com alvo de toque e a sua ação', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final taps = <String>[];
    await show(
      tester,
      Scaffold(
        body: JourneyNoteHeader(
          steps: [
            (text: 'Primeiro', onTap: () => taps.add('1')),
            (text: 'Segundo', onTap: () => taps.add('2')),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Primeiro'));
    await tester.tap(find.text('Segundo'));
    expect(taps, ['1', '2']);
    final node = tester.getSemantics(find.text('Primeiro'));
    expect(node, isSemantics(label: 'Primeiro', isButton: true));
    expect(node.rect.height, greaterThanOrEqualTo(CntSize.touch));
    handle.dispose();
  });

  testWidgets('os passos mudam com a voz', (tester) async {
    await show(tester, const CatalogJourneyNote());
    expect(find.text('Fechar novembro'), findsOneWidget);
    await show(tester, const CatalogJourneyNote(), playful: true);
    expect(find.text('Novembro acabou. Dois minutos e fecha'), findsOneWidget);
  });
}
