import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_legend.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/pages/news_focus_page.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/dados_de_mercado_widgets.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/focus_charts.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/panorama.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cume_widths.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  Future<void> open(
    WidgetTester tester,
    PanoramaSection section,
    CumeCase at, [
    PanoramaData data = PanoramaData.ready,
  ]) async {
    await showCume(tester, PanoramaPreview(section, data: data), at);
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull, reason: 'Sem estouro');
  }

  CumeCase at(double width, {double scale = 1}) =>
      (width: width, scale: scale, dark: true, masked: false);

  testCume(
    'Panorama, Notícias',
    build: (_) => const PanoramaPreview(PanoramaSection.noticias),
  );

  // As outras seções ficam sobre o fundo da página, sem card: a margem é
  // conferida pela seção, e a prosa pela regra comum.
  for (final section in PanoramaSection.values.skip(1)) {
    for (final cume in cumeCases) {
      testWidgets('Panorama, ${section.label} · ${cume.width.toInt()}, texto '
          '${cume.scale}, ${cume.dark ? 'escuro' : 'claro'}'
          '${cume.masked ? ', valores ocultos' : ''}', (tester) async {
        await open(tester, section, cume);
        final view = tester.getRect(find.byType(NewsFocusView));
        final margin = CntPageScaffold.marginFor(cume.width);
        final blocks = [
          for (final type in [CntSectionCard, FocusCharts])
            for (final element in find.byType(type).evaluate())
              tester.getRect(find.byElementPredicate((e) => e == element)),
        ];
        expect(
          blocks.map((r) => r.left).reduce((a, b) => a < b ? a : b),
          closeTo(view.left + margin, 1),
        );
        expect(
          blocks.map((r) => r.right).reduce((a, b) => a > b ? a : b),
          closeTo(view.right - margin, 1),
        );
        expect(
          cumeProblems(tester, cume).where((p) => p.startsWith('prosa')),
          isEmpty,
        );
      });
    }
  }

  for (final section in PanoramaSection.values) {
    for (final data in PanoramaData.values.skip(1)) {
      for (final width in [390.0, 2560.0]) {
        testWidgets('Panorama, ${section.label}: ${data.name} em $width', (
          tester,
        ) async {
          await open(tester, section, at(width), data);
          final retry = find.text('Tentar de novo');
          switch (data) {
            case PanoramaData.failure:
              expect(find.textContaining('Não foi possível'), findsOneWidget);
              expect(retry, findsOneWidget);
            case PanoramaData.stale:
              expect(find.textContaining('Falha ao atualizar'), findsOneWidget);
              // O calendário não informa quando foi lido.
              expect(
                find.textContaining('Exibindo os dados de 28/12/2026'),
                section == PanoramaSection.calendario
                    ? findsNothing
                    : findsOneWidget,
              );
              expect(retry, findsOneWidget);
            case PanoramaData.offline:
              expect(find.text('Você está sem conexão'), findsOneWidget);
            case PanoramaData.empty:
              expect(
                find.text(switch (section) {
                  PanoramaSection.noticias => 'Sem notícias agora',
                  PanoramaSection.focus => 'Boletim sem projeções',
                  PanoramaSection.indicadores => 'Curva de juros indisponível',
                  PanoramaSection.tesouro => 'Sem títulos agora',
                  PanoramaSection.fluxo => 'Fluxo indisponível',
                  PanoramaSection.calendario => 'Agenda vazia',
                }),
                findsOneWidget,
              );
              expect(find.text('N/D'), findsNothing);
            case PanoramaData.ready || PanoramaData.loading:
              expect(retry, findsNothing);
          }
        });
      }
    }
  }

  testWidgets('Focus: os três títulos ficam na mesma linha em 2560', (
    tester,
  ) async {
    await open(tester, PanoramaSection.focus, at(2560));
    final tops = [
      for (final title in [
        'Projeções do Boletim Focus',
        'Projeções anuais · IPCA',
        'Histórico semanal',
      ])
        tester.getRect(find.text(title)).top,
    ];
    expect(tops[1], closeTo(tops[0], 1));
    expect(tops[2], closeTo(tops[0], 1));
    expect(find.textContaining('Selecione um indicador'), findsOneWidget);
  });

  testWidgets('Notícias e resumo lado a lado, com a manchete até 680', (
    tester,
  ) async {
    await open(tester, PanoramaSection.noticias, at(2560));
    final headline = find.textContaining('Copom sinaliza');
    final summary = tester.getRect(find.text('Resumo do dia'));
    expect(
      tester.getSize(headline).width,
      lessThanOrEqualTo(CntSize.readingMax),
    );
    expect(tester.getRect(headline).right, lessThan(summary.left));
    expect(
      tester.getRect(find.text('WEGE3')).left,
      greaterThan(tester.getRect(headline).left + CntSize.readingMax),
      reason: 'Os ativos citados usam a largura que sobra',
    );
  });

  testWidgets('Fluxo usa a cor da série, com sinal, e não a de ganho e perda', (
    tester,
  ) async {
    await open(tester, PanoramaSection.fluxo, at(2560));
    final strip = find.byType(CntStatStrip);
    final marks = [
      for (final paint in tester.widgetList<CustomPaint>(
        find.descendant(of: strip, matching: find.byType(CustomPaint)),
      ))
        if (paint.painter case final CntLegendMarkPainter mark) mark.item.color,
    ];
    final series = tester
        .widget<CntChartFrame>(
          find.descendant(
            of: find.byType(CntInvestorFlowChart),
            matching: find.byType(CntChartFrame),
          ),
        )
        .series;
    expect(marks, series.map((s) => s.color));

    final c = tester.element(strip).cnt;
    for (final text in ['+R\$ 2.140,5 mi', '−R\$ 1.880,2 mi']) {
      final value = find.descendant(of: strip, matching: find.text(text));
      expect(value, findsOneWidget);
      final ink = DefaultTextStyle.of(tester.element(value)).style.color;
      expect(c.gainLoss, isNot(contains(ink)));
      expect([c.positive, c.negative], isNot(contains(ink)));
    }
    expect(
      tester.getRect(strip).right,
      lessThan(tester.getRect(find.byType(CntInvestorFlowChart)).left),
    );
  });

  testWidgets('Mudar a largura mantém a busca e a rolagem não a apaga', (
    tester,
  ) async {
    await open(tester, PanoramaSection.noticias, at(1100));
    await tester.enterText(find.byType(EditableText).first, 'WEG');
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('Copom sinaliza'), findsNothing);
    tester.view.physicalSize = const Size(2560, 1000);
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('WEG amplia'), findsOneWidget);
    expect(find.textContaining('Copom sinaliza'), findsNothing);
  });

  test('As fontes técnicas têm nome de gente', () {
    expect(formatMarketSourceLabel('dump'), 'Cópia local');
    expect(formatMarketSourceLabel('dadosdemercado_api'), 'Dados de Mercado');
    expect(
      formatMarketSourceLabel('bcb_public'),
      'Banco Central e Tesouro Nacional',
    );
  });
}
