import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/network/cnt_auth_client.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/smart_import_export_sheet.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_intelligence_cubit.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/dados_de_mercado_widgets.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockDio extends Mock implements Dio {}

class _MockPortfolioBloc extends MockBloc<PortfolioEvent, PortfolioState>
    implements PortfolioBloc {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

class _MockMarketIntelligenceCubit extends MockCubit<MarketIntelligenceState>
    implements MarketIntelligenceCubit {}

void main() {
  const preview =
      'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA';
  setUpAll(() {
    registerFallbackValue(
      const PortfolioResetRequested(confirmPhrase: 'ZERAR'),
    );
  });

  group('CntAuthMe RBAC (investor vs admin)', () {
    test('defaults to investor and isAdmin=false when fields are absent', () {
      final me = CntAuthMe.fromJson(const {
        'uid': 'u1',
        'email': 'investor@test.com',
        'name': 'Investidor',
      });
      expect(me.roles, const ['investor']);
      expect(me.isAdmin, isFalse);
    });

    test('parses admin role and isAdmin=true from /api/v1/auth/me payload', () {
      final me = CntAuthMe.fromJson(const {
        'uid': 'u2',
        'email': 'bruno.borghi@gmail.com',
        'name': 'Bruno',
        'roles': ['investor', 'admin'],
        'isAdmin': true,
      });
      expect(me.roles, contains('admin'));
      expect(me.isAdmin, isTrue);
    });
  });

  group('PortfolioApiDataSourceImpl', () {
    test(
      'fetchPortfolio returns empty snapshot without demo injection',
      () async {
        final dio = _MockDio();
        when(() => dio.get<Map<String, dynamic>>('/api/v1/portfolio'))
            .thenAnswer(
              (_) async => Response<Map<String, dynamic>>(
                requestOptions: RequestOptions(path: '/api/v1/portfolio'),
                statusCode: 200,
                data: const {
                  'ownerId': 'u1',
                  'assets': <dynamic>[],
                  'transactions': <dynamic>[],
                  'customProducts': <dynamic>[],
                  'classTargets': <String, dynamic>{},
                },
              ),
            );

        final ds = PortfolioApiDataSourceImpl(dio);
        final snapshot = await ds.fetchPortfolio();

        expect(snapshot.assets, isEmpty);
        expect(snapshot.transactions, isEmpty);
      },
    );

    test(
      'resetPortfolio posts confirmPhrase and returns backup JSON',
      () async {
        final dio = _MockDio();
        when(
          () => dio.post<Map<String, dynamic>>(
            '/api/v1/portfolio/reset',
            data: {'confirmPhrase': 'ZERAR'},
            options: any(named: 'options'),
          ),
        ).thenAnswer(
          (_) async => Response<Map<String, dynamic>>(
            requestOptions: RequestOptions(path: '/api/v1/portfolio/reset'),
            statusCode: 200,
            data: const {
              'cleared': true,
              'deletedCounts': {'assets': 3, 'transactions': 12},
              'backup': {'ownerId': 'u1', 'assets': <dynamic>[]},
              'resetAt': '2026-12-20T12:00:00Z',
            },
          ),
        );

        final ds = PortfolioApiDataSourceImpl(dio);
        final res = await ds.resetPortfolio(
          confirmPhrase: 'ZERAR',
          ownerId: 'u1',
          preview: preview,
          revision: 17,
        );

        expect(res.cleared, isTrue);
        expect(res.deletedCounts['assets'], 3);
        expect(res.backupJson, contains('"ownerId": "u1"'));
      },
    );
  });

  test(
    'Resposta perdida consulta o manifesto sem repetir a exclusão',
    () async {
      final dio = _MockDio();
      const path = '/api/v1/portfolio/reset';
      when(
        () => dio.post<Map<String, dynamic>>(
          path,
          data: any(named: 'data'),
          options: any(named: 'options'),
        ),
      ).thenThrow(DioException(requestOptions: RequestOptions(path: path)));
      when(
        () => dio.get<Map<String, dynamic>>(
          '$path/$preview',
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: path),
          data: {'status': 'cleared', 'id': preview, 'revision': 17},
        ),
      );
      final result = await PortfolioApiDataSourceImpl(dio).resetPortfolio(
        confirmPhrase: 'ZERAR',
        ownerId: 'u1',
        preview: preview,
        revision: 17,
      );
      expect(result.cleared, isTrue);
      expect(result.backupJson, isEmpty);
      verify(
        () => dio.post<Map<String, dynamic>>(
          path,
          data: any(named: 'data'),
          options: any(named: 'options'),
        ),
      ).called(1);
    },
  );

  group('PortfolioResetDangerCard widget', () {
    for (final dark in [false, true]) {
      for (final width in [360.0, 390.0, 1200.0, 1440.0]) {
        testWidgets('Restaurar exige frase e revisão $dark $width', (
          tester,
        ) async {
          tester.view.physicalSize = Size(width, width <= 390 ? 844 : 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final bloc = _MockPortfolioBloc();
          when(() => bloc.state).thenReturn(
            const PortfolioState(
              isAuthenticated: true,
              ownerId: 'u1',
              snapshot: PortfolioSnapshot(restoreId: preview, revision: 18),
              errorMessage: 'Prazo da cópia expirado.',
            ),
          );
          await tester.pumpWidget(
            MaterialApp(
              theme: dark ? CntTheme.dark() : CntTheme.light(),
              home: Scaffold(
                body: BlocProvider<PortfolioBloc>.value(
                  value: bloc,
                  child: const PortfolioResetDangerCard(),
                ),
              ),
            ),
          );
          expect(find.text('Revisão 18'), findsOneWidget);
          expect(find.text('Prazo da cópia expirado.'), findsOneWidget);
          final field = find.byKey(const Key('portfolio_reset_confirm_field'));
          final button = find.byKey(
            const Key('portfolio_reset_confirm_button'),
          );
          await tester.enterText(field, 'ZERAR');
          await tester.pump();
          expect(tester.widget<FilledButton>(button).onPressed, isNull);
          await tester.enterText(field, 'RESTAURAR');
          await tester.pump();
          await tester.tap(button);
          verify(
            () => bloc.add(
              const PortfolioResetRequested(
                confirmPhrase: 'RESTAURAR',
                preview: preview,
              ),
            ),
          ).called(1);
          expect(tester.takeException(), isNull);
        });
        testWidgets(
          'Exclusão bloqueada em falha de leitura e backup local $dark $width',
          (tester) async {
            tester.view.physicalSize = Size(width, 900);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            final bloc = _MockPortfolioBloc();
            when(() => bloc.state).thenReturn(
              const PortfolioState(
                status: PortfolioLoadStatus.failure,
                readFailed: true,
                lastResetBackupJson: '{}',
              ),
            );
            await tester.pumpWidget(
              MaterialApp(
                theme: dark ? CntTheme.dark() : CntTheme.light(),
                home: Scaffold(
                  body: BlocProvider<PortfolioBloc>.value(
                    value: bloc,
                    child: const PortfolioResetDangerCard(),
                  ),
                ),
              ),
            );
            expect(find.text('Salvar backup JSON'), findsOneWidget);
            expect(
              tester
                  .widget<FilledButton>(
                    find.byKey(const Key('portfolio_reset_confirm_button')),
                  )
                  .onPressed,
              isNull,
            );
            expect(
              tester
                  .widget<TextField>(
                    find.byKey(const Key('portfolio_reset_confirm_field')),
                  )
                  .enabled,
              isFalse,
            );
          },
        );
      }
    }
    testWidgets(
      'blocks confirm button until ZERAR is typed and dispatches event',
      (tester) async {
        final bloc = _MockPortfolioBloc();
        when(() => bloc.state).thenReturn(
          const PortfolioState(
            isAuthenticated: true,
            ownerId: 'u1',
            snapshot: PortfolioSnapshot(resetPreview: preview, revision: 17),
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: CntTheme.dark(),
            home: Scaffold(
              body: BlocProvider<PortfolioBloc>.value(
                value: bloc,
                child: const PortfolioResetDangerCard(),
              ),
            ),
          ),
        );

        final buttonFinder = find.byKey(
          const Key('portfolio_reset_confirm_button'),
        );
        expect(tester.widget<FilledButton>(buttonFinder).onPressed, isNull);

        await tester.enterText(
          find.byKey(const Key('portfolio_reset_confirm_field')),
          'apagar',
        );
        await tester.pump();
        expect(tester.widget<FilledButton>(buttonFinder).onPressed, isNull);

        await tester.enterText(
          find.byKey(const Key('portfolio_reset_confirm_field')),
          'ZERAR',
        );
        await tester.pump();
        expect(tester.widget<FilledButton>(buttonFinder).onPressed, isNotNull);

        await tester.tap(buttonFinder);
        await tester.pump();
        verify(
          () => bloc.add(
            const PortfolioResetRequested(
              confirmPhrase: 'ZERAR',
              preview: preview,
            ),
          ),
        ).called(1);
      },
    );
  });

  group('DumpsHubTab RBAC visibility', () {
    AuthState buildAuthState({required bool isAdmin}) => AuthState(
      status: AuthStatus.authenticated,
      session: AuthSessionEntity(
        mode: AuthSessionMode.authenticated,
        profile: UserProfileEntity.guest(),
        backendAuth: CntAuthMe(
          uid: 'u1',
          email: isAdmin ? 'admin@test.com' : 'user@test.com',
          name: isAdmin ? 'Admin' : 'User',
          authProvider: 'firebase_oidc',
          serverRuntime: 'dotnet-10',
          serverVersion: '3.0.0',
          scalarUrl: '/scalar',
          roles: isAdmin ? const ['investor', 'admin'] : const ['investor'],
          isAdmin: isAdmin,
        ),
      ),
    );

    testWidgets('hides admin upload and refresh buttons for regular investor', (
      tester,
    ) async {
      final authBloc = _MockAuthBloc();
      final intelCubit = _MockMarketIntelligenceCubit();
      when(() => authBloc.state).thenReturn(buildAuthState(isAdmin: false));
      when(() => intelCubit.state).thenReturn(const MarketIntelligenceState());

      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.dark(),
          home: Scaffold(
            body: MultiBlocProvider(
              providers: [
                BlocProvider<AuthBloc>.value(value: authBloc),
                BlocProvider<MarketIntelligenceCubit>.value(value: intelCubit),
              ],
              child: const SingleChildScrollView(child: DumpsHubTab()),
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('admin_upload_dump_button')), findsNothing);
      expect(
        find.byKey(const Key('admin_refresh_snapshots_button')),
        findsNothing,
      );
      expect(find.byKey(const Key('admin_restricted_notice')), findsOneWidget);
    });

    testWidgets('shows admin upload and refresh buttons when isAdmin is true', (
      tester,
    ) async {
      final authBloc = _MockAuthBloc();
      final intelCubit = _MockMarketIntelligenceCubit();
      when(() => authBloc.state).thenReturn(buildAuthState(isAdmin: true));
      when(() => intelCubit.state).thenReturn(const MarketIntelligenceState());

      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.dark(),
          home: Scaffold(
            body: MultiBlocProvider(
              providers: [
                BlocProvider<AuthBloc>.value(value: authBloc),
                BlocProvider<MarketIntelligenceCubit>.value(value: intelCubit),
              ],
              child: const SingleChildScrollView(child: DumpsHubTab()),
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('admin_upload_dump_button')), findsOneWidget);
      expect(
        find.byKey(const Key('admin_refresh_snapshots_button')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('admin_restricted_notice')), findsNothing);
      final refresh = find.byKey(const Key('admin_refresh_snapshots_button'));
      await tester.ensureVisible(refresh);
      await tester.tap(refresh);
      await tester.pumpAndSettle();
      expect(find.text('Confirmar atualização'), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(find.text('Confirmar atualização'), findsNothing);
      verifyNever(() => intelCubit.refreshAdminSnapshots());
    });
  });
}
