import 'package:comprei_no_topo_app/core/navigation/cnt_journey_signals.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_tokens.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_path_list.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_step_heading.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/tax_assessment.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/tax_report_page.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/explore_filters.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/fire_answer.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/opening_line.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/explorar.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/imposto.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/independencia.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cume_widths.dart';

Widget _screen(List<ScreenStory> screens, String tab, String state) => Builder(
  builder: screens
      .firstWhere((screen) => screen.name.endsWith(tab))
      .states
      .firstWhere((item) => item.name == state)
      .builder,
);

/// As frases de abertura de Explorar, Independência e Imposto de Renda.
void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  Future<void> show(
    WidgetTester tester,
    Widget page, {
    double width = 1440,
    double height = 3000,
    bool masked = false,
  }) async {
    await showCume(tester, page, (
      width: width,
      scale: 1,
      dark: true,
      masked: masked,
    ), height: height);
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    expect(tester.takeException(), isNull);
  }

  String? lead(WidgetTester tester) => tester
      .widgetList<CntLeadLine>(find.byType(CntLeadLine))
      .map((line) => line.readout.text)
      .singleOrNull;

  group('Explorar', () {
    Future<String?> at(WidgetTester tester, String tab, String state) async {
      await show(tester, _screen(explorarScreens, tab, state));
      return lead(tester);
    }

    for (final (tab, state, text) in [
      (
        'Buscar ativos',
        'Pronto',
        '5 ativos encontrados, ordenados por valor de mercado.',
      ),
      (
        'Buscar ativos',
        'Fundos Listados',
        '2 ativos encontrados, ordenados por liquidez diária.',
      ),
      (
        'Buscar ativos',
        'Todas as classes',
        '11 ativos encontrados, ordenados por código.',
      ),
      ('Buscar ativos', 'Filtro sem resultado', 'Nenhum ativo neste filtro.'),
      ('Buscar ativos', 'Vazio', null),
      ('Buscar ativos', 'Carregando', null),
      ('Buscar ativos', 'Falha', null),
      (
        'Fundos imobiliários',
        'Pronto',
        '3 fundos, ordenados por liquidez diária.',
      ),
      ('Fundos imobiliários', 'Vazio', null),
      ('Fundos imobiliários', 'Falha', null),
      // Um dos três não tem DY.
      ('Comparador', 'Pronto', 'PETR4 tem o maior DY entre os 2 com DY.'),
      (
        'Comparador',
        'Todos com DY',
        'PETR4 tem o maior DY entre os 3 comparados.',
      ),
      ('Comparador', 'Vazio', null),
      ('Comparador', 'Carregando', null),
      ('Alertas de preço', 'Pronto', '5 alertas, nenhum disparado.'),
      ('Alertas de preço', 'Disparado', '4 alertas, 2 disparados.'),
      ('Alertas de preço', 'Vazio', null),
      ('Alertas de preço', 'Falha', null),
    ]) {
      testWidgets('$tab · $state', (tester) async {
        expect(await at(tester, tab, state), text);
      });
    }

    testWidgets('o Comparador diz o maior DY quando todos têm', (tester) async {
      await show(tester, _screen(explorarScreens, 'Comparador', 'Pronto'));
      await tester.tap(find.byTooltip(RegExp('Remover NUBR3')).first);
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 150));
      }
      expect(lead(tester), 'PETR4 tem o maior DY entre os 2 comparados.');
    });

    testWidgets('a frase vem antes da busca, é cabeçalho e segue a ordem', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await show(tester, _screen(explorarScreens, 'Buscar ativos', 'Pronto'));
      expect(
        tester.getTopLeft(find.byType(CntLeadLine)).dy,
        lessThan(tester.getTopLeft(find.byType(ExploreFilters)).dy),
      );
      final node = tester
          .getSemantics(find.byType(SpokenLead))
          .getSemanticsData();
      expect(node.label, lead(tester));
      expect(node.flagsCollection.isHeader, isTrue);
      expect(node.flagsCollection.isLiveRegion, isTrue);
      await tester.tap(find.text('Preço'));
      await tester.pump(const Duration(seconds: 1));
      expect(lead(tester), '5 ativos encontrados, ordenados por preço.');
      handle.dispose();
    });

    testWidgets('no celular a busca não muda de lugar entre os resultados', (
      tester,
    ) async {
      Future<double> top(String state) async {
        await show(
          tester,
          _screen(explorarScreens, 'Buscar ativos', state),
          width: 390,
        );
        return tester.getTopLeft(find.byType(ExploreFilters)).dy;
      }

      expect(await top('Filtro sem resultado'), await top('Pronto'));
      expect(await top('Carregando'), await top('Pronto'));
    });
  });

  group('Independência', () {
    Widget story(String state) =>
        _screen(independenciaScreens, 'Independência financeira', state);

    testWidgets('abre com o ano, sem o título antigo, e leva à aba Renda', (
      tester,
    ) async {
      final opened = <CntPathTarget>[];
      await show(
        tester,
        CntPathOpener(
          onOpen: opened.add,
          child: CntJourneySignals(
            missingToNextStepPct: 20,
            child: story('Pronto'),
          ),
        ),
      );
      final answer = tester
          .widget<FireAnswerPanel>(find.byType(FireAnswerPanel))
          .answer!;
      expect(lead(tester), answer.lead.text);
      expect(lead(tester), matches(r'^Você chega lá em \d{4}\.$'));
      expect(
        find.textContaining('Prazo estimado', findRichText: true),
        findsNothing,
      );
      expect(find.text(answer.premises), findsOneWidget);
      await tester.tap(find.text('Faltam 20% para o próximo degrau'));
      expect(opened, [CntPathTarget.income]);
    });

    testWidgets('sem próximo degrau, não há caminho', (tester) async {
      await show(tester, CntPathOpener(onOpen: (_) {}, child: story('Pronto')));
      expect(find.byType(CntPathList), findsNothing);
    });

    testWidgets('meta além do prazo', (tester) async {
      await show(tester, story('Meta além do prazo'));
      expect(
        lead(tester),
        'Você chega lá depois de ${DateTime.now().year + 30}.',
      );
    });

    for (final state in ['Pronto', 'Meta além do prazo']) {
      testWidgets('com valores ocultos a frase some · $state', (tester) async {
        await show(tester, story(state), masked: true);
        expect(lead(tester), isNull);
        expect(find.textContaining('chega lá'), findsNothing);
      });
    }
  });

  group('Imposto de Renda', () {
    testWidgets('conta os meses e leva ao que tem DARF a pagar', (
      tester,
    ) async {
      await show(tester, const TaxStory(), height: 900);
      expect(lead(tester), 'Em 2025, 1 mês com DARF a pagar e 1 a conferir.');
      expect(
        tester.getTopLeft(find.byType(CntLeadLine)).dy,
        lessThan(tester.getTopLeft(find.byType(TaxPeriodCard)).dy),
      );
      final month = find.text('Cálculo de dezembro de 2025');
      final path = find.text('Dezembro tem DARF a pagar');
      // Sem escolha, o cálculo à vista já é o de dezembro.
      expect(month, findsOneWidget);
      expect(path, findsNothing);
      final october = find.text('Out').first;
      await tester.ensureVisible(october);
      await tester.pumpAndSettle();
      final steps = find.byType(CntStepHeading).evaluate().toList();
      await tester.tap(october);
      await tester.pumpAndSettle();
      expect(month, findsNothing);
      await tester.ensureVisible(path);
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(CntPathList)).width,
        lessThanOrEqualTo(CntSize.readingMax),
      );
      await tester.tap(path);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(month).dy, inInclusiveRange(0, 450));
      expect(find.text('Ver ano inteiro'), findsWidgets);
      // Chegou: o caminho sai, e os passos são os mesmos.
      expect(path, findsNothing);
      expect(find.byType(CntStepHeading).evaluate(), steps);
    });

    testWidgets('a frase não muda com valores ocultos', (tester) async {
      await show(tester, const TaxStory(), masked: true);
      expect(lead(tester), 'Em 2025, 1 mês com DARF a pagar e 1 a conferir.');
    });

    testWidgets('ano sem DARF não tem caminho', (tester) async {
      await show(tester, const TaxStory(state: TaxStoryState.settled));
      expect(
        lead(tester),
        'Em 2025, nenhum mês com DARF a pagar e 1 a conferir.',
      );
      expect(find.byType(CntPathList), findsNothing);
    });

    for (final state in [
      TaxStoryState.loading,
      TaxStoryState.failed,
      TaxStoryState.yearFailed,
      TaxStoryState.plain,
    ]) {
      testWidgets('sem frase em ${state.name}', (tester) async {
        await show(tester, TaxStory(state: state));
        expect(lead(tester), isNull);
        expect(find.byType(CntPathList), findsNothing);
      });
    }

    test('com os informes conferidos ou sem relatório, não há frase', () {
      expect(taxOpening(null).lead.isEmpty, isTrue);
      final report = <String, Object?>{
        'year': 2025,
        'calendar': [
          <String, Object?>{'month': 1, 'sales': 1, 'recordedBrl': 10},
        ],
        'assessment': <String, Object?>{
          'periods': [
            <String, Object?>{'month': 1, 'balances': <Object?>[]},
          ],
        },
        'sections': <Map<String, Object?>>[],
      };
      expect(
        taxOpening(report).lead.text,
        'Em 2025, nenhum mês com DARF a pagar e 1 a conferir.',
      );
      expect(
        taxOpening({
          ...report,
          'sections': [
            <String, Object?>{'title': 'Pendências', 'rows': <Object?>[]},
          ],
        }).lead.isEmpty,
        isTrue,
      );
    });
  });
}
