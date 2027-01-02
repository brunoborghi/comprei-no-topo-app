import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_trek.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/models/landing_content.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_access_card.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_page.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_scene.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_strip.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

final class _Showcase implements LandingShowcase {
  @override
  Widget? miniature(
    BuildContext context,
    LandingFeature feature, {
    required bool large,
  }) => SizedBox(height: 2000, child: Text('mini ${feature.id}'));
}

void main() {
  late _MockAuthBloc bloc;
  setUp(() => bloc = _MockAuthBloc());

  ScrollController scroll(WidgetTester tester) => tester
      .widget<CustomScrollView>(find.byType(CustomScrollView))
      .controller!;
  double progress(WidgetTester tester) =>
      tester.widget<LandingScene>(find.byType(LandingScene)).progress.value;

  Future<void> open(
    WidgetTester tester,
    Size size, {
    bool installed = false,
    bool returning = false,
    bool busy = false,
    bool still = true,
    String? error,
    double scale = 1,
    ThemeData? theme,
    LandingShowcase showcase = const LandingShowcase.empty(),
    Widget? index,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme ?? CntTheme.dark(),
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: still,
            textScaler: TextScaler.linear(scale),
          ),
          child: app!,
        ),
        home: BlocProvider<AuthBloc>.value(
          value: bloc,
          child: LandingPage(
            isBusy: busy,
            errorMessage: error,
            installed: installed,
            returning: returning,
            showcase: showcase,
            index: index,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> goTo(WidgetTester tester, double t) async {
    final controller = scroll(tester);
    final travel = CntTrek.segment(tester.view.physicalSize.height) * 6;
    controller.jumpTo(travel * t / 6);
    await tester.pump();
  }

  Finder title(LandingStop stop) => find.text(stop.copy.title);
  final enter = find.widgetWithText(CntButton, 'Entrar');
  final google = find.widgetWithText(CntButton, 'Entrar com Google');

  for (final size in [
    const Size(1440, 900),
    const Size(1366, 650),
    const Size(1024, 768),
    const Size(768, 1024),
    const Size(390, 844),
    const Size(360, 640),
  ]) {
    testWidgets('rolar troca os sete painéis em $size', (tester) async {
      await open(tester, size);
      for (final stop in LandingStop.values) {
        await goTo(tester, stop.index.toDouble());
        expect(progress(tester), closeTo(stop.index, 1e-6));
        for (final other in LandingStop.values) {
          // No celular baixo, a Chegada é só o cartão.
          if (stop == LandingStop.chegada && size.width < 768) continue;
          expect(
            title(other),
            other == stop ? findsOneWidget : findsNothing,
            reason: '${stop.id} / ${other.id}',
          );
        }
        for (final feature in stop.featuresOn(TargetPlatform.android)) {
          expect(find.text(feature.label), findsOneWidget);
        }
        expect(enter.hitTestable(), findsOneWidget, reason: stop.id);
        expect(tester.takeException(), isNull, reason: stop.id);
      }
      // O botão do cartão fica inteiro acima da faixa de paradas.
      expect(google.hitTestable(), findsOneWidget);
      expect(
        tester.getBottomLeft(google).dy,
        lessThanOrEqualTo(tester.getTopLeft(find.byType(LandingStrip)).dy),
      );
    });
  }

  testWidgets('o texto cabe no painel sem rolar por dentro', (tester) async {
    for (final size in [
      const Size(1440, 900),
      const Size(1024, 768),
      const Size(390, 844),
    ]) {
      await open(tester, size);
      for (final stop in LandingStop.values) {
        await goTo(tester, stop.index.toDouble());
        for (final inner in tester.stateList<ScrollableState>(
          find.descendant(
            of: find.byType(SingleChildScrollView),
            matching: find.byType(Scrollable),
          ),
        )) {
          expect(inner.position.maxScrollExtent, 0, reason: '$size ${stop.id}');
        }
      }
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('o palco fica preso no percurso e sai com ele', (tester) async {
    await open(
      tester,
      const Size(1440, 900),
      index: const SizedBox(height: 1500, child: Text('índice')),
    );
    final scene = find.byType(LandingScene);
    final travel = CntTrek.segment(900) * 6;
    for (final offset in [0.0, 1.0, travel / 3, travel]) {
      scroll(tester).jumpTo(offset);
      await tester.pump();
      expect(tester.getTopLeft(scene), Offset.zero, reason: '$offset');
      expect(progress(tester), closeTo(offset / travel * 6, 1e-6));
    }
    scroll(tester).jumpTo(travel + 300);
    await tester.pump();
    expect(tester.getTopLeft(scene).dy, -300);
    expect(progress(tester), 6);
    expect(tester.getTopLeft(find.text('índice')).dy, 600);
  });

  testWidgets('a página não é reconstruída ao rolar', (tester) async {
    await open(tester, const Size(1440, 900));
    final rebuilt = <Type, int>{};
    debugOnRebuildDirtyWidget = (element, _) => rebuilt.update(
      element.widget.runtimeType,
      (n) => n + 1,
      ifAbsent: () => 1,
    );
    try {
      for (var t = 0.0; t <= 6; t += .1) {
        await goTo(tester, t);
      }
    } finally {
      debugOnRebuildDirtyWidget = null;
    }
    expect(rebuilt[LandingPage], isNull);
    expect(rebuilt[LandingStrip], isNull);
    expect(rebuilt[LandingScene], isNull);
    // A faixa muda uma vez por parada.
    expect(rebuilt[ValueListenableBuilder<int>], 6);
  });

  testWidgets('parada, a página não pede quadro', (tester) async {
    await open(tester, const Size(1440, 900), still: false);
    expect(tester.binding.transientCallbackCount, 0);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('tocar numa parada leva até ela', (tester) async {
    await open(tester, const Size(1440, 900), still: false);
    await tester.tap(find.text('Paciência'));
    await tester.pumpAndSettle();
    expect(progress(tester), closeTo(4, 1e-6));
    expect(title(LandingStop.paciencia), findsOneWidget);
  });

  testWidgets('com movimento reduzido a faixa salta', (tester) async {
    await open(tester, const Size(1440, 900));
    await tester.tap(find.text('Novo topo'));
    await tester.pump();
    expect(progress(tester), closeTo(5, 1e-6));
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('no celular, a faixa só nomeia a parada ativa', (tester) async {
    await open(tester, const Size(390, 844));
    final strip = find.byType(LandingStrip);
    Finder name(String text) =>
        find.descendant(of: strip, matching: find.text(text));
    expect(name('Partida'), findsOneWidget);
    expect(name('Topo'), findsNothing);
    await goTo(tester, 2);
    expect(name('Partida'), findsNothing);
    expect(name('Topo'), findsOneWidget);
  });

  testWidgets('a faixa e o painel ativo são lidos pelo leitor de tela', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await open(tester, const Size(1440, 900));
    await goTo(tester, 2.3);
    expect(find.bySemanticsLabel('Parada 3 de 7, Topo'), findsOneWidget);
    expect(find.bySemanticsLabel('Você comprou aqui.'), findsOneWidget);
    expect(find.bySemanticsLabel('Dá vontade de vender tudo.'), findsNothing);
    semantics.dispose();
  });

  testWidgets('onde a página abre', (tester) async {
    Future<double> at(
      Size size, {
      bool installed = false,
      bool returning = false,
      String? error,
    }) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await open(
        tester,
        size,
        installed: installed,
        returning: returning,
        error: error,
      );
      return progress(tester);
    }

    const phone = Size(390, 844), desktop = Size(1440, 900);
    expect(await at(phone), 0);
    expect(await at(phone, installed: true), 6);
    expect(google.hitTestable(), findsOneWidget);
    expect(await at(desktop, installed: true), 0);
    expect(await at(desktop, returning: true), 6);
    expect(await at(desktop, error: 'Sem conexão.'), 6);
    expect(find.text('Sem conexão.'), findsOneWidget);
  });

  testWidgets('"Conhecer o app" leva à Partida', (tester) async {
    await open(tester, const Size(390, 844), installed: true);
    await tester.tap(find.text('Conhecer o app'));
    await tester.pump();
    expect(progress(tester), 0);
    expect(title(LandingStop.partida), findsOneWidget);
  });

  testWidgets('"Entrar" inicia o acesso de qualquer parada, sem rolar', (
    tester,
  ) async {
    await open(tester, const Size(1440, 900));
    for (final stop in LandingStop.values) {
      await goTo(tester, stop.index.toDouble());
      await tester.tap(enter);
      await tester.pump();
      expect(progress(tester), closeTo(stop.index, 1e-6));
    }
    verify(() => bloc.add(const AuthSignInWithGoogleRequested())).called(7);
  });

  testWidgets('mudar a altura da janela mantém a parada', (tester) async {
    await open(tester, const Size(390, 844));
    await goTo(tester, 3);
    tester.view.physicalSize = const Size(390, 780);
    await tester.pump();
    await tester.pump();
    expect(progress(tester), closeTo(3, 1e-6));
    expect(scroll(tester).offset, closeTo(CntTrek.segment(780) * 3, 1e-6));
    expect(title(LandingStop.arrependimento), findsOneWidget);
  });

  testWidgets('a cena é a mesma no tema claro, e o cartão segue o tema', (
    tester,
  ) async {
    await open(tester, const Size(1440, 900), theme: CntTheme.light());
    Color? ink(Finder text) =>
        tester.renderObject<RenderParagraph>(text).text.style?.color;
    expect(ink(title(LandingStop.partida)), CntColors.dark.chromeText);
    await goTo(tester, 6);
    expect(
      ink(
        find.descendant(
          of: find.byType(LandingAccessCard),
          matching: find.text('Entrar'),
        ),
      ),
      CntColors.light.textPrimary,
    );
  });

  testWidgets('a miniatura é a do primeiro recurso, só fora do celular', (
    tester,
  ) async {
    await open(tester, const Size(1440, 900), showcase: _Showcase());
    expect(find.textContaining('mini '), findsNothing);
    await goTo(tester, 1);
    expect(find.text('mini mercado'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await goTo(tester, 6);
    expect(find.textContaining('mini '), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await open(tester, const Size(390, 844), showcase: _Showcase());
    await goTo(tester, 1);
    expect(find.textContaining('mini '), findsNothing);
  });

  testWidgets('com texto a 200% nada estoura', (tester) async {
    for (final size in [
      const Size(1440, 900),
      const Size(768, 1024),
      const Size(360, 640),
    ]) {
      await open(tester, size, scale: 2, error: 'Sem conexão.');
      for (var k = 0; k <= 6; k++) {
        await goTo(tester, k.toDouble());
        expect(tester.takeException(), isNull, reason: '$size $k');
      }
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
}
