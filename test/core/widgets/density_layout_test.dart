import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget wrap(Widget child, {required bool compact}) {
    return MaterialApp(
      theme: CntTheme.light(),
      home: Theme(
        data: CntTheme.withDensity(CntTheme.light(), compact: compact),
        child: MediaQuery(
          data: const MediaQueryData(size: Size(1200, 1300)),
          child: Scaffold(body: child),
        ),
      ),
    );
  }

  EdgeInsets cardPadding(WidgetTester tester) {
    final card = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(CntSectionCard),
            matching: find.byType(Container),
          )
          .first,
    );
    return card.padding! as EdgeInsets;
  }

  testWidgets(
    'compact density reduces card padding and keeps 44dp pager targets',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 1300);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        wrap(
          const CntSectionCard(
            title: 'Lista',
            child: Text('Linha confortável'),
          ),
          compact: false,
        ),
      );
      final comfortablePadding = cardPadding(tester);

      await tester.pumpWidget(
        wrap(
          const CntSectionCard(title: 'Lista', child: Text('Linha compacta')),
          compact: true,
        ),
      );
      final compactPadding = cardPadding(tester);
      expect(compactPadding.left, lessThan(comfortablePadding.left));

      await tester.pumpWidget(
        wrap(
          CntPager(
            page: 1,
            totalPages: 3,
            totalItems: 47,
            onPageChanged: (_) {},
          ),
          compact: true,
        ),
      );

      final pageNode = tester.getSemantics(find.text('2'));
      expect(pageNode.label, contains('Página 2'));
      final pageTarget = tester.getSize(
        find
            .ancestor(of: find.text('2'), matching: find.byType(SizedBox))
            .first,
      );
      expect(pageTarget.width, greaterThanOrEqualTo(44));
      expect(pageTarget.height, greaterThanOrEqualTo(44));
    },
  );

  testWidgets(
    'list rows shrink in compact density without dropping below 44dp',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 1300);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      Future<double> rowHeight({required bool compact}) async {
        await tester.pumpWidget(
          wrap(
            CntPagedList<String>(
              items: List<String>.generate(8, (i) => 'Item ${i + 1}'),
              itemBuilder: (context, item, index) => Text(item),
            ),
            compact: compact,
          ),
        );
        return tester
            .getSize(
              find
                  .ancestor(
                    of: find.text('Item 1'),
                    matching: find.byType(ConstrainedBox),
                  )
                  .first,
            )
            .height;
      }

      final comfortable = await rowHeight(compact: false);
      final compact = await rowHeight(compact: true);
      expect(comfortable, greaterThanOrEqualTo(52));
      expect(compact, greaterThanOrEqualTo(44));
      expect(compact, lessThan(comfortable));
    },
  );
}
