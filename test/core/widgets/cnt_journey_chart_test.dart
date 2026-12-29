import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_journey_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_summit_chart.dart'
    show WealthPoint;
import 'package:comprei_no_topo_app/core/widgets/cnt_journey_pin.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';

final _data = [
  for (final (i, value) in <double?>[10, 20, null, 40, 30].indexed)
    WealthPoint(label: 'm$i', wealth: value, date: DateTime.utc(2025, 11 + i)),
];
const _pins = <CntJourneyMonth>[
  (index: 1, group: CntJourneyGroup.marks, count: 1),
  (index: 3, group: CntJourneyGroup.tops, count: 4),
];

void main() {
  late ValueNotifier<int?> reading;
  int? selected;

  setUp(() {
    selected = null;
    reading = ValueNotifier(null);
    addTearDown(reading.dispose);
  });

  Future<Rect> show(WidgetTester tester, {bool still = true}) async {
    final privacy = await testPrivacy();
    addTearDown(privacy.close);
    await tester.pumpWidget(
      cntApp(
        CntJourneyChart(
          data: _data,
          pins: _pins,
          selected: 3,
          onSelected: (i) => selected = i,
          reading: reading,
          label: 'Patrimônio',
          describe: (i) => 'mês $i',
        ),
        privacy: privacy,
        still: still,
      ),
    );
    return tester.getRect(find.byType(CntJourneyChart));
  }

  CntJourneyGeometry plot(Size size, {bool small = false}) =>
      CntJourneyGeometry([for (final p in _data) p.wealth], size, small: small);

  test('o topo cabe com o alfinete mais alto, e a base é zero', () {
    for (final small in [true, false]) {
      final g = plot(const Size(600, 300), small: small);
      expect(g.at(3).dy, g.area.top);
      expect(g.y(0), g.area.bottom);
      expect(g.at(1).dy, closeTo((g.area.top + g.area.bottom) / 2, .001));
      expect(g.area.top, greaterThan(CntJourneyPin.stemLong + CntSize.logoXs));
    }
  });

  test('o mês lido pula a lacuna e a linha se divide nela', () {
    final g = plot(const Size(600, 300));
    expect(g.monthAt(-50), 0);
    expect(g.monthAt(g.x(2) - 1), 1);
    expect(g.monthAt(g.x(2) + 1), 3);
    expect(g.monthAt(900), 4);
    expect(g.runs.map((run) => run.length), [2, 2]);
    expect((g.first, g.last), (0, 4));
  });

  test('sem saldo nenhum, não há leitura', () {
    final g = CntJourneyGeometry(const [null, null], const Size(600, 300));
    expect(
      (g.first, g.last, g.monthAt(10), g.runs.length),
      (null, null, null, 0),
    );
  });

  test('o toque acha a cabeça do alfinete, e não a haste do vizinho', () {
    final g = plot(const Size(600, 300));
    final head = g.at(1).translate(10, -CntJourneyPin.stemShort - 14);
    expect(g.pinAt(head, _pins), 1);
    expect(g.pinAt(g.at(0), _pins), isNull);
  });

  test('o nome do topo sabe onde há alfinete', () {
    final g = plot(const Size(600, 300));
    const low = <CntJourneyMonth>[
      (index: 0, group: CntJourneyGroup.marks, count: 1),
    ];
    expect(g.pinnedAt(g.x(3) - 40, g.x(3), _pins), isTrue);
    expect(g.pinnedAt(0, 100, low), isFalse);
  });

  testWidgets('o ponteiro lê o mês e, ao sair, volta a hoje', (tester) async {
    final box = await show(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(box.centerLeft + const Offset(30, 0));
    expect(reading.value, 0);
    await mouse.moveTo(box.bottomRight + const Offset(50, 50));
    await tester.pump();
    expect(reading.value, isNull);
  });

  testWidgets('o dedo arrastado lê o mês e, ao soltar, volta a hoje', (
    tester,
  ) async {
    final box = await show(tester);
    final finger = await tester.startGesture(box.center);
    await finger.moveBy(const Offset(40, 0));
    await finger.moveTo(box.centerRight - const Offset(10, 0));
    expect(reading.value, 4);
    await finger.up();
    expect(reading.value, isNull);
    expect(selected, isNull);
  });

  testWidgets('tocar o alfinete escolhe o mês', (tester) async {
    final box = await show(tester);
    final g = plot(box.size);
    await tester.tapAt(box.topLeft + g.at(1).translate(0, -40));
    expect(selected, 1);
  });

  testWidgets('as setas andam pelos meses com saldo', (tester) async {
    await show(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    for (final (key, month) in [
      (LogicalKeyboardKey.arrowLeft, 3),
      (LogicalKeyboardKey.arrowLeft, 1),
      (LogicalKeyboardKey.home, 0),
      (LogicalKeyboardKey.arrowLeft, 0),
      (LogicalKeyboardKey.end, 4),
      (LogicalKeyboardKey.escape, null),
    ]) {
      await tester.sendKeyEvent(key);
      expect(reading.value, month);
    }
  });

  testWidgets('o leitor de tela acha os meses e os alfinetes', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(tester);
    final chart = tester.getSemantics(find.bySemanticsLabel('Patrimônio'));
    expect(chart.value, 'mês 4');
    expect(chart.decreasedValue, 'mês 3');
    final pin = tester.getSemantics(
      find.bySemanticsLabel('Fevereiro de 2026, 4 marcos'),
    );
    expect(
      pin,
      isSemantics(isButton: true, isSelected: true, hasTapAction: true),
    );
    semantics.dispose();
  });

  testWidgets(
    'só o ponto de hoje fica em laço, e nada com movimento reduzido',
    (tester) async {
      await show(tester);
      expect(tester.hasRunningAnimations, isFalse);
      await show(tester, still: false);
      await tester.pump(const Duration(seconds: 5));
      expect(tester.hasRunningAnimations, isTrue);
    },
  );
}
