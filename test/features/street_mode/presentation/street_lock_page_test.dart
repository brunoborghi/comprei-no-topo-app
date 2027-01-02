import 'dart:async';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_settings.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_state.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/unlock_gate.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_cubit.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_state_view.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/pages/street_lock_page.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/street_texts.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../street_fakes.dart';
import '../street_fixture.dart';

void main() {
  late StreetCubit cubit;
  late int signOuts, permissions;
  setUp(() => signOuts = permissions = 0);

  Future<void> show(
    WidgetTester tester,
    StreetWorld world, {
    StreetPlatform platform = StreetPlatform.android,
    ThemeData? theme,
    double scale = 1,
    Future<void> Function()? onAllowLocation,
    Future<Result<void>> Function()? onCreatePasskey,
    Future<void> Function(StreetReason)? onOpenSettings,
  }) async {
    cubit = world.cubit(platform);
    addTearDown(() => unawaited(cubit.close()));
    await cubit.sessionStarted('dono');
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          theme: theme ?? CntTheme.light(),
          builder: (context, _) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: StreetLockPage(
              web: platform == StreetPlatform.web,
              onSignOut: () => signOuts++,
              onCreatePasskey: onCreatePasskey,
              onOpenSettings: onOpenSettings,
              onAllowLocation: () async {
                permissions++;
                await onAllowLocation?.call();
              },
            ),
          ),
          home: const SizedBox(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  List<String> buttons(WidgetTester tester) => [
    for (final button in tester.widgetList<CntButton>(find.byType(CntButton)))
      button.label,
  ];

  const unlock = StreetTexts.unlock, signOut = StreetTexts.signOut;

  group('cada motivo, com a frase e as ações', () {
    for (final (reason, arrange, phrase, actions) in [
      (
        StreetReason.street,
        (StreetWorld w) {},
        'Você está fora de uma rede segura.',
        [unlock, signOut],
      ),
      (
        StreetReason.newPoint,
        (StreetWorld w) => w.network = reading(point: otherPoint),
        'Esta rede tem o nome de uma rede segura, mas o ponto de acesso é '
            'novo.',
        [unlock, signOut],
      ),
      (
        StreetReason.noPermission,
        (StreetWorld w) =>
            w.network = reading(name: null, point: null, allowed: false),
        'Sem a permissão de localização, o app não consegue ler o Wi-Fi.',
        [unlock, StreetTexts.allowLocation, signOut],
      ),
      (
        StreetReason.locationOff,
        (StreetWorld w) =>
            w.network = reading(name: null, point: null, locationOn: false),
        'Com a localização desligada, o app não consegue ler o Wi-Fi.',
        [unlock, signOut],
      ),
      (
        StreetReason.noBiometrics,
        (StreetWorld w) => w.available = UnlockAvailability.noneEnrolled,
        'Este aparelho não tem biometria cadastrada. Fora de uma rede segura, '
            'o app fica fechado.',
        [signOut],
      ),
    ]) {
      testWidgets(reason.name, (tester) async {
        final world = StreetWorld();
        arrange(world);
        await show(tester, world);
        expect(cubit.state.reason, reason);
        expect(find.text('Modo rua'), findsOneWidget);
        expect(find.text(phrase), findsOneWidget);
        expect(buttons(tester), actions);
        // Só quem tem o que ligar no sistema recebe a orientação.
        expect(
          find.textContaining('nos ajustes do aparelho'),
          reason == StreetReason.locationOff ||
                  reason == StreetReason.noBiometrics
              ? findsOneWidget
              : findsNothing,
        );
        await tester.tap(find.text(signOut));
        expect(signOuts, 1);
      });
    }

    testWidgets('biometricsLocked, devolvido pelo sistema', (tester) async {
      final world = StreetWorld()..outcome = UnlockOutcome.lockedTemporarily;
      await show(tester, world);
      await tester.tap(find.text(unlock));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'A biometria está travada pelo sistema. Tente de novo em instantes.',
        ),
        findsOneWidget,
      );
      expect(buttons(tester), [StreetTexts.tryAgain, signOut]);
      world.outcome = UnlockOutcome.ok;
      await tester.tap(find.text(StreetTexts.tryAgain));
      await tester.pumpAndSettle();
      expect(cubit.state.status, StreetStatus.unlocked);
    });

    testWidgets('biometricsChanged, que só a onda 3 produz', (tester) async {
      await show(tester, StreetWorld());
      cubit.emit(
        const StreetStateView(
          street: StreetState.locked(StreetReason.biometricsChanged),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(
          'A biometria deste aparelho mudou. Abra o app em uma rede segura '
          'para confirmar.',
        ),
        findsOneWidget,
      );
      expect(buttons(tester), [signOut]);
    });

    testWidgets('web, com a passkey criada', (tester) async {
      await show(tester, StreetWorld(), platform: StreetPlatform.web);
      expect(
        find.text('No navegador, o modo rua pede a passkey em toda abertura.'),
        findsOneWidget,
      );
      expect(buttons(tester), [StreetTexts.usePasskey, signOut]);
      await tester.tap(find.text(StreetTexts.usePasskey));
      await tester.pumpAndSettle();
      expect(cubit.state.status, StreetStatus.unlocked);
    });

    testWidgets('web, sem passkey: cria, e só então oferece o uso', (
      tester,
    ) async {
      final world = StreetWorld()..available = UnlockAvailability.noneEnrolled;
      Result<void> answer = const Err(AuthFailure(message: 'Falhou.'));
      await show(
        tester,
        world,
        platform: StreetPlatform.web,
        onCreatePasskey: () async {
          if (answer.isSuccess) {
            world.available = UnlockAvailability.ready;
            await cubit.returnedToScreen();
          }
          return answer;
        },
      );
      expect(buttons(tester), [StreetTexts.createPasskey, signOut]);
      await tester.tap(find.text(StreetTexts.createPasskey));
      await tester.pumpAndSettle();
      expect(find.text('Falhou.'), findsOneWidget);
      answer = const Success(null);
      await tester.tap(find.text(StreetTexts.createPasskey));
      await tester.pumpAndSettle();
      expect(find.text('Falhou.'), findsNothing);
      expect(buttons(tester), [StreetTexts.usePasskey, signOut]);
      expect(world.prompts, 0);
    });

    for (final outcome in [UnlockOutcome.canceled, UnlockOutcome.failed]) {
      testWidgets('web, passkey apagada no sistema ($outcome): oferece criar', (
        tester,
      ) async {
        final world = StreetWorld()..outcome = outcome;
        Result<void> answer = const Err(
          AuthFailure(message: 'Cancelada.', isCancelled: true),
        );
        await show(
          tester,
          world,
          platform: StreetPlatform.web,
          onCreatePasskey: () async => answer,
        );
        expect(buttons(tester), [StreetTexts.usePasskey, signOut]);
        await tester.tap(find.text(StreetTexts.usePasskey));
        await tester.pumpAndSettle();
        final both = [
          StreetTexts.usePasskey,
          StreetTexts.createPasskey,
          signOut,
        ];
        expect(buttons(tester), both);

        // Desistir de criar não tira a opção.
        await tester.tap(find.text(StreetTexts.createPasskey));
        await tester.pumpAndSettle();
        expect(buttons(tester), both);

        answer = const Success(null);
        await tester.tap(find.text(StreetTexts.createPasskey));
        await tester.pumpAndSettle();
        expect(buttons(tester), [StreetTexts.usePasskey, signOut]);
        expect(world.prompts, 1);
      });
    }

    testWidgets('web, sem a ação de criar, não há botão morto', (tester) async {
      final world = StreetWorld()..available = UnlockAvailability.noneEnrolled;
      await show(tester, world, platform: StreetPlatform.web);
      expect(buttons(tester), [signOut]);
    });

    testWidgets('com a ação de ajustes, o botão leva o motivo', (tester) async {
      final opened = <StreetReason>[];
      await show(
        tester,
        StreetWorld()
          ..network = reading(name: null, point: null, locationOn: false),
        onOpenSettings: (reason) async => opened.add(reason),
      );
      expect(buttons(tester), [unlock, StreetTexts.openSettings, signOut]);
      await tester.tap(find.text(StreetTexts.openSettings));
      await tester.pumpAndSettle();
      expect(opened, [StreetReason.locationOff]);
    });

    testWidgets('web sem suporte explica e não desbloqueia', (tester) async {
      final world = StreetWorld()..available = UnlockAvailability.noHardware;
      await show(tester, world, platform: StreetPlatform.web);
      expect(
        find.textContaining('Este navegador não tem como verificar'),
        findsOneWidget,
      );
      expect(buttons(tester), [signOut]);
    });
  });

  testWidgets('cancelar a biometria não muda o motivo nem mostra erro', (
    tester,
  ) async {
    final world = StreetWorld()..outcome = UnlockOutcome.canceled;
    await show(tester, world);
    await tester.tap(find.text(unlock));
    await tester.pumpAndSettle();
    expect(cubit.state.reason, StreetReason.street);
    expect(find.text('Verificação cancelada.'), findsNothing);
    expect(buttons(tester), [unlock, signOut]);
  });

  testWidgets('a falha aparece na tela, e um toque novo a retira', (
    tester,
  ) async {
    final world = StreetWorld()..outcome = UnlockOutcome.failed;
    await show(tester, world);
    await tester.tap(find.text(unlock));
    await tester.pumpAndSettle();
    final failure = find.text('Não foi possível verificar que é você.');
    expect(failure, findsOneWidget);
    world.prompt = Completer();
    await tester.tap(find.text(unlock));
    await tester.pump();
    expect(failure, findsNothing);
    // Com a tela do sistema aberta, um segundo toque não abre outra.
    await tester.tap(find.byType(CntButton).first, warnIfMissed: false);
    expect(world.prompts, 2);
    world.prompt!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('permitir a localização relê a rede', (tester) async {
    final world = StreetWorld()
      ..network = reading(name: null, point: null, allowed: false);
    await show(
      tester,
      world,
      onAllowLocation: () async => world.network = reading(),
    );
    await tester.tap(find.text(StreetTexts.allowLocation));
    await tester.pumpAndSettle();
    expect(permissions, 1);
    expect(cubit.state.status, StreetStatus.home);
  });

  group('pedido', () {
    StreetWorld asked(Duration ago) {
      final world = StreetWorld();
      return world
        ..now = account(
          pending: StreetRequest.disable(at: world.server.subtract(ago)),
        );
    }

    testWidgets('pronto, é confirmado na própria tela', (tester) async {
      await show(tester, asked(const Duration(hours: 2)));
      expect(find.text('Seu pedido está pronto'), findsOneWidget);
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();
      expect(cubit.state.status, StreetStatus.off);
    });

    testWidgets('fica pronto com a tela aberta', (tester) async {
      await show(tester, asked(const Duration(minutes: 10)));
      await tester.pump(const Duration(minutes: 49));
      expect(find.text('Confirmar'), findsNothing);
      await tester.pump(const Duration(minutes: 1));
      await tester.pump();
      expect(find.text('Confirmar'), findsOneWidget);
    });

    testWidgets('sem biometria não oferece o que não dá para fazer', (
      tester,
    ) async {
      await show(
        tester,
        asked(const Duration(hours: 2))
          ..available = UnlockAvailability.noHardware,
      );
      expect(find.text('Confirmar'), findsNothing);
    });

    testWidgets('em espera ou vencido, não aparece', (tester) async {
      await show(tester, asked(const Duration(minutes: 10)));
      expect(find.text('Confirmar'), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await show(tester, asked(const Duration(hours: 25)));
      expect(find.text('Confirmar'), findsNothing);
    });
  });

  testWidgets('a tela não mostra apelido de rede, conta nem valor', (
    tester,
  ) async {
    final world = StreetWorld()
      ..network = reading(point: otherPoint)
      ..now = account(
        pending: StreetRequest.network(
          at: DateTime.utc(2027, 1, 1, 10),
          mark: awayMark,
          label: 'Trabalho',
        ),
      );
    await show(tester, world);
    expect(cubit.state.sameName?.label, 'Casa');
    final handle = tester.ensureSemantics();
    final shown = [
      for (final text in tester.widgetList<RichText>(find.byType(RichText)))
        text.text.toPlainText(),
      ..._labels(tester),
    ].join('\n');
    for (final private in [
      'Casa',
      'Trabalho',
      homeName,
      homePoint,
      otherPoint,
      'dono',
      '@',
      r'R$',
    ]) {
      expect(shown, isNot(contains(private)));
    }
    expect(find.byType(CntUserAvatar), findsNothing);
    handle.dispose();
  });

  testWidgets('leitor de tela: título, motivo anunciado e botões com nome', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await show(tester, StreetWorld());
    expect(
      tester.getSemantics(find.text('Modo rua')),
      isSemantics(label: 'Modo rua', isHeader: true),
    );
    expect(
      tester.getSemantics(find.text('Você está fora de uma rede segura.')),
      isSemantics(
        label: 'Você está fora de uma rede segura.',
        isLiveRegion: true,
      ),
    );
    for (final label in [unlock, signOut]) {
      expect(
        tester.getSemantics(find.widgetWithText(TextButton, label)),
        isSemantics(label: label, isButton: true, isEnabled: true),
      );
    }
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('teclado: Enter desbloqueia e Tab leva a Sair da conta', (
    tester,
  ) async {
    final world = StreetWorld()..outcome = UnlockOutcome.canceled;
    await show(tester, world, platform: StreetPlatform.web);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(world.prompts, 1);
    // Cancelada, o foco continua no mesmo botão.
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(world.prompts, 2);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(signOuts, 1);
  });

  for (final size in const [
    Size(320, 568),
    Size(390, 844),
    Size(768, 1024),
    Size(1200, 800),
    Size(1440, 900),
    Size(844, 390),
  ]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('cabe em $size com texto a $scale', (tester) async {
        tester.view
          ..physicalSize = size
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final world = StreetWorld()
          ..network = reading(name: null, point: null, allowed: false);
        world.now = account(
          pending: StreetRequest.disable(
            at: world.server.subtract(const Duration(hours: 2)),
          ),
        );
        for (final theme in [
          CntTheme.light(),
          CntTheme.dark(),
          CntTheme.dark(highContrast: true),
        ]) {
          await show(tester, world, theme: theme, scale: scale);
          expect(tester.takeException(), isNull);
          await tester.ensureVisible(find.text(signOut));
          await tester.pumpAndSettle();
          expect(
            tester.getRect(find.text(signOut)).bottom,
            lessThanOrEqualTo(size.height),
          );
          expect(
            tester.getSize(find.widgetWithText(TextButton, signOut)).width,
            lessThanOrEqualTo(440),
          );
        }
      });
    }
  }
}

List<String> _labels(WidgetTester tester) {
  final labels = <String>[];
  void visit(SemanticsNode node) {
    labels.addAll([node.label, node.value, node.hint]);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return labels;
}
