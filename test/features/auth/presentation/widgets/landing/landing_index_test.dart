import 'package:comprei_no_topo_app/core/copy/cnt_landing.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/models/landing_content.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_feature_panel.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_index.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final class _Showcase implements LandingShowcase {
  final asked = <(LandingFeature, bool)>[];

  @override
  Widget? miniature(
    BuildContext context,
    LandingFeature feature, {
    required bool large,
  }) {
    asked.add((feature, large));
    return feature == LandingFeature.mercado ? const Text('miniatura') : null;
  }
}

void main() {
  const desktop = Size(1440, 900), phone = Size(390, 844);

  Future<void> open(
    WidgetTester tester,
    Size size, {
    LandingShowcase showcase = const LandingShowcase.empty(),
    VoidCallback? onSignIn,
    bool busy = false,
    double scale = 1,
    ThemeData? theme,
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
            disableAnimations: true,
            textScaler: TextScaler.linear(scale),
          ),
          child: app!,
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            child: LandingIndex(
              showcase: showcase,
              busy: busy,
              onSignIn: onSignIn ?? () {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Finder item(LandingFeature feature) => find.byWidgetPredicate(
    (w) => w is LandingIndexItem && w.feature == feature,
  );
  final panel = find.byType(LandingFeatureDetail);

  test('os grupos seguem a navegação, sem a Administração', () {
    expect(LandingIndex.groups.map((g) => g.$1), [
      AppNavGroup.carteira.label,
      AppNavGroup.mercadoENoticias.label,
      AppNavGroup.planejamento.label,
      CntLanding.everywhere,
    ]);
    expect(
      LandingIndex.groups.expand((g) => g.$2).toList(),
      LandingFeature.values,
    );
  });

  test('cada área tem um parágrafo e três itens, sem promessa', () {
    final promise = RegExp(
      r'garantid|lucro|%|por cento|\d+,\d',
      caseSensitive: false,
    );
    final texts = <String>[
      CntLandingGuide.title,
      CntLandingGuide.support,
      CntLandingGuide.footer,
      for (final feature in LandingFeature.values) ...[
        LandingFeatureDetail.copyOf(feature).body,
        ...LandingFeatureDetail.copyOf(feature).points,
        feature.subtitle,
      ],
    ];
    for (final text in texts) {
      expect(text.trim(), isNotEmpty);
      expect(text, isNot(matches(promise)));
    }
    for (final feature in LandingFeature.values) {
      expect(
        LandingFeatureDetail.copyOf(feature).points,
        hasLength(3),
        reason: feature.id,
      );
    }
    expect(
      LandingFeature.values.map(LandingFeatureDetail.copyOf).toSet(),
      hasLength(16),
    );
  });

  for (final size in [
    desktop,
    const Size(1024, 768),
    const Size(768, 1024),
    phone,
    const Size(360, 640),
  ]) {
    testWidgets('os 16 itens abrem o detalhe em $size', (tester) async {
      await open(tester, size);
      for (final feature in LandingFeature.values) {
        final destination = feature.destination;
        for (final text in [
          destination?.label ?? feature.label,
          destination?.subtitle ?? feature.subtitle,
        ]) {
          expect(
            find.descendant(of: item(feature), matching: find.text(text)),
            findsOneWidget,
          );
        }
        await tester.ensureVisible(item(feature));
        await tester.pump();
        await tester.tap(item(feature));
        await tester.pumpAndSettle();
        final copy = LandingFeatureDetail.copyOf(feature);
        for (final text in [feature.group, copy.body, ...copy.points]) {
          expect(
            find.descendant(of: panel, matching: find.text(text)),
            findsOneWidget,
          );
        }
        // O nome e a descrição estão no item e no cabeçalho do painel.
        expect(find.text(feature.label), findsNWidgets(2));
        expect(find.text(feature.subtitle), findsNWidgets(2));
        expect(
          find.byKey(const ValueKey('cnt-detail-drawer')),
          size.width < 768 ? findsNothing : findsOneWidget,
        );
        expect(tester.takeException(), isNull, reason: feature.id);
        await tester.tap(find.byTooltip('Fechar painel'));
        await tester.pumpAndSettle();
        expect(panel, findsNothing);
      }
    });
  }

  testWidgets('pelo teclado, fechar devolve o foco ao item', (tester) async {
    await open(tester, desktop);
    // A ordem do foco é a do índice.
    for (final feature in LandingFeature.values) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus!.debugLabel, feature.id);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(panel, findsOneWidget);
      expect(FocusManager.instance.primaryFocus!.debugLabel, isNot(feature.id));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(panel, findsNothing);
      expect(FocusManager.instance.primaryFocus!.debugLabel, feature.id);
    }
  });

  testWidgets('pelo toque, fechar também devolve o foco', (tester) async {
    await open(tester, phone);
    await tester.tap(item(LandingFeature.bussola));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Fechar painel'));
    await tester.pumpAndSettle();
    expect(
      FocusManager.instance.primaryFocus!.debugLabel,
      LandingFeature.bussola.id,
    );
  });

  testWidgets('o painel pede a miniatura grande, e sem ela fica só o texto', (
    tester,
  ) async {
    final showcase = _Showcase();
    await open(tester, desktop, showcase: showcase);
    expect(showcase.asked, isEmpty);
    await tester.tap(item(LandingFeature.mercado));
    await tester.pumpAndSettle();
    expect(showcase.asked.toSet(), {(LandingFeature.mercado, true)});
    expect(find.text('miniatura'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await tester.tap(item(LandingFeature.bussola));
    await tester.pumpAndSettle();
    expect(panel, findsOneWidget);
    expect(find.text('miniatura'), findsNothing);
  });

  testWidgets('o rodapé inicia o acesso, e ocupado não repete', (tester) async {
    var calls = 0;
    await open(tester, desktop, onSignIn: () => calls++);
    final google = find.byType(CntButton);
    await tester.ensureVisible(google);
    await tester.tap(google);
    expect(find.text(CntLandingGuide.footer), findsOneWidget);
    expect(calls, 1);
    await open(tester, desktop, onSignIn: () => calls++, busy: true);
    await tester.tap(google, warnIfMissed: false);
    expect(calls, 1);
  });

  testWidgets('no tema claro o índice é grafite e o painel segue o tema', (
    tester,
  ) async {
    await open(tester, desktop, theme: CntTheme.light());
    Color? ink(Finder text) =>
        tester.renderObject<RenderParagraph>(text).text.style?.color;
    expect(ink(find.text(CntLandingGuide.title)), CntColors.dark.textPrimary);
    await tester.tap(item(LandingFeature.fire));
    await tester.pumpAndSettle();
    expect(
      ink(find.text(CntLandingGuide.fire.points.first)),
      CntColors.light.textSecondary,
    );
  });

  testWidgets('o leitor de tela ouve o nome e a descrição como botão', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await open(tester, desktop);
    expect(
      tester.getSemantics(item(LandingFeature.ir)),
      isSemantics(
        isButton: true,
        hasTapAction: true,
        label: '${AppDestination.ir.label}\n${AppDestination.ir.subtitle}',
      ),
    );
    semantics.dispose();
  });

  testWidgets('com texto a 200% nada estoura', (tester) async {
    for (final size in [desktop, const Size(768, 1024), const Size(360, 640)]) {
      await open(tester, size, scale: 2);
      expect(tester.takeException(), isNull, reason: '$size');
      await tester.ensureVisible(item(LandingFeature.explorar));
      await tester.pump();
      await tester.tap(item(LandingFeature.explorar));
      await tester.pumpAndSettle();
      expect(panel, findsOneWidget);
      expect(tester.takeException(), isNull, reason: '$size');
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
}
