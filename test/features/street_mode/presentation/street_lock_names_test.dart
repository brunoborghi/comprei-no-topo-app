import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/network_reading.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_settings.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/pages/street_lock_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../street_fakes.dart';
import '../street_fixture.dart';

void main() {
  const name = 'Sala de teste';

  Future<void> expectHidden(
    WidgetTester tester,
    NetworkReading network, {
    bool pending = false,
  }) async {
    final semantics = tester.ensureSemantics();
    final named = home.withPointLabel(homeMark.pointHash, name);
    final server = DateTime.utc(2027, 1, 1, 12);
    final world = StreetWorld(
      account: account(
        networks: [named],
        pending: pending
            ? StreetRequest.network(
                at: server.subtract(const Duration(hours: 2)),
                mark: awayMark,
                label: 'Trabalho',
              )
            : null,
      ),
    )..network = network;
    final cubit = world.cubit();
    addTearDown(cubit.close);
    await cubit.sessionStarted('A');
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          theme: CntTheme.dark(),
          home: StreetLockPage(
            web: false,
            onAllowLocation: () async {},
            onSignOut: () {},
            onCreatePasskey: () async => const Success(null),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Modo rua'), findsOneWidget);
    for (final private in [name, 'Casa', 'Trabalho', 'Ponto 1']) {
      expect(find.textContaining(private), findsNothing);
      expect(find.bySemanticsLabel(RegExp(private)), findsNothing);
    }
    semantics.dispose();
  }

  testWidgets('a tela de bloqueio não mostra nome de ponto', (tester) async {
    await expectHidden(tester, awayReading);
  });

  testWidgets('nem com um ponto novo da mesma rede', (tester) async {
    await expectHidden(tester, reading(point: otherPoint));
  });

  testWidgets('nem com um pedido pronto', (tester) async {
    await expectHidden(tester, awayReading, pending: true);
  });
}
