import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final dark in [false, true]) {
    for (final high in [false, true]) {
      testWidgets(
        'Hierarquia, contraste e foco · escuro=$dark alto contraste=$high',
        (tester) async {
          final base = dark
              ? CntTheme.dark(highContrast: high)
              : CntTheme.light(highContrast: high);
          final c = base.extension<CntColors>()!;
          for (final compact in [false, true]) {
            final theme = CntTheme.withDensity(base, compact: compact);
            await tester.pumpWidget(
              MaterialApp(theme: theme, home: const Scaffold()),
            );
            await tester.pumpAndSettle();
            final context = tester.element(find.byType(Scaffold));
            final primary = theme.filledButtonTheme.style!;
            final secondary = theme.outlinedButtonTheme.style!;
            final danger = CntActionStyles.of(context, CntActionKind.danger);
            expect(primary.backgroundColor!.resolve({}), c.primaryButtonBg);
            expect(secondary.backgroundColor!.resolve({}), Colors.transparent);
            expect(secondary.side!.resolve({})!.color, c.borderControl);
            expect(secondary.side!.resolve({})!.width, 1);
            expect(danger.backgroundColor!.resolve({}), c.dangerButtonBg);
            expect(
              danger.backgroundColor!.resolve({
                WidgetState.hovered,
                WidgetState.pressed,
              }),
              c.dangerButtonPressed,
            );
            expect(
              primary.backgroundColor!.resolve({WidgetState.hovered}),
              c.primaryButtonHover,
            );
            expect(
              primary.backgroundColor!.resolve({WidgetState.pressed}),
              c.primaryButtonPressed,
            );

            for (final style in [
              primary,
              secondary,
              theme.textButtonTheme.style!,
              theme.iconButtonTheme.style!,
              danger,
              CntActionStyles.of(context, CntActionKind.quiet),
            ]) {
              // Os 4 px a mais são repostos pela densidade do Material.
              expect(
                style.minimumSize!.resolve({})!.height,
                (compact ? 36 : 40) + 4,
              );
              expect(style.tapTargetSize, MaterialTapTargetSize.padded);
              final rest = style.shape!.resolve({})! as CntFocusBorder;
              final focused =
                  style.shape!.resolve({WidgetState.focused})!
                      as CntFocusBorder;
              expect(rest.ring, isNull);
              expect(focused.ring, c.focus);
              expect(
                style.side!.resolve({WidgetState.focused}),
                style.side!.resolve({}),
                reason: 'O foco não muda a borda do controle',
              );
              final overlay = style.overlayColor!;
              if (style != primary && style != danger) {
                expect(overlay.resolve({WidgetState.pressed}), c.pressed);
                expect(overlay.resolve({WidgetState.hovered}), c.hover);
              }
              expect(
                overlay.resolve({WidgetState.disabled, WidgetState.hovered}),
                Colors.transparent,
              );
              for (final states in [
                <WidgetState>{},
                {WidgetState.pressed},
                {WidgetState.hovered},
              ]) {
                final bg =
                    Color.alphaBlend(
                      overlay.resolve(states)!,
                      Color.alphaBlend(
                        style.backgroundColor!.resolve(states)!,
                        c.card,
                      ),
                    ).computeLuminance() +
                    .05;
                final fg =
                    style.foregroundColor!.resolve(states)!.computeLuminance() +
                    .05;
                expect(
                  fg > bg ? fg / bg : bg / fg,
                  greaterThanOrEqualTo(4.5),
                  reason: '$states, compact=$compact',
                );
              }
            }
          }
        },
      );
    }
  }

  testWidgets(
    'Confirmação rola e separa cancelamento de exclusão com texto ampliado',
    (tester) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final answers = <bool?>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.dark(),
          builder: (context, child) => MediaQuery.withClampedTextScaling(
            minScaleFactor: 2,
            maxScaleFactor: 2,
            child: child!,
          ),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  answers.add(
                    await showDialog<bool>(
                      context: context,
                      builder: (ctx) => CntActionDialog(
                        title: 'Excluir alerta de ALFA3?',
                        content: const Text(
                          'Você deixará de acompanhar esta condição de preço.',
                        ),
                        primary: FilledButton(
                          style: CntActionStyles.of(ctx, CntActionKind.danger),
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Excluir alerta'),
                        ),
                      ),
                    ),
                  );
                },
                child: const Text('Abrir'),
              ),
            ),
          ),
        ),
      );
      for (final action in ['Cancelar', 'Excluir alerta']) {
        await tester.tap(find.text('Abrir'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final button = find.text(action);
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(find.byType(CntActionDialog), findsNothing);
      }
      expect(answers, [false, true]);
    },
  );

  for (final (width, scale) in [(320.0, 2.0), (390.0, 1.0), (940.0, 1.0)]) {
    testWidgets('Ações adaptam-se a ${width}px, escala $scale', (tester) async {
      tester.view.physicalSize = Size(width, 1100);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final focus = FocusNode();
      addTearDown(focus.dispose);
      final events = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.light(),
          home: MediaQuery(
            data: MediaQueryData(
              size: Size(width, 1100),
              textScaler: TextScaler.linear(scale),
            ),
            child: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 24,
                  children: [
                    CntActionGroup(
                      primary: FilledButton(
                        onPressed: () => events.add('launch'),
                        child: const Text('Registrar movimentação'),
                      ),
                      secondary: [
                        OutlinedButton(
                          onPressed: () => events.add('export'),
                          child: const Text('Exportar'),
                        ),
                        const TextButton(
                          onPressed: null,
                          child: Text('Histórico'),
                        ),
                      ],
                    ),
                    CntActionBar(
                      leading: TextButton(
                        onPressed: () => events.add('clear'),
                        child: const Text('Limpar'),
                      ),
                      secondary: CntButton.quiet(
                        label: 'Cancelar',
                        onPressed: () => events.add('cancel'),
                      ),
                      primary: FilledButton(
                        focusNode: focus,
                        onPressed: () => events.add('save'),
                        child: const Text('Salvar'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final launch = find.widgetWithText(
        FilledButton,
        'Registrar movimentação',
      );
      final save = find.widgetWithText(FilledButton, 'Salvar');
      final export = find.byType(OutlinedButton);
      if (width < 500) {
        expect(tester.getSize(launch).width, width - 32);
        expect(
          tester.getBottomLeft(launch).dy,
          lessThan(tester.getTopLeft(export).dy),
        );
        expect(tester.getSize(save).width, width - 32);
        expect(
          tester.getBottomLeft(save).dy,
          lessThan(tester.getTopLeft(find.text('Cancelar')).dy),
        );
      } else {
        expect(tester.getCenter(launch).dy, tester.getCenter(export).dy);
        expect(tester.getTopRight(save).dx, width - 16);
        expect(
          tester.getCenter(save).dy,
          tester.getCenter(find.text('Cancelar')).dy,
        );
      }
      await tester.tap(launch);
      await tester.tap(export);
      await tester.tap(find.text('Histórico'));
      await tester.tap(find.text('Limpar'));
      await tester.tap(find.text('Cancelar'));
      focus.requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(events, ['launch', 'export', 'clear', 'cancel', 'save']);
      // No teclado, a principal vem primeiro e o cancelamento por último.
      events.clear();
      for (var i = 0; i < 2; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      }
      await tester.pumpAndSettle();
      expect(events, ['clear', 'cancel']);
    });
  }

  testWidgets('O link sem destino não responde e o externo se anuncia', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: Scaffold(
          body: Column(
            children: [
              const CntActionLink(label: 'Ver extrato', onTap: null),
              CntActionLink(
                label: 'Abrir na Receita',
                external: true,
                onTap: () => taps++,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ver extrato'));
    await tester.tap(find.text('Abrir na Receita'));
    expect(taps, 1);
    expect(
      find.bySemanticsLabel(RegExp('Abrir na Receita\nAbre em outra janela')),
      findsOneWidget,
    );
    handle.dispose();
  });
}
