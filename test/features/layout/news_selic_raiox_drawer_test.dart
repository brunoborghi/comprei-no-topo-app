import 'package:comprei_no_topo_app/app/market_actions.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/security_valuation_service.dart';
import 'package:comprei_no_topo_app/features/assets/domain/usecases/compute_valuation_usecase.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/pages/assets_page.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_raiox_pane.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_intelligence_cubit.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/news_focus_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/pages/news_focus_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/repositories/cerrado_notes_repository.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/cubit/risk_cerrado_cubit.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/pages/risk_cerrado_page.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPortfolioBloc extends Mock implements PortfolioBloc {}

class _MockNewsFocusBloc extends Mock implements NewsFocusBloc {}

class _MockMarketIntelligenceCubit extends Mock
    implements MarketIntelligenceCubit {}

class _MockAiAnalystBloc extends Mock implements AiAnalystBloc {}

class _FakeNotesRepository implements CerradoNotesRepository {
  @override
  Map<String, int> readLocalNotes({required String ownerId}) => {};

  @override
  Future<Result<Map<String, int>>> saveNotes({
    required String ownerId,
    required bool isAuthenticated,
    required Map<String, int> notes,
  }) async => Success(notes);
}

void main() {
  final now = DateTime.utc(2026, 12, 18);

  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
    registerFallbackValue(const NewsFocusLoaded(portfolioTickers: []));
    registerFallbackValue(
      const AiMarketBriefingRequested(
        portfolioTickers: [],
        allocationSummary: {},
        headlines: [],
        focus: [],
      ),
    );
  });

  PortfolioAssetEntity asset(String ticker) {
    return PortfolioAssetEntity(
      id: 'asset_$ticker',
      ownerId: 'uid',
      ticker: ticker,
      name: ticker,
      assetClass: AssetClass.acoesBr,
      sector: 'Teste',
      currency: CurrencyCode.brl,
      quantity: 10,
      avgPrice: 10,
      currentPrice: 12,
      fxRate: 1,
      balanceBrl: 120,
      investedBrl: 100,
      createdAt: now,
      updatedAt: now,
    );
  }

  Future<void> registerAi() async {
    if (getIt.isRegistered<AiAnalystBloc>()) {
      await getIt.unregister<AiAnalystBloc>();
    }
    final ai = _MockAiAnalystBloc();
    when(() => ai.state).thenReturn(const AiAnalystState());
    when(() => ai.stream).thenAnswer((_) => const Stream.empty());
    when(() => ai.close()).thenAnswer((_) async {});
    when(() => ai.add(any())).thenReturn(null);
    getIt.registerLazySingleton<AiAnalystBloc>(() => ai);
  }

  testWidgets('Notícias mostra manchetes antes do briefing', (tester) async {
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final news = [
      NewsItemEntity(
        id: '1',
        title: 'Ibovespa fecha em alta',
        publisher: 'Valor',
        link: 'https://example.com/a',
        publishedAt: now,
        category: 'Macro',
        relatedTickers: const ['PETR4'],
        source: 'rss',
      ),
    ];
    final newsState = NewsFocusState(
      status: NewsFocusStatus.ready,
      allNews: news,
      visibleNews: news,
    );
    final newsBloc = _MockNewsFocusBloc();
    when(() => newsBloc.state).thenReturn(newsState);
    when(() => newsBloc.stream).thenAnswer((_) => Stream.value(newsState));
    when(() => newsBloc.close()).thenAnswer((_) async {});
    when(() => newsBloc.add(any())).thenReturn(null);

    final intelligence = _MockMarketIntelligenceCubit();
    when(() => intelligence.state).thenReturn(const MarketIntelligenceState());
    when(() => intelligence.stream).thenAnswer((_) => const Stream.empty());
    when(() => intelligence.close()).thenAnswer((_) async {});
    when(() => intelligence.loadAll()).thenAnswer((_) async {});

    await registerAi();
    if (getIt.isRegistered<NewsFocusBloc>()) {
      await getIt.unregister<NewsFocusBloc>();
    }
    if (getIt.isRegistered<MarketIntelligenceCubit>()) {
      await getIt.unregister<MarketIntelligenceCubit>();
    }
    getIt.registerFactory<NewsFocusBloc>(() => newsBloc);
    getIt.registerFactory<MarketIntelligenceCubit>(() => intelligence);

    final portfolio = _MockPortfolioBloc();
    when(() => portfolio.state)
        .thenReturn(const PortfolioState(status: PortfolioLoadStatus.ready));
    when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
    when(() => portfolio.close()).thenAnswer((_) async {});

    await tester.pumpWidget(
      BlocProvider<PortfolioBloc>.value(
        value: portfolio,
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const Scaffold(body: AppMarketActions(child: NewsFocusPage())),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));

    final headline = tester.getTopLeft(find.text('Ibovespa fecha em alta'));
    final briefing = tester.getTopLeft(
      find.text('Resumo Diário Inteligente com IA'),
    );
    expect(headline.dy, lessThan(briefing.dy));
    expect(find.text('Gerar Briefing'), findsOneWidget);
  });

  testWidgets('Risco exige CDI mensal e ignora Selic pontual', (tester) async {
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    if (getIt.isRegistered<RiskCerradoCubit>()) {
      await getIt.unregister<RiskCerradoCubit>();
    }
    getIt.registerFactory<RiskCerradoCubit>(
      () =>
          RiskCerradoCubit(const RiskCerradoService(), _FakeNotesRepository()),
    );

    const macro = MacroSnapshotEntity(
      source: 'bcb_public',
      updatedAt: '2026-12-18',
      referenceDate: '2026-12-18',
      currentRates: MacroCurrentRatesEntity(
        selicPct: 13.25,
        cdiPct: 13.15,
        ipca12mPct: 4.5,
        usdBrl: 5.4,
      ),
      focus: [],
      yieldCurves: [],
      history8w: [],
    );
    final intelligence = _MockMarketIntelligenceCubit();
    when(() => intelligence.state)
        .thenReturn(const MarketIntelligenceState(macro: macro));
    when(() => intelligence.stream).thenAnswer(
      (_) => Stream.value(const MarketIntelligenceState(macro: macro)),
    );
    when(() => intelligence.close()).thenAnswer((_) async {});
    when(() => intelligence.loadAll()).thenAnswer((_) async {});
    if (getIt.isRegistered<MarketIntelligenceCubit>()) {
      await getIt.unregister<MarketIntelligenceCubit>();
    }
    getIt.registerFactory<MarketIntelligenceCubit>(() => intelligence);

    final bloc = _MockPortfolioBloc();
    when(() => bloc.state).thenReturn(
      PortfolioState(
        status: PortfolioLoadStatus.ready,
        snapshot: PortfolioSnapshot(assets: [asset('PETR4')]),
      ),
    );
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => bloc.close()).thenAnswer((_) async {});
    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    final privacy = PrivacyCubit(prefs);
    addTearDown(privacy.close);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<PortfolioBloc>.value(value: bloc),
          BlocProvider<PrivacyCubit>.value(value: privacy),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const Scaffold(body: RiskCerradoPage()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.textContaining('13,25%'), findsNothing);
    expect(find.textContaining('Excesso sobre CDI'), findsWidgets);
    expect(find.textContaining('11,75%'), findsNothing);
  });

  testWidgets('Raio-X usa metade da largura em desktop de 1200 px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    if (!getIt.isRegistered<ComputeValuationUseCase>()) {
      getIt.registerLazySingleton<ComputeValuationUseCase>(
        () => ComputeValuationUseCase(const SecurityValuationService()),
      );
    }
    await registerAi();

    final bloc = _MockPortfolioBloc();
    when(() => bloc.state).thenReturn(
      PortfolioState(
        status: PortfolioLoadStatus.ready,
        snapshot: PortfolioSnapshot(assets: [asset('ITUB4')]),
      ),
    );
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => bloc.close()).thenAnswer((_) async {});
    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    final privacy = PrivacyCubit(prefs);
    addTearDown(privacy.close);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<PortfolioBloc>.value(value: bloc),
          BlocProvider<PrivacyCubit>.value(value: privacy),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: const MediaQuery(
            data: MediaQueryData(size: Size(1200, 900)),
            child: Scaffold(body: AssetsPage()),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text(AssetClass.acoesBr.label));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ITUB4').first);
    await tester.pumpAndSettle();

    expect(find.byType(SecurityRaioXPane), findsOneWidget);
    final drawer = find.byKey(const ValueKey('cnt-detail-drawer'));
    expect(drawer, findsOneWidget);
    expect(tester.getSize(drawer).width, 600);
  });
}
