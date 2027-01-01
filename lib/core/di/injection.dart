import 'package:comprei_no_topo_app/features/admin/domain/usecases/admin_usecases.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/earnings_note_cubit.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/thesis_drafts.dart';
import 'package:comprei_no_topo_app/features/insights/domain/usecases/insights_usecases.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/letter_cubit.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/mirror_cubit.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/question_cubit.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/thesis_cubit.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/what_if_cubit.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_follow_up.dart';
import 'package:comprei_no_topo_app/features/notices/domain/usecases/notices_usecases.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_fundamentals.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/usecases/load_portfolio_exposure.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/bloc/risk_cerrado_bloc.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/load_journey_candles.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_bloc.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_recall_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_tops_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_income_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_habits_cubit.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_series_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/news_focus_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_reference_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_indices_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/live_market_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/fire_simulator_cubit.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_comparison_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_catalog_bloc.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/bloc/dividends_ledger_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/domain/usecases/load_security_profile.dart';
import 'package:comprei_no_topo_app/features/assets/domain/usecases/compute_valuation_usecase.dart';
import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/market_search_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/cvm_financials_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/file_export_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/smart_import_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/plan_revert_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/plan_statement_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/data/repositories/dio_tax_report_repository.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/query_tax_report.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/tax_report_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:comprei_no_topo_app/core/contracts/connection_signal.dart';
import 'package:comprei_no_topo_app/core/network/connection_monitor.dart';
import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/features/dividends/data/repositories/ledger_file_picker.dart';
import 'package:comprei_no_topo_app/features/dividends/data/repositories/dio_ledger_repository.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/usecases/query_ledger.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/bloc/ledger_bloc.dart';
import 'package:dio/dio.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/benchmark_api.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/benchmark_history.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/wealth_daily_bloc.dart';
import 'package:comprei_no_topo_app/core/di/injection.config.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

final GetIt getIt = GetIt.instance;

@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: false,
  asExtension: true,
)
Future<void> configureDependencies() async {
  await getIt.init();
  // Escuta o mesmo cliente que as telas usam. `lib/app` o liga na abertura.
  getIt.registerLazySingleton<ConnectionSignal>(() {
    final monitor = ConnectionMonitor();
    getIt<Dio>().interceptors.add(monitor);
    return monitor;
  });
  getIt.registerFactory<QueryTaxReport>(() {
    final auth = getIt<FirebaseAuth>();
    final owner = auth.currentUser?.uid;
    final session = SessionAccess.forAuth(auth);
    final generation = session.generation;
    return QueryTaxReport(
      DioTaxReportRepository(
        getIt<Dio>(),
        ownerId: owner,
        generation: generation,
        active: () =>
            auth.currentUser?.uid == owner && session.allows(owner, generation),
      ),
    );
  });
  getIt.registerFactory<TaxReportBloc>(
    () => TaxReportBloc(
      getIt<QueryTaxReport>(),
      sessionEnded: SessionAccess.forAuth(getIt<FirebaseAuth>())
          .cancel
          .whenCancel
          .asStream(),
    ),
  );
  getIt.registerFactory<LedgerBloc>(() {
    final auth = getIt<FirebaseAuth>();
    final owner = auth.currentUser?.uid;
    final session = SessionAccess.forAuth(auth);
    final generation = session.generation;
    final privacy = getIt<PrivacyCubit>();
    final repository = DioLedgerRepository(
      getIt<Dio>(),
      ownerId: owner,
      generation: generation,
      active: () =>
          auth.currentUser?.uid == owner && session.allows(owner, generation),
    );
    return LedgerBloc(
      QueryLedger(repository),
      LedgerFilePicker(),
      masked: () => privacy.state,
      privacyChanges: privacy.stream,
    );
  });
  getIt.registerLazySingleton<LoadBenchmarkHistory>(
    () => BenchmarkApi(getIt<Dio>()).load,
  );
}

