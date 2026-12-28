import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final width in [320.0, 390.0]) {
    testWidgets('Navegação a 200% em $width mantém os cinco destinos', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      int? selected;
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.light(),
          home: Scaffold(
            bottomNavigationBar: CntMobileBottomBar(
              activeDestination: AppDestination.visaoGeral,
              triggeredAlertsCount: 0,
              onSelectDestination: (i) => selected = i,
              onOpenMoreSheet: () {},
            ),
          ),
        ),
      );
      expect(
        tester.getTopLeft(find.text('Mais')).dy,
        greaterThan(tester.getTopLeft(find.text('Proventos')).dy),
      );
      for (final tab in AppDestination.mobilePrimary) {
        final label = find.text(tab.mobileLabel);
        expect(
          tester.widget<Text>(label).overflow,
          isNot(TextOverflow.ellipsis),
        );
        await tester.tap(label);
        expect(selected, tab.index);
      }
      expect(tester.takeException(), isNull);
    });
  }
  group('Onda A — Fundação Mobile (CntSectionCard, Tipografia e SafeArea)', () {
    testWidgets(
      'CntSectionCard empilha título acima de action larga em 360x800 sem colapsar verticalmente',
      (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            theme: CntTheme.light(),
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: CntSectionCard(
                  title: 'Rebalanceamento por Nota — Diagrama do Cerrado',
                  subtitle:
                      'Atribua notas de convicção de 1 a 10 para cada ativo.',
                  action: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton(
                        onPressed: () {},
                        child: const Text('Usar notas do Checklist'),
                      ),
                      OutlinedButton(
                        onPressed: () {},
                        child: const Text('Resetar'),
                      ),
                      FilledButton(
                        onPressed: () {},
                        child: const Text('Salvar notas'),
                      ),
                    ],
                  ),
                  child: const Text('Conteúdo'),
                ),
              ),
            ),
          ),
        );

        final titleFinder = find.text(
          'Rebalanceamento por Nota — Diagrama do Cerrado',
        );
        final saveFinder = find.text('Salvar notas');
        expect(titleFinder, findsOneWidget);
        expect(saveFinder, findsOneWidget);

        final titleRect = tester.getRect(titleFinder);
        final saveRect = tester.getRect(saveFinder);

        // Título ocupa largura confortável (não colapsa em 1 letra por linha)
        expect(titleRect.width, greaterThan(220));
        expect(titleRect.height, lessThan(85));
        // Action fica empilhada abaixo do título
        expect(saveRect.top, greaterThan(titleRect.bottom));
      },
    );

    testWidgets(
      'CntTextStyles aplica escala tipográfica mobile (< 768px) e desktop (>= 768px)',
      (tester) async {
        late CntTextStyles mobileTexts;
        late CntTextStyles desktopTexts;

        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            theme: CntTheme.dark(),
            home: Builder(
              builder: (context) {
                mobileTexts = context.cntText;
                return const SizedBox.shrink();
              },
            ),
          ),
        );

        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1.0;
        await tester.pumpWidget(
          MaterialApp(
            theme: CntTheme.dark(),
            home: Builder(
              builder: (context) {
                desktopTexts = context.cntText;
                return const SizedBox.shrink();
              },
            ),
          ),
        );

        expect(mobileTexts.body.fontSize, greaterThanOrEqualTo(14.5));
        expect(mobileTexts.label.fontSize, greaterThanOrEqualTo(13));
        expect(mobileTexts.caption.fontSize, greaterThanOrEqualTo(12));
        expect(desktopTexts.label.fontSize, greaterThanOrEqualTo(13));
      },
    );

    testWidgets(
      'CntMobileBottomBar e CntBottomSheetContainer respeitam inset inferior de 48dp do Android',
      (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            theme: CntTheme.dark(),
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(360, 800),
                padding: EdgeInsets.only(bottom: 48),
                viewPadding: EdgeInsets.only(bottom: 48),
              ),
              child: Scaffold(
                body: const Center(child: Text('Conteúdo')),
                bottomNavigationBar: CntMobileBottomBar(
                  activeDestination: AppDestination.visaoGeral,
                  triggeredAlertsCount: 0,
                  onSelectDestination: (_) {},
                  onOpenMoreSheet: () {},
                ),
              ),
            ),
          ),
        );

        final maisRect = tester.getRect(find.text('Mais'));
        // Aba "Mais" fica acima da barra do sistema (800 - 48 = 752)
        expect(maisRect.bottom, lessThanOrEqualTo(752));

        // Valida CntBottomSheetContainer com inset de 48dp
        await tester.pumpWidget(
          MaterialApp(
            theme: CntTheme.dark(),
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(360, 800),
                padding: EdgeInsets.only(bottom: 48),
                viewPadding: EdgeInsets.only(bottom: 48),
              ),
              child: const Scaffold(
                body: Align(
                  alignment: Alignment.bottomCenter,
                  child: CntBottomSheetContainer(
                    minBottomPadding: 16,
                    child: Text('Conta e preferências'),
                  ),
                ),
              ),
            ),
          ),
        );

        final itemRect = tester.getRect(find.text('Conta e preferências'));
        expect(itemRect.bottom, lessThanOrEqualTo(800 - 48 - 16));
      },
    );

    testWidgets(
      'CntSegmentedTabs suporta 4 opções longas sem overflow e expand: true em 390x844',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        var selectedStress = 'q20';
        var selectedFire = 'base';

        await tester.pumpWidget(
          MaterialApp(
            theme: CntTheme.dark(),
            home: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CntSegmentedTabs<String>(
                      selected: selectedStress,
                      onChanged: (v) => selectedStress = v,
                      items: const [
                        (id: 'q10', label: 'Queda -10%'),
                        (id: 'q20', label: 'Queda -20%'),
                        (id: 'c30', label: 'Crise -30%'),
                        (id: 's2', label: 'Selic +2 p.p.'),
                      ],
                    ),
                    const SizedBox(height: 16),
                    CntSegmentedTabs<String>(
                      selected: selectedFire,
                      onChanged: (v) => selectedFire = v,
                      expand: true,
                      items: const [
                        (id: 'cons', label: 'Conserv.'),
                        (id: 'base', label: 'Base'),
                        (id: 'otim', label: 'Otimista'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);

        final fireContainerRect = tester.getRect(
          find.byType(CntSegmentedTabs<String>).last,
        );
        final consRect = tester.getRect(find.text('Conserv.'));
        final otimRect = tester.getRect(find.text('Otimista'));
        // Com expand: true, o último item fica no terço direito da cápsula
        expect(otimRect.center.dx, greaterThan(fireContainerRect.center.dx));
        expect(consRect.center.dx, lessThan(fireContainerRect.center.dx));
      },
    );
  });
}
