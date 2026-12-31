import 'dart:ui';

import 'package:comprei_no_topo_app/core/copy/cnt_readings.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_high_water.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_summit_text.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_summit_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_purchase_label.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<WealthPoint> _points(List<double?> values, {bool dated = false}) => [
  for (final (i, value) in values.indexed)
    WealthPoint(
      label: 'Mês ${i + 1}',
      wealth: value,
      date: dated ? DateTime(2026, i + 2, 0) : null,
    ),
];

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  bool masked = false,
  bool readings = false,
}) => tester.pumpWidget(
  BlocProvider(
    create: (_) => PrivacyCubit(SharedDevicePreferences(_prefs))..emit(masked),
    child: MaterialApp(
      theme: CntTheme.dark(),
      home: Scaffold(
        body: SingleChildScrollView(
          child: SizedBox(
            width: 700,
            child: CntReadings(shown: readings, child: child),
          ),
        ),
      ),
    ),
  ),
);

/// O que [target] desenha, na origem dele.
List<RecordedInvocation> _painted(WidgetTester tester, Finder target) {
  final canvas = TestRecordingCanvas();
  tester
      .renderObject(target)
      .paint(TestRecordingPaintingContext(canvas), Offset.zero);
  return canvas.invocations;
}

late SharedPreferences _prefs;

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    _prefs = await SharedPreferences.getInstance();
  });

  group('frase', () {
    final now = DateTime(2026, 12, 28);
    CntHighWater? high(List<double?> values) =>
        WealthPoint.highWater(_points(values, dated: true));
    String told(List<double?> values, {bool masked = false}) =>
        highWaterReadout(high(values), masked: masked, now: now).text;

    test('abaixo do topo diz quanto, de onde e há quantos dias', () {
      expect(
        told([100000, 200000, 190000]),
        '5,0% abaixo do topo de R\$ 200 mil, há 31 dias.',
      );
    });
    test('com valores ocultos, o percentual fica e o dinheiro some', () {
      final text = told([100000, 200000, 190000], masked: true);
      expect(text, startsWith('5,0% abaixo do topo'));
      expect(text, isNot(contains('200')));
    });
    test('no topo e sem histórico', () {
      expect(told([100, 150, 200]), startsWith('No topo desde '));
      expect(told([100]), 'Ainda sem histórico para medir o topo.');
    });
  });

  testWidgets('novo topo ganha o selo; abaixo, não', (tester) async {
    await _pump(
      tester,
      CntSummitChart(isMasked: false, data: _points([100, 150, 200])),
    );
    expect(find.text('Novo topo'), findsWidgets);
    await _pump(
      tester,
      CntSummitChart(isMasked: false, data: _points([100, 200, 190])),
    );
    expect(find.text('Novo topo'), findsNothing);
  });

  testWidgets('o período não muda o topo de que a frase fala', (tester) async {
    final all = _points([100000, 400000, 150000, 180000, 170000, 160000]);
    await _pump(
      tester,
      CntSummitChart(
        isMasked: false,
        data: all.sublist(2),
        summit: WealthPoint.highWater(all),
      ),
      readings: true,
    );
    expect(
      find.textContaining('60,0% abaixo do topo', findRichText: true),
      findsOneWidget,
    );
    final frame = tester.widget<CntChartFrame>(find.byType(CntChartFrame));
    expect(frame.marks.whereType<CntTopMark>(), isEmpty);
    expect(frame.moment, isNull);
  });

  testWidgets('um ponto e série com lacuna não quebram o desenho', (
    tester,
  ) async {
    for (final values in <List<double?>>[
      [],
      [100],
      [100, null, null, 200, 150],
    ]) {
      await _pump(
        tester,
        CntSummitChart(isMasked: false, data: _points(values)),
      );
      expect(tester.takeException(), isNull);
      await _pump(
        tester,
        CntSummitChart.compact(isMasked: false, data: _points(values)),
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('o cursor diz a fase só com o tom descontraído', (tester) async {
    for (final playful in [true, false]) {
      await _pump(
        tester,
        CntVoice(
          playful: playful,
          child: CntSummitChart(
            isMasked: false,
            data: _points([100, 200, 150, 160]),
          ),
        ),
      );
      final frame = tester.widget<CntChartFrame>(find.byType(CntChartFrame));
      expect(frame.moment?.call(2), playful ? 'Arrependimento' : null);
      expect(frame.moment?.call(3), playful ? 'Paciência' : null);
    }
  });

  testWidgets('a hachura vai do nível do topo até a linha, e não a passa', (
    tester,
  ) async {
    for (final values in <List<double?>>[
      // Com virada, a curva não passa dos pontos.
      [374500, 388400, 396400, 377100, 361300],
      // Só queda.
      [396400, 388400, 377100, 361300],
      [100, 200, 150, 180, 120, 190],
      [100, 200, 150, null, 170, 120],
    ]) {
      await _pump(
        tester,
        CntSummitChart(isMasked: false, data: _points(values)),
      );
      final chart = find.byType(LineChart);
      final line =
          _painted(tester, chart)
                  .where((call) => call.invocation.memberName == #drawPath)
                  .map((call) => call.invocation.positionalArguments)
                  .firstWhere(
                    (args) => (args[1] as Paint).style == PaintingStyle.stroke,
                  )
                  .first
              as Path;
      final marks = find.byWidgetPredicate(
        (w) => w is CustomPaint && '${w.painter.runtimeType}' == '_Marks',
      );
      final hatch = _painted(tester, marks)
          .where((call) => call.invocation.memberName == #clipPath)
          .map((call) => call.invocation.positionalArguments.first as Path)
          .toList();
      expect(hatch, isNotEmpty);
      final shift = tester.getTopLeft(chart) - tester.getTopLeft(marks);
      final from = hatch.first.getBounds().left;
      var checked = 0;
      for (final metric in line.computeMetrics()) {
        for (var at = 2.0; at < metric.length - 2; at += 2) {
          final point = metric.getTangentForOffset(at)!.position + shift;
          if (point.dx < from + 2) continue;
          final below = point.translate(0, 1);
          expect(
            hatch.any((path) => path.contains(below)),
            isFalse,
            reason: '$values: hachura abaixo da linha em $point',
          );
          // Junto do topo, o vão tem menos de 1 px.
          if (point.dy - hatch.first.getBounds().top > 2) {
            expect(
              hatch.any((path) => path.contains(point.translate(0, -1))),
              isTrue,
              reason: '$values: vão sem hachura em $point',
            );
          }
          checked++;
        }
      }
      expect(checked, greaterThan(20));
    }
  });

  testWidgets('o rótulo do topo não encosta no halo da compra', (tester) async {
    for (final scale in [1.0, 1.5]) {
      await _pump(
        tester,
        MediaQuery.withClampedTextScaling(
          minScaleFactor: scale,
          maxScaleFactor: scale,
          child: CntSummitChart(
            isMasked: false,
            data: _points([374500, 388400, 396400, 377100, 361300]),
            pins: [
              CntSummitPin(
                2,
                nearTop: true,
                spoken: 'Maior patrimônio',
                label: (_) => const Text('Maior patrimônio'),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final pins = find.byWidgetPredicate(
        (w) => w is CustomPaint && '${w.painter.runtimeType}' == '_Pins',
      );
      final halo = _painted(tester, pins)
          .where((call) => call.invocation.memberName == #drawCircle)
          .map((call) => call.invocation.positionalArguments)
          .firstWhere((args) => args[1] == CntSize.pinHalo / 2);
      final top =
          tester.getTopLeft(pins).dy +
          (halo.first as Offset).dy -
          CntSize.pinHalo / 2;
      final label = tester.getRect(
        find.textContaining('TOPO', findRichText: true),
      );
      expect(top - label.bottom, greaterThanOrEqualTo(CntSpace.x1 - .01));
    }
  });

  testWidgets('a compacta tem 120 de altura e nenhum cursor', (tester) async {
    await _pump(
      tester,
      CntSummitChart.compact(isMasked: false, data: _points([100, 200, 150])),
    );
    expect(find.byType(CntChartFrame), findsNothing);
    expect(
      find.byWidgetPredicate((w) => w is CustomPaint && w.size.height == 120),
      findsOneWidget,
    );
  });

  testWidgets('o alfinete sob o cursor mostra a compra', (tester) async {
    final label = CntPurchaseLabel(
      date: DateTime(2026, 2, 14),
      quantity: 100,
      price: 9.38,
      changePct: 12.4,
      nearTop: true,
    );
    await _pump(
      tester,
      CntVoice(
        playful: true,
        child: CntSummitChart(
          isMasked: false,
          data: _points([100, 200, 150, 160]),
          pins: [
            CntSummitPin(
              1,
              nearTop: true,
              spoken: label.spoken(masked: false),
              label: (_) => label,
            ),
          ],
        ),
      ),
    );
    final area = tester.getRect(find.byType(LineChart));
    // O segundo dos quatro pontos, a um terço da largura.
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer();
    addTearDown(mouse.removePointer);
    await mouse.moveTo(area.centerLeft + Offset(area.width / 3, 0));
    await tester.pumpAndSettle();
    expect(find.text('Você comprou aqui'), findsOneWidget);
    expect(find.text('100 a R\$\u00a09,38'), findsOneWidget);
  });

  group('métrica', () {
    testWidgets('diz a distância, no topo ou o motivo', (tester) async {
      for (final (values, value, caption) in [
        ([100000.0, 200000.0, 190000.0], '5,0%', 'R\$ 200 mil'),
        ([100000.0, 190000.0, 200000.0], 'No topo', ''),
        ([100000.0], '—', 'Ainda sem histórico'),
      ]) {
        await _pump(
          tester,
          CntSummitMetric(WealthPoint.highWater(_points(values))),
        );
        expect(find.text('Distância do topo'), findsOneWidget);
        expect(find.text(value), findsOneWidget);
        if (caption.isNotEmpty) {
          expect(find.textContaining(caption), findsOneWidget);
        }
      }
    });
    testWidgets('oculta o dinheiro e não o percentual', (tester) async {
      await _pump(
        tester,
        CntSummitMetric(WealthPoint.highWater(_points([1e5, 2e5, 1.9e5]))),
        masked: true,
      );
      expect(find.text('5,0%'), findsOneWidget);
      expect(find.textContaining('200'), findsNothing);
    });
  });

  testWidgets('a frase da marca só abre a etiqueta no tom descontraído', (
    tester,
  ) async {
    for (final playful in [true, false]) {
      await _pump(
        tester,
        CntVoice(
          playful: playful,
          child: CntPurchaseLabel(
            date: DateTime(2026, 3, 14),
            quantity: 100,
            price: 9.38,
            nearTop: true,
          ),
        ),
      );
      expect(
        find.text('Você comprou aqui'),
        playful ? findsOneWidget : findsNothing,
      );
      expect(find.textContaining('14/03/2026'), findsOneWidget);
    }
  });

  testWidgets('a etiqueta oculta quantidade e preço, não a variação', (
    tester,
  ) async {
    final label = CntPurchaseLabel(
      date: DateTime(2026, 3, 14),
      quantity: 100,
      price: 9.38,
      changePct: 12.4,
      nearTop: true,
    );
    await _pump(tester, label, masked: true);
    expect(find.textContaining('9,38', findRichText: true), findsNothing);
    expect(find.textContaining('12,4', findRichText: true), findsOneWidget);
    expect(find.textContaining('14/03/2026'), findsOneWidget);
    expect(label.spoken(masked: true), isNot(contains('9,38')));
  });
}
