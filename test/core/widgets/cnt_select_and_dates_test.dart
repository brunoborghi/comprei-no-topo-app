import 'dart:ui' show Tristate;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    Widget child, {
    double width = 600,
    double scale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.light(),
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(width, 800),
            textScaler: TextScaler.linear(scale),
          ),
          child: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    );
  }

  const options = {'acoes': 'Ações', 'fiis': 'FIIs', 'etfs': 'ETFs'};

  testWidgets('Seleção por teclado, grupos e foco de volta', (tester) async {
    final handle = tester.ensureSemantics();
    String? value;
    await show(
      tester,
      StatefulBuilder(
        builder: (context, set) => CntSelectField<String>(
          label: 'Classe',
          options: options,
          placeholder: 'Escolha',
          groups: const {
            'Renda variável': ['acoes', 'fiis'],
            'Fundos': ['etfs'],
          },
          value: value,
          onChanged: (next) => set(() => value = next),
        ),
      ),
    );
    expect(find.text('Escolha'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    final trigger = FocusManager.instance.primaryFocus;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(find.text('Fundos'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(value, 'fiis');
    expect(FocusManager.instance.primaryFocus, trigger);

    await tester.tap(find.text('FIIs'));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('FIIs').last),
      isSemantics(
        hasCheckedState: true,
        isChecked: true,
        isInMutuallyExclusiveGroup: true,
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Fundos'), findsNothing);
    expect(value, 'fiis');
    handle.dispose();
  });

  testWidgets('Desabilitado não abre; fora do poço há anel próprio', (
    tester,
  ) async {
    await show(
      tester,
      Column(
        children: [
          CntSelectField<String>(
            label: 'Classe',
            options: options,
            value: 'fiis',
            enabled: false,
            onChanged: (_) {},
          ),
          CntDropdown<String?>(
            value: null,
            onChanged: (_) {},
            items: const [
              DropdownMenuItem(value: null, child: Text('Nenhuma')),
              DropdownMenuItem(value: 'a', child: Text('Conta A')),
            ],
          ),
        ],
      ),
    );
    await tester.tap(find.text('FIIs'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('ETFs'), findsNothing);
    expect(find.text('Nenhuma'), findsOneWidget, reason: 'Nulo é um valor');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(
      tester
          .widget<CntFocusRing>(
            find.descendant(
              of: find.byType(CntDropdown<String?>),
              matching: find.byType(CntFocusRing),
            ),
          )
          .focused,
      isTrue,
    );
  });

  final input = find.byType(EditableText);
  String text(WidgetTester tester) =>
      tester.widget<EditableText>(input.first).controller.text;

  testWidgets('Data digitada, colada, incompleta e fora do período', (
    tester,
  ) async {
    DateTime? value;
    await show(
      tester,
      StatefulBuilder(
        builder: (context, set) => CntDateField(
          label: 'Data',
          value: value,
          firstDate: DateTime(2020),
          lastDate: DateTime(2026, 12, 31),
          onChanged: (next) => set(() => value = next),
          onCleared: () => set(() => value = null),
        ),
      ),
    );
    await tester.tap(input);
    for (final (typed, shown) in [
      ('1', '1'),
      ('1/', '01/'),
      ('01/3', '01/3'),
      ('01/3/', '01/03/'),
      ('01/03/2', '01/03/2'),
    ]) {
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: typed,
          selection: TextSelection.collapsed(offset: typed.length),
        ),
      );
      await tester.pump();
      expect(text(tester), shown);
    }
    expect(value, isNull);
    for (final (pasted, date) in [
      ('12032026', DateTime(2026, 3, 12)),
      ('2025-06-13', DateTime(2025, 6, 13)),
      ('3.4.2024', DateTime(2024, 4, 3)),
    ]) {
      await tester.enterText(input, pasted);
      await tester.pump();
      expect(value, date, reason: pasted);
    }
    // A data anterior deixa de valer e o aviso só vem ao sair.
    await tester.enterText(input, '3102');
    await tester.pump();
    expect(value, isNull);
    expect(text(tester), '31/02');
    expect(find.textContaining('Use uma data'), findsNothing);
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pump();
    expect(find.textContaining('Use uma data'), findsOneWidget);
    await tester.enterText(input, '01/01/2019');
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pump();
    expect(value, isNull);
    expect(
      find.text('Escolha uma data entre 01/01/2020 e 31/12/2026.'),
      findsOneWidget,
    );
    await tester.enterText(input, '01/01/2021');
    await tester.pump();
    expect(find.textContaining('Escolha uma data'), findsNothing);
    expect(value, DateTime(2021));
  });

  for (final (width, scale, paired) in [
    (324.0, 1.0, true),
    (300.0, 1.0, false),
    (324.0, 2.0, false),
  ]) {
    testWidgets('Período em $width px, texto $scale', (tester) async {
      CntDateSpan value = (from: null, to: null);
      await show(
        tester,
        StatefulBuilder(
          builder: (context, set) => CntDateRange(
            value: value,
            onChanged: (next) => set(() => value = next),
            firstDate: DateTime(2020),
            lastDate: DateTime(2026, 5, 20),
            today: DateTime(2026, 5, 20),
          ),
        ),
        width: width,
        scale: scale,
      );
      expect(tester.takeException(), isNull);
      bool chosen(String label) =>
          tester.getSemantics(find.text(label)).flagsCollection.isSelected ==
          Tristate.isTrue;
      expect(chosen('Tudo'), isTrue);
      expect(
        tester.getTopLeft(find.text('De')).dy ==
            tester.getTopLeft(find.text('Até')).dy,
        paired,
      );
      await tester.tap(find.text('Mês anterior'));
      await tester.pump();
      expect(value, (from: DateTime(2026, 4), to: DateTime(2026, 4, 30)));
      await tester.tap(find.text('Este mês'));
      await tester.pump();
      expect(value.to, DateTime(2026, 5, 20), reason: 'Para no limite');
      expect(chosen('Este mês'), isTrue);
      await tester.ensureVisible(input.last);
      await tester.enterText(input.last, '01/04/2026');
      await tester.pump();
      expect(chosen('Este mês'), isFalse);
      expect(CntDateRange.isValid(value), isFalse);
      expect(find.textContaining('igual ou posterior'), findsOneWidget);
    });
  }
}
