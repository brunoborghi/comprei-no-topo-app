import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';

void main() {
  late PrivacyCubit privacy;
  setUp(() async => privacy = await testPrivacy());
  tearDown(() => privacy.close());

  testWidgets('Valor à direita, e abaixo quando não cabe', (tester) async {
    for (final (width, scale, beside) in [
      (320.0, 1.0, true),
      (320.0, 2.0, false),
      (180.0, 1.0, false),
    ]) {
      await tester.pumpWidget(
        cntApp(
          const CntKeyValue(label: 'Taxas', value: Text('1,20')),
          privacy: privacy,
          width: width,
          scale: scale,
        ),
      );
      final label = tester.getRect(find.text('Taxas'));
      final value = tester.getRect(find.text('1,20'));
      if (beside) {
        expect(value.right, closeTo(width, .1));
        expect(value.center.dy, closeTo(label.center.dy, 1));
      } else {
        expect(value.top, greaterThanOrEqualTo(label.bottom));
        expect(value.left, label.left);
      }
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Rótulo e valor num só nó; o total usa o papel maior', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      cntApp(
        const CntKeyValueList(
          children: [
            CntKeyValue(label: 'Compra', value: CntAmount(1000), leader: true),
            CntKeyValue(
              label: 'Total',
              value: CntAmount(1001),
              kind: CntKeyValueKind.emphasis,
            ),
          ],
        ),
        privacy: privacy,
      ),
    );
    expect(tester.getSemantics(find.text('Compra')).label, 'Compra\nmil reais');
    double height(int i) => tester.getSize(find.byType(CntAmount).at(i)).height;
    expect(height(1), greaterThan(height(0)));
    semantics.dispose();
  });

  testWidgets('Copiar e pedir ajuda', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await tester.pumpWidget(
      cntApp(
        const CntKeyValue(
          label: 'Código',
          value: Text('ABC'),
          copyText: 'ABC',
          term: CntTerm.precoLucro,
        ),
        privacy: privacy,
      ),
    );
    await tester.tap(find.byTooltip('Copiar Código'));
    await tester.pump();
    expect(copied, 'ABC');
    expect(find.byTooltip('Copiado'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.byTooltip('Copiar Código'), findsOneWidget);
    expect(
      find.byTooltip('Entenda ${CntTerm.precoLucro.label}'),
      findsOneWidget,
    );
  });

  testWidgets('Valor muito grande não estoura a linha', (tester) async {
    await tester.pumpWidget(
      cntApp(
        const CntKeyValue(
          label: 'Patrimônio total da carteira consolidada',
          value: CntAmount(1234567890123.45),
          kind: CntKeyValueKind.emphasis,
        ),
        privacy: privacy,
        width: 280,
        theme: CntTheme.light(highContrast: true),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