/// Typed factories for route and BlocProvider composition. The creating provider
/// owns each factory BLoC. Session-bound dependencies resolve on creation.
abstract final class ScreenFactory {
  static AiAnalystBloc aiAnalystBloc() => getIt<AiAnalystBloc>();
  static SmartImportBloc smartImportBloc() => getIt<SmartImportBloc>();
  static PlanStatementBloc planStatementBloc() => getIt<PlanStatementBloc>();
  static PlanRevertBloc planRevertBloc() => getIt<PlanRevertBloc>();
  static FileExportBloc fileExportBloc() => getIt<FileExportBloc>();
  static LoadMarketCandles? loadMarketCandles() =>
      getIt.isRegistered<LoadMarketCandles>()
      ? getIt<LoadMarketCandles>()
      : null;
  static CvmFinancialsBloc cvmFinancialsBloc() => getIt<CvmFinancialsBloc>();
  static MarketSearchBloc marketSearchBloc() => getIt<MarketSearchBloc>();
  static DevicePreferences? devicePreferences() =>
      getIt.isRegistered<DevicePreferences>()
      ? getIt<DevicePreferences>()
      : null;
  static ComputeValuationUseCase? computeValuationUseCase() =>
      getIt.isRegistered<ComputeValuationUseCase>()
      ? getIt<ComputeValuationUseCase>()
      : null;
  static LoadSecurityProfile? loadSecurityProfile() =>
      getIt.isRegistered<LoadSecurityProfile>()
      ? getIt<LoadSecurityProfile>()
      : null;
  static DividendsLedgerBloc dividendsLedgerBloc() =>
      getIt<DividendsLedgerBloc>();
  static JourneyBloc journeyBloc() => getIt<JourneyBloc>();
  static JourneyTopsCubit journeyTopsCubit() => getIt<JourneyTopsCubit>();
  static LoadJourneyCandles? loadJourneyCandles() =>
      getIt.isRegistered<LoadJourneyCandles>()
      ? getIt<LoadJourneyCandles>()
      : null;
  static JourneyRecallCubit journeyRecallCubit() => getIt<JourneyRecallCubit>();
  static JourneyIncomeCubit journeyIncomeCubit() => getIt<JourneyIncomeCubit>();
  static JourneyHabitsCubit journeyHabitsCubit() => getIt<JourneyHabitsCubit>();
  static LetterCubit letterCubit() => getIt<LetterCubit>();
  static QuestionCubit questionCubit() => getIt<QuestionCubit>();
  static MirrorCubit mirrorCubit() => getIt<MirrorCubit>();
  static WhatIfCubit whatIfCubit() => getIt<WhatIfCubit>();
  static ThesisCubit thesisCubit() => getIt<ThesisCubit>();
  static EarningsNoteCubit earningsNoteCubit() => getIt<EarningsNoteCubit>();
  static QueryTaxReport queryTaxReport() => getIt<QueryTaxReport>();
  static LedgerBloc Function()? ledgerFactory() =>
      getIt.isRegistered<LedgerBloc>() ? () => getIt<LedgerBloc>() : null;
  static ExploreCatalogBloc exploreCatalogBloc() => getIt<ExploreCatalogBloc>();
  static ExploreComparisonBloc exploreComparisonBloc() =>
      getIt<ExploreComparisonBloc>();
  static FireSimulatorCubit fireSimulatorCubit() => getIt<FireSimulatorCubit>();
  static FireProjectionService fireProjectionService() =>
      getIt<FireProjectionService>();
  static TaxReportBloc taxReportBloc() => getIt<TaxReportBloc>();
  static LiveMarketBloc liveMarketBloc() => getIt<LiveMarketBloc>();
  static MarketIndicesBloc marketIndicesBloc() => getIt<MarketIndicesBloc>();
  static MarketReferenceBloc marketReferenceBloc() =>
      getIt<MarketReferenceBloc>();
  static NewsFocusBloc newsFocusBloc() => getIt<NewsFocusBloc>();
  static MarketSeriesBloc marketSeriesBloc() => getIt<MarketSeriesBloc>();
  static LoadBenchmarkHistory? loadBenchmarkHistory() =>
      getIt.isRegistered<LoadBenchmarkHistory>()
      ? getIt<LoadBenchmarkHistory>()
      : null;
  static WealthDailyBloc? wealthDailyBloc() =>
      getIt.isRegistered<PortfolioRepository>()
      ? WealthDailyBloc(getIt<PortfolioRepository>())
      : null;
  static RiskCerradoBloc riskCerradoBloc() => getIt<RiskCerradoBloc>();

  /// Nulas em teste e no catálogo, sem o contêiner: a seção fica sem leitura.
  static LoadFinancials? loadFinancials() =>
      getIt.isRegistered<LoadFinancials>() ? getIt<LoadFinancials>() : null;
  static LoadFiiInsight? loadFiiInsight() =>
      getIt.isRegistered<LoadFiiInsight>() ? getIt<LoadFiiInsight>() : null;
  static SearchScreener? searchScreener() =>
      getIt.isRegistered<SearchScreener>() ? getIt<SearchScreener>() : null;
  static LoadTickerFundamentals? loadTickerFundamentals() =>
      getIt.isRegistered<LoadTickerFundamentals>()
      ? getIt<LoadTickerFundamentals>()
      : null;
  static LoadPortfolioFundamentals? loadPortfolioFundamentals() =>
      getIt.isRegistered<LoadPortfolioFundamentals>()
      ? getIt<LoadPortfolioFundamentals>()
      : null;
  static LoadPortfolioExposure? loadPortfolioExposure() =>
      getIt.isRegistered<LoadPortfolioExposure>()
      ? getIt<LoadPortfolioExposure>()
      : null;

