import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/app/analytics/measurement_notice.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_moment.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/copy/measurement_copy.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/auth_login_gate.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/auth_welcome_overlay.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Auth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

AuthState _account({bool seen = false, bool measured = true}) => AuthState(
  status: AuthStatus.authenticated,
  session: AuthSessionEntity(
    mode: AuthSessionMode.authenticated,
    profile: UserProfileEntity.guest().copyWith(
      ownerId: 'a',
      isGuest: false,
      analyticsEnabled: measured,
      analyticsNoticeSeen: seen,
    ),
  ),
);
final _guest = AuthState(
  status: AuthStatus.guest,
  session: AuthSessionEntity.guest(),
);

void main() {
  late _Auth auth;
  late SharedDevicePreferences preferences;
  late PrivacyCubit privacy;
  late BuildContext screen;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    privacy = PrivacyCubit(preferences);
    auth = _Auth();
  });
  tearDown(() => privacy.close());

  Widget app(Widget home, {bool still = false}) => MultiBlocProvider(
    providers: [
      BlocProvider<AuthBloc>.value(value: auth),
      BlocProvider<PrivacyCubit>.value(value: privacy),
    ],
    child: MaterialApp(
      theme: CntTheme.dark(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: still),
        child: child!,
      ),
      home: home,
    ),
  );
  final page = Scaffold(
    body: Builder(
      builder: (context) {
        screen = context;
        return const SizedBox.expand();
      },
    ),
  );
  void show() => showMeasurementNotice(screen, preferences: preferences);

  testWidgets('aparece uma vez, diz o que sai e grava o visto', (tester) async {
    when(() => auth.state).thenReturn(_account());
    await tester.pumpWidget(app(page));
    show();
    await tester.pumpAndSettle();
    expect(find.text(MeasurementCopy.noticeTitle), findsOneWidget);
    for (final part in ['Google', 'ativos', 'erro', 'dinheiro', 'e-mail']) {
      expect(MeasurementCopy.notice, contains(part));
      expect(MeasurementCopy.detail, contains(part));
    }
    expect(find.text('Ajustar'), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    verify(() => auth.add(const AuthMeasurementNoticeSeen('a'))).called(1);

    // Com uma ação e um texto maior, fica além do tempo dos outros destaques.
    await tester.pump(CntMoment.duration);
    await tester.pumpAndSettle();
    expect(find.byType(CntMoment), findsOneWidget);
    await tester.pump(CntMoment.duration);
    await tester.pumpAndSettle();
    expect(find.byType(CntMoment), findsNothing);

    // A conta não confirmou: neste aparelho não repete, mas tenta gravar.
    show();
    await tester.pumpAndSettle();
    expect(find.byType(CntMoment), findsNothing);
    verify(() => auth.add(const AuthMeasurementNoticeSeen('a'))).called(1);
  });

  testWidgets('não aparece para quem já viu, desligou ou não entrou', (
    tester,
  ) async {
    for (final state in [
      _account(seen: true),
      _account(measured: false),
      _guest,
    ]) {
      when(() => auth.state).thenReturn(state);
      await tester.pumpWidget(app(page));
      show();
      await tester.pumpAndSettle();
      expect(find.byType(CntMoment), findsNothing);
    }
    verifyNever(() => auth.add(const AuthMeasurementNoticeSeen('a')));
  });

  for (final still in [false, true]) {
    testWidgets('a entrada avisa depois das boas-vindas, parada=$still', (
      tester,
    ) async {
      var entered = 0;
      whenListen(auth, Stream.fromIterable([_account()]), initialState: _guest);
      await tester.pumpWidget(
        app(
          AuthLoginGate(onEntered: () => entered++, child: page),
          still: still,
        ),
      );
      await tester.pump();
      await tester.pump();
      if (!still) {
        expect(find.byType(AuthWelcomeOverlay), findsOneWidget);
        expect(entered, 0);
      }
      await tester.pumpAndSettle();
      expect(find.byType(AuthWelcomeOverlay), findsNothing);
      expect(entered, 1);
    });
  }
}
