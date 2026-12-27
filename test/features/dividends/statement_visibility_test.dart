import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/widgets/statement_widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'filtro do extrato sob uma rota aguarda e descarta a busca ao sair',
    (tester) async {
      final search = TextEditingController();
      addTearDown(search.dispose);
      final queries = <String>[];
      Widget screen(bool covered) => MaterialApp(
        theme: CntTheme.light(),
        home: ShellOverlayScope(
          covered: covered,
          child: Scaffold(
            body: StatementFilters(
              controller: search,
              group: null,
              onGroup: (_) {},
              onSearch: queries.add,
            ),
          ),
        ),
      );
      await tester.pumpWidget(screen(false));
      await tester.enterText(find.byType(TextField), 'PETR');
      await tester.pump(const Duration(milliseconds: 150));
      await tester.enterText(find.byType(TextField), 'PETR4');
      await tester.pumpWidget(screen(true));
      await tester.pump(const Duration(milliseconds: 400));
      expect(queries, isEmpty);
      await tester.pumpWidget(screen(false));
      await tester.pump(Duration.zero);
      expect(queries, ['PETR4']);
      await tester.enterText(find.byType(TextField), 'ITUB4');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 400));
      expect(queries, ['PETR4']);
    },
  );
}
