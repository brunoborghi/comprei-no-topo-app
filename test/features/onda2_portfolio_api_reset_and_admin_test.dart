import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/network/cnt_auth_client.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/smart_import_export_sheet.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mocktail/mocktail.dart';

class _MockDio extends Mock implements Dio {}

class _MockPortfolioBloc extends MockBloc<PortfolioEvent, PortfolioState>
    implements PortfolioBloc {}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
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
              'deletedCounts': {
                'assets': 3,
                'transactions': 12,
                'planQuotes': 24,
                'planMigrations': 1,
              },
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
        expect(res.deletedCounts['planQuotes'], 24);
        expect(res.deletedCounts['planMigrations'], 1);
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
                body: AppPortfolioScope.value(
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
          expect(tester.widget<CntButton>(button).onPressed, isNull);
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
                  body: AppPortfolioScope.value(
                    value: bloc,
                    child: const PortfolioResetDangerCard(),
                  ),
                ),
              ),
            );
            expect(find.text('Salvar backup JSON'), findsOneWidget);
            expect(
              tester
                  .widget<CntButton>(
                    find.byKey(const Key('portfolio_reset_confirm_button')),
                  )
                  .onPressed,
              isNull,
            );
            expect(
              tester
                  .widget<CntTextField>(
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
              body: AppPortfolioScope.value(
                value: bloc,
                child: const PortfolioResetDangerCard(),
              ),
            ),
          ),
        );

        final buttonFinder = find.byKey(
          const Key('portfolio_reset_confirm_button'),
        );
        expect(tester.widget<CntButton>(buttonFinder).onPressed, isNull);

        await tester.enterText(
          find.byKey(const Key('portfolio_reset_confirm_field')),
          'apagar',
        );
        await tester.pump();
        expect(tester.widget<CntButton>(buttonFinder).onPressed, isNull);

        await tester.enterText(
          find.byKey(const Key('portfolio_reset_confirm_field')),
          'ZERAR',
        );
        await tester.pump();
        expect(tester.widget<CntButton>(buttonFinder).onPressed, isNotNull);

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
}