  /// Da mudança brapi-acompanhamento. Nulas pelo mesmo motivo.
  static LoadNewsFeed? loadNewsFeed() =>
      getIt.isRegistered<LoadNewsFeed>() ? getIt<LoadNewsFeed>() : null;
  static LoadNextEarnings? loadNextEarnings() =>
      getIt.isRegistered<LoadNextEarnings>() ? getIt<LoadNextEarnings>() : null;
  static LoadOwnership? loadOwnership() =>
      getIt.isRegistered<LoadOwnership>() ? getIt<LoadOwnership>() : null;
  static LoadOptions? loadOptions() =>
      getIt.isRegistered<LoadOptions>() ? getIt<LoadOptions>() : null;
  static LoadOptionChain? loadOptionChain() =>
      getIt.isRegistered<LoadOptionChain>() ? getIt<LoadOptionChain>() : null;
  static WatchNotices? watchNotices() =>
      getIt.isRegistered<WatchNotices>() ? getIt<WatchNotices>() : null;
  static MarkNoticesRead? markNoticesRead() =>
      getIt.isRegistered<MarkNoticesRead>() ? getIt<MarkNoticesRead>() : null;
  static DeleteNotice? deleteNotice() =>
      getIt.isRegistered<DeleteNotice>() ? getIt<DeleteNotice>() : null;
  static RegisterPushDevice? registerPushDevice() =>
      getIt.isRegistered<RegisterPushDevice>()
      ? getIt<RegisterPushDevice>()
      : null;
  static UnregisterPushDevice? unregisterPushDevice() =>
      getIt.isRegistered<UnregisterPushDevice>()
      ? getIt<UnregisterPushDevice>()
      : null;

  /// Da administração, em recargas-e-configuracao. Nulas pelo mesmo motivo.
  static LoadAdminSettings? loadAdminSettings() =>
      getIt.isRegistered<LoadAdminSettings>()
      ? getIt<LoadAdminSettings>()
      : null;
  static SaveAdminSettings? saveAdminSettings() =>
      getIt.isRegistered<SaveAdminSettings>()
      ? getIt<SaveAdminSettings>()
      : null;
  static LoadSettingsHistory? loadSettingsHistory() =>
      getIt.isRegistered<LoadSettingsHistory>()
      ? getIt<LoadSettingsHistory>()
      : null;
  static LoadBrapiUsage? loadBrapiUsage() =>
      getIt.isRegistered<LoadBrapiUsage>() ? getIt<LoadBrapiUsage>() : null;
  static LoadAiUsage? loadAiUsage() =>
      getIt.isRegistered<LoadAiUsage>() ? getIt<LoadAiUsage>() : null;
  static LoadAccessLists? loadAccessLists() =>
      getIt.isRegistered<LoadAccessLists>() ? getIt<LoadAccessLists>() : null;
  static SaveAccessLists? saveAccessLists() =>
      getIt.isRegistered<SaveAccessLists>() ? getIt<SaveAccessLists>() : null;

  /// Da Bússola, em jornada-de-ia. Nulas pelo mesmo motivo.
  static LoadAiBudget? loadAiBudget() =>
      getIt.isRegistered<LoadAiBudget>() ? getIt<LoadAiBudget>() : null;
  static LoadSeenFindings? loadSeenFindings() =>
      getIt.isRegistered<LoadSeenFindings>() ? getIt<LoadSeenFindings>() : null;
  static MarkFindingsSeen? markFindingsSeen() =>
      getIt.isRegistered<MarkFindingsSeen>() ? getIt<MarkFindingsSeen>() : null;
  static LoadLetters? loadLetters() =>
      getIt.isRegistered<LoadLetters>() ? getIt<LoadLetters>() : null;
  static WriteLetter? writeLetter() =>
      getIt.isRegistered<WriteLetter>() ? getIt<WriteLetter>() : null;
  static ExplainAnswer? explainAnswer() =>
      getIt.isRegistered<ExplainAnswer>() ? getIt<ExplainAnswer>() : null;
  static LoadTheses? loadTheses() =>
      getIt.isRegistered<LoadTheses>() ? getIt<LoadTheses>() : null;
  static SaveThesis? saveThesis() =>
      getIt.isRegistered<SaveThesis>() ? getIt<SaveThesis>() : null;
  static DeleteThesis? deleteThesis() =>
      getIt.isRegistered<DeleteThesis>() ? getIt<DeleteThesis>() : null;
  static CheckThesis? checkThesis() =>
      getIt.isRegistered<CheckThesis>() ? getIt<CheckThesis>() : null;
  static ThesisDrafts? thesisDrafts() =>
      getIt.isRegistered<ThesisDrafts>() ? getIt<ThesisDrafts>() : null;
  static LoadEarningsNote? loadEarningsNote() =>
      getIt.isRegistered<LoadEarningsNote>() ? getIt<LoadEarningsNote>() : null;
}
