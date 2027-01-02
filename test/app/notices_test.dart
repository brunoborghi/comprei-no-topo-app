import 'dart:async';

import 'package:comprei_no_topo_app/app/notices.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/features/notices/presentation/bloc/notices_bloc.dart';
import 'package:comprei_no_topo_app/features/notices/presentation/bloc/push_cubit.dart';
import 'package:comprei_no_topo_app/features/notices/presentation/widgets/notices_inbox.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/notices/notices_support.dart';
import '../features/street_mode/street_fakes.dart';
import '../features/street_mode/street_fixture.dart';

class _Auth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _Privacy extends MockCubit<bool> implements PrivacyCubit {}

void main() {
  final signedIn = AuthState(
    status: AuthStatus.authenticated,
    session: AuthSessionEntity(
      mode: AuthSessionMode.authenticated,
      profile: UserProfileEntity.guest().copyWith(ownerId: 'dono'),
      hasExistingCloudProfile: true,
    ),
  );
  final signedOut = AuthState(
    status: AuthStatus.guest,
    session: AuthSessionEntity.guest(),
  );

  late FakeNotices repository;
  late FakePush push;
  late GoRouter router;
  late NoticesBloc notices;
  late PushCubit cubit;

  Future<void> start(
    WidgetTester tester, {
    String at = '/outra',
    List<AuthState> states = const [],
    bool mounted = true,
    StreetWorld? street,
  }) async {
    repository = FakeNotices();
    push = FakePush();
    notices = repository.bloc();
    cubit = pushCubit(push, FakeDevices());
    router = GoRouter(
      initialLocation: at,
      routes: [
        GoRoute(path: noticesPath, redirect: (_, _) => noticesOverview),
        GoRoute(
          path: AppDestination.visaoGeral.path,
          builder: (_, state) => AppNoticesLink(
            open: state.uri.queryParameters['painel'] == 'avisos',
            child: const Scaffold(body: Text('Visão geral')),
          ),
        ),
        GoRoute(
          path: '/outra',
          builder: (_, _) => const Scaffold(body: Text('Outra')),
        ),
      ],
    );
    final gate = (street ?? StreetWorld(account: account(enabled: false)))
        .cubit();
    addTearDown(() => unawaited(gate.close()));
    await gate.sessionStarted('dono');
    final auth = _Auth();
    whenListen(auth, Stream.fromIterable(states), initialState: signedOut);
    // A assinatura nasceu no relógio do teste: esperar o fim dela trava.
    addTearDown(() => unawaited(notices.close()));
    addTearDown(() => unawaited(cubit.close()));
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: auth),
          BlocProvider.value(value: notices),
          BlocProvider.value(value: cubit),
          BlocProvider.value(value: gate),
        ],
        child: AppNotices(
          router: router,
          taps: push.taps,
          child: mounted
              ? MaterialApp.router(
                  theme: CntTheme.light(),
                  routerConfig: router,
                )
              : const SizedBox(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  String location() =>
      router.routerDelegate.currentConfiguration.uri.toString();

  testWidgets('/avisos abre a caixa sobre a Visão geral e limpa o endereço', (
    tester,
  ) async {
    await start(tester, at: noticesPath);
    expect(find.byType(NoticesInbox), findsOneWidget);
    expect(location(), AppDestination.visaoGeral.path);
    await tester.tap(find.byTooltip('Fechar avisos'));
    await tester.pumpAndSettle();
    expect(find.byType(NoticesInbox), findsNothing);
    expect(find.text('Visão geral'), findsOneWidget);
    // O link funciona de novo.
    router.go(noticesPath);
    await tester.pumpAndSettle();
    expect(find.byType(NoticesInbox), findsOneWidget);
  });

  testWidgets('o toque abre a caixa sobre a tela atual, uma vez', (
    tester,
  ) async {
    await start(tester, at: '/outra');
    push.opened.add(null);
    await tester.pumpAndSettle();
    push.opened.add(null);
    await tester.pumpAndSettle();
    expect(find.byType(NoticesInbox), findsOneWidget);
    expect(location(), '/outra');
  });

  testWidgets('antes de entrar, o toque espera a sessão', (tester) async {
    await start(tester, mounted: false);
    push.opened.add(null);
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(router.routeInformationProvider.value.uri.path, noticesPath);
  });

  testWidgets('a sessão liga os avisos sem pedir permissão, e a saída limpa', (
    tester,
  ) async {
    await start(tester, states: [signedIn]);
    expect(
      (notices.state.ownerId, cubit.state.status),
      ('dono', PushStatus.off),
    );
    expect(push.calls, isEmpty);
    await start(tester, states: [signedIn, signedOut]);
    expect(
      (notices.state.ownerId, cubit.state.status),
      (null, PushStatus.unknown),
    );
  });

  testWidgets('com o modo rua bloqueado, nenhum aviso é lido', (tester) async {
    final street = StreetWorld();
    await start(tester, states: [signedIn], street: street);
    expect(repository.streams, isEmpty);
    expect(
      (notices.state.ownerId, cubit.state.status),
      (null, PushStatus.unknown),
    );
    // Chega à rede segura, abre; sai dela, para.
    street.moveTo(reading());
    await tester.pumpAndSettle();
    expect(repository.streams.keys, ['dono']);
    expect(notices.state.ownerId, 'dono');
    street.moveTo(awayReading);
    await tester.pumpAndSettle();
    expect(notices.state.ownerId, isNull);
    expect(repository.streams['dono']!.hasListener, isFalse);
  });

  for (final width in [320.0, 360.0, 375.0, 1024.0, 1440.0]) {
    testWidgets('o sino cabe no topo em $width', (tester) async {
      tester.view
        ..physicalSize = Size(width, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final privacy = _Privacy();
      whenListen(privacy, const Stream<bool>.empty(), initialState: false);
      var taps = 0;
      Future<void> show(int unread, {VoidCallback? open}) => tester.pumpWidget(
        BlocProvider<PrivacyCubit>.value(
          value: privacy,
          child: MaterialApp(
            theme: CntTheme.light(),
            home: AppShell(
              currentIndex: 1,
              onSelectDestination: (_) {},
              onToggleTheme: () {},
              unreadNotices: unread,
              onOpenNotices: open,
              body: const SizedBox(),
            ),
          ),
        ),
      );
      await show(0);
      expect(find.byTooltip('Avisos'), findsNothing);
      await show(0, open: () => taps++);
      expect(find.byTooltip('Avisos'), findsOneWidget);
      await show(120, open: () => taps++);
      expect(find.text('99+'), findsOneWidget);
      await tester.tap(find.byTooltip('Avisos, 120 não lidos'));
      expect(taps, 1);
      expect(tester.takeException(), isNull);
    });
  }
}
