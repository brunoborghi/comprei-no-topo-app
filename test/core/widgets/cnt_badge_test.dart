import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance() + .05, y = b.computeLuminance() + .05;
  return x > y ? x / y : y / x;
}

void main() {
  late PrivacyCubit privacy;
  setUp(() async => privacy = await testPrivacy());
  tearDown(() => privacy.close());

  for (final (name, c) in [
    ('escuro', CntColors.dark),
    ('claro', CntColors.light),
  ]) {
    test('Texto de selo e contador com 4,5:1 no $name', () {
      for (final tone in CntTone.values) {
        for (final base in [c.canvas, c.card]) {
          final soft = Color.alphaBlend(tone.soft(c), base);
          expect(
            _contrast(tone.onSoft(c), soft),
            greaterThanOrEqualTo(4.5),
            reason: '$tone',
          );
          expect(
            _contrast(tone.ink(c), base),
            greaterThanOrEqualTo(4.5),
            reason: '$tone sem fundo',
          );
        }
      }
      // Variação sobre linha ou cartão escolhido.
      for (final ink in [c.positive, c.negative, c.textSecondary]) {
        for (final base in [c.canvas, c.card]) {
          expect(
            _contrast(ink, Color.alphaBlend(c.primarySoft, base)),
            greaterThanOrEqualTo(4.5),
          );
        }
      }
      expect(_contrast(c.card, c.negative), greaterThanOrEqualTo(4.5));
      expect(
        _contrast(c.primaryButtonFg, c.primaryButtonBg),
        greaterThanOrEqualTo(4.5),
      );
      expect(_contrast(c.textSecondary, c.elevated), greaterThanOrEqualTo(4.5));
    });
  }

  testWidgets('Selo de 20 de altura, que cresce com o texto', (tester) async {
    await tester.pumpWidget(
      cntApp(CntBadge.status(CntStatus.pending), privacy: privacy),
    );
    expect(find.text('Pendente'), findsOneWidget);
    expect(tester.getSize(find.byType(CntBadge)).height, 20);
    await tester.pumpWidget(
      cntApp(
        CntBadge.status(CntStatus.marketClosed),
        privacy: privacy,
        scale: 2,
        width: 100,
      ),
    );
    expect(tester.getSize(find.byType(CntBadge)).height, greaterThan(20));
    expect(tester.takeException(), isNull);
  });

  test('Todo estado cabe em três palavras', () {
    for (final status in CntStatus.values) {
      expect(status.label.split(' ').length, lessThanOrEqualTo(3));
    }
  });

  testWidgets('Contador de 18, com 99+ e o número real na leitura', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(cntApp(const CntCount(3), privacy: privacy));
    expect(tester.getSize(find.byType(CntCount)), const Size.square(18));
    await tester.pumpWidget(cntApp(const CntCount(128), privacy: privacy));
    expect(find.text('99+'), findsOneWidget);
    expect(tester.getSemantics(find.text('99+')).label, '128');
    await tester.pumpWidget(cntApp(const CntCount.dot(), privacy: privacy));
    expect(tester.getSize(find.byType(CntCount)), const Size.square(8));
    semantics.dispose();
  });
}
