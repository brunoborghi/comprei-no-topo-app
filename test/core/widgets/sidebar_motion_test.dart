import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// P-26: ao recolher e ao abrir, nada na barra lateral pula de lugar.
void main() {
  const frame = Duration(milliseconds: 8);

  Future<void> show(
    WidgetTester tester, {
    required bool collapsed,
    bool still = false,
    bool tablet = false,
    double scale = 1,
    int alerts = 2,
  }) async {
    tester.view
      ..physicalSize = const Size(1440, 1100)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: MediaQuery(
          data: MediaQueryData(
            size: const Size(1440, 1100),
            disableAnimations: still,
            textScaler: TextScaler.linear(scale),
          ),
          child: Align(
            alignment: Alignment.topLeft,
            child: CntDesktopSidebar(
              activeDestination: AppDestination.proventos,
              showRailOnly: collapsed,
              isTablet: tablet,
              profileName: 'Marina Exemplo',
              profileInitials: 'ME',
              isAccountConnected: true,
              isAdmin: true,
              triggeredAlertsCount: alerts,
              onToggleCollapsed: () {},
              onSelectDestination: (_) {},
            ),
          ),
        ),
      ),
    );
  }

  double width(WidgetTester tester) =>
      tester.getSize(find.byType(CntDesktopSidebar)).width;

  /// O meio de cada ícone do menu, da marca, do retrato e do botão.
  Map<String, Offset> places(WidgetTester tester) => {
    for (final item in AppDestination.values)
      if (find.byIcon(item.icon).evaluate().length == 1)
        item.label: tester.getCenter(find.byIcon(item.icon)),
    'marca': tester.getCenter(find.byType(CntBrandMark)),
    'retrato': tester.getCenter(find.text('ME')),
    'botão': tester.getCenter(find.byType(CntIconButton)),
  };

  for (final (name, scale) in [('', 1.0), (', texto a 130%', 1.3)]) {
    for (final closing in [true, false]) {
      testWidgets('${closing ? 'Recolher' : 'Abrir'} não faz nada pular$name', (
        tester,
      ) async {
        await show(tester, collapsed: !closing, scale: scale);
        final from = places(tester);
        expect(from.length, greaterThan(10));
        await show(tester, collapsed: closing, scale: scale);
        var before = from, edge = width(tester), frames = 0;
        while (tester.hasRunningAnimations) {
          await tester.pump(frame);
          final now = places(tester), next = width(tester);
          // Nada anda mais que a borda da barra no mesmo quadro: ela percorre
          // 176 px, mais que qualquer ícone, e dá a velocidade da animação. O
          // botão segue a borda e ainda desce, daí a folga de um décimo. O pixel
          // cobre os quadros em que ela quase para.
          final limit = (next - edge).abs() * 1.1 + 1;
          expect(now.keys, before.keys);
          for (final MapEntry(:key, :value) in now.entries) {
            expect(
              (value - before[key]!).distance,
              lessThan(limit),
              reason: '$key, de ${edge.round()} para ${next.round()} px',
            );
          }
          before = now;
          edge = next;
          frames++;
        }
        expect(frames, greaterThan(20));
        expect(edge, closing ? CntSize.sidebarRail : CntSize.sidebar);

        // Os ícones do menu não passam do lugar de chegada nem o antecipam.
        for (final item in AppDestination.values) {
          final start = from[item.label], end = before[item.label];
          if (start == null || end == null) continue;
          expect((start.dx - end.dx).abs(), lessThan(CntSpace.x2));
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('Os ícones não saem da margem esquerda no caminho', (
    tester,
  ) async {
    await show(tester, collapsed: false);
    final open = places(tester);
    await show(tester, collapsed: true);
    final path = <Map<String, Offset>>[];
    while (tester.hasRunningAnimations) {
      await tester.pump(frame);
      path.add(places(tester));
    }
    for (final item in AppDestination.values) {
      final start = open[item.label];
      if (start == null) continue;
      final end = path.last[item.label]!;
      for (final at in path) {
        final dx = at[item.label]!.dx;
        expect(dx, greaterThanOrEqualTo(math.min(start.dx, end.dx) - .01));
        expect(dx, lessThanOrEqualTo(math.max(start.dx, end.dx) + .01));
      }
    }
  });

  testWidgets('Recolhida, a coluna de ícones fica no meio da barra', (
    tester,
  ) async {
    for (final tablet in [false, true]) {
      await show(tester, collapsed: true, still: true, tablet: tablet);
      const middle = CntSize.sidebarRail / 2;
      expect(
        tester.getCenter(find.byIcon(AppDestination.proventos.icon)).dx,
        middle,
      );
      expect(tester.getCenter(find.byType(CntBrandMark)).dx, middle);
      expect(tester.getCenter(find.text('ME')).dx, closeTo(middle, .5));
      expect(
        find.byIcon(LucideIcons.panelLeftOpen),
        tablet ? findsNothing : findsOneWidget,
      );
    }
  });

  testWidgets('Com movimento reduzido, a troca é imediata', (tester) async {
    await show(tester, collapsed: false, still: true);
    final open = places(tester);
    await show(tester, collapsed: true, still: true);
    await tester.pump();
    expect(width(tester), CntSize.sidebarRail);
    expect(tester.hasRunningAnimations, isFalse);
    await show(tester, collapsed: false, still: true);
    await tester.pump();
    expect(width(tester), CntSize.sidebar);
    expect(places(tester), open);
  });
}
