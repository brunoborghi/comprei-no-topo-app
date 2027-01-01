import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/mirror_reading.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/purchase_preview.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/thesis.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/findings_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/mirror_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/questions_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/thesis_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/thesis_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/pages/compass_page.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/purchase_preview_panel.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/thesis_block.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_scope.dart';
import 'package:comprei_no_topo_app/widgetbook/insights_fixture.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  Future<void> show(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(1440, 3000),
    bool masked = false,
    ValueChanged<CntPathTarget>? onOpen,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final privacy = await testPrivacy();
    addTearDown(privacy.close);
    await privacy.setMasked(masked);
    await tester.pumpWidget(
      BlocProvider.value(
        value: privacy,
        child: MaterialApp(
          theme: CntTheme.dark(),
          home: CntPathOpener(
            onOpen: onOpen ?? (_) {},
            child: Scaffold(body: child),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
  }

  test('a aba vai no endereço e volta dele', () {
    expect(
      [for (final tab in InsightTab.values) tab.id],
      ['achados', 'carta', 'perguntas', 'espelho', 'e-se'],
    );
    for (final tab in InsightTab.values) {
      final uri = Uri.parse(tab.path);
      expect(uri.path, AppDestination.bussola.path);
      expect(InsightTab.parse(uri.queryParameters['tab']), tab);
    }
    expect(InsightTab.parse(null), isNull);
    expect(InsightTab.parse('outra'), isNull);
  });

  for (final tab in InsightTab.values) {
    testWidgets('sem fonte, ${tab.label} diz que não está disponível', (
      tester,
    ) async {
      await show(tester, CompassPage(tab: tab, onTabChanged: (_) {}));
      expect(find.text(CompassPage.unavailable), findsOneWidget);
      // Nenhum esqueleto fica girando.
      expect(tester.hasRunningAnimations, isFalse);
    });
  }

  testWidgets('tocar numa aba avisa quem guarda o endereço', (tester) async {
    InsightTab? asked;
    await show(
      tester,
      CompassPage(tab: InsightTab.achados, onTabChanged: (tab) => asked = tab),
    );
    await tester.tap(find.text('Espelho'));
    expect(asked, InsightTab.espelho);
  });

  testWidgets('achados novos à vista avisam uma vez', (tester) async {
    var shown = 0;
    final state = InsightTabReady(catalogFindings);
    Widget page() => CompassPage(
      tab: InsightTab.achados,
      onTabChanged: (_) {},
      sources: InsightSources(
        findings: (_) => state,
        onFindingsShown: (_) => shown++,
      ),
    );
    await show(tester, page());
    await show(tester, page());
    expect(shown, 1);
  });

  testWidgets('o achado leva à tela que o explica', (tester) async {
    CntPathTarget? opened;
    await show(
      tester,
      const CatalogCompassPage(InsightTab.achados),
      onOpen: (target) => opened = target,
    );
    await tester.tap(find.text('Ver PETR4'));
    expect(opened, CntPathTarget.asset('PETR4'));
  });

  testWidgets('uma carta do arquivo abre e volta', (tester) async {
    await show(tester, const CatalogCompassPage(InsightTab.carta));
    expect(find.text('Carta desta semana'), findsOneWidget);
    await tester.tap(find.text('Semana de 21/12/2026'));
    await tester.pumpAndSettle();
    expect(find.text('Carta desta semana'), findsNothing);
    await tester.tap(find.text('Voltar para esta semana'));
    await tester.pumpAndSettle();
    expect(find.text('Carta desta semana'), findsOneWidget);
  });

  testWidgets('a carta não tem um segundo botão cheio', (tester) async {
    await show(
      tester,
      CatalogCompassPage(InsightTab.carta, letter: catalogLetterNotWritten),
    );
    final write = tester.widget<CntButton>(
      find.widgetWithText(CntButton, 'Escrever agora'),
    );
    expect(write.kind, isNot(CntButtonKind.primary));
  });

  testWidgets('a pergunta tocada abre a resposta; sem dado, não abre', (
    tester,
  ) async {
    await show(
      tester,
      CatalogCompassPage(
        InsightTab.perguntas,
        questions: catalogQuestionsShort,
      ),
    );
    final goals = QuestionsCopy.text(QuestionId.goalGap);
    await tester.tap(find.text(goals), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text(goals), findsOneWidget);
    expect(find.text('Sem meta definida por classe'), findsOneWidget);
    final drop = QuestionsCopy.text(QuestionId.marketDrop);
    await tester.tap(find.text(drop));
    await tester.pumpAndSettle();
    expect(find.text(drop), findsNWidgets(2));
  });

  testWidgets('a máscara cobre os reais e deixa os percentuais', (
    tester,
  ) async {
    await show(tester, const CatalogCompassPage(InsightTab.eSe), masked: true);
    expect(find.text('−3,2%'), findsOneWidget);
    expect(find.textContaining('120.300'), findsNothing);
    final handle = tester.ensureSemantics();
    expect(find.bySemanticsLabel(RegExp(r'120[.,]3')), findsNothing);
    handle.dispose();

    await show(
      tester,
      const PurchasePreviewPanel(
        PurchasePreview(
          ticker: 'PETR4',
          assetWeightPct: (before: 22, after: 26.3),
          averagePriceBrl: (before: 31.4, after: 33.12),
          magicNumberPct: (before: 12, after: 15),
        ),
      ),
      masked: true,
    );
    expect(find.text('22% → 26,3%'), findsOneWidget);
    for (final hidden in ['31,40', '33,12', '12%', '15%']) {
      expect(find.textContaining(hidden), findsNothing, reason: hidden);
    }
  });

  testWidgets('o painel de compra não mostra linha sem dado nem botão', (
    tester,
  ) async {
    await show(
      tester,
      const PurchasePreviewPanel(
        PurchasePreview(ticker: 'PETR4', assetWeightPct: (before: 0, after: 4)),
      ),
    );
    expect(find.text('Peso do ativo'), findsOneWidget);
    expect(find.text('Preço médio'), findsNothing);
    expect(find.textContaining('máxima'), findsNothing);
    expect(find.byType(CntButton), findsNothing);
  });

  group('tese', () {
    final thesis = Thesis(
      ticker: 'CNTA3',
      text: 'A dívida está caindo.',
      version: 1,
      updatedAt: DateTime(2026, 12),
    );
    Widget block(
      ThesisView view, {
      ValueChanged<String>? onSave,
      VoidCallback? onDelete,
    }) => ThesisBlock(
      view,
      onSave: onSave ?? (_) {},
      onDelete: onDelete ?? () {},
      onCheck: () {},
      onRetry: () {},
    );

    testWidgets('vazia não grava; com texto, grava', (tester) async {
      String? saved;
      await show(
        tester,
        block(const ThesisViewReady(), onSave: (text) => saved = text),
      );
      expect(find.text(ThesisCopy.privacy), findsOneWidget);
      await tester.tap(find.text(ThesisCopy.save));
      await tester.pump();
      expect(saved, isNull);
      expect(find.text(ThesisCopy.empty), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'a' * 300);
      await tester.tap(find.text(ThesisCopy.save));
      expect(saved, hasLength(Thesis.maxLength));
    });

    testWidgets('gravação recusada mantém o texto; confirmada, fecha', (
      tester,
    ) async {
      await show(tester, block(ThesisViewReady(thesis: thesis)));
      await tester.tap(find.text(ThesisCopy.edit));
      await tester.pump();
      await tester.enterText(find.byType(EditableText), 'Outra frase.');
      for (final save in [ThesisSave.saving, ThesisSave.failed]) {
        await show(tester, block(ThesisViewReady(thesis: thesis, save: save)));
      }
      expect(find.text('Outra frase.'), findsOneWidget);
      expect(find.text(ThesisCopy.saveFailed), findsOneWidget);
      for (final save in [ThesisSave.saving, ThesisSave.idle]) {
        await show(tester, block(ThesisViewReady(thesis: thesis, save: save)));
      }
      expect(find.byType(EditableText), findsNothing);
    });

    testWidgets('apagar pede confirmação', (tester) async {
      var deleted = 0;
      await show(
        tester,
        block(ThesisViewReady(thesis: thesis), onDelete: () => deleted++),
      );
      await tester.tap(find.text(ThesisCopy.delete));
      await tester.pumpAndSettle();
      expect(find.text(ThesisCopy.deleteQuestion), findsOneWidget);
      expect(deleted, 0);
      await tester.tap(find.text(ThesisCopy.delete).last);
      await tester.pumpAndSettle();
      expect(deleted, 1);
    });
  });

  test('as duas vozes citam os mesmos números e nenhuma aconselha', () {
    final advice = RegExp(
      r'\b(compre|venda|vender|deveria|recomend\w+|aproveite|evite)\b',
      caseSensitive: false,
    );
    List<String> numbers(String text) =>
        [for (final m in RegExp(r'\d+(?:,\d+)?%?').allMatches(text)) m[0]!]
          ..sort();
    final kinds = <InsightKind>{};
    for (final finding in catalogAllFindings.findings) {
      final insight = finding.insight;
      kinds.add(insight.kind);
      final plain = FindingsCopy.phrase(insight);
      final playful = FindingsCopy.phrase(insight, playful: true);
      expect(numbers(playful), numbers(plain), reason: plain);
      for (final text in [plain, playful]) {
        expect(text, isNot(matches(advice)));
        expect(text, isNot(contains(r'R$')));
      }
    }
    expect(kinds, InsightKind.values.toSet());
    for (final reading in catalogMirror.readings) {
      final playful = MirrorCopy.phrase(reading, playful: true);
      expect(numbers(playful), numbers(MirrorCopy.phrase(reading)));
      expect(playful, isNot(matches(advice)));
    }
    expect(MirrorReadingId.values, hasLength(catalogMirror.readings.length));
  });

  testWidgets('o ponto de novidade tem nome, e some sem novidade', (
    tester,
  ) async {
    Widget shell(bool lit) => AppShell(
      currentIndex: AppDestination.visaoGeral.index,
      onSelectDestination: (_) {},
      hasNewFindings: lit,
      body: const SizedBox(),
    );
    final news = find.byWidgetPredicate(
      (widget) =>
          widget is Semantics &&
          '${widget.properties.label} ${widget.properties.hint}'.contains(
            'achados novos',
          ),
    );
    for (final size in [
      const Size(1440, 1000),
      const Size(900, 1000),
      const Size(390, 844),
    ]) {
      await show(tester, shell(true), size: size);
      expect(news, findsWidgets, reason: '$size');
      await show(tester, shell(false), size: size);
      expect(news, findsNothing);
    }
    // A folha "Mais" lê os controles do app.
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        builder: (context, app) => CatalogScope(child: app!),
        home: shell(true),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mais'));
    await tester.pumpAndSettle();
    expect(find.text('Bússola'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('há achados novos'), skipOffstage: false),
      findsWidgets,
    );
  });
}
