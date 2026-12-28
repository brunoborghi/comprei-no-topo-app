import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_slider_field.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> show(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      theme: CntTheme.light(),
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: 400, child: child),
        ),
      ),
    ),
  );

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  group('Deslizante', () {
    late List<double> moved, computed;
    late double value;
    Future<void> field(
      WidgetTester tester, {
      bool editable = false,
      bool enabled = true,
    }) {
      moved = [];
      computed = [];
      value = 50;
      return show(
        tester,
        StatefulBuilder(
          builder: (context, set) => CntSliderField(
            label: 'Taxa',
            value: value,
            min: 0,
            max: 100,
            divisions: 100,
            editable: editable,
            format: (v) => CntFormat.percent(v, decimals: 0),
            onChanged: moved.add,
            onChangeEnd: !enabled
                ? null
                : (next) {
                    computed.add(next);
                    set(() => value = next);
                  },
          ),
        ),
      );
    }

    testWidgets('o arraste muda o rótulo e só calcula ao soltar', (
      tester,
    ) async {
      await field(tester);
      expect(find.text('50%'), findsOneWidget);
      final drag = await tester.startGesture(
        tester.getCenter(find.byType(Slider)),
      );
      for (var i = 0; i < 4; i++) {
        await drag.moveBy(const Offset(20, 0));
        await tester.pump();
      }
      expect(moved, isNotEmpty);
      expect(find.text('50%'), findsNothing);
      expect(find.text('${moved.last.round()}%'), findsOneWidget);
      expect(computed, isEmpty);
      await drag.up();
      await tester.pumpAndSettle();
      expect(computed, [moved.last]);
    });

    testWidgets('setas andam um passo e Page Up e Page Down, dez', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await field(tester);
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(computed.last, closeTo(51, 1e-6));
      await press(tester, LogicalKeyboardKey.pageUp);
      expect(computed.last, closeTo(61, 1e-6));
      await press(tester, LogicalKeyboardKey.pageDown);
      await press(tester, LogicalKeyboardKey.pageDown);
      expect(computed.last, closeTo(41, 1e-6));
      expect(
        tester.getSemantics(find.byType(Slider)),
        isSemantics(label: 'Taxa', value: '41%', isSlider: true),
      );
      handle.dispose();
    });

    testWidgets('o número exato vale ao enviar', (tester) async {
      await field(tester, editable: true);
      await tester.enterText(find.byType(EditableText), '73');
      await tester.pump();
      expect(computed, isEmpty);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(computed, [73]);
      expect(tester.widget<Slider>(find.byType(Slider)).value, 73);
    });

    testWidgets('desabilitado não se move', (tester) async {
      await field(tester, enabled: false);
      await tester.drag(find.byType(Slider), const Offset(60, 0));
      await tester.pumpAndSettle();
      expect(moved, isEmpty);
      expect(find.text('50%'), findsOneWidget);
    });
  });

  testWidgets('Caixa: três estados, linha inteira e espaço', (tester) async {
    final handle = tester.ensureSemantics();
    bool? value;
    await show(
      tester,
      StatefulBuilder(
        builder: (context, set) => CntCheckbox(
          label: 'FIIs',
          value: value,
          onChanged: (next) => set(() => value = next),
        ),
      ),
    );
    final node = find.byType(CntCheckbox);
    expect(
      tester.getSemantics(node),
      isSemantics(label: 'FIIs', isCheckStateMixed: true, isEnabled: true),
    );
    expect(tester.getSize(node).height, greaterThanOrEqualTo(44));
    await tester.tap(find.text('FIIs'));
    await tester.pumpAndSettle();
    expect(value, isTrue);
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.space);
    expect(value, isFalse);
    expect(
      tester.getSemantics(node),
      isSemantics(label: 'FIIs', hasCheckedState: true, isChecked: false),
    );
    handle.dispose();
  });

  const options = {'a': 'Um', 'b': 'Dois', 'c': 'Três'};
  for (final chips in [false, true]) {
    testWidgets('${chips ? 'Chips' : 'Opções'}: uma parada de Tab e setas', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var value = 'b';
      void Function(String) change(StateSetter set) =>
          (next) => set(() => value = next);
      await show(
        tester,
        StatefulBuilder(
          builder: (context, set) => chips
              ? CntChoiceChips<String>(
                  label: 'Grupo',
                  options: options,
                  value: value,
                  onChanged: change(set),
                )
              : CntRadioGroup<String>(
                  label: 'Grupo',
                  options: options,
                  value: value,
                  onChanged: change(set),
                ),
        ),
      );
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(value, 'c');
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(value, 'a', reason: 'Dá a volta');
      await press(tester, LogicalKeyboardKey.end);
      expect(value, 'c');
      await tester.tap(find.text('Dois'));
      await tester.pumpAndSettle();
      expect(value, 'b');
      expect(
        tester.getSemantics(find.text('Dois')),
        isSemantics(
          label: 'Dois',
          isChecked: true,
          hasCheckedState: true,
          isInMutuallyExclusiveGroup: true,
        ),
      );
      handle.dispose();
    });
  }

  testWidgets('Interruptor: alvo de 44, um anúncio e desabilitado', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var value = false;
    await show(
      tester,
      StatefulBuilder(
        builder: (context, set) => Column(
          children: [
            CntSwitch(
              label: 'Avisos',
              value: value,
              onChanged: (next) => set(() => value = next),
            ),
            const CntPreferenceSwitch(
              title: 'Tema',
              value: true,
              onChanged: null,
            ),
          ],
        ),
      ),
    );
    final target = find.byType(CntSwitch);
    expect(tester.getSize(target).height, greaterThanOrEqualTo(44));
    await tester.tap(target);
    await tester.pumpAndSettle();
    expect(value, isTrue);
    expect(
      tester.getSemantics(target),
      isSemantics(label: 'Avisos', hasToggledState: true, isToggled: true),
    );
    expect(
      tester.getSemantics(find.byType(CntPreferenceSwitch)),
      isSemantics(label: 'Tema', isToggled: true, isEnabled: false),
    );
    handle.dispose();
  });

  testWidgets('Chip: X próprio, só X e desabilitado', (tester) async {
    var taps = 0, removed = 0;
    await show(
      tester,
      Wrap(
        children: [
          CntFilterChip(
            label: 'FIIs',
            selected: true,
            removeTooltip: 'Remover FIIs',
            onTap: () => taps++,
            onRemove: () => removed++,
          ),
          CntFilterChip(
            label: 'ETFs',
            selected: true,
            removeTooltip: 'Remover ETFs',
            onTap: null,
            onRemove: () => removed++,
          ),
          CntFilterChip(
            label: 'BDRs',
            selected: false,
            enabled: false,
            onTap: () => taps++,
          ),
        ],
      ),
    );
    await tester.tap(find.text('FIIs'));
    expect((taps, removed), (1, 0));
    await tester.tap(find.byTooltip('Remover FIIs'));
    expect((taps, removed), (1, 1));
    expect(
      tester.getSize(find.byTooltip('Remover FIIs')).height,
      greaterThanOrEqualTo(44),
    );
    await tester.tap(find.text('ETFs'), warnIfMissed: false);
    await tester.tap(find.text('BDRs'), warnIfMissed: false);
    expect((taps, removed), (1, 1));
    await tester.tap(find.byTooltip('Remover ETFs'));
    expect((taps, removed), (1, 2));
  });
}
