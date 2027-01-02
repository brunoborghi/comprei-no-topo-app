import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/app/open_session.dart';
import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_cubit.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../features/street_mode/street_fakes.dart';
import '../features/street_mode/street_fixture.dart';

class _Auth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _Portfolio extends MockBloc<PortfolioEvent, PortfolioState>
    implements PortfolioBloc {}

class _Alerts extends MockBloc<PriceAlertsEvent, PriceAlertsState>
    implements PriceAlertsBloc {}

AuthState signedIn(String owner) => AuthState(
  status: AuthStatus.authenticated,
  session: AuthSessionEntity(
    mode: AuthSessionMode.authenticated,
    profile: UserProfileEntity.guest().copyWith(ownerId: owner),
    hasExistingCloudProfile: true,
  ),
);

void main() {
  const clear = PortfolioSubscriptionRequested(
    ownerId: 'guest',
    isAuthenticated: false,
    clearOnly: true,
  );
  const clearAlerts = PriceAlertsSubscriptionRequested(
    ownerId: 'guest',
    isAuthenticated: false,
  );
  PortfolioSubscriptionRequested open(String owner) =>
      PortfolioSubscriptionRequested(ownerId: owner, isAuthenticated: true);
  PriceAlertsSubscriptionRequested openAlerts(String owner) =>
      PriceAlertsSubscriptionRequested(ownerId: owner, isAuthenticated: true);

  late List<Object> portfolio, alerts;
  late StreamController<AuthState> auth;
  late StreetCubit street;
  late SessionAccess access;
  late GlobalKey<ScaffoldMessengerState> messenger;

  setUpAll(() {
    registerFallbackValue(clear);
    registerFallbackValue(clearAlerts);
  });

  Future<void> start(WidgetTester tester, StreetWorld world) async {
    portfolio = [];
    alerts = [];
    auth = StreamController.broadcast();
    street = world.cubit();
    access = SessionAccess();
    access.approve('A', access.begin('A'));
    messenger = GlobalKey();
    final authBloc = _Auth(), money = _Portfolio(), bells = _Alerts();
    whenListen(
      authBloc,
      auth.stream,
      initialState: AuthState(
        status: AuthStatus.guest,
        session: AuthSessionEntity.guest(),
      ),
    );
    when(() => money.add(any())).thenAnswer(
      (call) => portfolio.add(call.positionalArguments.single as Object),
    );
    when(() => bells.add(any())).thenAnswer(
      (call) => alerts.add(call.positionalArguments.single as Object),
    );
    addTearDown(() => unawaited(street.close()));
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider.value(value: street),
          BlocProvider<PortfolioBloc>.value(value: money),
          BlocProvider<PriceAlertsBloc>.value(value: bells),
        ],
        child: AppOpenSession(
          access: access,
          messenger: messenger,
          child: MaterialApp(
            theme: CntTheme.light(),
            scaffoldMessengerKey: messenger,
            home: const Scaffold(),
          ),
        ),
      ),
    );
  }

  Future<void> enter(WidgetTester tester, String owner) async {
    auth.add(signedIn(owner));
    await tester.pump();
    await street.sessionStarted(owner);
    await tester.pump();
  }

  testWidgets('a conta sozinha não carrega nada: espera o portão', (
    tester,
  ) async {
    await start(tester, StreetWorld(account: account(enabled: false)));
    auth.add(signedIn('A'));
    await tester.pump();
    expect([...portfolio, ...alerts], isEmpty);
    await street.sessionStarted('A');
    await tester.pump();
    expect(portfolio, [open('A')]);
    expect(alerts, [openAlerts('A')]);
  });

  testWidgets('em rede segura carrega; na rua, só depois do desbloqueio', (
    tester,
  ) async {
    await start(tester, StreetWorld()..network = reading());
    await enter(tester, 'A');
    expect(portfolio, [open('A')]);

    await tester.pumpWidget(const SizedBox());
    await start(tester, StreetWorld());
    await enter(tester, 'A');
    expect([...portfolio, ...alerts], isEmpty);
    await street.unlock();
    await tester.pump();
    expect(portfolio, [open('A')]);
    expect(alerts, [openAlerts('A')]);
  });

  testWidgets('bloquear limpa, cancela o que está em curso e tira o aviso', (
    tester,
  ) async {
    final world = StreetWorld()..network = reading();
    await start(tester, world);
    await enter(tester, 'A');
    final request = RequestOptions(path: '/api/qualquer');
    access.track(request);
    final before = access.generation;
    messenger.currentState!.showSnackBar(
      cntSnackBar('Compra registrada', type: CntNoticeType.success),
    );
    await tester.pumpAndSettle();
    expect(find.text('Compra registrada'), findsOneWidget);

    world.moveTo(awayReading);
    await tester.pump();
    await tester.pump();
    expect(portfolio, [open('A'), clear]);
    expect(alerts, [openAlerts('A'), clearAlerts]);
    expect(request.cancelToken!.isCancelled, isTrue);
    // A resposta atrasada é recusada, e a conta continua aprovada.
    expect(access.allows('A', before), isFalse);
    expect(access.allows('A', access.generation), isTrue);
    expect(find.text('Compra registrada'), findsNothing);

    await street.unlock();
    await tester.pump();
    expect(portfolio, [open('A'), clear, open('A')]);
    expect(alerts, [openAlerts('A'), clearAlerts, openAlerts('A')]);
  });

  testWidgets('sair limpa uma vez e não reaprova a conta', (tester) async {
    await start(tester, StreetWorld()..network = reading());
    await enter(tester, 'A');
    access.invalidate();
    auth.add(AuthState.initial());
    await tester.pump();
    street.sessionEnded();
    await tester.pump();
    expect(portfolio, [open('A'), clear]);
    expect(access.allows('A', access.generation), isFalse);
  });

  testWidgets('trocar de conta nunca carrega a nova com o portão da antiga', (
    tester,
  ) async {
    final world = StreetWorld()..network = reading();
    await start(tester, world);
    await enter(tester, 'A');
    world.network = awayReading;
    // Como no app: o portão recomeça antes de este ouvinte ver a conta nova.
    unawaited(street.sessionStarted('B'));
    auth.add(signedIn('B'));
    await tester.pump();
    await tester.pump();
    expect(portfolio, [open('A'), clear]);
    await street.unlock();
    await tester.pump();
    expect(portfolio.last, open('B'));
  });
}
