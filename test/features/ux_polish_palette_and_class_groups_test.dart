import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/asset_class_summary_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

PortfolioAssetEntity _asset({
  required String id,
  required String ticker,
  required AssetClass assetClass,
  required double balanceBrl,
  required double investedBrl,
  double? dy12m,
}) {
  final now = DateTime(2026, 12, 19);
  return PortfolioAssetEntity(
    id: id,
    ownerId: 'u1',
    ticker: ticker,
    name: ticker,
    assetClass: assetClass,
    sector: 'Setor',
    currency: assetClass == AssetClass.stocksEua
        ? CurrencyCode.usd
        : CurrencyCode.brl,
    quantity: 10,
    avgPrice: investedBrl / 10,
    currentPrice: balanceBrl / 10,
    fxRate: 1.0,
    balanceBrl: balanceBrl,
    investedBrl: investedBrl,
    weightPct: 0,
    dy12m: dy12m,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  group('AssetClassSummaryService', () {
    const service = AssetClassSummaryService();

    test('returns empty list for empty portfolio', () {
      expect(service.groupByClass(const []), isEmpty);
    });

    test('groups assets by class sorted by total balance with exact metrics', () {
      final assets = [
        _asset(
          id: '1',
          ticker: 'ITUB4',
          assetClass: AssetClass.acoesBr,
          balanceBrl: 60000,
          investedBrl: 50000,
          dy12m: 6.0,
        ),
        _asset(
          id: '2',
          ticker: 'WEGE3',
          assetClass: AssetClass.acoesBr,
          balanceBrl: 40000,
          investedBrl: 30000,
          dy12m: 1.5,
        ),
        _asset(
          id: '3',
          ticker: 'HGLG11',
          assetClass: AssetClass.fiis,
          balanceBrl: 50000,
          investedBrl: 55000,
          dy12m: 9.0,
        ),
      ];

      final groups = service.groupByClass(assets, portfolioTotalBrl: 150000);
      expect(groups.length, 2);

      // Ações BR first (100k > 50k)
      final acoes = groups[0];
      expect(acoes.assetClass, AssetClass.acoesBr);
      expect(acoes.assetCount, 2);
      expect(acoes.totalBalanceBrl, closeTo(100000, 0.01));
      expect(acoes.totalInvestedBrl, closeTo(80000, 0.01));
      expect(acoes.profitBrl, closeTo(20000, 0.01));
      expect(acoes.profitPct, closeTo(25.0, 0.01));
      expect(acoes.portfolioWeightPct, closeTo(66.67, 0.05));
      expect(acoes.weightedDy12mPct, closeTo(4.2, 0.01));
      expect(acoes.assets.first.ticker, 'ITUB4');

      // FIIs second (50k)
      final fiis = groups[1];
      expect(fiis.assetClass, AssetClass.fiis);
      expect(fiis.assetCount, 1);
      expect(fiis.profitBrl, closeTo(-5000, 0.01));
      expect(fiis.portfolioWeightPct, closeTo(33.33, 0.05));
    });
  });

  group('Theme palette & loader color', () {
    test('CntColors provides distinct Dark and Light chart palettes', () {
      expect(
        CntColors.dark.assetClassColor('Ações BR'),
        isNot(equals(CntColors.light.assetClassColor('Ações BR'))),
      );
      expect(
        CntColors.dark.benchmarkColor('cdi'),
        isNot(equals(CntColors.light.benchmarkColor('cdi'))),
      );
    });

    test('ProgressIndicatorTheme uses brand violet in both Dark and Light', () {
      expect(
        CntTheme.dark().progressIndicatorTheme.color,
        CntColors.dark.primary,
      );
      expect(
        CntTheme.light().progressIndicatorTheme.color,
        CntColors.light.primary,
      );
    });
  });

  group('Design System Widgets', () {
    testWidgets('showCntRightDrawer updates outer surface when theme toggles', (
      tester,
    ) async {
      final modeNotifier = ValueNotifier<ThemeMode>(ThemeMode.dark);
      addTearDown(modeNotifier.dispose);

      await tester.pumpWidget(
        ValueListenableBuilder<ThemeMode>(
          valueListenable: modeNotifier,
          builder: (_, mode, _) => MaterialApp(
            theme: CntTheme.light(),
            darkTheme: CntTheme.dark(),
            themeMode: mode,
            home: Builder(
              builder: (ctx) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () {
                      showCntRightDrawer<void>(
                        context: ctx,
                        title: 'Teste Tema',
                        body: TextButton(
                          onPressed: () => modeNotifier.value = ThemeMode.light,
                          child: const Text('Trocar para Claro'),
                        ),
                      );
                    },
                    child: const Text('Abrir'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();

      Container findDrawerShell() => tester.widgetList<Container>(
            find.byType(Container),
          ).firstWhere((w) {
            final dec = w.decoration;
            return dec is BoxDecoration &&
                (dec.color == CntColors.dark.surface ||
                    dec.color == CntColors.light.surface);
          });

      expect(
        (findDrawerShell().decoration as BoxDecoration).color,
        CntColors.dark.surface,
      );

      await tester.tap(find.text('Trocar para Claro'));
      await tester.pumpAndSettle();

      expect(
        (findDrawerShell().decoration as BoxDecoration).color,
        CntColors.light.surface,
      );
    });

    testWidgets('CntSlider renders slim track without tick marks', (
      tester,
    ) async {
      double current = 5.0;
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.dark(),
          home: Scaffold(
            body: Center(
              child: StatefulBuilder(
                builder: (ctx, setState) => CntSlider(
                  value: current,
                  min: 0,
                  max: 10,
                  divisions: 10,
                  onChanged: (v) => setState(() => current = v),
                ),
              ),
            ),
          ),
        ),
      );

      final sliderTheme = tester.widget<SliderTheme>(find.byType(SliderTheme));
      expect(sliderTheme.data.trackHeight, 2);
      expect(sliderTheme.data.trackShape, isA<RectangularSliderTrackShape>());
      final thumb = sliderTheme.data.thumbShape! as RoundSliderThumbShape;
      expect(thumb.enabledThumbRadius, 6);
      expect(thumb.elevation, 0);
      expect(
        tester.getSize(find.byType(Slider)).height,
        greaterThanOrEqualTo(44),
      );
      await tester.tapAt(
        tester.getCenter(find.byType(Slider)) + const Offset(160, 0),
      );
      await tester.pumpAndSettle();
      expect(current, greaterThan(5));
      expect(sliderTheme.data.tickMarkShape, SliderTickMarkShape.noTickMark);
    });

    testWidgets(
      'CntEqualHeightRow stretches shorter sibling card to tallest height',
      (tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        const shortKey = ValueKey<String>('short_card');
        const tallKey = ValueKey<String>('tall_card');

        await tester.pumpWidget(
          MaterialApp(
            theme: CntTheme.light(),
            home: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(24),
                child: CntEqualHeightRow(
                  children: [
                    LayoutBuilder(
                      builder: (_, _) =>
                          const SizedBox(key: shortKey, height: 90),
                    ),
                    const SizedBox(key: tallKey, height: 220),
                  ],
                ),
              ),
            ),
          ),
        );

        final shortSize = tester.getSize(find.byKey(shortKey));
        final tallSize = tester.getSize(find.byKey(tallKey));
        expect(shortSize.height, equals(220));
        expect(tallSize.height, equals(220));
      },
    );
  });
}
