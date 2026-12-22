import 'dart:io';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/auth_login_gate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:bloc_test/bloc_test.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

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
    expect(index.contains('#101114'), isTrue);
    expect(manifest.contains('#101114'), isTrue);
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
    expect(scaffold.backgroundColor, const Color(0xFF101114));
    expect(find.text('Preparando sua carteira...'), findsOneWidget);
    expect(find.text('#120E20'), findsNothing);
  });
}
