import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_combobox.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _all = [
  for (final (ticker, name) in [
    ('ALFA3', 'Alfa Energia'),
    ('BETA4', 'Beta Bancos'),
    ('LUME11', 'Lume Logística'),
  ])
    CntSuggestion(value: ticker, title: ticker, subtitle: name),
];

class _Host extends StatefulWidget {
  const _Host({required this.log, this.status = CntSuggestionStatus.ready});
  final List<String> log;
  final CntSuggestionStatus status;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  var _found = _all;

  @override
  Widget build(BuildContext context) => CntCombobox<String>(
    label: 'Ativo',
    hint: 'Código ou nome',
    suggestions: _found,
    status: widget.status,
    onSearch: (query) => setState(() {
      widget.log.add('busca $query');
      _found = [
        for (final item in _all)
          if (item.title.startsWith(query.toUpperCase())) item,
      ];
    }),
    onSelected: (value) => widget.log.add('escolha $value'),
    onRetry: () => widget.log.add('de novo'),
    onEmptyAction: (query) => widget.log.add('mercado $query'),
  );
}

void main() {
  late List<String> log;
  setUp(() => log = []);

  Future<void> show(
    WidgetTester tester, {
    CntSuggestionStatus status = CntSuggestionStatus.ready,
    Alignment at = Alignment.topCenter,
    Size size = const Size(1200, 800),
    double scale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(scale),
          ),
          child: Scaffold(
            body: Align(
              alignment: at,
              child: SizedBox(
                width: 300,
                child: _Host(log: log, status: status),
              ),
            ),
          ),
        ),
      ),
    );
  }

  final input = find.byType(EditableText);
  String text(WidgetTester tester) =>
      tester.widget<EditableText>(input).controller.text;
  Future<void> key(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pump();
  }

  testWidgets('Setas percorrem, Enter escolhe e o foco fica no campo', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await show(tester);
    await tester.tap(input);
    await tester.pumpAndSettle();
    expect(find.text('ALFA3'), findsOneWidget);
    expect(find.bySemanticsLabel('3 sugestões'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.arrowDown);
    await key(tester, LogicalKeyboardKey.arrowDown);
    expect(
      tester.getSemantics(find.text('BETA4')),
      isSemantics(isSelected: true, isLiveRegion: true, isButton: true),
    );
    await key(tester, LogicalKeyboardKey.arrowUp);
    await key(tester, LogicalKeyboardKey.arrowUp);
    expect(
      tester.getSemantics(find.text('LUME11')),
      isSemantics(isSelected: true),
    );
    await key(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(log, ['escolha LUME11']);
    expect(text(tester), 'LUME11');
    expect(find.text('ALFA3'), findsNothing);
    expect(tester.widget<EditableText>(input).focusNode.hasFocus, isTrue);
    handle.dispose();
  });

  testWidgets('Esc fecha, mantém o texto e a seta reabre', (tester) async {
    await show(tester);
    await tester.enterText(input, 'be');
    await tester.pump(CntMotion.debounce);
    await tester.pumpAndSettle();
    expect(log, ['busca be']);
    expect(find.text('BETA4'), findsOneWidget);
    expect(find.text('ALFA3'), findsNothing);
    await key(tester, LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('BETA4'), findsNothing);
    expect(text(tester), 'be');
    await key(tester, LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(find.text('BETA4'), findsOneWidget);
    await tester.tapAt(const Offset(1100, 700));
    await tester.pumpAndSettle();
    expect(find.text('BETA4'), findsNothing);
  });

  testWidgets('Voltar do Android fecha só a lista', (tester) async {
    await show(tester);
    await tester.tap(input);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('ALFA3'), findsNothing);
    expect(input, findsOneWidget);
  });

  testWidgets('Toque escolhe', (tester) async {
    await show(tester);
    await tester.tap(input);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beta Bancos'));
    await tester.pumpAndSettle();
    expect(log, ['escolha BETA4']);
  });

  testWidgets('Sem resultado leva ao mercado, também pelo teclado', (
    tester,
  ) async {
    await show(tester);
    await tester.enterText(input, 'zzz');
    await tester.pump(CntMotion.debounce);
    await tester.pumpAndSettle();
    expect(find.text('Nada encontrado para “zzz”'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.arrowDown);
    await key(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(log, ['busca zzz', 'mercado zzz']);
    expect(find.text('Buscar no mercado'), findsNothing);
  });

  testWidgets('Buscando e falha', (tester) async {
    final handle = tester.ensureSemantics();
    await show(tester, status: CntSuggestionStatus.loading);
    await tester.tap(input);
    await tester.pump();
    await tester.pump();
    await tester.pump(CntMotion.regular.base);
    expect(find.bySemanticsLabel('Buscando'), findsOneWidget);
    expect(find.text('ALFA3'), findsNothing);
    await show(tester, status: CntSuggestionStatus.failed);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tentar de novo'));
    expect(log, ['de novo']);
    handle.dispose();
  });

  for (final (at, size, scale) in [
    (Alignment.topCenter, const Size(1200, 800), 1.0),
    (Alignment.bottomCenter, const Size(320, 640), 2.0),
  ]) {
    testWidgets('Lista na largura do campo, $at, texto $scale', (tester) async {
      await show(tester, at: at, size: size, scale: scale);
      await tester.tap(input);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final list = tester.getRect(
        find
            .ancestor(
              of: find.text('ALFA3'),
              matching: find.byType(SingleChildScrollView),
            )
            .first,
      );
      expect(list.width, 300);
      expect(list.height, lessThanOrEqualTo(360));
      expect(list.top, greaterThanOrEqualTo(0));
      expect(list.bottom, lessThanOrEqualTo(size.height));
      final field = tester.getRect(find.byType(TextField));
      expect(list.overlaps(field), isFalse);
    });
  }
}
