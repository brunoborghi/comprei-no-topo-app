import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(1200, 800),
    double scale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.light(),
        home: MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(scale),
          ),
          child: Scaffold(
            body: Padding(padding: const EdgeInsets.all(16), child: child),
          ),
        ),
      ),
    );
  }

  String text(WidgetTester tester) =>
      tester.widget<EditableText>(find.byType(EditableText)).controller.text;

  /// Digita tecla a tecla, como o teclado do sistema.
  Future<void> type(WidgetTester tester, String keys) async {
    for (final key in keys.split('')) {
      final value = tester
          .widget<EditableText>(find.byType(EditableText))
          .controller
          .value;
      final at = value.selection.isValid
          ? value.selection
          : TextSelection.collapsed(offset: value.text.length);
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: value.text.replaceRange(at.start, at.end, key),
          selection: TextSelection.collapsed(offset: at.start + 1),
        ),
      );
      await tester.pump();
    }
  }

  testWidgets('Com várias linhas o campo cresce até o limite e depois rola', (
    tester,
  ) async {
    final text = TextEditingController(text: 'a');
    addTearDown(text.dispose);
    await show(
      tester,
      CntTextField(
        label: 'Texto',
        controller: text,
        minLines: 2,
        maxLines: 4,
        autocorrect: false,
      ),
    );
    double height() => tester.getSize(find.byType(EditableText)).height;
    final two = height();
    text.text = 'a\nb\nc\nd';
    await tester.pump();
    expect(height(), two * 2);
    text.text = 'a\nb\nc\nd\ne\nf';
    await tester.pump();
    expect(height(), two * 2);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect((field.autocorrect, field.enableSuggestions), (false, false));
    expect(tester.takeException(), isNull);
  });

  test('Leitura de valor colado', () {
    for (final (raw, value) in [
      ('1.234,56', 1234.56),
      (r'R$ 1.234,56', 1234.56),
      (r'US$ 1,234.56', 1234.56),
      ('1234.5', 1234.5),
      ('1.234', 1234.0),
      ('12.345.678', 12345678.0),
      ('1,234,567', 1234567.0),
      ('0.125', 0.125),
      ('0,0425', 0.0425),
      ('−3,5%', -3.5),
      ('12,', 12.0),
      ('abc', null),
      ('', null),
      ('1-2', null),
    ]) {
      expect(parsePastedNumber(raw), value, reason: raw);
    }
  });

  testWidgets('Formata ao sair e aceita ponto e vírgula como decimal', (
    tester,
  ) async {
    double? value;
    final node = FocusNode();
    addTearDown(node.dispose);
    await show(
      tester,
      StatefulBuilder(
        builder: (context, set) => CntNumberField(
          label: 'Preço',
          value: value,
          focusNode: node,
          onChanged: (next) => set(() => value = next),
        ),
      ),
    );
    for (final keys in ['1234.5', '1234,5']) {
      node.requestFocus();
      await tester.pump();
      await tester.enterText(find.byType(EditableText), '');
      await type(tester, keys);
      expect(text(tester), '1234,5');
      expect(value, 1234.5);
      node.unfocus();
      await tester.pump();
      expect(text(tester), '1.234,50');
    }
    // A segunda vírgula, a terceira casa e a letra não entram.
    node.requestFocus();
    await tester.pump();
    expect(text(tester), '1234,50');
    await type(tester, ',9x');
    expect(text(tester), '1234,50');

    await tester.enterText(find.byType(EditableText), r'R$ 2.500,75');
    expect(value, 2500.75);
    await tester.enterText(find.byType(EditableText), '');
    expect(value, isNull);
    node.unfocus();
    await tester.pump();
    expect(text(tester), '');
  });

  testWidgets('Casas decimais escolhidas, sem cortar nem inventar', (
    tester,
  ) async {
    double? value = 12.346;
    final node = FocusNode();
    addTearDown(node.dispose);
    Future<void> field({int? decimals = 12, CntNumberKind? kind}) => show(
      tester,
      StatefulBuilder(
        builder: (context, set) => CntNumberField(
          label: 'Preço',
          kind: kind ?? CntNumberKind.money,
          decimals: decimals,
          value: value,
          focusNode: node,
          onChanged: (next) => set(() => value = next),
        ),
      ),
    );
    Future<void> leave() async {
      node.unfocus();
      await tester.pump();
    }

    await field();
    expect(text(tester), '12,346');
    for (final (keys, read, shown) in [
      ('12.346', 12.346, '12,346'),
      ('0,0000123456', .0000123456, '0,0000123456'),
      ('123456,789', 123456.789, '123.456,789'),
      ('1.250,50', 1250.5, '1.250,50'),
      ('1.250.000,5', 1250000.5, '1.250.000,50'),
      ('7,', 7.0, '7,00'),
    ]) {
      node.requestFocus();
      await tester.pump();
      await tester.enterText(find.byType(EditableText), '');
      await type(tester, keys);
      expect(value, read, reason: keys);
      await leave();
      expect(text(tester), shown, reason: keys);
    }

    value = 1234;
    await field(kind: CntNumberKind.quantity);
    await leave();
    expect(text(tester), '1.234');

    // Em centavos, o ponto antes de três algarismos é milhar.
    await field(decimals: null);
    for (final (keys, read) in [
      ('1.000', 1000.0),
      ('1.250,50', 1250.5),
      ('12.5', 12.5),
      ('1,256', 1.25),
    ]) {
      node.requestFocus();
      await tester.pump();
      await tester.enterText(find.byType(EditableText), '');
      await type(tester, keys);
      expect(value, read, reason: keys);
      await leave();
    }
    // Colado, o meio centavo vai para o par.
    for (final (pasted, read) in [
      ('0,125', .12),
      ('0,135', .14),
      ('1,005', 1.0),
      ('0,126', .13),
      ('30,8649', 30.86),
    ]) {
      await tester.enterText(find.byType(EditableText), '');
      await tester.enterText(find.byType(EditableText), pasted);
      expect(value, read, reason: pasted);
    }
  });

  testWidgets('Setas somam um passo, com Shift dez, e respeitam o mínimo', (
    tester,
  ) async {
    double? value = 5;
    await show(
      tester,
      StatefulBuilder(
        builder: (context, set) => CntNumberField(
          label: 'Quantidade',
          kind: CntNumberKind.quantity,
          stepper: true,
          value: value,
          onChanged: (next) => set(() => value = next),
        ),
      ),
    );
    await tester.tap(find.byType(EditableText));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    expect(value, 6);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    expect(value, 16);
    for (var i = 0; i < 3; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    }
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(value, 0);
    await tester.tap(find.byTooltip('Aumentar Quantidade'));
    await tester.pump();
    expect(value, 1);
    await tester.tap(find.byTooltip('Diminuir Quantidade'));
    await tester.pump();
    expect(value, 0);
  });

  testWidgets('Sinal só com mínimo negativo e valor de fora reformata', (
    tester,
  ) async {
    Widget field(double? value, {double? min = 0}) => CntNumberField(
      label: 'Variação',
      kind: CntNumberKind.percent,
      min: min,
      value: value,
      onChanged: (_) {},
    );
    await show(tester, field(0.0425));
    expect(text(tester), '0,04');
    await show(tester, field(-1234.5, min: null));
    expect(text(tester), '−1.234,50');
    await tester.enterText(find.byType(EditableText), '-7,25');
    expect(text(tester), '−7,25');
    await show(tester, field(1, min: 0));
    await tester.enterText(find.byType(EditableText), '-7,25');
    expect(text(tester), isNot(contains('−')));
  });

  testWidgets('O erro ocupa a linha da ajuda e o foco não desloca', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    Widget field(String? error) => Column(
      children: [
        CntTextField(label: 'Nome', error: error, optional: true),
        const Text('Abaixo'),
      ],
    );
    await show(tester, field(null));
    final below = tester.getTopLeft(find.text('Abaixo')).dy;
    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Abaixo')).dy, below);
    await show(tester, field('Informe um nome.'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Abaixo')).dy, below);
    expect(find.byIcon(LucideIcons.circleAlert), findsOneWidget);
    expect(
      tester.getSemantics(find.text('Informe um nome.')),
      isSemantics(label: 'Informe um nome.', isLiveRegion: true),
    );
    expect(find.text('Nome (opcional)'), findsOneWidget);
    expect(find.bySemanticsLabel('Nome, opcional'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('Limpar, mostrar, somente leitura e desabilitado', (
    tester,
  ) async {
    final changes = <String>[];
    final controller = TextEditingController(text: 'segredo');
    addTearDown(controller.dispose);
    await show(
      tester,
      CntTextField(
        label: 'Chave',
        controller: controller,
        clearable: true,
        sensitive: true,
        onChanged: changes.add,
      ),
    );
    bool hidden() =>
        tester.widget<EditableText>(find.byType(EditableText)).obscureText;
    expect(hidden(), isTrue);
    await tester.tap(find.byTooltip('Mostrar Chave'));
    await tester.pump();
    expect(hidden(), isFalse);
    await tester.tap(find.byTooltip('Limpar Chave'));
    await tester.pump();
    expect(changes, ['']);
    expect(find.byTooltip('Limpar Chave'), findsNothing);

    controller.text = 'fixo';
    await show(
      tester,
      CntTextField(
        label: 'Chave',
        controller: controller,
        clearable: true,
        readOnly: true,
      ),
    );
    expect(find.byIcon(LucideIcons.lock), findsOneWidget);
    expect(find.byTooltip('Limpar Chave'), findsNothing);
    await show(
      tester,
      CntTextField(label: 'Chave', controller: controller, enabled: false),
    );
    await tester.tap(find.byType(EditableText), warnIfMissed: false);
    await tester.pump();
    expect(tester.testTextInput.hasAnyClients, isFalse);
  });

  testWidgets('A busca espera a digitação; limpar e enviar valem na hora', (
    tester,
  ) async {
    final searches = <String>[];
    await show(
      tester,
      CntSearchField(hint: 'Buscar ativo', onSearch: searches.add),
    );
    final input = find.byType(EditableText);
    await tester.enterText(input, 'pe');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.enterText(input, 'petr ');
    await tester.pump(const Duration(milliseconds: 299));
    expect(searches, isEmpty);
    await tester.pump(const Duration(milliseconds: 1));
    expect(searches, ['petr']);
    await tester.enterText(input, 'petr4');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    expect(searches, ['petr', 'petr4']);
    await tester.pump();
    await tester.tap(find.byTooltip('Limpar busca'));
    await tester.pump(const Duration(seconds: 1));
    expect(searches, ['petr', 'petr4', '']);
  });

  testWidgets('A busca sem borda usa o papel command e limpa', (tester) async {
    final typed = <String>[];
    await show(
      tester,
      CntSearchField.command(
        hint: 'Ativo, seção ou ação',
        onChanged: typed.add,
      ),
    );
    expect(find.byType(CntFieldWell), findsNothing);
    final input = tester.widget<TextField>(find.byType(TextField));
    expect(input.style!.fontSize, 17);
    expect(input.decoration!.border, InputBorder.none);
    expect(tester.getSize(find.byType(CntSearchField)).height, 52);
    expect(find.byTooltip('Limpar busca'), findsNothing);
    await tester.enterText(find.byType(TextField), 'petr');
    await tester.pump();
    await tester.tap(find.byTooltip('Limpar busca'));
    await tester.pump();
    expect(typed, ['petr', '']);
  });

  testWidgets('Alturas por largura e texto a 200% sem corte', (tester) async {
    double well(WidgetTester tester) => tester
        .getSize(
          find
              .ancestor(
                of: find.byType(TextField),
                matching: find.byType(AnimatedContainer),
              )
              .first,
        )
        .height;
    const field = CntNumberField(
      label: 'Aporte por mês',
      helper: 'Valor que entra todo mês, sem contar proventos.',
      stepper: true,
      value: 1234.5,
      onChanged: _ignore,
    );
    await show(tester, field);
    expect(well(tester), 40);
    await show(tester, field, size: const Size(390, 800));
    await tester.pumpAndSettle();
    expect(well(tester), 48);
    await show(tester, field, size: const Size(320, 800), scale: 2);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(well(tester), greaterThan(60));
  });
}

void _ignore(double? _) {}
