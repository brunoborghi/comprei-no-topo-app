import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress_ring.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double scale = 1,
  bool still = true,
}) => tester.pumpWidget(
  MaterialApp(
    theme: CntTheme.dark(),
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(390, 800),
        textScaler: TextScaler.linear(scale),
        disableAnimations: still,
      ),
      child: Material(child: Center(child: child)),
    ),
  ),
);

void main() {
  testWidgets('Diz o que mede e o número real, também acima de 100%', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      const CntProgressRing(1.3, text: '130%', label: 'MXRF11, Magic Number'),
    );
    expect(
      tester.getSemantics(find.byType(CntProgressRing)),
      matchesSemantics(label: 'MXRF11, Magic Number', value: '130%'),
    );
    expect(find.text('130%'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('Oculto, não mostra nem lê o número', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      const CntProgressRing(.64, text: '64%', label: 'KNCR11', masked: true),
    );
    expect(find.text('64%', findRichText: true), findsNothing);
    expect(
      tester.getSemantics(find.byType(CntProgressRing)),
      matchesSemantics(label: 'KNCR11', value: maskedValueLabel),
    );
    handle.dispose();
  });

  for (final size in CntProgressRingSize.values) {
    testWidgets('${size.name}: o número cabe no anel a 200%', (tester) async {
      await _pump(
        tester,
        CntProgressRing(1, text: '100%', label: 'Exemplo', size: size),
        scale: 2,
      );
      expect(tester.takeException(), isNull);
      final ring = tester.getRect(find.byType(CntProgressRing));
      final text = tester.getRect(find.text('100%'));
      expect(text.width, lessThan(ring.width - size.stroke * 2));
    });
  }

  testWidgets('Parado com movimento reduzido, e nunca em laço', (tester) async {
    const ring = CntProgressRing(.64, text: '64%', label: 'Exemplo');
    await _pump(tester, ring);
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pumpWidget(const SizedBox());
    await _pump(tester, ring, still: false);
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });
}
