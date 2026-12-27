import 'inv14_web.dart' if (dart.library.io) 'inv14_io.dart';

import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/app/portfolio_overview.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Portfolio extends Mock implements PortfolioBloc {}

class _Alerts extends Mock implements PriceAlertsBloc {}

void main() {
  const token = String.fromEnvironment('INV14_SESSION');
  if (token.isEmpty) return;
  setUpAll(() => registerFallbackValue(const PortfolioLiveQuotesRequested()));
  for (final width in [360, 390, 1200, 1440]) {
    for (final dark in [false, true]) {
      testWidgets('Carteira autenticada · $width · escuro $dark', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(
          width.toDouble(),
          width < 600 ? 844 : 900,
        );
        addTearDown(tester.view.reset);
        final dio = Dio(
          BaseOptions(
            baseUrl: 'http://127.0.0.1:18615',
            headers: {'Authorization': 'Bearer $token'},
          ),
        );
        addTearDown(() => dio.close(force: true));
        final snapshot = (await tester.runAsync(
          () =>
              localRead(() => PortfolioApiDataSourceImpl(dio).fetchPortfolio()),
        ))!;
        expect(snapshot.transactions.length, 1682);
        expect(snapshot.returnReport?['version'], 'returns.v1');
        expect(snapshot.returnReport?['quality'], 'unavailable');
        expect(snapshot.returnReport?['qualityVersion'], 1);
        expect(snapshot.totalProfitabilityPct, isNull);
        SharedPreferences.setMockInitialValues({});
        final privacy = PrivacyCubit(
          SharedDevicePreferences(await SharedPreferences.getInstance()),
        );
        addTearDown(privacy.close);
        final portfolio = _Portfolio();
        when(() => portfolio.state).thenReturn(
          PortfolioState(
            status: PortfolioLoadStatus.ready,
            isAuthenticated: true,
            snapshot: snapshot,
            summary: const PortfolioValuationService().computeSummary(snapshot),
          ),
        );
        when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
        when(() => portfolio.add(any())).thenReturn(null);
        final alerts = _Alerts();
        when(() => alerts.state).thenReturn(const PriceAlertsState());
        when(() => alerts.stream).thenAnswer((_) => const Stream.empty());
        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              AppPortfolioScope.value(value: portfolio),
              BlocProvider<PrivacyCubit>.value(value: privacy),
              BlocProvider<PriceAlertsBloc>.value(value: alerts),
            ],
            child: MaterialApp(
              theme: dark ? CntTheme.dark() : CntTheme.light(),
              home: const Scaffold(body: AppPortfolioOverview()),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.textContaining('Parcial · '), findsOneWidget);
        expect(find.text('Patrimônio parcial'), findsOneWidget);
        if (const bool.fromEnvironment('INV14_K')) {
          expect(
            find.textContaining('DY 12M', findRichText: true),
            findsWidgets,
          );
        } else {
          expect(find.text('Projeção indisponível'), findsOneWidget);
        }
        final audit = find.text('Memória da rentabilidade');
        await tester.ensureVisible(audit);
        await tester.pumpAndSettle();
        await tester.tap(audit);
        await tester.pumpAndSettle();
        expect(find.textContaining('Sem janela comum'), findsOneWidget);
        expect(find.textContaining('2026-12 · —'), findsOneWidget);
        if (const bool.fromEnvironment('INV14_J')) {
          final report = snapshot.returnReport!;
          for (final key in ['classes', 'instruments']) {
            final rows = (report[key] as List)
                .expand((s) => s['points'] as List)
                .where(
                  (p) =>
                      p['input']['estimate'] == 'distribution' &&
                      p['returnPct'] != null,
                );
            expect(rows, isNotEmpty);
            expect(rows.every((p) => p['quality'] == 'estimated'), isTrue);
          }
        }
        if (const bool.fromEnvironment('INV14_H')) {
          final panel = find.text('Proventos e contribuição estimada');
          expect(panel, findsOneWidget);
          await tester.ensureVisible(panel);
          await tester.pumpAndSettle();
          await tester.tap(panel);
          await tester.pumpAndSettle();
          expect(find.textContaining('Bruto estimado'), findsWidgets);
          expect(find.textContaining('PTAX '), findsWidgets);
          if (const bool.fromEnvironment('INV14_K')) {
            final international = find.text(
              'Rentabilidade bruta internacional',
            );
            await tester.ensureVisible(international);
            await tester.pumpAndSettle();
            await tester.tap(international);
            await tester.pumpAndSettle();
            expect(find.textContaining('Retorno bruto estimado'), findsWidgets);
            final series = snapshot.returnReport!['instruments'] as List;
            expect(
              series
                  .expand((s) => s['points'] as List)
                  .any(
                    (p) =>
                        p['input']['estimate'] == 'equity_income' &&
                        p['quality'] == 'estimated',
                  ),
              isTrue,
            );
          }
          if (const bool.fromEnvironment('INV14_J')) {
            expect(find.textContaining('Leilão de frações'), findsOneWidget);
          }
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
}
