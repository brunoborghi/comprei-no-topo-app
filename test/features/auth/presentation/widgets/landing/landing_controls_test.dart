import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_landing.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_trek.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/analytics/landing_action.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/models/landing_content.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/auth_login_gate.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_feature_panel.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_index.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_page.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_panel.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_route.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_scene.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_strip.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

final class _Showcase implements LandingShowcase {
  const _Showcase();

  @override
  Widget? miniature(
    BuildContext context,
    LandingFeature feature, {
    required bool large,
  }) => SizedBox(height: 200, child: Text('mini ${feature.id} $large'));
}

/// Teclado, leitor de tela, painel de detalhe e medição da entrada.
void main() {
  const desktop = Size(1440, 900), phone = Size(390, 844);

  final guest = AuthState(
    status: AuthStatus.guest,
    session: AuthSessionEntity.guest(),
  );
  final actions = <LandingAction>[];
  setUp(actions.clear);

  Future<void> open(
    WidgetTester tester,
    Size size, {
    bool still = true,
    double scale = 1,
    LandingStop? start,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      BlocProvider<AuthBloc>.value(
        value: _MockAuthBloc(),
        child: MaterialApp(
          theme: CntTheme.dark(),
          home: const SizedBox(),
          // Acima do roteador, como no app.
          builder: (context, _) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: still,
              textScaler: TextScaler.linear(scale),
            ),
            child: LandingRoute(
              child: LandingPage(
                isBusy: false,
                installed: false,
                start: start,
                showcase: const _Showcase(),
                onAction: actions.add,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  ScrollController scroll(WidgetTester tester) => tester
      .widget<CustomScrollView>(find.byType(CustomScrollView))
      .controller!;
  double progress(WidgetTester tester) =>
      tester.widget<LandingScene>(find.byType(LandingScene)).progress.value;
  double travel(WidgetTester tester) =>
      CntTrek.segment(tester.view.physicalSize.height) * CntTrek.last;

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  /// O que está em foco: o nome do botão, da parada ou do recurso.
  String focused(WidgetTester tester) {
    final context = FocusManager.instance.primaryFocus!.context!;
    final text = find
        .descendant(
          of: find.byWidget(context.widget),
          matching: find.byType(Text),
        )
        .evaluate();
    return text.isEmpty ? '' : (text.first.widget as Text).data!;
  }

  bool onStrip() =>
      FocusManager.instance.primaryFocus!.context!
          .findAncestorWidgetOfExactType<LandingStrip>() !=
      null;

  for (final still in [true, false]) {
    testWidgets('as teclas andam de parada em parada, reduzido $still', (
      tester,
    ) async {
      await open(tester, desktop, still: still);
      for (final (key, to) in const [
        (LogicalKeyboardKey.pageDown, 1),
        (LogicalKeyboardKey.space, 2),
        (LogicalKeyboardKey.arrowDown, 3),
        (LogicalKeyboardKey.pageUp, 2),
        (LogicalKeyboardKey.arrowUp, 1),
        (LogicalKeyboardKey.end, 6),
        (LogicalKeyboardKey.home, 0),
        (LogicalKeyboardKey.arrowUp, 0),
      ]) {
        await press(tester, key);
        expect(progress(tester), closeTo(to, 1e-6), reason: key.keyLabel);
      }
    });
  }

  testWidgets('com movimento reduzido, o painel troca sem deslocar', (
    tester,
  ) async {
    Future<double> top(bool still, double t) async {
      await tester.pumpWidget(const SizedBox());
      await open(tester, desktop, still: still);
      scroll(tester).jumpTo(travel(tester) * t / 6);
      await tester.pump();
      return tester.getTopLeft(find.text(LandingStop.topo.copy.title)).dy;
    }

    expect(await top(true, 2.3), await top(true, 2));
    expect(await top(false, 2.3), isNot(await top(false, 2)));
  });

  testWidgets('do meio do trecho, a tecla vai à parada vizinha', (
    tester,
  ) async {
    await open(tester, desktop);
    scroll(tester).jumpTo(travel(tester) * 2.4 / 6);
    await tester.pump();
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(progress(tester), closeTo(3, 1e-6));
    scroll(tester).jumpTo(travel(tester) * 2.4 / 6);
    await tester.pump();
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(progress(tester), closeTo(2, 1e-6));
  });

  testWidgets('duas teclas seguidas andam duas paradas', (tester) async {
    await open(tester, desktop, still: false);
    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
    await tester.pumpAndSettle();
    expect(progress(tester), closeTo(2, 1e-6));
  });

  testWidgets('depois da Chegada, as teclas rolam o índice e voltam', (
    tester,
  ) async {
    await open(tester, desktop, start: LandingStop.chegada);
    final end = travel(tester);
    await press(tester, LogicalKeyboardKey.pageDown);
    expect(scroll(tester).offset, greaterThan(end));
    await press(tester, LogicalKeyboardKey.end);
    expect(scroll(tester).offset, scroll(tester).position.maxScrollExtent);
    for (var i = 0; i < 20 && scroll(tester).offset > end; i++) {
      await press(tester, LogicalKeyboardKey.pageUp);
    }
    expect(scroll(tester).offset, end);
    await press(tester, LogicalKeyboardKey.pageUp);
    expect(progress(tester), closeTo(5, 1e-6));
  });

  testWidgets('a ordem do foco, sem mover a história', (tester) async {
    await open(tester, desktop, start: LandingStop.topo);
    final at = scroll(tester).offset;
    final seen = <String>[];
    for (var i = 0; i < 12; i++) {
      await press(tester, LogicalKeyboardKey.tab);
      expect(scroll(tester).offset, at, reason: '${seen.lastOrNull}');
      seen.add(focused(tester));
    }
    expect(seen, [
      CntLanding.skip,
      CntLanding.enter,
      for (final feature in LandingStop.topo.featuresOn(TargetPlatform.android))
        feature.label,
      for (final stop in LandingStop.values) stop.copy.name,
    ]);
    // O índice vem depois e fica à vista.
    await press(tester, LogicalKeyboardKey.tab);
    final item = FocusManager.instance.primaryFocus!;
    expect(
      item.context!.findAncestorWidgetOfExactType<LandingIndex>(),
      isNotNull,
    );
    expect(item.rect.bottom, lessThanOrEqualTo(desktop.height));
    // E voltar traz o palco de novo.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await press(tester, LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(focused(tester), LandingStop.chegada.copy.name);
    expect(scroll(tester).offset, lessThanOrEqualTo(travel(tester)));
  });

  testWidgets('o espaço num botão é do botão', (tester) async {
    await open(tester, desktop);
    for (var i = 0; i < 4; i++) {
      await press(tester, LogicalKeyboardKey.tab);
    }
    expect(onStrip(), isTrue);
    expect(focused(tester), LandingStop.euforia.copy.name);
    await press(tester, LogicalKeyboardKey.space);
    expect(progress(tester), closeTo(1, 1e-6));
  });

  for (final size in [desktop, phone]) {
    testWidgets('"Pular para o acesso" leva ao botão do Google em $size', (
      tester,
    ) async {
      await open(tester, size);
      final link = find.ancestor(
        of: find.text(CntLanding.skip),
        matching: find.byType(Opacity),
      );
      expect(tester.widget<Opacity>(link.first).opacity, 0);
      await press(tester, LogicalKeyboardKey.tab);
      expect(tester.widget<Opacity>(link.first).opacity, 1);
      await press(tester, LogicalKeyboardKey.enter);
      expect(progress(tester), 6);
      expect(
        FocusManager.instance.primaryFocus!.debugLabel,
        'Entrar com Google',
      );
      expect(tester.widget<Opacity>(link.first).opacity, 0);
    });
  }

  testWidgets('o recurso em foco sai com a parada, e as teclas continuam', (
    tester,
  ) async {
    await open(tester, desktop, start: LandingStop.topo);
    for (var i = 0; i < 3; i++) {
      await press(tester, LogicalKeyboardKey.tab);
    }
    expect(focused(tester), LandingFeature.ativos.label);
    await press(tester, LogicalKeyboardKey.pageDown);
    await press(tester, LogicalKeyboardKey.pageDown);
    expect(progress(tester), closeTo(4, 1e-6));
  });

  testWidgets('em cada parada, só o painel dela está na leitura', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    for (final size in [desktop, phone]) {
      for (final stop in LandingStop.values) {
        await open(tester, size, start: stop);
        for (final other in LandingStop.values) {
          if (size == phone && other == LandingStop.chegada) continue;
          expect(
            find.semantics.byPredicate(
              (node) =>
                  node.label == other.copy.title &&
                  node.flagsCollection.isHeader,
            ),
            other == stop ? findsOne : findsNothing,
            reason: '$size ${stop.id} ${other.id}',
          );
        }
        final selected = find.semantics.byPredicate(
          (node) => node.label.startsWith('Parada '),
        );
        expect(
          selected.evaluate().map((node) => node.label),
          contains(CntLanding.stopLabel(stop.index + 1, 7, stop.copy.name)),
        );
        // O atalho e o acesso são lidos em toda parada.
        expect(find.bySemanticsLabel(CntLanding.skip), findsOneWidget);
        expect(find.bySemanticsLabel(CntLanding.enter), findsWidgets);
        // A miniatura não é um segundo botão sem nome.
        expect(
          find.bySemanticsLabel(RegExp('Conhecer o app')),
          stop == LandingStop.chegada ? findsOneWidget : findsNothing,
        );
        await tester.pumpWidget(const SizedBox());
      }
    }
    semantics.dispose();
  });

  testWidgets('o leitor ouve a ordem: atalho, entrar, painel, cena, faixa', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await open(tester, desktop, start: LandingStop.topo);
    final read = tester.semantics
        .simulatedAccessibilityTraversal()
        .map((node) => node.label)
        .where((label) => label.isNotEmpty)
        .toList();
    int at(String label) => read.indexWhere((l) => l.contains(label));
    final order = [
      at(CntLanding.skip),
      at(CntLanding.enter),
      at(LandingStop.topo.copy.title),
      at(LandingFeature.ativos.label),
      at('Parada 1 de 7'),
    ];
    expect(order, isNot(contains(-1)), reason: '$read');
    expect(order, [...order]..sort(), reason: '$read');
    semantics.dispose();
  });

  testWidgets('a faixa anuncia onde chegou', (tester) async {
    final said = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
      SystemChannels.accessibility,
      (message) async {
        said.add(((message! as Map)['data'] as Map)['message']);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(
            SystemChannels.accessibility,
            null,
          ),
    );
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(supportsAnnounce: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await open(tester, desktop);
    await tester.tap(find.text('Topo'));
    await tester.pumpAndSettle();
    expect(said.nonNulls, ['Parada 3 de 7, Topo']);
  });

  group('o painel de detalhe', () {
    final panel = find.byType(LandingFeatureDetail);

    for (final size in [desktop, phone]) {
      testWidgets('o recurso abre, e fechar devolve o foco a ele em $size', (
        tester,
      ) async {
        await open(tester, size, start: LandingStop.topo);
        await tester.tap(find.text(LandingFeature.extrato.label));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(panel, findsOneWidget);
        expect(find.text('mini extrato true'), findsOneWidget);
        await press(tester, LogicalKeyboardKey.escape);
        expect(panel, findsNothing);
        expect(focused(tester), LandingFeature.extrato.label);
        expect(progress(tester), closeTo(2, 1e-6));
      });
    }

    testWidgets('a miniatura abre o primeiro recurso', (tester) async {
      await open(tester, desktop, start: LandingStop.topo);
      await tester.tap(find.text('mini ativos false'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('mini ativos true'), findsOneWidget);
      await press(tester, LogicalKeyboardKey.escape);
      expect(focused(tester), LandingFeature.ativos.label);
    });

    testWidgets('abre no portão do app, e o voltar do Android o fecha', (
      tester,
    ) async {
      tester.view
        ..physicalSize = desktop
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final bloc = _MockAuthBloc();
      whenListen(bloc, const Stream<AuthState>.empty(), initialState: guest);
      await tester.pumpWidget(
        BlocProvider<AuthBloc>.value(
          value: bloc,
          child: MaterialApp(
            theme: CntTheme.dark(),
            home: const SizedBox(),
            builder: (_, _) =>
                const AuthLoginGate(showcase: _Showcase(), child: SizedBox()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await press(tester, LogicalKeyboardKey.pageDown);
      await tester.tap(find.text(LandingFeature.mercado.label));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(panel, findsOneWidget);
      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pumpAndSettle();
      expect(panel, findsNothing);
      // Sem painel, o voltar é do sistema.
      expect(await tester.binding.handlePopRoute(), isFalse);
    });
  });

  group('o que a medição vai ouvir', () {
    Iterable<String> seen() =>
        actions.whereType<LandingStopSeen>().map((action) => action.stop.id);

    testWidgets('cada parada uma vez, e o salto não conta as do caminho', (
      tester,
    ) async {
      await open(tester, desktop, still: false);
      expect(seen(), ['partida']);
      await tester.tap(find.text('Paciência'));
      await tester.pumpAndSettle();
      expect(seen(), ['partida', 'paciencia']);
      expect(
        actions.whereType<LandingStopChosen>().single.stop,
        LandingStop.paciencia,
      );
      for (var t = 4.0; t >= 0; t -= .25) {
        scroll(tester).jumpTo(travel(tester) * t / 6);
        await tester.pump();
      }
      expect(seen(), [
        'partida',
        'paciencia',
        'arrependimento',
        'topo',
        'euforia',
      ]);
    });

    testWidgets('a origem do acesso, do painel e "Conhecer o app"', (
      tester,
    ) async {
      await open(tester, desktop, start: LandingStop.chegada);
      await tester.tap(find.widgetWithText(CntButton, CntLanding.enter));
      await tester.tap(find.text(CntLanding.enterWithGoogle).first);
      await tester.tap(find.text(CntLanding.tour));
      await tester.pumpAndSettle();
      await press(tester, LogicalKeyboardKey.pageDown);
      await tester.tap(find.text(LandingFeature.mercado.label).first);
      await tester.pumpAndSettle();
      await press(tester, LogicalKeyboardKey.escape);
      scroll(tester).jumpTo(scroll(tester).position.maxScrollExtent);
      await tester.pumpAndSettle();
      await tester.tap(find.text(CntLanding.enterWithGoogle).last);
      await tester.tap(find.text(LandingFeature.widget.label).last);
      await tester.pumpAndSettle();
      expect(
        actions.whereType<LandingSignInStarted>().map((a) => a.source.id),
        ['header', 'arrival', 'index'],
      );
      expect(actions.whereType<LandingTourStarted>(), hasLength(1));
      expect(
        actions.whereType<LandingFeatureOpened>().map(
          (a) => (a.feature.id, a.origin.id),
        ),
        [('mercado', 'stop'), ('widget', 'index')],
      );
    });
  });

  testWidgets('acima de 1,3 a miniatura sai e o texto usa a largura', (
    tester,
  ) async {
    for (final (size, scale, shown) in const [
      (desktop, 1.3, true),
      (desktop, 1.5, false),
      (Size(1024, 768), 1.3, true),
      (Size(768, 1024), 2.0, false),
      (Size(1024, 768), 2.0, false),
      (Size(1366, 650), 2.0, false),
      (Size(844, 390), 1.0, true),
      (Size(844, 390), 2.0, false),
    ]) {
      for (final stop in LandingStop.values) {
        await tester.pumpWidget(const SizedBox());
        await open(tester, size, scale: scale, start: stop);
        expect(tester.takeException(), isNull, reason: '$size $scale $stop');
        if (stop.featuresOn(TargetPlatform.android).isEmpty) continue;
        expect(
          find.textContaining(' false'),
          shown ? findsOneWidget : findsNothing,
          reason: '$size $scale $stop',
        );
        // Pelo teclado, o painel rola por dentro até o último recurso.
        final last = find.descendant(
          of: find.byType(LandingPanel),
          matching: find.text(
            stop.featuresOn(TargetPlatform.android).last.label,
          ),
        );
        final at = scroll(tester).offset;
        for (var i = 0; i < 5; i++) {
          await press(tester, LogicalKeyboardKey.tab);
        }
        expect(scroll(tester).offset, at);
        expect(last.hitTestable(), findsOneWidget, reason: '$size $scale');
      }
    }
  });
}
