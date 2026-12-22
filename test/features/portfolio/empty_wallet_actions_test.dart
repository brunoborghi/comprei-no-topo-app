import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/pages/assets_page.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/pages/portfolio_overview_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPortfolioBloc extends Mock implements PortfolioBloc {}

class _MockPriceAlertsBloc extends Mock implements PriceAlertsBloc {}

void main() {
  setUpAll(() {
    registerFallbackValue(const PortfolioLiveQuotesRequested());
  });

  testWidgets('conta sem posição oferece importar, lançar ou explorar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final privacy = PrivacyCubit(prefs);
    addTearDown(privacy.close);

    const summary = PortfolioSummaryEntity(
      totalBalanceBrl: 0,
      totalInvestedBrl: 0,
      totalProfitBrl: 0,
      totalProfitPct: 0,
      weightedDy12mPct: 0,
      projectedAnnualDividendsBrl: 0,
      top3ConcentrationPct: 0,
      allocations: [],
      topGainers: [],
      topLosers: [],
      topPositions: [],
    );

    final portfolio = _MockPortfolioBloc();
    when(() => portfolio.state).thenReturn(
      const PortfolioState(
        status: PortfolioLoadStatus.ready,
        snapshot: PortfolioSnapshot(),
        summary: summary,
      ),
    );
    when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
    when(() => portfolio.close()).thenAnswer((_) async {});
    when(() => portfolio.add(any())).thenReturn(null);

    final alerts = _MockPriceAlertsBloc();
    when(() => alerts.state).thenReturn(const PriceAlertsState());
    when(() => alerts.stream).thenAnswer((_) => const Stream.empty());
    when(() => alerts.close()).thenAnswer((_) async {});

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<PrivacyCubit>.value(value: privacy),
          BlocProvider<PortfolioBloc>.value(value: portfolio),
          BlocProvider<PriceAlertsBloc>.value(value: alerts),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const Scaffold(body: PortfolioOverviewPage()),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Carregando carteira...'), findsNothing);
    expect(find.text('Importar'), findsOneWidget);
    expect(find.text('Lançar'), findsOneWidget);
    expect(find.text('Explorar'), findsOneWidget);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<PrivacyCubit>.value(value: privacy),
          BlocProvider<PortfolioBloc>.value(value: portfolio),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const Scaffold(body: AssetsPage()),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Nenhum ativo encontrado.'), findsNothing);
    expect(find.text('Importar'), findsOneWidget);
    expect(find.text('Lançar'), findsOneWidget);
    expect(find.text('Explorar'), findsOneWidget);
  });
}
