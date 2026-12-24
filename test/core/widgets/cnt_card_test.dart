import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets(
      'Contraste das variações sobre fundos coloridos · escuro=$dark',
      (tester) async {
        final theme = dark ? CntTheme.dark() : CntTheme.light();
        final c = theme.extension<CntColors>()!;
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: const Scaffold(
              body: Column(
                children: [
                  CntMetricChange(change: 2, child: Text('+2%')),
                  CntMetricChange(change: -3, child: Text('-3%')),
                  CntMetricChange(change: 0, child: Text('0%')),
                ],
              ),
            ),
          ),
        );
        for (final sample in ['+2%', '-3%', '0%']) {
          final label = find.text(sample);
          final ink = DefaultTextStyle.of(tester.element(label)).style.color!;
          final badge = tester.widget<DecoratedBox>(
            find.ancestor(of: label, matching: find.byType(DecoratedBox)).first,
          );
          final tint = (badge.decoration as BoxDecoration).color!;
          for (final surface in [
            for (final tone in CntCardTone.values)
              CntCardSurface.decoration(c, tone: tone).color!,
            CntCardSurface.decoration(c, selected: true).color!,
          ]) {
            final background = Color.alphaBlend(tint, surface);
            final fg = ink.computeLuminance() + .05;
            final bg = background.computeLuminance() + .05;
            expect(
              fg > bg ? fg / bg : bg / fg,
              greaterThanOrEqualTo(4.5),
              reason: '$sample em $surface',
            );
          }
        }
      },
    );
    testWidgets(
      'KPIs alinham valores com títulos de uma ou duas linhas · escuro=$dark',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            theme: dark ? CntTheme.dark() : CntTheme.light(),
            home: const Scaffold(
              body: Padding(
                padding: EdgeInsets.all(16),
                child: CntEqualHeightRow(
                  gap: 12,
                  children: [
                    CntKpiCard(
                      tone: CntCardTone.featured,
                      icon: LucideIcons.wallet,
                      label: 'Saldo',
                      value: Text('123,45'),
                      caption: Text('24 ativos'),
                    ),
                    CntKpiCard(
                      icon: LucideIcons.trendingUp,
                      label: 'Sobre\ncusto',
                      value: Text('+9,99%'),
                      caption: Text('Desde a origem da carteira'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        final first = find.text('123,45');
        expect(
          tester.getCenter(first).dy,
          closeTo(tester.getCenter(find.text('+9,99%')).dy, .75),
        );
        final figures = DefaultTextStyle.of(tester.element(first)).style;
        final caption = DefaultTextStyle.of(
          tester.element(find.text('24 ativos')),
        ).style;
        expect(figures.fontFeatures, CntTheme.tabular);
        expect(figures.fontSize, greaterThan(caption.fontSize!));
        final surfaces = find.byType(CntCardSurface);
        expect(tester.getSize(surfaces.first), tester.getSize(surfaces.last));
        expect(tester.takeException(), isNull);
      },
    );
  }
}
