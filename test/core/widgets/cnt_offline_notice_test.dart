import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/connection_signal.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Signal implements ConnectionSignal {
  final _changes = StreamController<bool>.broadcast(sync: true);

  @override
  bool offline = false;

  @override
  Stream<bool> get changes => _changes.stream;

  void set(bool value) {
    offline = value;
    _changes.add(value);
  }
}

void main() {
  Future<_Signal> show(
    WidgetTester tester, {
    VoidCallback? onRetry,
    Widget? tabs,
  }) async {
    final signal = _Signal();
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: Material(
          child: ConnectionScope(
            signal: signal,
            child: CntPageScaffold(
              tabs: tabs,
              notice: CntOfflineNotice(onRetry: onRetry),
              body: [
                for (var i = 0; i < 20; i++)
                  SizedBox(key: ValueKey(i), height: 100, child: Text('b$i')),
              ],
            ),
          ),
        ),
      ),
    );
    return signal;
  }

  double top(WidgetTester tester, int i) =>
      tester.getTopLeft(find.byKey(ValueKey(i))).dy;

  testWidgets('Aparece e some com a conexão, sem deixar espaço', (
    tester,
  ) async {
    var retries = 0;
    final signal = await show(tester, onRetry: () => retries++);
    final rest = top(tester, 0);
    expect(find.text('Você está sem conexão'), findsNothing);
    signal.set(true);
    await tester.pump();
    expect(find.text('Você está sem conexão'), findsOneWidget);
    expect(top(tester, 0), greaterThan(rest));
    await tester.tap(find.text('Tentar de novo'));
    expect(retries, 1);
    signal.set(false);
    await tester.pump();
    expect(find.text('Você está sem conexão'), findsNothing);
    expect(top(tester, 0), rest);
  });

  testWidgets('É anunciado pelo leitor de tela', (tester) async {
    final handle = tester.ensureSemantics();
    final signal = await show(tester);
    signal.set(true);
    await tester.pump();
    var node = tester.getSemantics(find.text('Você está sem conexão'));
    while (!node.flagsCollection.isLiveRegion && node.parent != null) {
      node = node.parent!;
    }
    expect(node.flagsCollection.isLiveRegion, isTrue);
    handle.dispose();
  });

  for (final tabs in [null, const SizedBox(height: 48, child: Text('Abas'))]) {
    testWidgets('Com a tela rolada, o que está à vista não se move'
        '${tabs == null ? '' : ', com abas presas'}', (tester) async {
      final signal = await show(tester, tabs: tabs);
      await tester.drag(find.text('b3'), const Offset(0, -700));
      await tester.pumpAndSettle();
      final before = top(tester, 9);
      for (final offline in [true, false, true]) {
        signal.set(offline);
        await tester.pump();
        expect(top(tester, 9), before, reason: '$offline');
      }
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 3000));
      await tester.pumpAndSettle();
      expect(find.text('Você está sem conexão'), findsOneWidget);
    });
  }

  testWidgets('Sem escopo, vale como conectado', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: const Material(child: CntOfflineNotice()),
      ),
    );
    expect(tester.getSize(find.byType(CntOfflineNotice).first).height, 600);
    expect(find.text('Você está sem conexão'), findsNothing);
  });
}
