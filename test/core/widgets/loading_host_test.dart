import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_scope.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() => SharedPreferences.setMockInitialValues({}));
  final progress = find.byType(CntTopProgress);

  for (final width in [390.0, 834.0, 1440.0]) {
    testWidgets('Marca e barra únicas sem mover o conteúdo em $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final state = ValueNotifier(0);
      addTearDown(state.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.light(),
          home: CatalogScope(
            child: ValueListenableBuilder<int>(
              valueListenable: state,
              builder: (_, phase, _) => AppShell(
                currentIndex: 0,
                onSelectDestination: (_) {},
                loading: phase == 1,
                quotesLoading: phase == 2,
                body: SingleChildScrollView(
                  child: Column(
                    children: [
                      TickerMode(
                        enabled: phase == 0 || phase == 3,
                        child: const CntRefreshMark(),
                      ),
                      if (phase == 1) const CntRefreshMark(),
                      const SizedBox(
                        key: Key('data'),
                        height: 2000,
                        width: double.infinity,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      final mark = find.byType(CntBrandMark);
      expect(tester.getSize(mark), Size.square(width < 768 ? 24 : 28));
      final logoRect = tester.getRect(mark);
      final header = find.byType(CntTopHeader);
      final data = find.byKey(const Key('data'));
      final rect = tester.getRect(header);
      final start = tester.getTopLeft(data);
      expect(rect.top, 0);
      for (final phase in [1, 2, 3, 4, 0]) {
        state.value = phase;
        await tester.pump();
        await tester.pump();
        expect(tester.getRect(header), rect);
        expect(tester.getTopLeft(data), start);
        expect(progress, phase == 4 ? findsNothing : findsOneWidget);
        expect(tester.getRect(mark), logoRect);
        expect(tester.widget<CntBrandMark>(mark).loop, phase != 4);
        if (phase != 4) {
          expect(tester.getRect(progress), rect.topLeft & Size(rect.width, 3));
        }
      }
      await tester.drag(
        find.byType(SingleChildScrollView).last,
        const Offset(0, -240),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(tester.getTopLeft(data).dy, lessThan(start.dy));
      expect(tester.getTopLeft(progress), rect.topLeft);
      state.value = 4;
      await tester.pumpAndSettle();
      expect(tester.widget<CntBrandMark>(mark).loop, isFalse);
    });
  }
  testWidgets(
    'A marca repete até a carga terminar e respeita movimento reduzido',
    (tester) async {
      Widget mark({bool loading = true, bool reduced = false}) => MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: Center(child: CntBrandMark(size: 24, loop: loading)),
      );
      final painter = find.byType(CustomPaint);
      await tester.pumpWidget(mark());
      for (var cycle = 0; cycle < 3; cycle++) {
        await tester.pump(const Duration(milliseconds: 300));
        expect(painter, paintsExactlyCountTimes(#drawPath, 1));
        expect(painter, paintsExactlyCountTimes(#drawCircle, 0));
        await tester.pump(const Duration(milliseconds: 700));
        expect(painter, paints..circle(color: CntColors.brandPeakDot));
        await tester.pump(const Duration(milliseconds: 200));
      }
      await tester.pumpWidget(mark(reduced: true));
      expect(painter, paints..circle(color: CntColors.brandPeakDot));
      expect(tester.binding.transientCallbackCount, 0);
      await tester.pumpWidget(mark());
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpWidget(mark(loading: false));
      expect(painter, paints..circle(color: CntColors.brandPeakDot));
      expect(tester.binding.transientCallbackCount, 0);
    },
  );

  testWidgets(
    'Progresso do lote expõe o percentual e respeita redução de movimento',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.dark(),
          home: const MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Column(
              children: [
                CntTopProgress(value: .25, label: 'Importando'),
                CntTopProgress(),
              ],
            ),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Importando')).value,
        '25%',
      );
      expect(
        find.descendant(
          of: progress,
          matching: find.byType(TweenAnimationBuilder<double>),
        ),
        findsNothing,
      );
    },
  );
  testWidgets('Campos independentes preservam o card e os dados já recebidos', (
    tester,
  ) async {
    final stage = ValueNotifier(0);
    addTearDown(stage.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.light(),
        home: Scaffold(
          body: CntLoadingHost(
            child: ValueListenableBuilder<int>(
              valueListenable: stage,
              builder: (_, step, _) => CntSectionCard(
                title: 'Posição',
                child: Column(
                  children: [
                    const Text('Ativo confirmado'),
                    CntPending(
                      loading: step < 1,
                      label: 'Cotação',
                      placeholder: const CntBone(.5, 24),
                      child: const SizedBox(
                        height: 24,
                        child: Text('Preço recebido'),
                      ),
                    ),
                    CntPending(
                      loading: step < 2,
                      label: 'Histórico',
                      placeholder: const CntBone(1, 140),
                      child: const SizedBox(
                        height: 140,
                        child: Text('Série recebida'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final card = tester.element(find.byType(CntSectionCard));
    final rect = tester.getRect(find.byType(CntSectionCard));
    for (final step in [0, 1, 2]) {
      stage.value = step;
      await tester.pumpAndSettle();
      expect(tester.element(find.byType(CntSectionCard)), same(card));
      expect(tester.getRect(find.byType(CntSectionCard)), rect);
      expect(find.text('Ativo confirmado'), findsOneWidget);
      expect(
        find.text('Preço recebido'),
        step >= 1 ? findsOneWidget : findsNothing,
      );
      expect(
        find.text('Série recebida'),
        step >= 2 ? findsOneWidget : findsNothing,
      );
      expect(find.byType(CntBone), findsNWidgets(2 - step));
      expect(progress, step < 2 ? findsOneWidget : findsNothing);
    }
  });
}
