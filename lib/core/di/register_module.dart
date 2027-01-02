import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/core/analytics/analytics.dart';
import 'package:comprei_no_topo_app/core/analytics/data/firebase_analytics_sink.dart';
import 'package:comprei_no_topo_app/core/analytics/noop_analytics.dart';
import 'package:comprei_no_topo_app/core/notifications/push_service.dart';
import 'package:comprei_no_topo_app/core/config/env_config.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/network/dio_client.dart';
import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:comprei_no_topo_app/features/admin/domain/repositories/admin_repository.dart';
import 'package:comprei_no_topo_app/features/admin/domain/usecases/admin_usecases.dart';
import 'package:comprei_no_topo_app/features/insights/domain/repositories/insights_repository.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/thesis_drafts.dart';
import 'package:comprei_no_topo_app/features/insights/domain/usecases/insights_usecases.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_habits.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_income_trail.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/prepare_month_closing.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_journey.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/load_journey_candles.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/import_deduplication_service.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/import_preset_detector.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/portfolio_export_service.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/security_valuation_service.dart';
import 'package:comprei_no_topo_app/features/assets/domain/usecases/accrue_yield_curve_usecase.dart';
import 'package:comprei_no_topo_app/features/assets/domain/usecases/compute_valuation_usecase.dart';
import 'package:comprei_no_topo_app/features/assets/domain/usecases/load_security_profile.dart';
import 'package:comprei_no_topo_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:comprei_no_topo_app/features/auth/domain/usecases/continue_as_guest_usecase.dart';
import 'package:comprei_no_topo_app/features/auth/domain/usecases/sign_in_with_google_usecase.dart';
import 'package:comprei_no_topo_app/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:comprei_no_topo_app/features/auth/domain/usecases/update_user_preferences_usecase.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividend_ledger_service.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/usecases/load_dividend_events.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/magic_number_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/compare_securities.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/load_explore_profiles.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/query_explore_catalog.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/technical_indicators_service.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_follow_up.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_fundamentals.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:comprei_no_topo_app/features/notices/domain/repositories/notices_repository.dart';
import 'package:comprei_no_topo_app/features/notices/domain/repositories/push_device_repository.dart';
import 'package:comprei_no_topo_app/features/notices/domain/usecases/notices_usecases.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_lock.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/custom_curve_engine.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_command_coordinator.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/record_transaction_usecase.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/save_class_targets_usecase.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/repositories/portfolio_exposure_repository.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/usecases/load_portfolio_exposure.dart';
import 'package:comprei_no_topo_app/features/street_mode/data/datasources/biometric_unlock_gate.dart';
import 'package:comprei_no_topo_app/features/street_mode/data/datasources/no_network_reader.dart';
import 'package:comprei_no_topo_app/features/street_mode/data/datasources/passkey_unlock_gate.dart';
import 'package:comprei_no_topo_app/features/street_mode/data/datasources/street_device_channel.dart';
import 'package:comprei_no_topo_app/features/street_mode/data/datasources/wifi_network_reader.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_state.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/network_reader.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/street_device.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/street_repository.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/unlock_gate.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_cubit.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@module
abstract class RegisterModule {
  @preResolve
  @lazySingleton
  Future<SharedPreferences> provideSharedPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await clearLegacyPrivateData(prefs);
    return prefs;
  }

  @lazySingleton
  FirebaseAuth provideFirebaseAuth() => FirebaseAuth.instance;

  @lazySingleton
  Analytics provideAnalytics() =>
      EnvConfig.analyticsOn ? FirebaseAnalyticsSink() : const NoopAnalytics();

  /// Named Firestore instance shared 1:1 with the Web prototype.
  /// NEVER uses default `FirebaseFirestore.instance`.
  @lazySingleton
  FirebaseFirestore provideFirestore() {
    final db = FirebaseFirestore.instanceFor(
      app: Firebase.app(),
      databaseId: EnvConfig.firestoreDatabaseId,
    );
    db.settings = const Settings(persistenceEnabled: true);
    return db;
  }

  @lazySingleton
  Dio provideDio(FirebaseAuth firebaseAuth) => DioClientFactory.create(
    firebaseAuth: firebaseAuth,
    onForbidden: (_, _) {
      // O escopo privado já foi encerrado de forma síncrona.
      unawaited(firebaseAuth.signOut().catchError((Object _) {}));
    },
  );

  @lazySingleton
  SignInWithGoogleUseCase provideSignInWithGoogleUseCase(
    AuthRepository repository,
  ) => SignInWithGoogleUseCase(repository);

  @lazySingleton
  ContinueAsGuestUseCase provideContinueAsGuestUseCase(
    AuthRepository repository,
  ) => ContinueAsGuestUseCase(repository);

  @lazySingleton
  SignOutUseCase provideSignOutUseCase(
    AuthRepository repository,
    PushDeviceOwner owner,
    UnregisterPushDevice unregister,
    PushService push,
  ) => SignOutUseCase(
    repository,
    // Depois da saída as regras recusam apagar o registro.
    beforeSignOut: (ownerId) async {
      if (owner() != ownerId) return;
      await unregister(ownerId);
      await push.deleteToken().timeout(const Duration(seconds: 4));
    },
  );

  @lazySingleton
  PushService providePushService() => FirebasePushService();

  @lazySingleton
  UpdateUserPreferencesUseCase provideUpdateUserPreferencesUseCase(
    AuthRepository repository,
  ) => UpdateUserPreferencesUseCase(repository);

  // Wave 1 Pure Domain Services & UseCases
  @lazySingleton
  CustomCurveEngine provideCustomCurveEngine() => const CustomCurveEngine();

  @lazySingleton
  SecurityValuationService provideSecurityValuationService() =>
      const SecurityValuationService();

  @lazySingleton
  PortfolioCommandCoordinator providePortfolioCommandCoordinator(
    PortfolioDailyAttempts attempts,
  ) => PortfolioCommandCoordinator(attempts, withPortfolioLock);

  @lazySingleton
  PortfolioValuationService providePortfolioValuationService() =>
      const PortfolioValuationService();

  @lazySingleton
  DividendsAnalyticsService provideDividendsAnalyticsService() =>
      const DividendsAnalyticsService();

  @lazySingleton
  DividendLedgerService provideDividendLedgerService(
    DividendsAnalyticsService analytics,
  ) => DividendLedgerService(analytics);

  @lazySingleton
  LoadMarketCandles provideMarketCandles(LiveMarketRepository repository) =>
      LoadMarketCandles(repository);

  @lazySingleton
  QueryExploreCatalog provideExploreCatalog(
    MarketQuotesRepository repository,
  ) => QueryExploreCatalog(repository);

  @lazySingleton
  LoadExploreProfiles provideExploreProfiles(
    MarketQuotesRepository repository,
  ) => LoadExploreProfiles(repository);

  @lazySingleton
  CompareSecurities provideComparison(
    LoadExploreProfiles profiles,
    MarketIntelligenceRepository intelligence,
  ) => CompareSecurities(profiles, intelligence);

  @lazySingleton
  BuildJourney provideBuildJourney() => const BuildJourney();

  @lazySingleton
  ThesisDrafts provideThesisDrafts(FirebaseAuth auth) =>
      ThesisDrafts(generation: () => SessionAccess.forAuth(auth).generation);

  @lazySingleton
  LoadJourneyCandles provideLoadJourneyCandles(
    LoadMarketCandles candles,
    FirebaseAuth auth,
  ) => LoadJourneyCandles(
    candles,
    generation: () => SessionAccess.forAuth(auth).generation,
  );

  @lazySingleton
  MagicNumberService provideMagicNumberService() => const MagicNumberService();

  @lazySingleton
  BuildIncomeTrail provideBuildIncomeTrail(MagicNumberService magic) =>
      BuildIncomeTrail(magic);

  @lazySingleton
  BuildHabits provideBuildHabits(MagicNumberService magic) =>
      BuildHabits(PrepareMonthClosing(magic));

  @lazySingleton
  LoadDividendEvents provideLoadDividendEvents(
    MarketQuotesRepository repository,
  ) => LoadDividendEvents(repository);

  @lazySingleton
  LoadSecurityProfile provideLoadSecurityProfile(
    MarketQuotesRepository repository,
  ) => LoadSecurityProfile(repository);

  @lazySingleton
  ComputeValuationUseCase provideComputeValuationUseCase(
    SecurityValuationService service,
  ) => ComputeValuationUseCase(service);

  @lazySingleton
  AccrueYieldCurveUseCase provideAccrueYieldCurveUseCase(
    CustomCurveEngine engine,
  ) => AccrueYieldCurveUseCase(engine);

  @lazySingleton
  RecordTransactionUseCase provideRecordTransactionUseCase(
    PortfolioRepository repository,
    PortfolioValuationService valuationService,
    CustomCurveEngine curveEngine,
  ) => RecordTransactionUseCase(repository, valuationService, curveEngine);

  @lazySingleton
  SaveClassTargetsUseCase provideSaveClassTargetsUseCase(
    PortfolioRepository repository,
  ) => SaveClassTargetsUseCase(repository);

  // Wave 2 Pure Domain Services & UseCases
  @lazySingleton
  RiskCerradoService provideRiskCerradoService() => const RiskCerradoService();

  @lazySingleton
  TechnicalIndicatorsService provideTechnicalIndicatorsService() =>
      const TechnicalIndicatorsService();

  @lazySingleton
  FireProjectionService provideFireProjectionService() =>
      const FireProjectionService();

  @lazySingleton
  ImportPresetRegistry provideImportPresetRegistry() =>
      const ImportPresetRegistry();

  // Wave 3 Pure Domain Services
  @lazySingleton
  ImportDeduplicationService provideImportDeduplicationService() =>
      const ImportDeduplicationService();

  @lazySingleton
  PortfolioExportService providePortfolioExportService() =>
      const PortfolioExportService();

  // Leituras de fundamentos da mudança brapi-fundamentos.
  @lazySingleton
  LoadFinancials provideLoadFinancials(
    MarketIntelligenceRepository repository,
  ) => LoadFinancials(repository);

  @lazySingleton
  LoadFiiInsight provideLoadFiiInsight(
    MarketIntelligenceRepository repository,
  ) => LoadFiiInsight(repository);

  @lazySingleton
  SearchScreener provideSearchScreener(
    MarketIntelligenceRepository repository,
  ) => SearchScreener(repository);

  @lazySingleton
  LoadTickerFundamentals provideLoadTickerFundamentals(
    MarketIntelligenceRepository repository,
  ) => LoadTickerFundamentals(repository);

  @lazySingleton
  LoadPortfolioFundamentals provideLoadPortfolioFundamentals(
    MarketIntelligenceRepository repository,
  ) => LoadPortfolioFundamentals(repository);

  @lazySingleton
  LoadPortfolioExposure provideLoadPortfolioExposure(
    PortfolioExposureRepository repository,
  ) => LoadPortfolioExposure(repository);

  // Leituras e avisos da mudança brapi-acompanhamento.
  @lazySingleton
  LoadNewsFeed provideLoadNewsFeed(LiveMarketRepository repository) =>
      LoadNewsFeed(repository);

  @lazySingleton
  LoadNextEarnings provideLoadNextEarnings(LiveMarketRepository repository) =>
      LoadNextEarnings(repository);

  @lazySingleton
  LoadOwnership provideLoadOwnership(MarketIntelligenceRepository repository) =>
      LoadOwnership(repository);

  @lazySingleton
  LoadOptions provideLoadOptions(MarketIntelligenceRepository repository) =>
      LoadOptions(repository);

  @lazySingleton
  LoadOptionChain provideLoadOptionChain(
    MarketIntelligenceRepository repository,
  ) => LoadOptionChain(repository);

  @lazySingleton
  WatchNotices provideWatchNotices(NoticesRepository repository) =>
      WatchNotices(repository);

  @lazySingleton
  MarkNoticesRead provideMarkNoticesRead(NoticesRepository repository) =>
      MarkNoticesRead(repository);

  @lazySingleton
  DeleteNotice provideDeleteNotice(NoticesRepository repository) =>
      DeleteNotice(repository);

  @lazySingleton
  RegisterPushDevice provideRegisterPushDevice(
    PushDeviceRepository repository,
  ) => RegisterPushDevice(repository);

  @lazySingleton
  PushDeviceOwner providePushDeviceOwner(PushDeviceRepository repository) =>
      PushDeviceOwner(repository);

  @lazySingleton
  UnregisterPushDevice provideUnregisterPushDevice(
    PushDeviceRepository repository,
  ) => UnregisterPushDevice(repository);

  // Textos da IA na Bússola, da mudança jornada-de-ia.
  @lazySingleton
  LoadAiBudget provideLoadAiBudget(InsightsRepository repository) =>
      LoadAiBudget(repository);

  @lazySingleton
  LoadSeenFindings provideLoadSeenFindings(InsightsRepository repository) =>
      LoadSeenFindings(repository);

  @lazySingleton
  MarkFindingsSeen provideMarkFindingsSeen(InsightsRepository repository) =>
      MarkFindingsSeen(repository);

  @lazySingleton
  LoadLetters provideLoadLetters(InsightsRepository repository) =>
      LoadLetters(repository);

  @lazySingleton
  WriteLetter provideWriteLetter(InsightsRepository repository) =>
      WriteLetter(repository);

  @lazySingleton
  ExplainAnswer provideExplainAnswer(InsightsRepository repository) =>
      ExplainAnswer(repository);

  @lazySingleton
  LoadTheses provideLoadTheses(InsightsRepository repository) =>
      LoadTheses(repository);

  @lazySingleton
  SaveThesis provideSaveThesis(InsightsRepository repository) =>
      SaveThesis(repository);

  @lazySingleton
  DeleteThesis provideDeleteThesis(InsightsRepository repository) =>
      DeleteThesis(repository);

  @lazySingleton
  CheckThesis provideCheckThesis(InsightsRepository repository) =>
      CheckThesis(repository);

  @lazySingleton
  LoadEarningsNote provideLoadEarningsNote(InsightsRepository repository) =>
      LoadEarningsNote(repository);

  // Administração da mudança recargas-e-configuracao.
  @lazySingleton
  LoadAdminSettings provideLoadAdminSettings(AdminRepository repository) =>
      LoadAdminSettings(repository);

  @lazySingleton
  SaveAdminSettings provideSaveAdminSettings(AdminRepository repository) =>
      SaveAdminSettings(repository);

  @lazySingleton
  LoadSettingsHistory provideLoadSettingsHistory(AdminRepository repository) =>
      LoadSettingsHistory(repository);

  @lazySingleton
  LoadBrapiUsage provideLoadBrapiUsage(AdminRepository repository) =>
      LoadBrapiUsage(repository);

  @lazySingleton
  LoadAiUsage provideLoadAiUsage(AdminRepository repository) =>
      LoadAiUsage(repository);

  @lazySingleton
  LoadAccessLists provideLoadAccessLists(AdminRepository repository) =>
      LoadAccessLists(repository);

  @lazySingleton
  SaveAccessLists provideSaveAccessLists(AdminRepository repository) =>
      SaveAccessLists(repository);

  // Rede, desbloqueio e estado da mudança modo-rua, por plataforma.
  @lazySingleton
  NetworkReader provideNetworkReader() =>
      _streetPlatform == StreetPlatform.android
      ? WifiNetworkReader()
      : const NoNetworkReader();

  @lazySingleton
  UnlockGate provideUnlockGate(FirebaseAuth auth, SharedPreferences prefs) =>
      _streetPlatform == StreetPlatform.web
      ? PasskeyUnlockGate(owner: () => auth.currentUser?.uid, store: prefs)
      : const BiometricUnlockGate();

  @lazySingleton
  StreetDevice provideStreetDevice() =>
      _streetPlatform == StreetPlatform.android
      ? const StreetDeviceChannel()
      : const NoStreetDevice();

  @lazySingleton
  StreetCubit provideStreetCubit(
    StreetRepository repository,
    NetworkReader reader,
    UnlockGate gate,
    StreetDevice device,
  ) => StreetCubit(repository, reader, gate, _streetPlatform, device: device);
}

StreetPlatform get _streetPlatform {
  if (kIsWeb) return StreetPlatform.web;
  return defaultTargetPlatform == TargetPlatform.android
      ? StreetPlatform.android
      : StreetPlatform.other;
}
