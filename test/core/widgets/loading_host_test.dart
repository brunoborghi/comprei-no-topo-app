import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_scope.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/pump_loading.dart';

void main() {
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
          expect(tester.getRect(progress), rect.topLeft & Size(rect.width, 2));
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
      // Sem tema em volta, a marca usa as cores do escuro.
      final pin = CntColors.dark.pin;
      for (var cycle = 0; cycle < 3; cycle++) {
        await tester.pump(const Duration(milliseconds: 200));
        expect(painter, paintsExactlyCountTimes(#drawPath, 1));
        expect(painter, paintsExactlyCountTimes(#drawCircle, 0));
        await tester.pump(const Duration(milliseconds: 600));
        expect(painter, paints..circle(color: pin));
        // Abaixo de 30 px a marca não tem o nível do topo.
        expect(painter, paintsExactlyCountTimes(#drawLine, 0));
        await tester.pump(const Duration(milliseconds: 400));
      }
      await tester.pumpWidget(mark(reduced: true));
      expect(painter, paints..circle(color: pin));
      expect(tester.binding.transientCallbackCount, 0);
      await tester.pumpWidget(mark());
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpWidget(mark(loading: false));
      expect(painter, paints..circle(color: pin));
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
      await pumpLoading(tester);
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
  testWidgets('A barra monta fora de um quadro, como na abertura do app', (
    tester,
  ) async {
    // runApp builds the first tree before any frame has begun, and that tree
    // is the startup loader. Here the build is forced between two frames.
    final shown = ValueNotifier(false);
    addTearDown(shown.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: Scaffold(
          body: ValueListenableBuilder<bool>(
            valueListenable: shown,
            builder: (_, show, _) =>
                show ? const CntTopProgress() : const SizedBox.shrink(),
          ),
        ),
      ),
    );
    shown.value = true;
    tester.binding.buildOwner!.buildScope(tester.binding.rootElement!);
    expect(tester.takeException(), isNull);
    expect(progress, findsOneWidget);
  });
  testWidgets('A barra e os skeletons seguem em movimento enquanto há carga', (
    tester,
  ) async {
    final late = ValueNotifier(false);
    addTearDown(late.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: Scaffold(
          body: Column(
            children: [
              const CntTopProgress(),
              const CntSkeleton(key: Key('first'), width: 80),
              ValueListenableBuilder<bool>(
                valueListenable: late,
                builder: (_, show, _) => show
                    ? const CntSkeleton(key: Key('second'), width: 80)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
    final rail = find.descendant(
      of: progress,
      matching: find.byType(FractionalTranslation),
    );
    double x() => tester.widget<FractionalTranslation>(rail).translation.dx;
    double alpha(String key) =>
        ((tester
                        .widget<Container>(
                          find.descendant(
                            of: find.byKey(Key(key)),
                            matching: find.byType(Container),
                          ),
                        )
                        .decoration
                    as BoxDecoration)
                .color!)
            .a;

    // Well past the old 4.8 s cut-off the segment is still crossing.
    await tester.pump(const Duration(seconds: 30));
    final before = x();
    await tester.pump(const Duration(milliseconds: 200));
    expect(x(), isNot(before));
    expect(tester.binding.hasScheduledFrame, isTrue);

    // It leaves by one edge and returns by the other, never turning around.
    var previous = x();
    var wraps = 0;
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      final now = x();
      if (now < previous) wraps++;
      previous = now;
    }
    expect(wraps, 2);

    // A placeholder that arrives later breathes with the one already there.
    await tester.pump(const Duration(milliseconds: 730));
    late.value = true;
    await tester.pump();
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 400));
      expect(alpha('second'), closeTo(alpha('first'), 1e-6));
    }
    final dimmed = alpha('first');
    await tester.pump(const Duration(milliseconds: 500));
    expect(alpha('first'), isNot(dimmed));
  });

  testWidgets('Movimento reduzido mantém barra e skeleton imóveis', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: Column(children: [CntTopProgress(), CntSkeleton(width: 80)]),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(CntLoadingLoop), findsNothing);
    expect(tester.binding.transientCallbackCount, 0);
  });

  group('Tempo do esqueleto', () {
    Widget app(bool loading) => MaterialApp(
      theme: CntTheme.dark(),
      home: Scaffold(
        body: CntPending(
          loading: loading,
          label: 'Carregando proventos',
          placeholder: const CntBone(.5, 20),
          child: const Text('Recebido'),
        ),
      ),
    );
    double alpha(WidgetTester tester) =>
        ((tester
                        .widget<Container>(
                          find.descendant(
                            of: find.byType(CntBone),
                            matching: find.byType(Container),
                          ),
                        )
                        .decoration
                    as BoxDecoration)
                .color!)
            .a;

    testWidgets('Carga curta não mostra esqueleto', (tester) async {
      await tester.pumpWidget(app(true));
      await tester.pump(const Duration(milliseconds: 280));
      expect(alpha(tester), 0);
      await tester.pumpWidget(app(false));
      expect(find.text('Recebido'), findsOneWidget);
      expect(find.byType(CntBone), findsNothing);
    });

    testWidgets('Depois de aparecer, fica 400 ms', (tester) async {
      await tester.pumpWidget(app(true));
      await tester.pump(const Duration(milliseconds: 310));
      expect(alpha(tester), greaterThan(.5));
      await tester.pumpWidget(app(false));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byType(CntBone), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.pump();
      expect(find.text('Recebido'), findsOneWidget);
      // Passado o mínimo, a resposta entra na hora.
      await tester.pumpWidget(app(true));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpWidget(app(false));
      expect(find.text('Recebido'), findsOneWidget);
    });

    testWidgets('A etapa seguinte de uma carga aparece sem nova espera', (
      tester,
    ) async {
      Widget step(int id) => MaterialApp(
        theme: CntTheme.dark(),
        home: CntAreaSkeleton.custom(
          key: ValueKey(id),
          label: 'Etapa $id',
          child: const CntBone(.5, 20),
        ),
      );
      await tester.pumpWidget(step(1));
      await tester.pump(const Duration(milliseconds: 310));
      await tester.pumpWidget(step(2));
      expect(alpha(tester), greaterThan(.5));
    });

    testWidgets('Um anúncio por região, com as formas mudas', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.dark(),
          home: const Scaffold(
            body: CntAreaSkeleton.custom(
              label: 'Carregando proventos',
              child: Column(
                children: [
                  CntShapedSkeleton.lines(),
                  CntShapedSkeleton.table(columns: [2, 1, 1], rows: 2),
                  CntShapedSkeleton.curve(height: 60),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 310));
      expect(
        tester.getSemantics(find.byType(CntAreaSkeleton)),
        isSemantics(label: 'Carregando proventos', isLiveRegion: true),
      );
      expect(find.bySemanticsLabel(RegExp('Carregando')), findsOneWidget);
      semantics.dispose();
    });
  });
}
