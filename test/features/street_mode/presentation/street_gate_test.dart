import 'dart:async';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_startup_loader.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_state.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_cubit.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/pages/street_lock_page.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/street_texts.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/widgets/street_gate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../street_fakes.dart';
import '../street_fixture.dart';

void main() {
  late int mounts;
  setUp(() => mounts = 0);

  Future<StreetCubit> show(
    WidgetTester tester,
    StreetWorld world, [
    StreetPlatform platform = StreetPlatform.android,
  ]) async {
    final cubit = world.cubit(platform);
    addTearDown(() => unawaited(cubit.close()));
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          theme: CntTheme.light(),
          // No lugar do app: acima do Navigator.
          builder: (context, child) => StreetGate(
            onAllowLocation: () async {},
            onSignOut: () {},
            onCreatePasskey: context.read<StreetCubit>().createPasskey,
            child: child!,
          ),
          home: _Route(onMount: () => mounts++),
        ),
      ),
    );
    unawaited(cubit.sessionStarted('dono'));
    await tester.pump();
    await tester.pump();
    return cubit;
  }

  testWidgets('antes da leitura da conta, espera sem montar rota', (
    tester,
  ) async {
    final world = StreetWorld()..loading = Completer();
    await show(tester, world);
    expect(find.byType(CntStartupLoader), findsOneWidget);
    expect(find.byType(Navigator), findsNothing);
    expect(mounts, 0);
  });

  testWidgets(
    'leitura que falha oferece tentar de novo, e a nova leitura abre',
    (tester) async {
      final world = StreetWorld(account: account(enabled: false), fails: true);
      await show(tester, world);
      expect(find.text(StreetTexts.unread), findsOneWidget);
      expect(mounts, 0);
      world.fails = false;
      await tester.tap(find.text(StreetTexts.tryAgain));
      await tester.pumpAndSettle();
      expect(find.text('rota'), findsOneWidget);
    },
  );

  testWidgets('bloqueado não monta rota; desbloquear monta', (tester) async {
    await show(tester, StreetWorld());
    expect(find.byType(StreetLockPage), findsOneWidget);
    expect(find.byType(Navigator), findsNothing);
    expect(mounts, 0);
    await tester.tap(find.text(StreetTexts.unlock));
    await tester.pumpAndSettle();
    expect(find.text('rota'), findsOneWidget);
    expect(find.byType(StreetLockPage), findsNothing);
  });

  testWidgets('sair da rede segura desmonta a rota no quadro seguinte', (
    tester,
  ) async {
    final world = StreetWorld()..network = reading();
    await show(tester, world);
    expect(find.text('rota'), findsOneWidget);
    world.moveTo(awayReading);
    await tester.pump();
    await tester.pump();
    expect(find.text('rota', skipOffstage: false), findsNothing);
    expect(find.byType(StreetLockPage), findsOneWidget);
    world.moveTo(reading());
    await tester.pump();
    await tester.pump();
    expect(find.text('rota'), findsOneWidget);
  });

  testWidgets('modo desligado e iPhone abrem direto', (tester) async {
    await show(tester, StreetWorld(account: account(enabled: false)));
    expect(find.text('rota'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await show(tester, StreetWorld(), StreetPlatform.other);
    expect(find.text('rota'), findsOneWidget);
  });
}

class _Route extends StatefulWidget {
  const _Route({required this.onMount});
  final VoidCallback onMount;

  @override
  State<_Route> createState() => _RouteState();
}

class _RouteState extends State<_Route> {
  @override
  void initState() {
    super.initState();
    widget.onMount();
  }

  @override
  Widget build(BuildContext context) => const Scaffold(body: Text('rota'));
}
