import 'dart:ui' show Tristate;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_calendar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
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

  group('Próprio', () {
    const base = Duration(milliseconds: 220);
    final cell = find.ancestor(
      of: find.text('13'),
      matching: find.byType(CntPressable),
    );
    final june = find.text('13'), july = find.text('31');

    testWidgets('Page Up e Page Down andam um mês; Home e End, a semana', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await open(tester, initial: DateTime(2025, 5, 31));
      // O foco já nasce no dia escolhido.
      expect(focused(tester), '31 de maio de 2025');
      for (final (key, date) in [
        (LogicalKeyboardKey.pageDown, '30 de junho de 2025'),
        (LogicalKeyboardKey.end, '30 de junho de 2025'),
        (LogicalKeyboardKey.home, '29 de junho de 2025'),
        (LogicalKeyboardKey.pageUp, '31 de maio de 2025'),
        (LogicalKeyboardKey.home, '25 de maio de 2025'),
        (LogicalKeyboardKey.end, '31 de maio de 2025'),
        (LogicalKeyboardKey.arrowRight, '1 de junho de 2025'),
        (LogicalKeyboardKey.end, '7 de junho de 2025'),
      ]) {
        await press(tester, key);
        expect(focused(tester), date, reason: key.keyLabel);
      }
      await press(tester, LogicalKeyboardKey.escape);
      expect(result, (closed: true, day: null));
      semantics.dispose();
    });

    testWidgets('Page Up e Page Down param no período', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester, initial: DateTime(2026, 7, 28));
      await press(tester, LogicalKeyboardKey.pageDown);
      expect(focused(tester), '20 de agosto de 2026');
      await press(tester, LogicalKeyboardKey.pageDown);
      expect(focused(tester), '20 de agosto de 2026');
      await press(tester, LogicalKeyboardKey.end);
      expect(focused(tester), '20 de agosto de 2026');
      semantics.dispose();
    });

    testWidgets('A grade é uma parada do Tab, entre o cabeçalho e as ações', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await open(tester);
      final stops = <String>[];
      for (var i = 0; i < 6; i++) {
        stops.add(
          read(tester)
              .firstWhere(
                (node) =>
                    node.flagsCollection.isFocused == Tristate.isTrue &&
                    node.flagsCollection.isButton,
              )
              .label,
        );
        await press(tester, LogicalKeyboardKey.tab);
      }
      expect(stops[0], 'sexta-feira, 13 de junho de 2025');
      expect(stops.sublist(1, 3), ['Cancelar', 'Selecionar']);
      expect(stops[3], 'junho de 2025');
      expect(focused(tester), '13 de junho de 2025');
      semantics.dispose();
    });

    testWidgets('A seta de mês leva o foco da grade, e não o rouba de fora', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await open(tester, initial: DateTime(2026, 6, 13));
      await tap(tester, next);
      expect(focused(tester), '13 de julho de 2026');
      // Pelo teclado, a seta para no limite e o foco volta para a grade.
      await press(tester, LogicalKeyboardKey.pageUp);
      for (var i = 0; i < 5; i++) {
        await press(tester, LogicalKeyboardKey.tab);
      }
      await press(tester, LogicalKeyboardKey.enter);
      expect(tester.widget<Text>(title).data, 'julho de 2026');
      expect(focused(tester), isNull);
      await press(tester, LogicalKeyboardKey.enter);
      expect(tester.widget<Text>(title).data, 'agosto de 2026');
      expect(focused(tester), '13 de agosto de 2026');
      await press(tester, LogicalKeyboardKey.escape);
      expect(result, (closed: true, day: null));
      semantics.dispose();
    });

    testWidgets('A lista de anos também anda pelas setas', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(
        tester,
        initial: DateTime(2025, 6, 13),
        first: DateTime(1),
        last: DateTime(9999, 12, 31),
      );
      String? year() => read(tester)
          .where((node) => node.flagsCollection.isFocused == Tristate.isTrue)
          .map((node) => node.label)
          .where((label) => RegExp(r'^\d{4}$').hasMatch(label))
          .firstOrNull;
      await tap(tester, title);
      expect(year(), '2025');
      for (var i = 0; i < 10; i++) {
        await press(tester, LogicalKeyboardKey.arrowUp);
      }
      expect(year(), '1995');
      expect(find.text('1995').hitTestable(), findsOneWidget);
      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.enter);
      expect(tester.widget<Text>(title).data, 'junho de 1996');
      expect(focused(tester), '13 de junho de 1996');
      semantics.dispose();
    });

    testWidgets('O leitor de tela ouve o dia, o limite e a troca de mês', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final said = <String>[];
      tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(SystemChannels.accessibility, (
            message,
          ) async {
            if (message case {
              'type': 'announce',
              'data': {'message': final String text},
            }) {
              said.add(text);
            }
            return null;
          });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
            .setMockDecodedMessageHandler<Object?>(
              SystemChannels.accessibility,
              null,
            ),
      );
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(supportsAnnounce: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await open(tester, initial: DateTime(2026, 7, 5));
      await tap(tester, next);
      await tap(tester, find.text('4'));
      expect(said, [
        'agosto de 2026',
        'Selecionada terça-feira, 4 de agosto de 2026',
      ]);
      final late = day(tester, '21 de agosto de 2026');
      expect(late.label, 'sexta-feira, 21 de agosto de 2026, indisponível');
      expect(late.hasAction(SemanticsAction.tap), isFalse);
      expect(late.hasAction(SemanticsAction.focus), isFalse);
      final heading = read(tester)
          .singleWhere((node) => node.label == 'agosto de 2026');
      expect(heading.tooltip, 'Escolher ano');
      expect(heading.flagsCollection.isExpanded, Tristate.isFalse);
      expect(heading.flagsCollection.isLiveRegion, isFalse);
      semantics.dispose();
    });

    testWidgets('Sem suporte ao aviso, o título do mês é uma região viva', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(supportsAnnounce: false);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await open(tester);
      final heading = read(tester)
          .singleWhere((node) => node.label == 'junho de 2025');
      expect(heading.flagsCollection.isLiveRegion, isTrue);
      semantics.dispose();
    });

    testWidgets('O mês desliza de lado em base', (tester) async {
      await open(tester, reduced: false);
      final rest = tester.getCenter(june).dx;
      await tester.tap(next);
      await tester.pump();
      expect(tester.widget<Text>(title).data, 'julho de 2025');
      await tester.pump(base ~/ 2);
      // Os dois meses estão à vista, cada um no seu caminho.
      expect(june, findsNWidgets(2));
      expect(tester.getCenter(june.first).dx, lessThan(rest));
      await tester.pump(base ~/ 2 - const Duration(milliseconds: 1));
      expect(june, findsNWidgets(2));
      await tester.pump(const Duration(milliseconds: 2));
      expect(june, findsOneWidget);
      expect(july, findsOneWidget);
    });

    testWidgets('Troca de mês e de ano na hora com movimento reduzido', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(next);
      await tester.pump();
      expect(june, findsOneWidget);
      expect(july, findsOneWidget);
      await tester.tap(title);
      await tester.pump();
      expect(june, findsNothing);
      expect(tester.hasRunningAnimations, isFalse);
    });

    for (final reduced in [false, true]) {
      testWidgets('O mês acompanha o dedo, movimento reduzido $reduced', (
        tester,
      ) async {
        await open(tester, reduced: reduced, size: const Size(390, 800));
        final rest = tester.getCenter(june).dx;
        final drag = await tester.startGesture(tester.getCenter(june));
        await drag.moveBy(const Offset(-30, 0));
        await drag.moveBy(const Offset(-60, 0));
        await tester.pump(const Duration(seconds: 1));
        expect(
          tester.getCenter(june.first).dx,
          moreOrLessEquals(rest - 60, epsilon: 31),
        );
        // Solto antes da metade, volta.
        await drag.up(timeStamp: const Duration(seconds: 1));
        await tester.pump();
        if (!reduced) {
          expect(tester.getCenter(june.first).dx, lessThan(rest - 20));
          await tester.pumpAndSettle();
        }
        expect(tester.getCenter(june).dx, moreOrLessEquals(rest));
        expect(tester.widget<Text>(title).data, 'junho de 2025');
      });
    }

    testWidgets('Setas repetidas não perdem mês', (tester) async {
      await open(tester, reduced: false);
      for (var i = 0; i < 5; i++) {
        await tester.tap(next);
        await tester.pump(const Duration(milliseconds: 40));
      }
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(title).data, 'novembro de 2025');
      expect(june, findsOneWidget);
    });

    testWidgets('A célula tem 36 no ponteiro e 44 no toque', (tester) async {
      await open(tester);
      expect(tester.getSize(cell), const Size(36, 36));
      for (final width in [390.0, 800.0]) {
        await open(
          tester,
          platform: TargetPlatform.android,
          size: Size(width, 800),
        );
        expect(tester.getSize(cell), const Size(44, 44), reason: '$width');
      }
    });

    testWidgets('O diálogo não muda de altura entre meses e anos', (
      tester,
    ) async {
      await open(tester);
      final dialog = find.byType(ClipRSuperellipse).last;
      final height = tester.getSize(dialog).height;
      for (var i = 0; i < 12; i++) {
        await tap(tester, next);
        expect(tester.getSize(dialog).height, height);
        // Os nomes longos cabem numa linha.
        final name = tester.widget<Text>(title).data;
        debugPrint('$name ${tester.getSize(title)}');
        expect(tester.getSize(title).height, lessThan(30), reason: name);
      }
      await tap(tester, title);
      expect(tester.getSize(dialog).height, height);
    });
  });
}
