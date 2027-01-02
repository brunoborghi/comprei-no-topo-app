import 'dart:async';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/unlock_gate.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/street_texts.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/widgets/street_biometrics_notice.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../street_fakes.dart';
import '../../street_fixture.dart';

void main() {
  Future<void> show(WidgetTester tester, StreetWorld world) async {
    final cubit = world.cubit();
    addTearDown(() => unawaited(cubit.close()));
    await cubit.sessionStarted('dono');
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const Scaffold(body: StreetBiometricsNotice()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final confirm = find.text('Confirmar nova biometria');

  testWidgets('só aparece em rede segura e com a biometria mudada', (
    tester,
  ) async {
    await show(tester, StreetWorld()..network = reading());
    expect(find.byType(CntNotice), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await show(tester, StreetWorld()..fingerChanged = true);
    expect(find.byType(CntNotice), findsNothing);
  });

  testWidgets('confirma: cancelar mantém, falhar avisa, aceitar encerra', (
    tester,
  ) async {
    final world = StreetWorld()
      ..network = reading()
      ..fingerChanged = true
      ..outcome = UnlockOutcome.canceled;
    await show(tester, world);
    expect(find.text(StreetTexts.biometricsChanged), findsOneWidget);
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(find.byType(CntNotice), findsOneWidget);

    world.outcome = UnlockOutcome.failed;
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(find.text('Não foi possível verificar que é você.'), findsOneWidget);

    world.outcome = UnlockOutcome.ok;
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(confirm, findsNothing);
    expect(find.text(StreetTexts.biometricsConfirmed), findsOneWidget);
    expect(world.prompts, 3);
  });
}
