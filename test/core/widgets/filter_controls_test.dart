import 'dart:ui' show Tristate;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_file_drop.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/widgets/ledger_date_range.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final scale in [1.0, 2.0]) {
    testWidgets('Atalhos do extrato refletem as duas datas com escala $scale', (
      tester,
    ) async {
      final now = DateTime.now();
      var draft = {'instrument': 'ABCD4'};
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.light(),
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: SingleChildScrollView(
                child: SizedBox(
                  width: 328,
                  child: StatefulBuilder(
                    builder: (context, update) {
                      return LedgerDateRange(
                        draft: draft,
                        onChanged: (next) => update(() => draft = next),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      bool selected(String label) =>
          tester.getSemantics(find.text(label)).flagsCollection.isSelected ==
          Tristate.isTrue;
      expect(selected('Este mês'), isFalse);
      expect(selected('Mês anterior'), isFalse);
      final start = tester.getTopLeft(find.text('De'));
      final end = tester.getTopLeft(find.text('Até'));
      expect(start.dy == end.dy, scale == 1);
      for (final (label, offset) in [('Este mês', 0), ('Mês anterior', -1)]) {
        final target = find.widgetWithText(CntTapTarget, label);
        expect(tester.getSize(target).height, greaterThanOrEqualTo(44));
        await tester.tap(target);
        await tester.pumpAndSettle();
        expect(draft, {
          'instrument': 'ABCD4',
          ...LedgerDateRange.month(DateTime(now.year, now.month + offset)),
        });
        expect(selected(label), isTrue);
      }
      await tester.enterText(
        find.byType(TextField).last,
        '15${draft['to']!.substring(2)}',
      );
      await tester.pumpAndSettle();
      expect(LedgerDateRange.errors(draft), isEmpty);
      expect(selected('Este mês'), isFalse);
      expect(selected('Mês anterior'), isFalse);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('O menu distingue fechar de escolher todas as classes', (
    tester,
  ) async {
    final changes = <int?>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: Scaffold(
          body: CntFilterMenu<int?>(
            tooltip: 'Filtrar por classe',
            options: const {null: 'Todas', 1: 'FIIs'},
            selected: 1,
            onSelected: changes.add,
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Filtrar por classe'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(changes, isEmpty);
    await tester.tap(find.byTooltip('Filtrar por classe'));
    await tester.pumpAndSettle();
    await tester.tapAt(tester.getCenter(find.text('Todas')));
    await tester.pumpAndSettle();
    expect(changes, [null]);
  });

  testWidgets('O menu mostra o valor com prefixo e pode ser desabilitado', (
    tester,
  ) async {
    Future<void> show({bool enabled = true, bool compact = false}) =>
        tester.pumpWidget(
          MaterialApp(
            theme: CntTheme.light(),
            home: Scaffold(
              body: Align(
                child: CntFilterMenu<String>(
                  tooltip: 'Ordenar posições',
                  prefix: 'Ordenar',
                  options: const {'saldo': 'Saldo', 'nome': 'Nome'},
                  selected: 'saldo',
                  enabled: enabled,
                  compact: compact,
                  onSelected: (_) {},
                ),
              ),
            ),
          ),
        );
    await show();
    await tester.tap(find.text('Ordenar: Saldo'));
    await tester.pumpAndSettle();
    expect(find.text('Nome'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await show(enabled: false, compact: true);
    await tester.tap(find.text('Saldo'));
    await tester.pumpAndSettle();
    expect(find.text('Nome'), findsNothing);
  });

  testWidgets('A área de arquivo segue a situação e, sem arraste, é o botão', (
    tester,
  ) async {
    var picks = 0;
    Future<void> show(CntFileStatus status, {bool? canDrop}) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.dark(),
          home: Scaffold(
            body: CntFileDrop(
              formats: 'CSV ou JSON',
              status: status,
              canDrop: canDrop,
              onPick: () => picks++,
              onDrop: (_) {},
            ),
          ),
        ),
      );
      await tester.pump();
    }

    await show(const CntFileIdle());
    expect(find.text('Solte o arquivo aqui'), findsNothing);
    await tester.tap(find.text('Escolher arquivo'));
    await show(const CntFileIdle(), canDrop: true);
    expect(find.text('Solte o arquivo aqui'), findsOneWidget);
    await show(const CntFileReading('a.csv', progress: .5));
    expect(find.text('a.csv'), findsOneWidget);
    expect(find.byType(CntButton), findsNothing);
    await show(const CntFileReady('a.csv', size: 1300000));
    expect(find.text('1,3 MB'), findsOneWidget);
    await tester.tap(find.text('Trocar'));
    await show(const CntFileFailed('Sem coluna Ativo.'));
    expect(find.text('Sem coluna Ativo.'), findsOneWidget);
    await tester.tap(find.text('Tentar outro arquivo'));
    expect(picks, 3);
    expect(tester.takeException(), isNull);
  });
}
