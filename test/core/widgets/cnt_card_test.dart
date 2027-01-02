import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:comprei_no_topo_app/shared/showcase/showcase_portfolio.dart'
    show showcaseSummary;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/cnt_app.dart';

void main() {
  group('CntMetric', () {
    late PrivacyCubit privacy;
    setUp(() async => privacy = await testPrivacy());
    tearDown(() => privacy.close());

    testWidgets('O valor em dinheiro recebe o papel do tom', (tester) async {
      Future<double> size(CntMetric metric) async {
        await tester.pumpWidget(cntApp(metric, privacy: privacy));
        final span = tester
            .widget<RichText>(
              find.descendant(
                of: find.byType(CntAmount),
                matching: find.byType(RichText),
              ),
            )
            .text;
        double? size;
        span.visitChildren((child) {
          if (child is TextSpan && (child.text ?? '').contains('1.240')) {
            size = child.style!.fontSize;
          }
          return true;
        });
        return size!;
      }

      const value = CntAmount(1240);
      expect(await size(const CntMetric(label: 'a', value: value)), 26);
      expect(
        await size(
          const CntMetric(label: 'a', value: value, tone: CntCardTone.inset),
        ),
        20,
      );
      expect(await size(const CntMetric.hero(label: 'a', value: value)), 48);
    });

    testWidgets('Com destino, é um só botão com seta e hover', (tester) async {
      final semantics = tester.ensureSemantics();
      var taps = 0;
      for (final widget in [
        CntMetric(
          label: 'Renda',
          value: const CntAmount(1240),
          onTap: () => taps++,
        ),
        CntKpiCard(
          label: 'Renda',
          value: const CntAmount(1240),
          onTap: () => taps++,
        ),
      ]) {
        await tester.pumpWidget(cntApp(widget, privacy: privacy));
        expect(find.byIcon(LucideIcons.chevronRight), findsOneWidget);
        expect(
          tester.getSemantics(find.text('Renda')),
          isSemantics(
            label: 'Renda\nmil 240 reais',
            isButton: true,
            hasTapAction: true,
          ),
        );
        await tester.tap(find.text('Renda'));
      }
      expect(taps, 2);
      semantics.dispose();
    });

    testWidgets('Carregando, o rótulo já aparece', (tester) async {
      await tester.pumpWidget(
        cntApp(
          const CntMetric.hero(label: 'Patrimônio', value: null),
          privacy: privacy,
          still: true,
        ),
      );
      expect(find.text('Patrimônio'), findsOneWidget);
      expect(find.byType(CntAmount), findsNothing);
    });

    testWidgets('A faixa quebra em duas colunas e depois em uma', (
      tester,
    ) async {
      for (final (width, scale, rows) in [
        (700.0, 1.0, 1),
        (400.0, 1.0, 2),
        (300.0, 1.0, 4),
        (700.0, 2.0, 2),
        (500.0, 2.0, 4),
      ]) {
        await tester.pumpWidget(
          cntApp(
            CntStatStrip(
              children: [
                for (final label in ['A', 'B', 'C', 'D'])
                  CntMetric(label: label, value: const CntAmount(12345.67)),
              ],
            ),
            privacy: privacy,
            width: width,
            scale: scale,
          ),
        );
        final tops = {
          for (final label in ['A', 'B', 'C', 'D'])
            tester.getTopLeft(find.text(label)).dy,
        };
        expect(tops, hasLength(rows), reason: '$width · $scale');
        expect(tester.takeException(), isNull);
      }
    });
  });

  testWidgets('O card clicável é um botão e a seleção não muda o tamanho', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final privacy = await testPrivacy();
    addTearDown(privacy.close);
    for (final tone in CntCardTone.values) {
      var taps = 0;
      Future<void> show({required bool selected}) => tester.pumpWidget(
        cntApp(
          CntCardSurface(
            tone: tone,
            selected: selected,
            onTap: () => taps++,
            child: const Text('Tema'),
          ),
          privacy: privacy,
        ),
      );
      await show(selected: false);
      final card = tester.getRect(find.byType(CntCardSurface));
      final text = tester.getRect(find.text('Tema'));
      expect(
        tester.getSemantics(find.text('Tema')),
        isSemantics(label: 'Tema', isButton: true, hasTapAction: true),
      );
      await show(selected: true);
      expect(tester.getRect(find.byType(CntCardSurface)), card);
      expect(tester.getRect(find.text('Tema')), text);
      expect(
        tester.getSemantics(find.text('Tema')),
        isSemantics(isSelected: true),
      );
      await tester.tap(find.text('Tema'));
      expect(taps, 1);
    }
    semantics.dispose();
  });

  testWidgets('O atalho lê título, apoio e valor num só botão', (tester) async {
    final semantics = tester.ensureSemantics();
    final privacy = await testPrivacy();
    addTearDown(privacy.close);
    for (final flat in [false, true]) {
      await tester.pumpWidget(
        cntApp(
          CntLinkCard(
            icon: LucideIcons.wallet,
            title: 'Proventos',
            subtitle: 'Em junho',
            value: const Text('Três'),
            flat: flat,
            onTap: () {},
          ),
          privacy: privacy,
        ),
      );
      expect(
        tester.getSemantics(find.text('Proventos')),
        isSemantics(
          label: 'Proventos\nEm junho\nTrês',
          isButton: true,
          hasTapAction: true,
        ),
      );
    }
    semantics.dispose();
  });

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
                  CntDelta(2, variant: CntDeltaVariant.pill),
                  CntDelta(-3, variant: CntDeltaVariant.pill),
                  CntDelta(0, variant: CntDeltaVariant.pill),
                ],
              ),
            ),
          ),
        );
        for (final sample in [2, -3, 0]) {
          final label = find.descendant(
            of: find.byWidgetPredicate(
              (w) => w is CntDelta && w.percent == sample,
            ),
            matching: find.byType(Text),
          );
          final ink = tester.widget<Text>(label).textSpan!.style!.color!;
          final badge = tester.widget<DecoratedBox>(
            find.ancestor(of: label, matching: find.byType(DecoratedBox)).first,
          );
          final tint = (badge.decoration as BoxDecoration).color!;
          for (final surface in [
            for (final tone in CntCardTone.values)
              // O tom de contorno deixa ver o fundo da tela.
              Color.alphaBlend(
                CntCardSurface.decoration(c, tone: tone).color!,
                c.canvas,
              ),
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

    testWidgets(
      'Em alto contraste, valor e sinal têm contraste e máscara juntos · escuro=$dark',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = SharedDevicePreferences(
          await SharedPreferences.getInstance(),
        );
        final privacy = PrivacyCubit(prefs);
        addTearDown(privacy.close);
        final lens = LensCubit(prefs);
        addTearDown(lens.close);
        tester.view.physicalSize = const Size(320, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final theme = dark
            ? CntTheme.dark(highContrast: true)
            : CntTheme.light(highContrast: true);
        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: privacy),
              BlocProvider.value(value: lens),
            ],
            child: MaterialApp(
              theme: theme,
              home: const MediaQuery(
                data: MediaQueryData(
                  size: Size(320, 844),
                  textScaler: TextScaler.linear(2),
                ),
                child: Scaffold(
                  body: SingleChildScrollView(
                    child: ExecutiveKpiStrip(
                      summary: showcaseSummary,
                      assetCount: 18,
                      totalProfitabilityPct: 18.7,
                      monthlyReturn: -2.6,
                      monthLabel: '10/2026',
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        // At this text size the readings stack, below the balance.
        final metrics = find.byType(CntMetric);
        for (final (view, count) in [
          (CntLens.business, 5),
          (CntLens.price, 4),
        ]) {
          await lens.setLens(view);
          await tester.pump();
          expect(metrics, findsNWidgets(count));
          for (var i = 1; i < count; i++) {
            expect(
              tester.getTopLeft(metrics.at(i)).dy,
              greaterThanOrEqualTo(tester.getBottomLeft(metrics.at(i - 1)).dy),
            );
          }
        }
        final c = theme.extension<CntColors>()!;
        final featured = CntCardSurface.decoration(
          c,
          tone: CntCardTone.featured,
        );
        expect(featured.color, c.card);
        expect((featured.shape as OutlinedBorder).side.color, c.primary);
        expect(find.textContaining('−2,60%'), findsOneWidget);
        await privacy.setMasked(true);
        await tester.pump();
        expect(find.textContaining('−2,60%'), findsOneWidget);
        expect(
          find.textContaining('428.750', findRichText: true),
          findsNothing,
        );
        expect(find.byIcon(LucideIcons.trendingUp), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
