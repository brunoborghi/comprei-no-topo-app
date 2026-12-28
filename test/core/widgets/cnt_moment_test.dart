import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_moment.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_art.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/cnt_app.dart';

void main() {
  late PrivacyCubit privacy;
  setUp(() async => privacy = await testPrivacy());
  tearDown(() => privacy.close());

  late BuildContext inner;
  Future<void> open(WidgetTester tester, {bool still = false}) =>
      tester.pumpWidget(
        cntApp(
          Builder(
            builder: (context) {
              inner = context;
              return const SizedBox(height: 10);
            },
          ),
          privacy: privacy,
          still: still,
        ),
      );
  bool fire(SharedPreferences store, String event) => showCntMoment(
    inner,
    preferences: SharedDevicePreferences(store),
    event: event,
    title: 'Novo topo',
    amount: 189400,
    message: 'Sua carteira passou do maior valor até hoje.',
  );

  testWidgets('Cada evento aparece uma vez, mesmo depois de reabrir', (
    tester,
  ) async {
    final store = await SharedPreferences.getInstance();
    await open(tester);
    expect(fire(store, 'novo-topo/a/2026-12-28'), isTrue);
    expect(fire(store, 'novo-topo/a/2026-12-28'), isFalse);
    await tester.pumpAndSettle();
    expect(find.byType(CntMoment), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.byType(CntMoment), findsNothing);

    // Outra abertura do app lê o que ficou gravado.
    await store.reload();
    await open(tester);
    expect(fire(store, 'novo-topo/a/2026-12-28'), isFalse);
    await tester.pumpAndSettle();
    expect(find.byType(CntMoment), findsNothing);
    expect(fire(store, 'novo-topo/a/2026-12-29'), isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(CntMoment), findsOneWidget);
    expect(store.getKeys().map(store.get).join(), isNot(contains('189')));
  });

  testWidgets('Com valores ocultos, o título não traz o número', (
    tester,
  ) async {
    final store = await SharedPreferences.getInstance();
    await open(tester);
    fire(store, 'mascara');
    await tester.pumpAndSettle();
    expect(find.textContaining('189.400'), findsOneWidget);
    await privacy.toggle();
    await tester.pumpAndSettle();
    expect(find.text('Novo topo'), findsOneWidget);
    expect(find.textContaining('189'), findsNothing);
  });

  testWidgets('Uma onda só, e nenhuma com movimento reduzido', (tester) async {
    final store = await SharedPreferences.getInstance();
    for (final still in [false, true]) {
      await open(tester, still: still);
      fire(store, 'onda $still');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      final wave = tester.widget<CntPinArt>(find.byType(CntPinArt)).ripple;
      if (still) {
        expect(wave, isNull);
      } else {
        expect(wave!.value, inExclusiveRange(0, 1));
        await tester.pumpAndSettle();
        expect(wave.value, 1);
        expect(tester.binding.hasScheduledFrame, isFalse);
      }
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
}
