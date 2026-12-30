import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_allocation_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_correlation_matrix.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_drift_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_portfolio_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_slider_field.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/risco.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cume_widths.dart';
import '../../support/tap_tab.dart';

const _tabs = ['Risco', 'Metas', 'Notas por ativo', 'Simulações'];

CumeCase _at(double width, {bool masked = false}) =>
    (width: width, scale: 1, dark: true, masked: masked);

Future<void> _open(WidgetTester tester, String tab) async {
  await tester.pump(const Duration(seconds: 1));
  if (tab != _tabs.first) await tapTab(tester, find.text(tab));
  await tester.pump(const Duration(seconds: 1));
}

/// A tela inteira cabe na janela, para nada ficar fora da lista.
Future<void> _show(
  WidgetTester tester,
  double width, {
  String tab = 'Risco',
  CatalogRiskPage page = const CatalogRiskPage(),
}) async {
  await showCume(tester, page, _at(width), height: 4000);
  await _open(tester, tab);
}

Rect _card(WidgetTester tester, String title) => tester.getRect(
  find
      .ancestor(of: find.text(title), matching: find.byType(CntSectionCard))
      .first,
);

void main() {
  for (final tab in _tabs) {
    testCume(
      'Risco e metas, $tab',
      build: (_) => const CatalogRiskPage(),
      height: 4000,
      settle: (tester) => _open(tester, tab),
    );
  }
  testCume(
    'Risco e metas, carregando',
    build: (_) => const CatalogRiskPage(at: CatalogRiskState.loading),
    height: 4000,
  );
  testCume(
    'Risco e metas, notas sem confirmação',
    build: (_) => const CatalogRiskPage(notes: CatalogNotes.unavailable),
    height: 4000,
    settle: (tester) => _open(tester, 'Notas por ativo'),
  );

  group('Aba Risco', () {
    testWidgets('2560: exposições, desvio e correlação na mesma linha', (
      tester,
    ) async {
      await _show(tester, 2560);
      final correlation = _card(tester, 'Correlação entre classes');
      final drift = _card(tester, 'Desvio da meta');
      expect(drift.top, correlation.top);
      expect(_card(tester, 'Maiores exposições').top, correlation.top);
      expect(drift.right, lessThan(correlation.left));
      expect(
        tester
            .widget<CntCorrelationMatrix>(find.byType(CntCorrelationMatrix))
            .layout,
        CntCorrelationLayout.grid,
      );
      expect(
        tester.widget<CntDriftChart>(find.byType(CntDriftChart)).title,
        'Desvio da meta por classe',
      );
      expect(find.text('Patrimônio'), findsNothing);
      // A tabela de amostras vem fechada, na linha de baixo.
      expect(find.text('Classe ou ativo'), findsNothing);
      await tester.tap(find.text('Amostras por classe e ativo'));
      await tester.pumpAndSettle();
      expect(find.text('Classe ou ativo'), findsOneWidget);
    });

    for (final (width, dark) in [(2560.0, true), (2560.0, false)]) {
      testWidgets(
        '$width: a linha acompanha o card que cresce depois · escuro=$dark',
        (tester) async {
          await showCume(tester, const CatalogRiskPage(), (
            width: width,
            scale: 1,
            dark: dark,
            masked: false,
          ), height: 4000);
          // Em etapas: os cards passam pela espera antes de ter o conteúdo.
          for (var step = 0; step < 4; step++) {
            await tester.pump(const Duration(milliseconds: 600));
            expect(tester.takeException(), isNull, reason: 'Etapa $step');
          }
          final correlation = _card(tester, 'Correlação entre classes');
          expect(
            tester.getRect(find.byType(CntCorrelationMatrix)).bottom,
            lessThan(correlation.bottom),
          );
          expect(
            _card(tester, 'Desvio da meta').bottom,
            closeTo(correlation.bottom, .5),
          );
        },
      );
    }

    for (final width in [1440.0, 1920.0]) {
      testWidgets('$width: a correlação divide a linha com as amostras', (
        tester,
      ) async {
        await _show(tester, width);
        expect(
          _card(tester, 'Maiores exposições').top,
          _card(tester, 'Desvio da meta').top,
        );
        final correlation = _card(tester, 'Correlação entre classes');
        final samples = _card(tester, 'Amostras por classe e ativo');
        expect(samples.top, correlation.top);
        expect(samples.left, greaterThan(correlation.right));
        expect(find.textContaining('Volatilidade anual · '), findsWidgets);
      });
    }

    testWidgets('1240: exposições e desvio em par, correlação na linha', (
      tester,
    ) async {
      await _show(tester, 1240);
      final drift = _card(tester, 'Desvio da meta');
      expect(_card(tester, 'Maiores exposições').top, drift.top);
      expect(
        _card(tester, 'Correlação entre classes').top,
        greaterThan(drift.bottom),
      );
    });

    testWidgets('mudar a largura mantém o que está aberto', (tester) async {
      await _show(tester, 1440);
      await tester.tap(find.byTooltip('Ver dados do gráfico').last);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Voltar ao gráfico'), findsOneWidget);
      tester.view.physicalSize = const Size(2560, 4000);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Voltar ao gráfico'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Carteira sem posições', () {
    for (final (at, shown) in [
      (CatalogRiskState.empty, CntEmptyPortfolioState),
      (CatalogRiskState.closed, CntClosedPortfolioState),
    ]) {
      for (final width in [390.0, 1440.0]) {
        testWidgets('${at.name} nas quatro abas · $width', (tester) async {
          await _show(tester, width, page: CatalogRiskPage(at: at));
          for (final tab in _tabs) {
            await tapTab(tester, find.text(tab));
            await tester.pumpAndSettle();
            expect(find.byType(shown), findsOneWidget, reason: tab);
            expect(
              find.textContaining('0,00', findRichText: true),
              findsNothing,
              reason: tab,
            );
          }
        });
      }
    }
  });

  group('Metas', () {
    for (final width in [390.0, 1440.0, 1920.0, 2560.0]) {
      testWidgets('nome e valor da legenda juntos · $width', (tester) async {
        await _show(tester, width, tab: 'Metas');
        expect(
          tester.getSize(find.byType(CntAllocationBar)).width,
          lessThanOrEqualTo(CntPageScaffold.asideMax),
        );
      });
    }

    Finder field(AssetClass cls) => find.descendant(
      of: find.byKey(ValueKey(cls)),
      matching: find.byType(EditableText),
    );

    testWidgets('o ponteiro só realça a linha', (tester) async {
      await _show(tester, 1920, tab: 'Metas');
      await tester.tap(field(AssetClass.fiis));
      await tester.enterText(field(AssetClass.fiis), '31');
      await tester.pump();
      List<Widget> rows() =>
          tester.widgetList(find.byType(CntSliderField)).toList();
      bool lit(AssetClass cls) => tester
          .widget<CntDataRow>(
            find.ancestor(
              of: find.byKey(ValueKey(cls)),
              matching: find.byType(CntDataRow),
            ),
          )
          .selected;
      final before = rows();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(
        tester.getCenter(find.byKey(const ValueKey(AssetClass.cripto))),
      );
      await tester.pump();
      expect(lit(AssetClass.cripto), isTrue);
      expect(lit(AssetClass.fiis), isFalse);
      expect(
        tester.widget<CntAllocationBar>(find.byType(CntAllocationBar)).selected,
        AssetClass.cripto.label,
      );
      // A mesma instância: o editor não foi refeito.
      for (final (i, row) in rows().indexed) {
        expect(identical(row, before[i]), isTrue);
      }
      final typed = tester.widget<EditableText>(field(AssetClass.fiis));
      expect(typed.focusNode.hasFocus, isTrue);
      expect(typed.controller.text, '31');
      await mouse.moveTo(Offset.zero);
      await tester.pump();
      expect(lit(AssetClass.cripto), isFalse);
    });

    testWidgets('mudar a largura não perde o número em digitação', (
      tester,
    ) async {
      await _show(tester, 1440, tab: 'Metas');
      await tester.enterText(field(AssetClass.fiis), '31');
      tester.view.physicalSize = const Size(2560, 4000);
      await tester.pump();
      expect(
        tester.widget<EditableText>(field(AssetClass.fiis)).controller.text,
        '31',
      );
    });

    for (final (width, scale) in [(390.0, 1.0), (390.0, 2.0), (1440.0, 1.0)]) {
      testWidgets('em edição, a soma fica presa · $width, texto $scale', (
        tester,
      ) async {
        await showCume(tester, const CatalogRiskPage(), (
          width: width,
          scale: scale,
          dark: true,
          masked: false,
        ), height: 700);
        await _open(tester, 'Metas');
        await tester.ensureVisible(field(AssetClass.fiis));
        await tester.pumpAndSettle();
        await tester.enterText(field(AssetClass.fiis), '21');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        final sum = find.text('Faltam 4 p.p.');
        final at = tester.getRect(sum);
        expect(at.bottom, lessThanOrEqualTo(700));
        await tester.drag(find.byType(CustomScrollView), const Offset(0, 300));
        await tester.pumpAndSettle();
        expect(tester.getRect(sum), at);
        expect(tester.takeException(), isNull);
        // Outra aba não leva o rodapé, e a edição continua lá.
        await tapTab(tester, find.text('Risco'));
        await tester.pumpAndSettle();
        expect(sum, findsNothing);
        await tapTab(tester, find.text('Metas'));
        await tester.pumpAndSettle();
        expect(sum, findsOneWidget);
      });
    }

    testWidgets('a soma é anunciada', (tester) async {
      final handle = tester.ensureSemantics();
      await _show(tester, 1440, tab: 'Metas');
      await tester.enterText(field(AssetClass.fiis), '21');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(
          find.bySemanticsLabel('Soma das metas: Faltam 4 p.p.'),
        ),
        isSemantics(isLiveRegion: true),
      );
      handle.dispose();
    });
  });

  group('Notas por ativo', () {
    testWidgets('cada nota diz o ativo e o valor', (tester) async {
      final handle = tester.ensureSemantics();
      await _show(tester, 1440, tab: 'Notas por ativo');
      final note = tester
          .getSemantics(
            find.descendant(
              of: find.byKey(const ValueKey('ITSA4')),
              matching: find.byType(CntSliderField),
            ),
          )
          .getSemanticsData();
      expect(note.label, 'ITSA4\nNota');
      expect(note.value, '9/10');
      expect(note.hasAction(SemanticsAction.increase), isTrue);
      expect(find.text('Itaúsa PN'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Ações BR')), findsWidgets);
      handle.dispose();
    });

    testWidgets('a falha pede nova tentativa e mantém a prévia', (
      tester,
    ) async {
      await _show(
        tester,
        390,
        tab: 'Notas por ativo',
        page: const CatalogRiskPage(notes: CatalogNotes.unavailable),
      );
      expect(find.byType(CntLoadFailure), findsOneWidget);
      expect(find.text('Tentar de novo'), findsOneWidget);
      expect(find.byType(CntSliderField), findsWidgets);
      await tester.tap(find.text('Tentar de novo'));
      await tester.pumpAndSettle();
      expect(find.byType(CntLoadFailure), findsOneWidget);
    });

    testWidgets('a consulta em andamento aparece na região', (tester) async {
      await _show(
        tester,
        1440,
        tab: 'Notas por ativo',
        page: const CatalogRiskPage(notes: CatalogNotes.loading),
      );
      expect(find.text('Consultando notas da conta…'), findsOneWidget);
    });

    testWidgets('as notas do aparelho são importadas pela faixa', (
      tester,
    ) async {
      await _show(
        tester,
        1440,
        tab: 'Notas por ativo',
        page: const CatalogRiskPage(notes: CatalogNotes.legacy),
      );
      await tester.tap(find.text('Importar notas locais'));
      await tester.pumpAndSettle();
      expect(find.text('Importar notas locais'), findsNothing);
      expect(find.text('Salvo'), findsOneWidget);
    });
  });

  testWidgets('Simulação: o patrimônio vem antes da perda, com o percentual', (
    tester,
  ) async {
    await _show(tester, 1440, tab: 'Simulações');
    final after = tester.getTopLeft(find.text('Patrimônio pós-choque'));
    final loss = tester.getTopLeft(find.text('Impacto estimado'));
    expect(after.dx, lessThan(loss.dx));
    expect(find.textContaining('% da carteira'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Metodologia')).dx,
      greaterThan(loss.dx + CntSpace.x8),
    );
  });

  testWidgets('Sem conexão, o aviso aparece sobre o que já carregou', (
    tester,
  ) async {
    final offline = riscoScreens.single.states.singleWhere(
      (state) => state.name == 'Sem conexão',
    );
    await showCume(tester, Builder(builder: offline.builder), _at(1440));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Você está sem conexão'), findsOneWidget);
    expect(find.text('Diversificação'), findsOneWidget);
  });

  for (final (name, stale, offline) in [
    ('Dado antigo', true, false),
    ('Dado antigo sem conexão', true, true),
    ('Falha', false, false),
    ('Falha sem conexão', false, true),
  ]) {
    testWidgets('$name: um aviso só', (tester) async {
      final state = riscoScreens.single.states.singleWhere(
        (state) => state.name == name,
      );
      await showCume(tester, Builder(builder: state.builder), _at(1440));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Tentar de novo'), findsOneWidget);
      expect(
        find.textContaining('Você está sem conexão'),
        offline ? findsOneWidget : findsNothing,
      );
      // A hora é a da carteira. A das cotações, 14:07, é outra.
      expect(
        find.textContaining('Exibindo os dados de 23/12/2026 13:40.'),
        stale ? findsOneWidget : findsNothing,
      );
    });
  }
}
