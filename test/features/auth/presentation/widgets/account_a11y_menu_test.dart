import 'dart:ui' show Tristate;

import 'package:comprei_no_topo_app/app/arrange.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_layouts.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/file_export_bloc.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/a11y_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/api_health_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/bench_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_choice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/copy/measurement_copy.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/account_preference_status.dart';
import 'package:comprei_no_topo_app/app/account_tools.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/smart_import_export_sheet.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/custom_products_overlay.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../support/transfer_fixture.dart';
import '../../../../support/pump_loading.dart';

/// Uma tela com um rascunho alterado.
class _Draft implements ArrangeHost {
  _Draft({required this.leaves});
  final bool leaves;
  int asked = 0;

  @override
  CntArrangeSurface get surface => arrangedScreens.first.surface;
  @override
  bool get panel => false;
  @override
  bool get arranging => true;
  @override
  void start() {}
  @override
  Future<bool> leave() async {
    asked++;
    return leaves;
  }

  @override
  void cancel() {}
  @override
  void reveal(String block) {}
}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

class _MockPortfolioBloc extends MockBloc<PortfolioEvent, PortfolioState>
    implements PortfolioBloc {}

class _MockApiHealthCubit extends MockCubit<ApiHealthState>
    implements ApiHealthCubit {}

void main() {
  late SharedPreferences prefs;
  late _MockAuthBloc authBloc;
  late _MockPortfolioBloc portfolioBloc;
  late _MockApiHealthCubit healthCubit;

  setUpAll(() {
    registerFallbackValue(const AuthStarted());
    registerFallbackValue(const AuthPreferencesRequested());
    registerFallbackValue(const PortfolioLiveQuotesRequested());
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    authBloc = _MockAuthBloc();
    portfolioBloc = _MockPortfolioBloc();
    healthCubit = _MockApiHealthCubit();
    when(() => authBloc.state).thenReturn(
      AuthState(status: AuthStatus.guest, session: AuthSessionEntity.guest()),
    );
    when(() => portfolioBloc.state).thenReturn(const PortfolioState());
    when(() => healthCubit.state).thenReturn(const ApiHealthState());
  });

  testWidgets('Only an acknowledged preference write is saved to the account', (
    tester,
  ) async {
    for (final row in {
      'unknown': 'Nenhuma gravação',
      'saving': 'Salvando preferências',
      'failed': 'Não foi possível salvar',
      'local': 'Preferências salvas neste aparelho',
      'confirmed': 'Preferências salvas na conta',
    }.entries) {
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.light(),
          home: Scaffold(
            body: AccountPreferenceStatus(preferenceStatus: row.key),
          ),
        ),
      );
      expect(find.bySemanticsLabel(RegExp(row.value)), findsOneWidget);
      if (row.key != 'confirmed') {
        expect(
          find.textContaining('Preferências salvas na conta'),
          findsNothing,
        );
      }
    }
  });

  Future<void> openMenu(
    WidgetTester tester,
    Size size, {
    bool dark = false,
    double scale = 1,
    LayoutCubit? layouts,
    ArrangeHub? hub,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>(
            create: (_) => ThemeCubit(SharedDevicePreferences(prefs)),
          ),
          BlocProvider<PrivacyCubit>(
            create: (_) => PrivacyCubit(SharedDevicePreferences(prefs)),
          ),
          BlocProvider<A11yCubit>(
            create: (_) => A11yCubit(SharedDevicePreferences(prefs)),
          ),
          BlocProvider<BenchCubit>(
            create: (_) => BenchCubit(SharedDevicePreferences(prefs)),
          ),
          BlocProvider<LensCubit>(
            create: (_) => LensCubit(SharedDevicePreferences(prefs)),
          ),
          if (layouts != null) BlocProvider.value(value: layouts),
          if (hub != null) BlocProvider.value(value: hub),
          BlocProvider<AuthBloc>.value(value: authBloc),
          AppPortfolioScope.value(value: portfolioBloc),
          BlocProvider<ApiHealthCubit>.value(value: healthCubit),
        ],
        child: MediaQuery(
          data: MediaQueryData(size: size),
          child: MaterialApp(
            theme: dark ? CntTheme.dark() : CntTheme.light(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => showAccountTools(context),
                  child: const Text('Abrir conta'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Abrir conta'));
    await pumpLoading(tester);
  }

  group('Organização das telas', () {
    final mine = ScreenLayout(order: const ['a']);
    LayoutCubit arranged() {
      final cubit = LayoutCubit(
        CatalogLayouts(
          LayoutDocument(
            forms: {
              CntLayoutForm.phone: {'ativos': mine, 'mercado': mine},
              CntLayoutForm.large: {
                'visao-geral--price': mine,
                'visao-geral--business': mine,
                'visao-geral.kpis': mine,
                'raio-x.tecnica': mine,
                'tela-antiga': mine,
              },
            },
            nav: const NavLayout(order: ['mercado']),
          ),
        ),
      );
      addTearDown(cubit.close);
      return cubit;
    }

    Finder row(String name) => find.ancestor(
      of: find.text(name),
      matching: find.byWidgetPredicate((widget) => widget is MergeSemantics),
    );
    Future<void> tap(WidgetTester tester, Finder what) async {
      await tester.ensureVisible(what);
      await tester.pumpAndSettle();
      await tester.tap(what);
      await tester.pumpAndSettle();
    }

    testWidgets('quem nunca organizou não a vê', (tester) async {
      final layouts = LayoutCubit(CatalogLayouts(const LayoutDocument()));
      addTearDown(layouts.close);
      await openMenu(tester, const Size(1200, 900), layouts: layouts);
      expect(find.text('Organização das telas'), findsNothing);
      expect(find.text('Restaurar tudo'), findsNothing);
    });

    for (final size in [const Size(390, 844), const Size(1200, 900)]) {
      testWidgets('restaura uma tela, o menu e tudo em $size', (tester) async {
        final layouts = arranged();
        await openMenu(tester, size, layouts: layouts);
        expect(find.text('Celular'), findsOneWidget);
        expect(find.text('Tela larga'), findsOneWidget);
        expect(row('Meus ativos'), findsOneWidget);
        expect(row('Mercado'), findsOneWidget);
        expect(row('Raio-X'), findsOneWidget);
        expect(row('Visão geral'), findsOneWidget);
        Finder restore(String name) =>
            find.descendant(of: row(name), matching: find.text('Restaurar'));
        await tap(tester, restore('Visão geral'));
        expect(find.text('Restaurar Visão geral?'), findsOneWidget);
        await tap(tester, find.text('Cancelar'));
        expect(row('Visão geral'), findsOneWidget);
        await tap(tester, restore('Visão geral'));
        await tap(tester, find.text('Restaurar').last);
        expect(row('Visão geral'), findsNothing);
        // As duas visões e os indicadores voltam juntos; o resto fica.
        expect(layouts.state.document.forms[CntLayoutForm.large]!.keys, [
          'raio-x.tecnica',
          'tela-antiga',
        ]);
        expect(layouts.state.document.forms[CntLayoutForm.phone], hasLength(2));
        await tap(tester, restore('Menu'));
        await tap(tester, find.text('Restaurar').last);
        expect(layouts.state.document.nav.isEmpty, isTrue);
        await tap(tester, find.text('Restaurar tudo'));
        await tap(tester, find.text('Restaurar').last);
        expect(layouts.state.document.isEmpty, isTrue);
        expect(find.text('Organização das telas'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    test('toda tela organizável tem um nome na lista', () {
      final known = {
        for (final destination in AppDestination.values) destination.id,
      };
      for (final screen in arrangedScreens) {
        for (final surface in [screen.surface, ...screen.surface.parts]) {
          for (final lens in CntLens.values) {
            final key = surface.keyFor(lens);
            expect(known, contains(key.split(RegExp(r'\.|--')).first));
          }
        }
      }
    });
  });

  for (final stay in [true, false]) {
    testWidgets('Sair com a organização não concluída pergunta: fica=$stay', (
      tester,
    ) async {
      when(() => authBloc.state).thenReturn(
        AuthState(
          status: AuthStatus.authenticated,
          session: AuthSessionEntity(
            mode: AuthSessionMode.authenticated,
            profile: AuthSessionEntity.guest().profile.copyWith(ownerId: 'u'),
          ),
        ),
      );
      final hub = ArrangeHub();
      addTearDown(hub.close);
      final screen = _Draft(leaves: !stay);
      hub.show(screen);
      await openMenu(tester, const Size(1200, 900), hub: hub);
      clearInteractions(authBloc);
      await tester.tap(find.text('Sair da conta Google'));
      await tester.pumpAndSettle();
      expect(screen.asked, 1);
      verifyNever(
        () => authBloc.add(any(that: isNot(isA<AuthSignOutRequested>()))),
      );
      if (stay) {
        verifyNever(() => authBloc.add(const AuthSignOutRequested()));
        expect(find.text('Minha conta'), findsOneWidget);
      } else {
        verify(() => authBloc.add(const AuthSignOutRequested())).called(1);
        expect(find.text('Minha conta'), findsNothing);
      }
    });
  }

  testWidgets('Conta não transfere uma abertura pendente para outro titular', (
    tester,
  ) async {
    AuthState account(String id) => AuthState(
      status: AuthStatus.authenticated,
      session: AuthSessionEntity(
        mode: AuthSessionMode.authenticated,
        profile: AuthSessionEntity.guest().profile.copyWith(ownerId: id),
      ),
    );
    when(() => authBloc.state).thenReturn(account('A'));
    when(() => portfolioBloc.state).thenReturn(
      const PortfolioState(
        ownerId: 'A',
        isAuthenticated: true,
        status: PortfolioLoadStatus.ready,
      ),
    );
    await openMenu(tester, const Size(1200, 900));
    await tester.tap(find.text('Carteira'));
    await tester.pumpAndSettle();
    // The session has changed but the previous frame is still interactive.
    when(() => authBloc.state).thenReturn(account('B'));
    await tester.tap(find.text('Outros ativos'));
    await tester.pumpAndSettle();
    expect(find.text('Minha conta'), findsNothing);
    expect(find.byType(CustomProductsOverlay), findsNothing);
  });

  for (final (label, panel) in [
    ('Importar e exportar', SmartImportExportSheet),
    ('Outros ativos', CustomProductsOverlay),
  ]) {
    testWidgets('Conta fecha antes de abrir $label', (tester) async {
      if (panel == SmartImportExportSheet) {
        getIt.registerFactory<FileExportBloc>(testFileExportBloc);
        addTearDown(() => getIt.unregister<FileExportBloc>());
      }
      when(() => portfolioBloc.state)
          .thenReturn(const PortfolioState(status: PortfolioLoadStatus.ready));
      await openMenu(tester, const Size(1200, 900));
      await tester.tap(find.text('Carteira'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(find.text('Minha conta'), findsNothing);
      expect(find.byType(panel), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final dark in [false, true]) {
    for (final width in [390.0, 1440.0]) {
      for (final failed in [false, true]) {
        testWidgets(
          'Conta distingue espera e falha $width dark=$dark failed=$failed',
          (tester) async {
            final profile = AuthSessionEntity.guest().profile.copyWith(
              ownerId: 'u',
              displayName: 'Usuário teste',
              email: 'test@example.com',
            );
            when(() => authBloc.state).thenReturn(
              AuthState(
                status: AuthStatus.authenticated,
                preferenceStatus: 'failed',
                session: AuthSessionEntity(
                  mode: AuthSessionMode.authenticated,
                  profile: profile,
                ),
              ),
            );
            when(() => portfolioBloc.state).thenReturn(
              PortfolioState(
                ownerId: 'u',
                isAuthenticated: true,
                status: failed
                    ? PortfolioLoadStatus.failure
                    : PortfolioLoadStatus.loading,
                readFailed: failed,
              ),
            );
            when(() => healthCubit.state).thenReturn(
              ApiHealthState(
                status: failed
                    ? HealthLoadStatus.offline
                    : HealthLoadStatus.loading,
              ),
            );
            await openMenu(tester, Size(width, 900), dark: dark);
            expect(find.text('Conta conectada'), findsOneWidget);
            expect(
              find.textContaining('Não foi possível salvar as preferências'),
              findsOneWidget,
            );
            expect(find.text('Sincronizada'), findsNothing);
            if (failed) {
              expect(find.text('Tentar de novo'), findsOneWidget);
              expect(find.text('Verificar conexão'), findsOneWidget);
            } else {
              expect(find.text('Carregando a carteira…'), findsOneWidget);
              expect(find.text('Verificando a plataforma…'), findsOneWidget);
              expect(find.text('Tentar de novo'), findsNothing);
            }
          },
        );
      }
    }
  }
  testWidgets('Tema da sessão acompanha o tema local ao alterar a escala', (
    tester,
  ) async {
    when(() => authBloc.state).thenReturn(
      AuthState(
        status: AuthStatus.authenticated,
        session: AuthSessionEntity(
          mode: AuthSessionMode.authenticated,
          profile: AuthSessionEntity.guest().profile.copyWith(ownerId: 'u'),
        ),
      ),
    );
    await openMenu(tester, const Size(1200, 900));
    final context = tester.element(find.text('Tema'));
    final theme = context.read<ThemeCubit>();
    final target = theme.isDark
        ? AppThemePreference.light
        : AppThemePreference.dark;
    await tester.tap(find.text(theme.isDark ? 'Escuro' : 'Claro'));
    await tester.pumpAndSettle();
    verifyNever(() => authBloc.add(any()));
    await tester.tap(find.text(theme.isDark ? 'Claro' : 'Escuro'));
    await tester.pumpAndSettle();
    expect(theme.contractValue, target.value);
    verify(
      () => authBloc.add(AuthPreferencesRequested(ownerId: 'u', theme: target)),
    ).called(1);
    await tester.tap(find.text('200%'));
    await tester.pumpAndSettle();
    expect(theme.contractValue, target.value);
  });

  testWidgets('desktop account menu exposes the four accessibility options', (
    tester,
  ) async {
    await openMenu(tester, const Size(1200, 900));

    expect(find.text('Tamanho do texto'), findsOneWidget);
    expect(find.text('Alto contraste'), findsOneWidget);
    expect(find.text('Reduzir movimento'), findsOneWidget);
    expect(find.text('Densidade'), findsOneWidget);

    await tester.tap(find.text('200%'));
    await tester.pumpAndSettle();
    expect(prefs.getInt('comprei_no_topo_text_scale'), 200);

    await tester.tap(find.text('Alto contraste'));
    await tester.pumpAndSettle();
    expect(prefs.getBool('comprei_no_topo_high_contrast'), isTrue);

    await tester.tap(find.text('Compacta'));
    await tester.pumpAndSettle();
    expect(prefs.getString('comprei_no_topo_density_mode'), 'compacta');

    // A bancada não vai para o perfil, e a densidade de antes fica guardada.
    clearInteractions(authBloc);
    await tester.tap(find.text('Tabela'));
    await tester.pumpAndSettle();
    expect(prefs.getBool('comprei_no_topo_bench'), isTrue);
    expect(prefs.getString('comprei_no_topo_density_mode'), 'compacta');
    verifyNever(() => authBloc.add(any()));
    await tester.tap(find.text('Compacta'));
    await tester.pumpAndSettle();
    expect(prefs.getBool('comprei_no_topo_bench'), isFalse);

    clearInteractions(authBloc);
    await tester.ensureVisible(find.text('Tom descontraído'));
    await tester.tap(find.text('Tom descontraído'));
    await tester.pumpAndSettle();
    expect(prefs.getBool('comprei_no_topo_playful_tone'), isTrue);
    await tester.ensureVisible(find.text('Mostrar leitura dos gráficos'));
    await tester.tap(find.text('Mostrar leitura dos gráficos'));
    await tester.pumpAndSettle();
    expect(prefs.getBool('comprei_no_topo_chart_readings'), isTrue);
    await tester.ensureVisible(find.text('Visão das análises'));
    await tester.tap(find.text('Técnica'));
    await tester.pumpAndSettle();
    expect(prefs.getString('comprei_no_topo_lens'), 'price');
    // Fica no aparelho: o perfil da conta não tem este campo.
    verifyNever(() => authBloc.add(any()));
    expect(find.textContaining('Só neste aparelho.'), findsNWidgets(3));
  });

  for (final measured in [true, false]) {
    testWidgets('a chave de medição se anuncia e grava, ligada=$measured', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      when(() => authBloc.state).thenReturn(
        AuthState(
          status: AuthStatus.authenticated,
          session: AuthSessionEntity(
            mode: AuthSessionMode.authenticated,
            profile: UserProfileEntity.guest().copyWith(
              ownerId: 'u',
              analyticsEnabled: measured,
            ),
          ),
        ),
      );
      await openMenu(tester, const Size(390, 844));
      final title = find.text(MeasurementCopy.title);
      await tester.ensureVisible(title);
      await tester.pumpAndSettle();
      final node = tester.getSemantics(
        find.ancestor(of: title, matching: find.byType(CntPreferenceSwitch)),
      );
      final data = node.getSemanticsData();
      expect(data.label, contains(MeasurementCopy.title));
      expect('${data.label}${data.hint}', contains(MeasurementCopy.detail));
      expect(
        data.flagsCollection.isToggled,
        measured ? Tristate.isTrue : Tristate.isFalse,
      );
      await tester.tap(title);
      verify(
        () => authBloc.add(
          AuthMeasurementChosen(ownerId: 'u', enabled: !measured),
        ),
      ).called(1);
      semantics.dispose();
    });
  }

  testWidgets('sem conta não há chave de medição', (tester) async {
    await openMenu(tester, const Size(1200, 900));
    expect(find.text('Tom descontraído'), findsOneWidget);
    expect(find.text(MeasurementCopy.title), findsNothing);
  });

  testWidgets('mobile account menu exposes the four accessibility options', (
    tester,
  ) async {
    await openMenu(tester, const Size(390, 844));

    expect(find.text('Tamanho do texto'), findsOneWidget);
    expect(find.text('Alto contraste'), findsOneWidget);
    expect(find.text('Reduzir movimento'), findsOneWidget);
    expect(find.text('Densidade'), findsOneWidget);

    await tester.ensureVisible(find.text('Reduzir movimento'));
    await tester.tap(find.text('Reduzir movimento'));
    await tester.pumpAndSettle();
    expect(prefs.getBool('comprei_no_topo_reduce_motion'), isTrue);
  });

  for (final size in [
    const Size(320, 740),
    const Size(844, 390),
    const Size(1920, 1080),
  ]) {
    testWidgets('Conta com texto ampliado, máscara e abas em $size', (
      tester,
    ) async {
      final session = AuthSessionEntity(
        mode: AuthSessionMode.authenticated,
        profile: AuthSessionEntity.guest().profile.copyWith(
          ownerId: 'u',
          displayName: 'Conta de teste com nome longo',
          email: 'usuario.teste@exemplo.com',
          photoUrl: 'invalid',
        ),
      );
      when(() => authBloc.state).thenReturn(
        AuthState(
          status: AuthStatus.authenticated,
          session: session,
          preferenceStatus: 'confirmed',
        ),
      );
      when(() => portfolioBloc.state).thenReturn(
        const PortfolioState(
          ownerId: 'u',
          isAuthenticated: true,
          status: PortfolioLoadStatus.ready,
        ),
      );
      when(() => healthCubit.state)
          .thenReturn(const ApiHealthState(status: HealthLoadStatus.online));
      await openMenu(tester, size, dark: true, scale: 2);
      Future<void> tapText(String text) async {
        await tester.ensureVisible(find.text(text));
        await tester.pumpAndSettle();
        await tester.tap(find.text(text));
        await tester.pumpAndSettle();
      }

      expect(tester.takeException(), isNull);
      expect(find.text('Conta de teste com nome longo'), findsOneWidget);
      expect(find.text('usuario.teste@exemplo.com'), findsOneWidget);
      if (size.width >= 768) {
        expect(
          tester.getSize(find.byKey(const ValueKey('cnt-detail-drawer'))).width,
          lessThanOrEqualTo(560),
        );
      }
      await tapText('Ocultar valores');
      expect(find.text('Conta protegida'), findsOneWidget);
      expect(find.text('usuario.teste@exemplo.com'), findsNothing);
      expect(find.text('Conta de teste com nome longo'), findsNothing);
      final avatar = tester.widget<CntUserAvatar>(find.byType(CntUserAvatar));
      expect(avatar.photoUrl, isNull);
      expect(avatar.initials, isEmpty);
      expect(prefs.getBool('comprei_no_topo_privacy_masked'), isTrue);
      await tapText('Carteira');
      expect(
        find.text('Plataforma online e carteira carregada.'),
        findsOneWidget,
      );
      expect(find.text('Tamanho do texto'), findsNothing);
      expect(find.text('Movimentações'), findsNothing);
      await tapText('Detalhes da sincronização');
      expect(find.text('Movimentações'), findsOneWidget);
      expect(find.text('Posições'), findsOneWidget);
      expect(find.text('Ainda não sincronizado'), findsNWidgets(2));
      expect(find.text('Livro'), findsNothing);
      expect(find.text('Projeção'), findsNothing);
      await tapText('Preferências');
      expect(find.text('Conta protegida'), findsOneWidget);
      await tapText('Ocultar valores');
      expect(find.text('usuario.teste@exemplo.com'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'A troca de conta bloqueia as ferramentas e oculta revisões de outro titular',
    (tester) async {
      when(() => authBloc.state).thenReturn(
        AuthState(
          status: AuthStatus.authenticated,
          session: AuthSessionEntity(
            mode: AuthSessionMode.authenticated,
            profile: AuthSessionEntity.guest().profile.copyWith(
              ownerId: 'novo',
            ),
          ),
        ),
      );
      when(() => portfolioBloc.state).thenReturn(
        const PortfolioState(
          ownerId: 'anterior',
          isAuthenticated: true,
          status: PortfolioLoadStatus.ready,
        ),
      );
      await openMenu(tester, const Size(1200, 900));
      await tester.tap(find.text('Carteira'));
      await tester.pumpAndSettle();
      expect(find.text('Aguardando a carteira.'), findsOneWidget);
      await tester.tap(find.text('Atualizar cotações'));
      await tester.tap(find.text('Recalcular carteira'));
      await tester.pumpAndSettle();
      verifyNever(() => portfolioBloc.add(any()));
      await tester.tap(find.text('Detalhes da sincronização'));
      await tester.pumpAndSettle();
      expect(find.text('Movimentações'), findsNothing);
    },
  );
}
