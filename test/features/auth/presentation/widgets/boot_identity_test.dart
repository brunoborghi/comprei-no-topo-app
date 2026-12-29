import 'dart:async';
import 'dart:io';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_startup_loader.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/auth_login_gate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:bloc_test/bloc_test.dart';

import '../../../../support/pump_loading.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

void main() {
  test('web preloader and manifest no longer use the old violet canvas', () {
    final index = File('web/index.html').readAsStringSync();
    expect(
      index.contains(
        '<meta name="viewport" content="width=device-width, initial-scale=1.0, viewport-fit=cover">',
      ),
      isTrue,
    );
    expect(index.contains('<!-- <meta name="viewport"'), isFalse);
    final manifest = File('web/manifest.json').readAsStringSync();
    expect(index.contains('#120E20'), isFalse);
    expect(manifest.contains('#120E20'), isFalse);
    expect(index.contains('#0E0E12'), isTrue);
    expect(index, contains('#F5F5F8'));
    expect(index, contains('prefers-reduced-motion: no-preference'));
    expect(index, contains('flutter.comprei_no_topo_reduce_motion'));
    expect(index, contains('flutter-first-frame'));
    // A abertura repete a marca e só sai quando o app avisa que há tela pronta.
    expect(index, contains('infinite both'));
    expect(index, contains('window.cntHoldSplash'));
    expect(index, contains("'cnt-app-ready'"));
    expect(manifest.contains('#0E0E12'), isTrue);
  });

  Finder markPaint() => find.descendant(
    of: find.byType(CntBrandMark),
    matching: find.byType(CustomPaint),
  );

  testWidgets('startup redraws the line, the pin and the old top while it waits', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: CntTheme.light(), home: const CntStartupLoader()),
    );
    expect(tester.getSize(markPaint()), const Size.square(112));
    expect(markPaint(), paintsExactlyCountTimes(#drawPath, 0));
    // A linha sobe até a compra antes de o alfinete e o nível aparecerem.
    await tester.pump(const Duration(milliseconds: 200));
    expect(markPaint(), paintsExactlyCountTimes(#drawPath, 1));
    expect(markPaint(), paintsExactlyCountTimes(#drawCircle, 0));
    expect(markPaint(), paintsExactlyCountTimes(#drawLine, 0));
    await tester.pump(const Duration(milliseconds: 200));
    expect(markPaint(), paints..circle(color: CntColors.brandPinOnLight));
    // No peso padrão o topo antigo tem quatro traços e o vale não é hachurado.
    expect(markPaint(), paintsExactlyCountTimes(#drawLine, 4));
    await tester.pump(const Duration(milliseconds: 200));
    expect(markPaint(), paints..circle(radius: 5.2));
    // Passado o ciclo de 1200 ms, a linha recomeça sem o alfinete.
    await tester.pump(const Duration(milliseconds: 700));
    expect(markPaint(), paintsExactlyCountTimes(#drawPath, 1));
    expect(markPaint(), paintsExactlyCountTimes(#drawCircle, 0));
    await pumpLoading(tester);
  });

  testWidgets('session result interrupts the reveal immediately', (
    tester,
  ) async {
    final bloc = _MockAuthBloc();
    final states = StreamController<AuthState>();
    addTearDown(states.close);
    final initial = AuthState.initial();
    whenListen(bloc, states.stream, initialState: initial);
    await tester.pumpWidget(
      BlocProvider<AuthBloc>.value(
        value: bloc,
        child: MaterialApp(
          theme: CntTheme.dark(),
          home: const AuthLoginGate(child: Text('Workspace')),
        ),
      ),
    );
    expect(markPaint(), paintsExactlyCountTimes(#drawPath, 0));
    await tester.pump(const Duration(milliseconds: 100));
    states.add(initial.copyWith(status: AuthStatus.guest));
    await tester.pump();
    await tester.pump();
    expect(find.byType(CntStartupLoader), findsNothing);
    expect(find.text('Continuar com Google'), findsOneWidget);
    expect(find.text('Workspace'), findsNothing);
  });

  testWidgets('boot screen uses the identity canvas and skips looping motion', (
    tester,
  ) async {
    final bloc = _MockAuthBloc();
    when(() => bloc.state).thenReturn(AuthState.initial());
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());

    await tester.pumpWidget(
      BlocProvider<AuthBloc>.value(
        value: bloc,
        child: MaterialApp(
          theme: CntTheme.dark(),
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: const AuthLoginGate(child: SizedBox.shrink()),
          ),
        ),
      ),
    );

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, CntColors.dark.canvas);
    expect(find.text('Preparando sua carteira...'), findsOneWidget);
    expect(find.text('#120E20'), findsNothing);
    expect(markPaint(), paints..circle(color: CntColors.dark.pin));
    expect(tester.binding.transientCallbackCount, 0);
  });
}
