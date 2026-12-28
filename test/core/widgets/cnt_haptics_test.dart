import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';

/// padroes.md 5.3: cada gesto vibra uma vez, no nível do que aconteceu.
void main() {
  late PrivacyCubit privacy;
  setUp(() async => privacy = await testPrivacy());
  tearDown(() => privacy.close());

  testWidgets('A vibração segue o que o toque fez', (tester) async {
    final buzz = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          buzz.add('${call.arguments}'.split('.').last);
        }
        return null;
      },
    );
    final field = FocusNode();
    addTearDown(field.dispose);
    late BuildContext inner;
    await tester.pumpWidget(
      cntApp(
        Builder(
          builder: (context) {
            inner = context;
            return Column(
              children: [
                CntPressable(onTap: () {}, child: const Text('Linha')),
                CntButton(label: 'Botão', onPressed: () {}),
                CntIconButton(
                  icon: Icons.add,
                  tooltip: 'Ícone',
                  onPressed: () {},
                ),
                CntButton.danger(label: 'Apagar', onPressed: () {}),
                TextField(focusNode: field),
              ],
            );
          },
        ),
        privacy: privacy,
      ),
    );
    Future<void> expectBuzz(Future<void> Function() act, List<String> levels) {
      buzz.clear();
      return act().then((_) async {
        await tester.pumpAndSettle();
        expect(buzz, levels);
      });
    }

    void toast(CntNoticeType type) => ScaffoldMessenger.of(inner)
      ..hideCurrentSnackBar()
      ..showSnackBar(cntSnackBar('Aviso', type: type));

    await expectBuzz(() => tester.tap(find.text('Linha')), ['selectionClick']);
    await expectBuzz(() => tester.tap(find.text('Botão')), ['lightImpact']);
    await expectBuzz(() => tester.tap(find.byTooltip('Ícone')), [
      'lightImpact',
    ]);
    await expectBuzz(() => tester.tap(find.text('Apagar')), ['heavyImpact']);
    await expectBuzz(() async => focusInvalidField(field), ['heavyImpact']);
    await expectBuzz(() async => toast(CntNoticeType.success), [
      'mediumImpact',
    ]);
    await expectBuzz(() async => toast(CntNoticeType.error), ['heavyImpact']);
    await expectBuzz(() async => toast(CntNoticeType.info), []);
  });
}
