import 'dart:ui' show Tristate;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_calendar.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  /// O que `showCntCalendar` devolveu, e se já devolveu.
  late ({bool closed, DateTime? day}) result;

  Future<void> open(
    WidgetTester tester, {
    DateTime? initial,
    DateTime? first,
    DateTime? last,
    bool reduced = true,
    Size size = const Size(1200, 800),
    double scale = 1,
    TargetPlatform platform = TargetPlatform.windows,
  }) async {
    result = (closed: false, day: null);
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark().copyWith(platform: platform),
        builder: (context, page) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: reduced,
            textScaler: TextScaler.linear(scale),
          ),
          child: page!,
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => CntButton(
              label: 'Abrir',
              onPressed: () async {
                final day = await showCntCalendar(
                  context: context,
                  initialDate: initial ?? DateTime(2025, 6, 13, 15, 40),
                  firstDate: first ?? DateTime(2024, 2, 10),
                  lastDate: last ?? DateTime(2026, 8, 20),
                  helpText: 'Data da operação',
                );
                result = (closed: true, day: day);
              },
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  /// Todos os itens que o leitor de tela encontra.
  List<SemanticsData> read(WidgetTester tester) {
    final found = <SemanticsData>[];
    void visit(SemanticsNode node) {
      found.add(node.getSemanticsData());
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(
      tester
          .binding
          .renderViews
          .first
          .owner!
          .semanticsOwner!
          .rootSemanticsNode!,
    );
    return found;
  }

  /// O item de um dia, pela data por extenso, com o dia da semana antes.
  SemanticsData day(WidgetTester tester, String date) {
    final label = RegExp('(feira|sábado|domingo), $date');
    return read(tester).singleWhere((node) => node.label.contains(label));
  }

  /// A data em foco, sem o que vem depois do ano.
  String? focused(WidgetTester tester) {
    for (final node in read(tester)) {
      if (node.flagsCollection.isFocused != Tristate.isTrue) continue;
      final date = RegExp(r', (\d+ de \S+ de \d{4})')
          .firstMatch(node.label)
          ?.group(1);
      if (date != null) return date;
    }
    return null;
  }

  /// Tab até um dia da grade.
  Future<void> toGrid(WidgetTester tester) async {
    for (var i = 0; i < 12 && focused(tester) == null; i++) {
      await press(tester, LogicalKeyboardKey.tab);
    }
    expect(focused(tester), isNotNull);
  }

  final title = find.textContaining(RegExp(r'^\D+ de \d{4}$'));
  final next = find.byTooltip('Próximo mês');
  final previous = find.byTooltip('Mês anterior');

  /// Escrito com o seletor do Material e mantido na troca pelo próprio
  /// (tarefa 1.1 de `calendario-proprio`).
  group('Contrato', () {
    testWidgets('Textos em português e semana a partir do domingo', (
      tester,
    ) async {
      await open(tester);
      for (final text in ['Data da operação', 'Cancelar', 'Selecionar']) {
        expect(find.text(text), findsOneWidget);
      }
      expect(tester.widget<Text>(title).data, 'junho de 2025');
      // 1º de junho de 2025 é um domingo.
      double x(String text) => tester.getCenter(find.text(text)).dx;
      expect(x('D'), moreOrLessEquals(x('1'), epsilon: 1));
      expect(x('T'), moreOrLessEquals(x('3'), epsilon: 1));
      final initials = tester
          .widgetList<Text>(find.textContaining(RegExp(r'^[A-Z]$')))
          .map((text) => text.data)
          .join();
      expect(initials, 'DSTQQSS');
      // Junho tem 30 dias, e o mês vizinho não aparece.
      expect(find.text('30'), findsOneWidget);
      expect(find.text('31'), findsNothing);
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('Devolve o dia escolhido, sem hora', (tester) async {
      await open(tester);
      await tap(tester, find.text('Selecionar'));
      expect(result, (closed: true, day: DateTime(2025, 6, 13)));

      await open(tester);
      await tap(tester, find.text('18'));
      expect(result.closed, isFalse);
      await tap(tester, find.text('Selecionar'));
      expect(result, (closed: true, day: DateTime(2025, 6, 18)));
    });

    testWidgets('Cancelar, Esc e o véu não devolvem nada', (tester) async {
      for (final leave in [
        () => tap(tester, find.text('Cancelar')),
        () => press(tester, LogicalKeyboardKey.escape),
        () async {
          await tester.tapAt(const Offset(5, 5));
          await tester.pumpAndSettle();
        },
      ]) {
        await open(tester);
        await tap(tester, find.text('18'));
        await leave();
        expect(result, (closed: true, day: null));
      }
    });

    testWidgets('Dia inicial fora do período abre no limite mais próximo', (
      tester,
    ) async {
      await open(tester, initial: DateTime(2020));
      expect(tester.widget<Text>(title).data, 'fevereiro de 2024');
      await tap(tester, find.text('Selecionar'));
      expect(result.day, DateTime(2024, 2, 10));

      await open(tester, initial: DateTime(2030));
      expect(tester.widget<Text>(title).data, 'agosto de 2026');
      await tap(tester, find.text('Selecionar'));
      expect(result.day, DateTime(2026, 8, 20));
    });

    testWidgets('Fora do período, o dia não responde e a seta para', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await open(tester, initial: DateTime(2026, 7, 5));
      await tap(tester, next);
      expect(tester.widget<Text>(title).data, 'agosto de 2026');
      await tester.tap(find.text('21'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(
        day(tester, '21 de agosto de 2026').flagsCollection.isEnabled,
        Tristate.isFalse,
      );
      expect(
        day(tester, '20 de agosto de 2026').flagsCollection.isEnabled,
        Tristate.isTrue,
      );
      await tester.tap(find.byType(IconButton).last, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(title).data, 'agosto de 2026');
      await tap(tester, find.text('Selecionar'));
      expect(result.day, DateTime(2026, 7, 5));
      semantics.dispose();
    });

    testWidgets('Passa de mês pela seta e pelo gesto, sem trocar o dia', (
      tester,
    ) async {
      await open(tester);
      await tap(tester, next);
      expect(tester.widget<Text>(title).data, 'julho de 2025');
      await tap(tester, previous);
      await tap(tester, previous);
      expect(tester.widget<Text>(title).data, 'maio de 2025');
      await tester.fling(find.text('15'), const Offset(-200, 0), 1000);
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(title).data, 'junho de 2025');
      await tester.fling(find.text('15'), const Offset(200, 0), 1000);
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(title).data, 'maio de 2025');
      await tap(tester, find.text('Selecionar'));
      expect(result.day, DateTime(2025, 6, 13));
    });

    testWidgets('A lista de anos troca o ano e mantém o dia e o mês', (
      tester,
    ) async {
      await open(tester);
      await tap(tester, title);
      expect(find.text('13'), findsNothing);
      expect(find.text('2024'), findsOneWidget);
      await tap(tester, find.text('2024'));
      expect(tester.widget<Text>(title).data, 'junho de 2024');
      await tap(tester, find.text('Selecionar'));
      expect(result.day, DateTime(2024, 6, 13));

      // O limite vale também aqui, e 29 de fevereiro vira 28.
      await open(tester, initial: DateTime(2025, 11, 30));
      await tap(tester, title);
      await tap(tester, find.text('2026'));
      expect(tester.widget<Text>(title).data, 'agosto de 2026');
      await tap(tester, find.text('Selecionar'));
      expect(result.day, DateTime(2026, 8, 20));
      await open(tester, initial: DateTime(2024, 2, 29));
      await tap(tester, title);
      await tap(tester, find.text('2025'));
      await tap(tester, find.text('Selecionar'));
      expect(result.day, DateTime(2025, 2, 28));
    });

    testWidgets('A lista de anos fecha sem trocar nada', (tester) async {
      await open(tester);
      await tap(tester, title);
      await tap(tester, title);
      expect(find.text('13'), findsOneWidget);
      await tap(tester, find.text('Selecionar'));
      expect(result.day, DateTime(2025, 6, 13));
    });

    testWidgets('As setas andam um dia e uma semana, e passam de mês', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await open(tester);
      await toGrid(tester);
      expect(focused(tester), '13 de junho de 2025');
      for (final (key, date) in [
        (LogicalKeyboardKey.arrowRight, '14 de junho de 2025'),
        (LogicalKeyboardKey.arrowDown, '21 de junho de 2025'),
        (LogicalKeyboardKey.arrowLeft, '20 de junho de 2025'),
        (LogicalKeyboardKey.arrowDown, '27 de junho de 2025'),
        (LogicalKeyboardKey.arrowDown, '4 de julho de 2025'),
      ]) {
        await press(tester, key);
        expect(focused(tester), date);
      }
      expect(tester.widget<Text>(title).data, 'julho de 2025');
      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(focused(tester), '27 de junho de 2025');
      expect(tester.widget<Text>(title).data, 'junho de 2025');
      // Mover o foco não escolhe.
      expect(
        day(tester, '13 de junho de 2025').flagsCollection.isSelected,
        Tristate.isTrue,
      );
      await press(tester, LogicalKeyboardKey.enter);
      expect(result.closed, isFalse);
      expect(
        day(tester, '27 de junho de 2025').flagsCollection.isSelected,
        Tristate.isTrue,
      );
      await press(tester, LogicalKeyboardKey.arrowUp);
      await press(tester, LogicalKeyboardKey.space);
      await tap(tester, find.text('Selecionar'));
      expect(result.day, DateTime(2025, 6, 20));
      semantics.dispose();
    });

    testWidgets('O foco para nos limites', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester, initial: DateTime(2026, 8, 19));
      await toGrid(tester);
      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(focused(tester), '20 de agosto de 2026');
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(focused(tester), '20 de agosto de 2026');
      semantics.dispose();
    });

    testWidgets('Cada dia é um botão com a data por extenso', (tester) async {
      final semantics = tester.ensureSemantics();
      final now = DateUtils.dateOnly(DateTime.now());
      await open(
        tester,
        initial: now,
        first: DateTime(now.year - 1),
        last: DateTime(now.year + 1),
      );
      final today = read(tester)
          .singleWhere((node) => node.label.toLowerCase().endsWith(', hoje'));
      expect(today.flagsCollection.isButton, isTrue);
      expect(today.flagsCollection.isSelected, Tristate.isTrue);
      expect(today.label, contains('${now.day} de '));
      expect(today.hasAction(SemanticsAction.tap), isTrue);

      await open(tester);
      final chosen = day(tester, '13 de junho de 2025');
      expect(chosen.label, contains('sexta-feira, 13 de junho de 2025'));
      expect(chosen.flagsCollection.isButton, isTrue);
      expect(chosen.flagsCollection.isSelected, Tristate.isTrue);
      expect(
        day(tester, '14 de junho de 2025').flagsCollection.isSelected,
        isNot(Tristate.isTrue),
      );
      semantics.dispose();
    });

    for (final (width, scale) in [(320.0, 2.0), (390.0, 1.0), (1200.0, 2.0)]) {
      testWidgets('Cabe em $width com texto a $scale', (tester) async {
        await open(tester, size: Size(width, 700), scale: scale);
        expect(tester.takeException(), isNull);
        await tap(tester, title);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
