import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_crossing_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_journey_chart.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tops_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_recall_line.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_tops_tab.dart';
import 'package:comprei_no_topo_app/widgetbook/journey_topos.dart';
import 'package:comprei_no_topo_app/shared/showcase/journey_topos_fixture.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/cnt_app.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(1440, 3200),
    double scale = 1,
    bool masked = false,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final privacy = await testPrivacy();
    await privacy.setMasked(masked);
    addTearDown(privacy.close);
    await tester.pumpWidget(
      BlocProvider<PrivacyCubit>.value(
        value: privacy,
        child: MaterialApp(
          theme: CntTheme.dark(),
          builder: (_, app) => MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(scale),
              disableAnimations: true,
            ),
            child: app!,
          ),
          home: Scaffold(body: child),
        ),
      ),
    );
    await tester.pump();
  }

  String written(WidgetTester tester) => tester
      .widgetList<RichText>(find.byType(RichText))
      .map((text) => text.text.toPlainText())
      .join('\n');

  List<int> pins(WidgetTester tester) => [
    for (final pin
        in tester.widget<CntJourneyChart>(find.byType(CntJourneyChart)).pins)
      pin.count,
  ];

  for (final part in CatalogJourneyPart.values) {
    for (final width in [390.0, 768.0, 1200.0, 1440.0]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('${part.label} cabe em $width, texto $scale', (
          tester,
        ) async {
          await show(
            tester,
            CatalogJourneyTops(part),
            size: Size(width, 5000),
            scale: scale,
          );
          expect(tester.takeException(), isNull);
          expect(tester.hasRunningAnimations, isFalse);
        });
      }
    }
  }

  const line = CatalogJourneyTops(CatalogJourneyPart.line);

  testWidgets('um alfinete por mês, com o mais recente escolhido', (
    tester,
  ) async {
    await show(tester, line);
    expect(pins(tester), [1, 1, 1, 1, 1, 2, 1, 1]);
    expect(find.text('Outubro de 2026'), findsOneWidget);
    // Na faixa e na lista.
    expect(find.text('3 meses seguidos de novo topo'), findsNWidgets(2));
  });

  testWidgets('o filtro vale para o gráfico, a faixa e a lista', (
    tester,
  ) async {
    await show(tester, line);
    await tester.tap(find.text('Marcos'));
    await tester.pump();
    expect(pins(tester), [1, 1, 1, 1]);
    expect(find.text('Maio de 2026'), findsOneWidget);
    expect(find.text('Topo superado em 14 meses'), findsNothing);
    expect(find.text('2025'), findsOneWidget, reason: 'só no eixo');
  });

  testWidgets('escolher um mês lista os marcos dele', (tester) async {
    await show(tester, line);
    tester.widget<CntJourneyChart>(find.byType(CntJourneyChart)).onSelected(39);
    await tester.pump();
    expect(find.text('Junho de 2026'), findsOneWidget);
    expect(find.text('Posição mantida em queda de 23%'), findsNWidgets(2));
    expect(find.text('Compra durante queda de 23%'), findsNWidgets(2));
  });

  for (final masked in [false, true]) {
    testWidgets('o ponteiro troca a leitura, ocultos $masked', (tester) async {
      await show(tester, line, masked: masked);
      expect(find.text('Patrimônio no último fechamento'), findsOneWidget);
      expect(find.text('1,4% abaixo do topo'), findsOneWidget);
      final chart = tester.getRect(find.byType(CntJourneyChart));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(chart.centerLeft + const Offset(1, 0));
      await tester.pump();
      expect(find.text('Março de 2023'), findsOneWidget);
      expect(find.text('94,7% abaixo do topo de hoje'), findsOneWidget);
      expect(written(tester).contains('8.000'), !masked);
      await mouse.moveTo(Offset.zero);
      await tester.pump();
      expect(find.text('Patrimônio no último fechamento'), findsOneWidget);
      expect(written(tester).contains('148.320'), !masked);
      expect(written(tester).contains('412'), !masked);
    });
  }

  testWidgets('o museu separa as compras, explica as de fora e abre o ativo', (
    tester,
  ) async {
    final opened = <String>[];
    await show(
      tester,
      CustomScrollView(
        slivers: [JourneyTopsTab(journeyTopsPrototype, onOpen: opened.add)],
      ),
      masked: true,
    );
    expect(find.text('4 superados, 2 em travessia.'), findsOneWidget);
    expect(find.byType(CntCrossingFrame), findsNWidgets(6));
    expect(written(tester), isNot(contains('52,10')));
    expect(written(tester), contains('+6,2%'));
    expect(written(tester), contains('10/07/2025'));
    await tester.tap(find.text('TOPO3'));
    expect(opened, ['TOPO3']);
    await tester.tap(find.text('3 compras não avaliadas'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Ficam de fora'), findsOneWidget);
  });

  testWidgets('sem compras perto da máxima, só a frase', (tester) async {
    await show(
      tester,
      CustomScrollView(
        slivers: [
          JourneyTopsTab(
            const JourneyTopsView(crossing: [], overcome: [], notEvaluated: 0),
            onOpen: (_) {},
          ),
        ],
      ),
    );
    expect(find.text('Nenhuma compra perto da máxima.'), findsOneWidget);
    expect(find.byType(Text), findsOneWidget);
  });

  testWidgets('a lembrança abre a Travessia e se dispensa pelo id', (
    tester,
  ) async {
    final calls = <String>[];
    await show(
      tester,
      JourneyRecallLine(
        journeyRecallPrototype,
        onOpen: () => calls.add('abrir'),
        onDismiss: calls.add,
      ),
    );
    await tester.tap(find.text('Ver na Travessia'));
    await tester.tap(find.byTooltip('Dispensar'));
    expect(calls, ['abrir', 'prototipo']);
  });

  test('colunas do museu: a área manda, e a peça nunca fica abaixo de 300', () {
    int columns(double width, {int longest = 20, double scale = 1}) =>
        JourneyTopsTab.columnsFor(width, longest: longest, scale: scale);
    // A área de 390, 768, 1200, 1440, 1920 e 2560 com a barra lateral.
    expect([358.0, 644.0, 900.0, 1124.0, 1604.0, 2244.0].map(columns), [
      1,
      2,
      2,
      3,
      5,
      7,
    ]);
    // Com poucas peças, a grade para em quatro.
    expect([1, 4, 5].map((n) => columns(2244, longest: n)), [4, 4, 5]);
    expect(columns(2244, scale: 2), 3);
  });

  test('durações em dias até 59 e em meses depois', () {
    expect([1, 47, 59, 60, 91, 234, 365, 429].map(crossingSpan), [
      '1 dia', '47 dias', '59 dias', '2 meses', //
      '2 meses', '7 meses', '12 meses', '14 meses',
    ]);
  });

  test('a abertura concorda com a contagem nas duas vozes', () {
    const dry = CntVoiceCopy(), fun = CntVoiceCopy(playful: true);
    expect(
      dry.topsLead(overcome: 1, crossing: 2),
      '1 superado, 2 em travessia.',
    );
    expect(dry.topsLead(overcome: 0, crossing: 1), '1 em travessia.');
    expect(fun.topsLead(overcome: 2, crossing: 0), '2 vencidos.');
    expect(
      fun.topsLead(overcome: 0, crossing: 0),
      'Nenhum topo. Isso é suspeito.',
    );
    expect(
      dry.purchaseAnniversary(1, 'WEGE3', '31%'),
      'Há 1 ano você comprou WEGE3. Hoje está 31% acima.',
    );
  });
}
