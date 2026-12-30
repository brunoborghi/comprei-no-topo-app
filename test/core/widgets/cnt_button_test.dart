import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    Widget child, {
    bool compact = false,
    double scale = 1,
    TargetPlatform platform = TargetPlatform.windows,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: CntTheme.withDensity(
        CntTheme.dark(),
        compact: compact,
      ).copyWith(platform: platform),
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(1200, 800),
          textScaler: TextScaler.linear(scale),
        ),
        child: Scaffold(body: Center(child: child)),
      ),
    ),
  );

  /// O desenho do botão, sem a margem invisível.
  double drawn(WidgetTester tester, Type type) => tester
      .getSize(
        find.descendant(of: find.byType(type), matching: find.byType(Material)),
      )
      .height;

  testWidgets('Alturas por tamanho e densidade, com alvo de 44', (
    tester,
  ) async {
    for (final compact in [false, true]) {
      for (final (size, button, icon) in [
        // A linha do texto com 8 acima e abaixo.
        (CntControlSize.sm, 34.0, 32.0),
        (CntControlSize.md, compact ? 36.0 : 40.0, compact ? 36.0 : 40.0),
        (CntControlSize.lg, 48.0, 44.0),
      ]) {
        var taps = 0;
        for (final kind in CntButtonKind.values) {
          await show(
            tester,
            CntButton(
              label: 'Salvar',
              kind: kind,
              size: size,
              onPressed: () => taps++,
            ),
            compact: compact,
          );
          await tester.pumpAndSettle();
          expect(drawn(tester, CntButton), button, reason: '$kind $size');
        }
        final target = tester.getRect(find.byType(CntButton));
        expect(target.height, size == CntControlSize.lg ? 48 : 44);
        await tester.tapAt(target.topCenter + const Offset(0, 1));
        expect(taps, 1);

        await show(
          tester,
          CntIconButton(
            icon: LucideIcons.star,
            tooltip: 'Favoritar',
            size: size,
            onPressed: () => taps++,
          ),
          compact: compact,
        );
        await tester.pumpAndSettle();
        expect(drawn(tester, CntIconButton), icon);
        final square = tester.getRect(find.byType(CntIconButton));
        expect(square.size, const Size(44, 44));
        await tester.tapAt(square.topLeft + const Offset(1, 1));
        expect(taps, 2);
      }
    }
  });

  testWidgets('A espera mantém a largura, anuncia e não aceita toque', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    Widget button({required bool loading}) => CntButton(
      label: 'Salvar',
      icon: LucideIcons.check,
      loading: loading,
      loadingLabel: 'Salvando alterações…',
      onPressed: () => taps++,
    );
    await show(tester, button(loading: false));
    final width = tester.getSize(find.byType(CntButton)).width;
    expect(find.bySemanticsLabel('Salvar'), findsOneWidget);
    await show(tester, button(loading: true));
    expect(tester.getSize(find.byType(CntButton)).width, width);
    expect(find.byType(CntSpinner), findsOneWidget);
    expect(
      tester.getSemantics(find.text('Salvando alterações…')),
      isSemantics(label: 'Salvando alterações…', isLiveRegion: true),
    );
    await tester.tap(find.byType(CntButton), warnIfMissed: false);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(taps, 0);
    handle.dispose();
  });

  testWidgets('Foco por teclado aciona e desabilitado sai da ordem', (
    tester,
  ) async {
    final events = <String>[];
    await show(
      tester,
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CntButton(label: 'Parado', onPressed: null),
          CntButton.ghost(label: 'Ver', onPressed: () => events.add('ver')),
          CntIconButton(
            icon: LucideIcons.x,
            tooltip: 'Fechar',
            onPressed: () => events.add('fechar'),
          ),
        ],
      ),
    );
    for (var i = 0; i < 2; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
    }
    expect(events, ['ver', 'fechar']);
  });

  testWidgets('Texto a 200% quebra sem cortar', (tester) async {
    await show(
      tester,
      const SizedBox(
        width: 200,
        child: CntButton(
          label: 'Registrar movimentação',
          icon: LucideIcons.plus,
          loadingLabel: 'Registrando…',
          onPressed: _noop,
        ),
      ),
      scale: 2,
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(CntButton)).height, greaterThan(60));
  });

  testWidgets('A tecla segue o sistema e o arco para no movimento reduzido', (
    tester,
  ) async {
    await show(
      tester,
      const CntKbd.command('K'),
      platform: TargetPlatform.macOS,
    );
    expect(find.text('⌘K'), findsOneWidget);
    await show(tester, const CntKbd.command('K'));
    await tester.pumpAndSettle();
    expect(find.text('Ctrl K'), findsOneWidget);
    expect(tester.getSize(find.byType(CntKbd)).height, 20);

    await show(tester, const CntSpinner());
    expect(tester.hasRunningAnimations, isTrue);
    await show(
      tester,
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: CntSpinner(),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });
}

void _noop() {
  testWidgets('Fora da espera, o arco escondido não pede quadros', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: CntButton(
          label: 'Cotações',
          loadingLabel: 'Atualizando…',
          onPressed: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
