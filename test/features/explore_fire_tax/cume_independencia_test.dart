import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_slider_field.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/fire_simulator_page.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/fire_answer.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/independencia.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';
import '../../support/cume_widths.dart';

final _states = independenciaScreens.single.states;

Widget _story(String name) =>
    Builder(builder: _states.firstWhere((state) => state.name == name).builder);

CumeCase _at(double width, {bool masked = false, double scale = 1}) =>
    (width: width, scale: scale, dark: true, masked: masked);

Finder _card(String ticker) => find.ancestor(
  of: find.text(ticker).first,
  matching: find.byType(CntCardSurface),
);

const _composition = 'Composição do saldo · cenário base';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  testCume('Independência financeira', build: (_) => _story('Pronto'));

  for (final state in _states) {
    for (final width in cumeWidths) {
      testWidgets('estado ${state.name} em ${width.toInt()}', (tester) async {
        await showCume(
          tester,
          Builder(builder: state.builder),
          _at(width, masked: state.masked),
        );
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        final failed = state.name.startsWith('Falha');
        final stale = state.name.startsWith('Dado antigo');
        final offline = state.name.toLowerCase().endsWith('sem conexão');
        // Um aviso só, com uma nova tentativa, mesmo com as duas causas.
        expect(
          find.textContaining('Você está sem conexão'),
          offline ? findsOneWidget : findsNothing,
        );
        expect(
          find.text('Tentar de novo'),
          failed || stale || offline ? findsOneWidget : findsNothing,
        );
        expect(
          find.byType(CntLoadFailure),
          failed || (stale && !offline) ? findsOneWidget : findsNothing,
        );
        // A hora é a da carteira. A das cotações, 14:02, é outra.
        expect(
          find.textContaining('Exibindo os dados de 28/12/2026 13:40.'),
          stale ? findsOneWidget : findsNothing,
        );
        // A resposta vem antes de tudo o que não é aviso.
        if (!failed) {
          expect(
            tester.getTopLeft(find.byType(FireAnswerPanel)).dy,
            lessThan(tester.getTopLeft(find.byType(FireKpiStrip)).dy),
          );
        }
      });
    }
  }

  testWidgets('em 2560 a margem é a do sistema e os blocos dividem a linha', (
    tester,
  ) async {
    await showCume(tester, _story('Pronto'), _at(2560), height: 3000);
    await tester.pump(const Duration(seconds: 2));
    expect(
      tester.getTopLeft(find.byType(FireAnswerPanel)).dx,
      CntSize.sidebar + CntPageScaffold.marginFor(2560),
    );
    double top(String title) => tester.getTopLeft(find.text(title)).dy;
    expect(top('Parâmetros'), top('Projeção do patrimônio'));
    final result = tester.getTopLeft(find.textContaining('Resultado em'));
    final income = tester.getTopLeft(find.text('Renda da carteira'));
    final chart = tester.getTopLeft(find.text(_composition));
    expect(chart.dy, result.dy);
    expect(chart.dx, greaterThan(result.dx));
    expect(income.dx, result.dx);
    expect(income.dy, greaterThan(result.dy));
    // A renda termina antes do gráfico: a linha não ficou mais alta.
    expect(
      tester.getBottomLeft(find.text('Ver proventos')).dy,
      lessThan(tester.getBottomLeft(find.text('Premissas do cálculo')).dy),
    );
    final cards = [
      for (final ticker in ['VALE3', 'HGLG11', 'ITUB4', 'MXRF11', 'BBAS3'])
        tester.getTopLeft(_card(ticker)).dy,
    ];
    expect(cards.take(3).toSet(), hasLength(1));
    expect(cards.skip(3).toSet(), hasLength(1));
    expect(cards.last, greaterThan(cards.first));
    expect(
      tester
          .widget<CntSegmentedTabs<int>>(find.byType(CntSegmentedTabs<int>))
          .expand,
      isFalse,
    );
  });

  for (final width in [390.0, 1440.0]) {
    testWidgets('em ${width.toInt()} a renda vem antes da composição', (
      tester,
    ) async {
      await showCume(tester, _story('Pronto'), _at(width), height: 5000);
      await tester.pump(const Duration(seconds: 2));
      double top(Finder finder) => tester.getTopLeft(finder).dy;
      final income = top(find.text('Renda da carteira'));
      expect(income, greaterThan(top(find.textContaining('Resultado em'))));
      expect(top(find.text(_composition)), greaterThan(income));
    });
  }

  for (final width in [390.0, 1440.0, 2560.0]) {
    testWidgets('em ${width.toInt()} a falha fica no meio da tela', (
      tester,
    ) async {
      await showCume(tester, _story('Falha'), _at(width));
      await tester.pump(const Duration(seconds: 1));
      expect(
        tester.widget<CntLoadFailure>(find.byType(CntLoadFailure)).size,
        CntStateSize.page,
      );
      final title = tester.getRect(
        find.text('Não foi possível carregar a carteira'),
      );
      final action = tester.getRect(find.text('Tentar de novo'));
      // A tela tem 1000 de altura. O desenho fica acima do título.
      expect(title.top, greaterThan(400));
      expect(action.bottom, lessThan(700));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('o prazo está na frase, e não em um indicador', (tester) async {
    for (final width in [390.0, 1440.0]) {
      await showCume(tester, _story('Pronto'), _at(width), height: 5000);
      await tester.pump(const Duration(seconds: 2));
      expect(
        find.textContaining('Prazo estimado', findRichText: true),
        findsNothing,
      );
    }
  });

  for (final width in [390.0, 1440.0]) {
    testWidgets('ocultar valores mantém a estrutura em ${width.toInt()}', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await showCume(tester, _story('Pronto'), _at(width), height: 5000);
      await tester.pump(const Duration(seconds: 2));
      const titles = [
        'Parâmetros',
        'Projeção do patrimônio',
        'Renda da carteira',
        'VALE3',
      ];
      List<double> tops() => [
        for (final title in titles) tester.getTopLeft(find.text(title)).dy,
      ];
      final before = tops();
      final answer = tester
          .widget<FireAnswerPanel>(find.byType(FireAnswerPanel))
          .answer!;
      final year = RegExp(r'\d{4}').firstMatch(answer.lead.text)![0]!;
      final told = RegExp(
        '${RegExp.escape(CntFormat.brlWords(answer.neededBrl))}|$year|'
        r'R\$\s?[0-9]|chega lá|já chegou|A meta|Patrimônio alvo: [^v]|'
        r'Depois de \d|já alcançada',
      );
      SemanticsFinder spoken() => find.semantics.byPredicate((node) {
        final data = node.getSemanticsData();
        return [
          data.label,
          data.value,
          data.increasedValue,
          data.decreasedValue,
          data.hint,
          data.tooltip,
        ].any(told.hasMatch);
      });
      // Com valores à vista, a mesma busca encontra o que não pode vazar.
      expect(spoken(), findsWidgets);
      await tester
          .element(find.byType(FireSimulatorPage))
          .read<PrivacyCubit>()
          .setMasked(true);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tops(), before);

      expect(find.byType(CntProgress), findsWidgets);
      expect(find.text('Aporte mensal'), findsOneWidget);
      expect(find.text('Renda mensal desejada'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) => w is CntSliderField && w.kind == CntNumberKind.money,
        ),
        findsNothing,
      );
      expect(
        find.textContaining(RegExp(r'R\$\s?[0-9]'), findRichText: true),
        findsNothing,
      );
      // O eixo conta os anos de hoje ao fim do prazo, e um deles pode ser o da
      // chegada. Fora dele, o ano não aparece.
      final axis = find
          .descendant(
            of: find.byType(CntChartFrame),
            matching: find.text(year, findRichText: true),
          )
          .evaluate()
          .toSet();
      expect(
        find
            .textContaining(year, findRichText: true)
            .evaluate()
            .where((element) => !axis.contains(element)),
        isEmpty,
      );
      expect(find.textContaining(RegExp(r'\d cotas?$')), findsNothing);
      expect(find.text('Alcançado'), findsNothing);
      expect(spoken(), findsNothing);
      // A forma das curvas fica, na escala de antes, sem a meta nem a chegada,
      // que dão o prazo.
      expect(
        tester
            .widget<CntFireProjectionChart>(find.byType(CntFireProjectionChart))
            .isMasked,
        isTrue,
      );
      final chart = tester.widget<CntChartFrame>(find.byType(CntChartFrame));
      expect(chart.masked, isTrue);
      // Sem partir do zero, a altura da curva não dá o prazo (R-15).
      expect(chart.zeroBaseline, isFalse);
      expect(chart.series.any((line) => line.reference), isFalse);
      expect(chart.marks.whereType<CntArrivalMark>(), isEmpty);
      expect(tester.takeException(), isNull);
      handle.dispose();
    });
  }

  testWidgets('trocar o prazo não refaz a entrada da projeção', (tester) async {
    await showCume(
      tester,
      _story('Pronto'),
      _at(1440),
      height: 3000,
      still: false,
    );
    await tester.pump(const Duration(seconds: 2));
    final state = tester.state(find.byType(CntChartFrame));
    final before = tester.widget<CntChartFrame>(find.byType(CntChartFrame));
    expect(plotRevealed(tester, find.byType(CntChartFrame)), isTrue);
    await tester.tap(find.text('20 anos'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    final after = tester.widget<CntChartFrame>(find.byType(CntChartFrame));
    expect(after.labels, isNot(before.labels));
    expect(tester.state(find.byType(CntChartFrame)), same(state));
    expect(plotRevealed(tester, find.byType(CntChartFrame)), isTrue);
  });

  testWidgets('mudar a janela mantém o prazo escolhido', (tester) async {
    await showCume(tester, _story('Pronto'), _at(1440), height: 3000);
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text('20 anos'));
    await tester.pump(const Duration(seconds: 1));
    final chart = tester.state(find.byType(CntChartFrame));
    await showCume(tester, _story('Pronto'), _at(2560), height: 3000);
    await tester.pump(const Duration(seconds: 2));
    expect(
      tester
          .widget<CntSegmentedTabs<int>>(find.byType(CntSegmentedTabs<int>))
          .selected,
      20,
    );
    expect(tester.state(find.byType(CntChartFrame)), same(chart));
  });

  testWidgets('Editar valores confere ao sair do campo e pergunta ao fechar', (
    tester,
  ) async {
    await showCume(tester, _story('Pronto'), _at(1440), height: 2000);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar valores'));
    await tester.pumpAndSettle();
    Finder field(String label) => find
        .byWidgetPredicate((w) => w is CntNumberField && w.label == label)
        .last;
    const problem = 'A renda deve ser positiva';
    await tester.enterText(field('Renda mensal desejada'), '0');
    await tester.pump();
    expect(find.text(problem), findsNothing);
    await tester.tap(field('Saldo inicial'));
    await tester.pumpAndSettle();
    expect(find.text(problem), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Descartar alterações?'), findsOneWidget);
    await tester.tap(find.text('Descartar'));
    await tester.pumpAndSettle();
    expect(find.text('Saldo inicial'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
