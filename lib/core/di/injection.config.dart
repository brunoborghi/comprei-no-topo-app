// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:cloud_firestore/cloud_firestore.dart' as _i974;
import 'package:comprei_no_topo_app/core/analytics/analytics.dart' as _i831;
import 'package:comprei_no_topo_app/core/contracts/api_health.dart' as _i1065;
import 'package:comprei_no_topo_app/core/contracts/asset_logos.dart' as _i337;
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart'
    as _i18;
import 'package:comprei_no_topo_app/core/contracts/remote_settings_source.dart'
    as _i136;
import 'package:comprei_no_topo_app/core/data/device_layout_store.dart'
    as _i356;
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart'
    as _i532;
import 'package:comprei_no_topo_app/core/di/register_module.dart' as _i919;
import 'package:comprei_no_topo_app/core/network/api_health_service.dart'
    as _i412;
import 'package:comprei_no_topo_app/core/network/asset_logo_service.dart'
    as _i156;
import 'package:comprei_no_topo_app/core/network/cnt_auth_client.dart' as _i722;
import 'package:comprei_no_topo_app/core/network/settings_api.dart' as _i513;
import 'package:comprei_no_topo_app/core/notifications/push_service.dart'
    as _i592;
import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart'
    as _i510;
import 'package:comprei_no_topo_app/core/preferences/layout_store.dart'
    as _i796;
import 'package:comprei_no_topo_app/core/presentation/bloc/market_search_bloc.dart'
    as _i388;
import 'package:comprei_no_topo_app/core/presentation/bloc/settings_cubit.dart'
    as _i1071;
import 'package:comprei_no_topo_app/core/presentation/cubit/a11y_cubit.dart'
    as _i1022;
import 'package:comprei_no_topo_app/core/presentation/cubit/api_health_cubit.dart'
    as _i149;
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart'
    as _i830;
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_tip_cubit.dart'
    as _i76;
import 'package:comprei_no_topo_app/core/presentation/cubit/bench_cubit.dart'
    as _i241;
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart'
    as _i171;
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart'
    as _i268;
import 'package:comprei_no_topo_app/core/presentation/cubit/page_size_cubit.dart'
    as _i951;
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart'
    as _i989;
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart'
    as _i690;
import 'package:comprei_no_topo_app/features/admin/data/datasources/admin_api.dart'
    as _i632;
import 'package:comprei_no_topo_app/features/admin/data/repositories/admin_repository_impl.dart'
    as _i537;
import 'package:comprei_no_topo_app/features/admin/domain/repositories/admin_repository.dart'
    as _i375;
import 'package:comprei_no_topo_app/features/admin/domain/usecases/admin_usecases.dart'
    as _i1062;
import 'package:comprei_no_topo_app/features/ai_import_export/data/repositories/ai_import_export_repository_impl.dart'
    as _i80;
import 'package:comprei_no_topo_app/features/ai_import_export/data/services/device_transfer_files.dart'
    as _i652;
import 'package:comprei_no_topo_app/features/ai_import_export/data/services/local_export_encoder.dart'
    as _i298;
import 'package:comprei_no_topo_app/features/ai_import_export/data/services/local_file_parser_and_exporter.dart'
    as _i233;
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/ai_import_export_repository.dart'
    as _i595;
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/transfer_files.dart'
    as _i133;
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/import_deduplication_service.dart'
    as _i579;
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/import_preset_detector.dart'
    as _i633;
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/portfolio_export_service.dart'
    as _i694;
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart'
    as _i278;
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/file_export_bloc.dart'
    as _i215;
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/plan_revert_bloc.dart'
    as _i484;
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/plan_statement_bloc.dart'
    as _i94;
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/smart_import_bloc.dart'
    as _i969;
import 'package:comprei_no_topo_app/features/assets/domain/services/security_valuation_service.dart'
    as _i618;
import 'package:comprei_no_topo_app/features/assets/domain/usecases/accrue_yield_curve_usecase.dart'
    as _i473;
import 'package:comprei_no_topo_app/features/assets/domain/usecases/compute_valuation_usecase.dart'
    as _i300;
import 'package:comprei_no_topo_app/features/assets/domain/usecases/load_security_profile.dart'
    as _i1051;
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/cvm_financials_bloc.dart'
    as _i120;
import 'package:comprei_no_topo_app/features/auth/data/datasources/auth_local_datasource.dart'
    as _i327;
import 'package:comprei_no_topo_app/features/auth/data/datasources/auth_remote_datasource.dart'
    as _i711;
import 'package:comprei_no_topo_app/features/auth/data/datasources/firestore_layout_remote.dart'
    as _i931;
import 'package:comprei_no_topo_app/features/auth/data/repositories/auth_repository_impl.dart'
    as _i1061;
import 'package:comprei_no_topo_app/features/auth/domain/repositories/auth_repository.dart'
    as _i186;
import 'package:comprei_no_topo_app/features/auth/domain/usecases/continue_as_guest_usecase.dart'
    as _i220;
import 'package:comprei_no_topo_app/features/auth/domain/usecases/sign_in_with_google_usecase.dart'
    as _i100;
import 'package:comprei_no_topo_app/features/auth/domain/usecases/sign_out_usecase.dart'
    as _i630;
import 'package:comprei_no_topo_app/features/auth/domain/usecases/update_user_preferences_usecase.dart'
    as _i107;
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart'
    as _i669;
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividend_ledger_service.dart'
    as _i1064;
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart'
    as _i58;
import 'package:comprei_no_topo_app/features/dividends/domain/usecases/load_dividend_events.dart'
    as _i512;
import 'package:comprei_no_topo_app/features/dividends/presentation/bloc/dividends_ledger_bloc.dart'
    as _i104;
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart'
    as _i211;
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/magic_number_service.dart'
    as _i192;
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/compare_securities.dart'
    as _i281;
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/load_explore_profiles.dart'
    as _i187;
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/query_explore_catalog.dart'
    as _i93;
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_catalog_bloc.dart'
    as _i817;
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_comparison_bloc.dart'
    as _i997;
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart'
    as _i36;
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/fire_simulator_cubit.dart'
    as _i566;
import 'package:comprei_no_topo_app/features/insights/data/datasources/insights_api.dart'
    as _i654;
import 'package:comprei_no_topo_app/features/insights/data/repositories/insights_repository_impl.dart'
    as _i474;
import 'package:comprei_no_topo_app/features/insights/domain/repositories/insights_repository.dart'
    as _i468;
import 'package:comprei_no_topo_app/features/insights/domain/services/thesis_drafts.dart'
    as _i265;
import 'package:comprei_no_topo_app/features/insights/domain/usecases/insights_usecases.dart'
    as _i204;
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/earnings_note_cubit.dart'
    as _i902;
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/findings_cubit.dart'
    as _i766;
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/letter_cubit.dart'
    as _i10;
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/mirror_cubit.dart'
    as _i325;
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/question_cubit.dart'
    as _i968;
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/thesis_cubit.dart'
    as _i118;
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/what_if_cubit.dart'
    as _i695;
import 'package:comprei_no_topo_app/features/journey/data/datasources/journey_settings_store.dart'
    as _i14;
import 'package:comprei_no_topo_app/features/journey/data/repositories/journey_settings_repository_impl.dart'
    as _i882;
import 'package:comprei_no_topo_app/features/journey/domain/repositories/journey_settings_repository.dart'
    as _i609;
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_habits.dart'
    as _i206;
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_income_trail.dart'
    as _i181;
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_journey.dart'
    as _i401;
import 'package:comprei_no_topo_app/features/journey/domain/usecases/load_journey_candles.dart'
    as _i273;
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_bloc.dart'
    as _i866;
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_habits_cubit.dart'
    as _i869;
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_income_cubit.dart'
    as _i324;
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_recall_cubit.dart'
    as _i772;
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_tops_cubit.dart'
    as _i1021;
import 'package:comprei_no_topo_app/features/market_news/data/datasources/market_remote_datasource.dart'
    as _i242;
import 'package:comprei_no_topo_app/features/market_news/data/repositories/live_market_repository_impl.dart'
    as _i313;
import 'package:comprei_no_topo_app/features/market_news/data/repositories/macro_strip_store.dart'
    as _i1036;
import 'package:comprei_no_topo_app/features/market_news/data/repositories/market_intelligence_repository_impl.dart'
    as _i861;
import 'package:comprei_no_topo_app/features/market_news/data/repositories/market_quotes_repository_impl.dart'
    as _i932;
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart'
    as _i277;
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/macro_strip_preferences.dart'
    as _i494;
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart'
    as _i344;
import 'package:comprei_no_topo_app/features/market_news/domain/services/technical_indicators_service.dart'
    as _i1067;
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_follow_up.dart'
    as _i710;
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_fundamentals.dart'
    as _i967;
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart'
    as _i428;
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/live_market_bloc.dart'
    as _i114;
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_indices_bloc.dart'
    as _i562;
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_reference_bloc.dart'
    as _i569;
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_series_bloc.dart'
    as _i189;
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/news_focus_bloc.dart'
    as _i1023;
import 'package:comprei_no_topo_app/features/notices/data/repositories/notices_repository_impl.dart'
    as _i386;
import 'package:comprei_no_topo_app/features/notices/data/repositories/push_device_repository_impl.dart'
    as _i835;
import 'package:comprei_no_topo_app/features/notices/domain/repositories/notices_repository.dart'
    as _i706;
import 'package:comprei_no_topo_app/features/notices/domain/repositories/push_device_repository.dart'
    as _i1024;
import 'package:comprei_no_topo_app/features/notices/domain/usecases/notices_usecases.dart'
    as _i70;
import 'package:comprei_no_topo_app/features/notices/presentation/bloc/notices_bloc.dart'
    as _i457;
import 'package:comprei_no_topo_app/features/notices/presentation/bloc/push_cubit.dart'
    as _i923;
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/plan_statement_api.dart'
    as _i1052;
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart'
    as _i941;
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_daily_attempts.dart'
    as _i326;
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_local_datasource.dart'
    as _i312;
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_operations.dart'
    as _i328;
import 'package:comprei_no_topo_app/features/portfolio/data/repositories/plan_statement_repository_impl.dart'
    as _i97;
import 'package:comprei_no_topo_app/features/portfolio/data/repositories/portfolio_repository_impl.dart'
    as _i227;
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/plan_statement_repository.dart'
    as _i749;
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart'
    as _i16;
import 'package:comprei_no_topo_app/features/portfolio/domain/services/custom_curve_engine.dart'
    as _i771;
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_command_coordinator.dart'
    as _i472;
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart'
    as _i1057;
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/record_transaction_usecase.dart'
    as _i816;
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/save_class_targets_usecase.dart'
    as _i990;
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart'
    as _i22;
import 'package:comprei_no_topo_app/features/risk_cerrado/data/datasources/cerrado_notes_store.dart'
    as _i415;
import 'package:comprei_no_topo_app/features/risk_cerrado/data/repositories/cerrado_notes_repository_impl.dart'
    as _i184;
import 'package:comprei_no_topo_app/features/risk_cerrado/data/repositories/portfolio_exposure_repository_impl.dart'
    as _i85;
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/repositories/cerrado_notes_repository.dart'
    as _i23;
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/repositories/portfolio_exposure_repository.dart'
    as _i954;
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart'
    as _i410;
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/usecases/load_portfolio_exposure.dart'
    as _i696;
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/bloc/risk_cerrado_bloc.dart'
    as _i5;
import 'package:comprei_no_topo_app/features/street_mode/data/datasources/street_local_datasource.dart'
    as _i957;
import 'package:comprei_no_topo_app/features/street_mode/data/datasources/street_remote_datasource.dart'
    as _i565;
import 'package:comprei_no_topo_app/features/street_mode/data/repositories/street_repository_impl.dart'
    as _i250;
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/network_reader.dart'
    as _i167;
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/street_device.dart'
    as _i719;
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/street_repository.dart'
    as _i15;
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/unlock_gate.dart'
    as _i854;
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_cubit.dart'
    as _i899;
import 'package:dio/dio.dart' as _i361;
import 'package:firebase_auth/firebase_auth.dart' as _i59;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    gh.factory<_i902.EarningsNoteCubit>(() => _i902.EarningsNoteCubit());
    gh.factory<_i10.LetterCubit>(() => _i10.LetterCubit());
    gh.factory<_i325.MirrorCubit>(() => _i325.MirrorCubit());
    gh.factory<_i968.QuestionCubit>(() => _i968.QuestionCubit());
    gh.factory<_i118.ThesisCubit>(() => _i118.ThesisCubit());
    gh.factory<_i695.WhatIfCubit>(() => _i695.WhatIfCubit());
    await gh.lazySingletonAsync<_i460.SharedPreferences>(
      () => registerModule.provideSharedPreferences(),
      preResolve: true,
    );
    gh.lazySingleton<_i59.FirebaseAuth>(
      () => registerModule.provideFirebaseAuth(),
    );
    gh.lazySingleton<_i831.Analytics>(() => registerModule.provideAnalytics());
    gh.lazySingleton<_i974.FirebaseFirestore>(
      () => registerModule.provideFirestore(),
    );
    gh.lazySingleton<_i592.PushService>(
      () => registerModule.providePushService(),
    );
    gh.lazySingleton<_i771.CustomCurveEngine>(
      () => registerModule.provideCustomCurveEngine(),
    );
    gh.lazySingleton<_i618.SecurityValuationService>(
      () => registerModule.provideSecurityValuationService(),
    );
    gh.lazySingleton<_i1057.PortfolioValuationService>(
      () => registerModule.providePortfolioValuationService(),
    );
    gh.lazySingleton<_i58.DividendsAnalyticsService>(
      () => registerModule.provideDividendsAnalyticsService(),
    );
    gh.lazySingleton<_i401.BuildJourney>(
      () => registerModule.provideBuildJourney(),
    );
    gh.lazySingleton<_i192.MagicNumberService>(
      () => registerModule.provideMagicNumberService(),
    );
    gh.lazySingleton<_i410.RiskCerradoService>(
      () => registerModule.provideRiskCerradoService(),
    );
    gh.lazySingleton<_i1067.TechnicalIndicatorsService>(
      () => registerModule.provideTechnicalIndicatorsService(),
    );
    gh.lazySingleton<_i211.FireProjectionService>(
      () => registerModule.provideFireProjectionService(),
    );
    gh.lazySingleton<_i633.ImportPresetRegistry>(
      () => registerModule.provideImportPresetRegistry(),
    );
    gh.lazySingleton<_i579.ImportDeduplicationService>(
      () => registerModule.provideImportDeduplicationService(),
    );
    gh.lazySingleton<_i694.PortfolioExportService>(
      () => registerModule.providePortfolioExportService(),
    );
    gh.lazySingleton<_i167.NetworkReader>(
      () => registerModule.provideNetworkReader(),
    );
    gh.lazySingleton<_i719.StreetDevice>(
      () => registerModule.provideStreetDevice(),
    );
    gh.lazySingleton<_i830.ArrangeHub>(() => _i830.ArrangeHub());
    gh.lazySingleton<_i766.FindingsCubit>(() => _i766.FindingsCubit());
    gh.lazySingleton<_i510.DevicePreferences>(
      () => _i532.SharedDevicePreferences(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i494.MacroStripPreferences>(
      () => _i1036.MacroStripStore(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i233.LocalFileParserAndExporter>(
      () =>
          _i233.LocalFileParserAndExporter(gh<_i694.PortfolioExportService>()),
    );
    gh.lazySingleton<_i133.TransferFiles>(() => _i652.DeviceTransferFiles());
    gh.lazySingleton<_i796.LayoutRemote>(
      () => _i931.FirestoreLayoutRemote(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
      ),
    );
    gh.lazySingleton<_i472.PortfolioDailyAttempts>(
      () => const _i326.DevicePortfolioDailyAttempts(),
    );
    gh.lazySingleton<_i300.ComputeValuationUseCase>(
      () => registerModule.provideComputeValuationUseCase(
        gh<_i618.SecurityValuationService>(),
      ),
    );
    gh.lazySingleton<_i265.ThesisDrafts>(
      () => registerModule.provideThesisDrafts(gh<_i59.FirebaseAuth>()),
    );
    gh.lazySingleton<_i76.ArrangeTipCubit>(
      () => _i76.ArrangeTipCubit(gh<_i510.DevicePreferences>()),
    );
    gh.lazySingleton<_i796.LayoutStore>(
      () => _i356.DeviceLayoutStore(
        gh<_i510.DevicePreferences>(),
        gh<_i796.LayoutRemote>(),
      ),
    );
    gh.lazySingleton<_i711.AuthRemoteDataSource>(
      () => _i711.AuthRemoteDataSourceImpl(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
      ),
    );
    gh.lazySingleton<_i473.AccrueYieldCurveUseCase>(
      () => registerModule.provideAccrueYieldCurveUseCase(
        gh<_i771.CustomCurveEngine>(),
      ),
    );
    gh.factory<_i866.JourneyBloc>(
      () => _i866.JourneyBloc(gh<_i401.BuildJourney>()),
    );
    gh.lazySingleton<_i957.StreetLocalDataSource>(
      () => _i957.StreetLocalDataSource(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i1064.DividendLedgerService>(
      () => registerModule.provideDividendLedgerService(
        gh<_i58.DividendsAnalyticsService>(),
      ),
    );
    gh.lazySingleton<_i1024.PushDeviceRepository>(
      () => _i835.PushDeviceRepositoryImpl(
        gh<_i974.FirebaseFirestore>(),
        gh<_i460.SharedPreferences>(),
      ),
    );
    gh.lazySingleton<_i133.ExportEncoder>(
      () => _i298.LocalExportEncoder(gh<_i233.LocalFileParserAndExporter>()),
    );
    gh.lazySingleton<_i854.UnlockGate>(
      () => registerModule.provideUnlockGate(
        gh<_i59.FirebaseAuth>(),
        gh<_i460.SharedPreferences>(),
      ),
    );
    gh.lazySingleton<_i1022.A11yCubit>(
      () => _i1022.A11yCubit(gh<_i510.DevicePreferences>()),
    );
    gh.lazySingleton<_i241.BenchCubit>(
      () => _i241.BenchCubit(gh<_i510.DevicePreferences>()),
    );
    gh.lazySingleton<_i268.LensCubit>(
      () => _i268.LensCubit(gh<_i510.DevicePreferences>()),
    );
    gh.lazySingleton<_i989.PrivacyCubit>(
      () => _i989.PrivacyCubit(gh<_i510.DevicePreferences>()),
    );
    gh.lazySingleton<_i690.ThemeCubit>(
      () => _i690.ThemeCubit(gh<_i510.DevicePreferences>()),
    );
    gh.factory<_i951.PageSizeCubit>(
      () => _i951.PageSizeCubit(gh<_i510.DevicePreferences>()),
    );
    gh.lazySingleton<_i70.RegisterPushDevice>(
      () => registerModule.provideRegisterPushDevice(
        gh<_i1024.PushDeviceRepository>(),
      ),
    );
    gh.lazySingleton<_i70.PushDeviceOwner>(
      () => registerModule.providePushDeviceOwner(
        gh<_i1024.PushDeviceRepository>(),
      ),
    );
    gh.lazySingleton<_i70.UnregisterPushDevice>(
      () => registerModule.provideUnregisterPushDevice(
        gh<_i1024.PushDeviceRepository>(),
      ),
    );
    gh.lazySingleton<_i361.Dio>(
      () => registerModule.provideDio(gh<_i59.FirebaseAuth>()),
    );
    gh.lazySingleton<_i312.PortfolioLocalDataSource>(
      () => _i312.PortfolioLocalDataSourceImpl(gh<_i460.SharedPreferences>()),
    );
    gh.factory<_i566.FireSimulatorCubit>(
      () => _i566.FireSimulatorCubit(gh<_i211.FireProjectionService>()),
    );
    gh.lazySingleton<_i472.PortfolioCommandCoordinator>(
      () => registerModule.providePortfolioCommandCoordinator(
        gh<_i472.PortfolioDailyAttempts>(),
      ),
    );
    gh.lazySingleton<_i595.AiImportExportRepository>(
      () => _i80.AiImportExportRepositoryImpl(
        gh<_i361.Dio>(),
        gh<_i233.LocalFileParserAndExporter>(),
      ),
    );
    gh.lazySingleton<_i706.NoticesRepository>(
      () => _i386.NoticesRepositoryImpl(gh<_i974.FirebaseFirestore>()),
    );
    gh.lazySingleton<_i14.JourneySettingsStore>(
      () => _i14.JourneySettingsStore(gh<_i974.FirebaseFirestore>()),
    );
    gh.lazySingleton<_i415.CerradoNotesStore>(
      () => _i415.CerradoNotesStore(gh<_i974.FirebaseFirestore>()),
    );
    gh.lazySingleton<_i565.StreetRemoteDataSource>(
      () => _i565.StreetRemoteDataSource(gh<_i974.FirebaseFirestore>()),
    );
    gh.lazySingleton<_i277.LiveMarketRepository>(
      () => _i313.LiveMarketRepositoryImpl(
        gh<_i361.Dio>(),
        gh<_i974.FirebaseFirestore>(),
        gh<_i460.SharedPreferences>(),
      ),
    );
    gh.lazySingleton<_i722.CntApiAuthClient>(
      () => _i722.CntApiAuthClient(gh<_i59.FirebaseAuth>()),
    );
    gh.lazySingleton<_i181.BuildIncomeTrail>(
      () => registerModule.provideBuildIncomeTrail(
        gh<_i192.MagicNumberService>(),
      ),
    );
    gh.lazySingleton<_i206.BuildHabits>(
      () => registerModule.provideBuildHabits(gh<_i192.MagicNumberService>()),
    );
    gh.lazySingleton<_i327.AuthLocalDataSource>(
      () => _i327.AuthLocalDataSourceImpl(gh<_i510.DevicePreferences>()),
    );
    gh.factory<_i215.FileExportBloc>(
      () => _i215.FileExportBloc(
        gh<_i133.TransferFiles>(),
        gh<_i133.ExportEncoder>(),
      ),
    );
    gh.factory<_i1023.NewsFocusBloc>(
      () => _i1023.NewsFocusBloc(gh<_i277.LiveMarketRepository>()),
    );
    gh.lazySingleton<_i36.PriceAlertsBloc>(
      () => _i36.PriceAlertsBloc(gh<_i277.LiveMarketRepository>()),
    );
    gh.lazySingleton<_i136.RemoteSettingsSource>(
      () => _i513.SettingsApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i171.LayoutCubit>(
      () => _i171.LayoutCubit(gh<_i796.LayoutStore>()),
    );
    gh.lazySingleton<_i242.MarketRemoteDataSource>(
      () => _i242.MarketRemoteDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i70.WatchNotices>(
      () => registerModule.provideWatchNotices(gh<_i706.NoticesRepository>()),
    );
    gh.lazySingleton<_i70.MarkNoticesRead>(
      () =>
          registerModule.provideMarkNoticesRead(gh<_i706.NoticesRepository>()),
    );
    gh.lazySingleton<_i70.DeleteNotice>(
      () => registerModule.provideDeleteNotice(gh<_i706.NoticesRepository>()),
    );
    gh.lazySingleton<_i428.LoadMarketCandles>(
      () =>
          registerModule.provideMarketCandles(gh<_i277.LiveMarketRepository>()),
    );
    gh.lazySingleton<_i710.LoadNewsFeed>(
      () =>
          registerModule.provideLoadNewsFeed(gh<_i277.LiveMarketRepository>()),
    );
    gh.lazySingleton<_i710.LoadNextEarnings>(
      () => registerModule.provideLoadNextEarnings(
        gh<_i277.LiveMarketRepository>(),
      ),
    );
    gh.lazySingleton<_i923.PushCubit>(
      () => _i923.PushCubit(
        gh<_i592.PushService>(),
        gh<_i70.PushDeviceOwner>(),
        gh<_i70.RegisterPushDevice>(),
        gh<_i70.UnregisterPushDevice>(),
      ),
    );
    gh.lazySingleton<_i954.PortfolioExposureRepository>(
      () => _i85.PortfolioExposureRepositoryImpl(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i273.LoadJourneyCandles>(
      () => registerModule.provideLoadJourneyCandles(
        gh<_i428.LoadMarketCandles>(),
        gh<_i59.FirebaseAuth>(),
      ),
    );
    gh.lazySingleton<_i632.AdminApi>(() => _i632.AdminApi(gh<_i361.Dio>()));
    gh.lazySingleton<_i654.InsightsApi>(
      () => _i654.InsightsApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i328.PortfolioOperations>(
      () => _i328.PortfolioOperations(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i1065.ApiHealthProbe>(
      () => _i412.ApiHealthService(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i15.StreetRepository>(
      () => _i250.StreetRepositoryImpl(
        gh<_i565.StreetRemoteDataSource>(),
        gh<_i957.StreetLocalDataSource>(),
        gh<_i59.FirebaseAuth>(),
      ),
    );
    gh.lazySingleton<_i941.PortfolioApiDataSource>(
      () => _i941.PortfolioApiDataSourceImpl(
        gh<_i361.Dio>(),
        gh<_i328.PortfolioOperations>(),
      ),
    );
    gh.lazySingleton<_i344.MarketIntelligenceRepository>(
      () => _i861.MarketIntelligenceRepositoryImpl(
        gh<_i242.MarketRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i18.MarketQuotesRepository>(
      () =>
          _i932.MarketQuotesRepositoryImpl(gh<_i242.MarketRemoteDataSource>()),
    );
    gh.lazySingleton<_i457.NoticesBloc>(
      () => _i457.NoticesBloc(
        gh<_i70.WatchNotices>(),
        gh<_i70.MarkNoticesRead>(),
        gh<_i70.DeleteNotice>(),
      ),
    );
    gh.lazySingleton<_i899.StreetCubit>(
      () => registerModule.provideStreetCubit(
        gh<_i15.StreetRepository>(),
        gh<_i167.NetworkReader>(),
        gh<_i854.UnlockGate>(),
        gh<_i719.StreetDevice>(),
      ),
    );
    gh.factory<_i114.LiveMarketBloc>(
      () => _i114.LiveMarketBloc(gh<_i428.LoadMarketCandles>()),
    );
    gh.lazySingleton<_i186.AuthRepository>(
      () => _i1061.AuthRepositoryImpl(
        gh<_i711.AuthRemoteDataSource>(),
        gh<_i327.AuthLocalDataSource>(),
        gh<_i722.CntApiAuthClient>(),
      ),
    );
    gh.lazySingleton<_i23.CerradoNotesRepository>(
      () => _i184.CerradoNotesRepositoryImpl(
        gh<_i460.SharedPreferences>(),
        gh<_i415.CerradoNotesStore>(),
        gh<_i59.FirebaseAuth>(),
      ),
    );
    gh.lazySingleton<_i696.LoadPortfolioExposure>(
      () => registerModule.provideLoadPortfolioExposure(
        gh<_i954.PortfolioExposureRepository>(),
      ),
    );
    gh.factory<_i562.MarketIndicesBloc>(
      () => _i562.MarketIndicesBloc(
        gh<_i18.MarketQuotesRepository>(),
        gh<_i494.MacroStripPreferences>(),
      ),
    );
    gh.lazySingleton<_i337.AssetLogos>(
      () => _i156.AssetLogoService(gh<_i722.CntApiAuthClient>()),
    );
    gh.factory<_i278.AiAnalystBloc>(
      () => _i278.AiAnalystBloc(gh<_i595.AiImportExportRepository>()),
    );
    gh.lazySingleton<_i375.AdminRepository>(
      () => _i537.AdminRepositoryImpl(gh<_i632.AdminApi>()),
    );
    gh.lazySingleton<_i609.JourneySettingsRepository>(
      () => _i882.JourneySettingsRepositoryImpl(
        gh<_i14.JourneySettingsStore>(),
        gh<_i59.FirebaseAuth>(),
      ),
    );
    gh.factory<_i324.JourneyIncomeCubit>(
      () => _i324.JourneyIncomeCubit(
        gh<_i181.BuildIncomeTrail>(),
        gh<_i609.JourneySettingsRepository>(),
      ),
    );
    gh.factory<_i388.MarketSearchBloc>(
      () => _i388.MarketSearchBloc(gh<_i18.MarketQuotesRepository>()),
    );
    gh.lazySingleton<_i149.ApiHealthCubit>(
      () => _i149.ApiHealthCubit(gh<_i1065.ApiHealthProbe>()),
    );
    gh.lazySingleton<_i468.InsightsRepository>(
      () => _i474.InsightsRepositoryImpl(gh<_i654.InsightsApi>()),
    );
    gh.factory<_i569.MarketReferenceBloc>(
      () => _i569.MarketReferenceBloc(gh<_i428.LoadMarketCandles>()),
    );
    gh.lazySingleton<_i16.PortfolioRepository>(
      () => _i227.PortfolioRepositoryImpl(
        gh<_i312.PortfolioLocalDataSource>(),
        gh<_i941.PortfolioApiDataSource>(),
      ),
    );
    gh.lazySingleton<_i93.QueryExploreCatalog>(
      () => registerModule.provideExploreCatalog(
        gh<_i18.MarketQuotesRepository>(),
      ),
    );
    gh.lazySingleton<_i187.LoadExploreProfiles>(
      () => registerModule.provideExploreProfiles(
        gh<_i18.MarketQuotesRepository>(),
      ),
    );
    gh.lazySingleton<_i512.LoadDividendEvents>(
      () => registerModule.provideLoadDividendEvents(
        gh<_i18.MarketQuotesRepository>(),
      ),
    );
    gh.lazySingleton<_i1051.LoadSecurityProfile>(
      () => registerModule.provideLoadSecurityProfile(
        gh<_i18.MarketQuotesRepository>(),
      ),
    );
    gh.lazySingleton<_i1071.SettingsCubit>(
      () => _i1071.SettingsCubit(gh<_i136.RemoteSettingsSource>()),
    );
    gh.factory<_i5.RiskCerradoBloc>(
      () => _i5.RiskCerradoBloc(
        gh<_i410.RiskCerradoService>(),
        gh<_i23.CerradoNotesRepository>(),
      ),
    );
    gh.lazySingleton<_i1052.PlanStatementApi>(
      () => _i1052.PlanStatementApi(
        gh<_i361.Dio>(),
        gh<_i328.PortfolioOperations>(),
      ),
    );
    gh.lazySingleton<_i1062.LoadAdminSettings>(
      () =>
          registerModule.provideLoadAdminSettings(gh<_i375.AdminRepository>()),
    );
    gh.lazySingleton<_i1062.SaveAdminSettings>(
      () =>
          registerModule.provideSaveAdminSettings(gh<_i375.AdminRepository>()),
    );
    gh.lazySingleton<_i1062.LoadSettingsHistory>(
      () => registerModule.provideLoadSettingsHistory(
        gh<_i375.AdminRepository>(),
      ),
    );
    gh.lazySingleton<_i1062.LoadBrapiUsage>(
      () => registerModule.provideLoadBrapiUsage(gh<_i375.AdminRepository>()),
    );
    gh.lazySingleton<_i1062.LoadAiUsage>(
      () => registerModule.provideLoadAiUsage(gh<_i375.AdminRepository>()),
    );
    gh.lazySingleton<_i1062.LoadAccessLists>(
      () => registerModule.provideLoadAccessLists(gh<_i375.AdminRepository>()),
    );
    gh.lazySingleton<_i1062.SaveAccessLists>(
      () => registerModule.provideSaveAccessLists(gh<_i375.AdminRepository>()),
    );
    gh.lazySingleton<_i204.LoadAiBudget>(
      () => registerModule.provideLoadAiBudget(gh<_i468.InsightsRepository>()),
    );
    gh.lazySingleton<_i204.LoadSeenFindings>(
      () => registerModule.provideLoadSeenFindings(
        gh<_i468.InsightsRepository>(),
      ),
    );
    gh.lazySingleton<_i204.MarkFindingsSeen>(
      () => registerModule.provideMarkFindingsSeen(
        gh<_i468.InsightsRepository>(),
      ),
    );
    gh.lazySingleton<_i204.LoadLetters>(
      () => registerModule.provideLoadLetters(gh<_i468.InsightsRepository>()),
    );
    gh.lazySingleton<_i204.WriteLetter>(
      () => registerModule.provideWriteLetter(gh<_i468.InsightsRepository>()),
    );
    gh.lazySingleton<_i204.ExplainAnswer>(
      () => registerModule.provideExplainAnswer(gh<_i468.InsightsRepository>()),
    );
    gh.lazySingleton<_i204.LoadTheses>(
      () => registerModule.provideLoadTheses(gh<_i468.InsightsRepository>()),
    );
    gh.lazySingleton<_i204.SaveThesis>(
      () => registerModule.provideSaveThesis(gh<_i468.InsightsRepository>()),
    );
    gh.lazySingleton<_i204.DeleteThesis>(
      () => registerModule.provideDeleteThesis(gh<_i468.InsightsRepository>()),
    );
    gh.lazySingleton<_i204.CheckThesis>(
      () => registerModule.provideCheckThesis(gh<_i468.InsightsRepository>()),
    );
    gh.lazySingleton<_i204.LoadEarningsNote>(
      () => registerModule.provideLoadEarningsNote(
        gh<_i468.InsightsRepository>(),
      ),
    );
    gh.factory<_i189.MarketSeriesBloc>(
      () => _i189.MarketSeriesBloc(gh<_i344.MarketIntelligenceRepository>()),
    );
    gh.lazySingleton<_i990.SaveClassTargetsUseCase>(
      () => registerModule.provideSaveClassTargetsUseCase(
        gh<_i16.PortfolioRepository>(),
      ),
    );
    gh.lazySingleton<_i100.SignInWithGoogleUseCase>(
      () => registerModule.provideSignInWithGoogleUseCase(
        gh<_i186.AuthRepository>(),
      ),
    );
    gh.lazySingleton<_i220.ContinueAsGuestUseCase>(
      () => registerModule.provideContinueAsGuestUseCase(
        gh<_i186.AuthRepository>(),
      ),
    );
    gh.lazySingleton<_i107.UpdateUserPreferencesUseCase>(
      () => registerModule.provideUpdateUserPreferencesUseCase(
        gh<_i186.AuthRepository>(),
      ),
    );
    gh.factory<_i120.CvmFinancialsBloc>(
      () => _i120.CvmFinancialsBloc(gh<_i344.MarketIntelligenceRepository>()),
    );
    gh.lazySingleton<_i967.LoadFinancials>(
      () => registerModule.provideLoadFinancials(
        gh<_i344.MarketIntelligenceRepository>(),
      ),
    );
    gh.lazySingleton<_i967.LoadFiiInsight>(
      () => registerModule.provideLoadFiiInsight(
        gh<_i344.MarketIntelligenceRepository>(),
      ),
    );
    gh.lazySingleton<_i967.SearchScreener>(
      () => registerModule.provideSearchScreener(
        gh<_i344.MarketIntelligenceRepository>(),
      ),
    );
    gh.lazySingleton<_i967.LoadTickerFundamentals>(
      () => registerModule.provideLoadTickerFundamentals(
        gh<_i344.MarketIntelligenceRepository>(),
      ),
    );
    gh.lazySingleton<_i967.LoadPortfolioFundamentals>(
      () => registerModule.provideLoadPortfolioFundamentals(
        gh<_i344.MarketIntelligenceRepository>(),
      ),
    );
    gh.lazySingleton<_i710.LoadOwnership>(
      () => registerModule.provideLoadOwnership(
        gh<_i344.MarketIntelligenceRepository>(),
      ),
    );
    gh.lazySingleton<_i710.LoadOptions>(
      () => registerModule.provideLoadOptions(
        gh<_i344.MarketIntelligenceRepository>(),
      ),
    );
    gh.lazySingleton<_i710.LoadOptionChain>(
      () => registerModule.provideLoadOptionChain(
        gh<_i344.MarketIntelligenceRepository>(),
      ),
    );
    gh.lazySingleton<_i816.RecordTransactionUseCase>(
      () => registerModule.provideRecordTransactionUseCase(
        gh<_i16.PortfolioRepository>(),
        gh<_i1057.PortfolioValuationService>(),
        gh<_i771.CustomCurveEngine>(),
      ),
    );
    gh.factory<_i869.JourneyHabitsCubit>(
      () => _i869.JourneyHabitsCubit(
        gh<_i206.BuildHabits>(),
        gh<_i609.JourneySettingsRepository>(),
        gh<_i510.DevicePreferences>(),
      ),
    );
    gh.factory<_i1021.JourneyTopsCubit>(
      () => _i1021.JourneyTopsCubit(
        gh<_i401.BuildJourney>(),
        gh<_i273.LoadJourneyCandles>(),
      ),
    );
    gh.factory<_i104.DividendsLedgerBloc>(
      () => _i104.DividendsLedgerBloc(
        gh<_i1064.DividendLedgerService>(),
        gh<_i512.LoadDividendEvents>(),
      ),
    );
    gh.factory<_i969.SmartImportBloc>(
      () => _i969.SmartImportBloc(
        gh<_i595.AiImportExportRepository>(),
        gh<_i579.ImportDeduplicationService>(),
        gh<_i816.RecordTransactionUseCase>(),
        gh<_i16.PortfolioRepository>(),
        gh<_i472.PortfolioCommandCoordinator>(),
        gh<_i133.TransferFiles>(),
        gh<_i633.ImportPresetRegistry>(),
      ),
    );
    gh.factory<_i772.JourneyRecallCubit>(
      () => _i772.JourneyRecallCubit(
        gh<_i510.DevicePreferences>(),
        gh<_i609.JourneySettingsRepository>(),
      ),
    );
    gh.lazySingleton<_i749.PlanStatementRepository>(
      () => _i97.PlanStatementRepositoryImpl(gh<_i1052.PlanStatementApi>()),
    );
    gh.factory<_i817.ExploreCatalogBloc>(
      () => _i817.ExploreCatalogBloc(
        gh<_i93.QueryExploreCatalog>(),
        gh<_i967.SearchScreener>(),
        gh<_i187.LoadExploreProfiles>(),
      ),
    );
    gh.lazySingleton<_i630.SignOutUseCase>(
      () => registerModule.provideSignOutUseCase(
        gh<_i186.AuthRepository>(),
        gh<_i70.PushDeviceOwner>(),
        gh<_i70.UnregisterPushDevice>(),
        gh<_i592.PushService>(),
      ),
    );
    gh.lazySingleton<_i281.CompareSecurities>(
      () => registerModule.provideComparison(
        gh<_i187.LoadExploreProfiles>(),
        gh<_i344.MarketIntelligenceRepository>(),
      ),
    );
    gh.lazySingleton<_i22.PortfolioBloc>(
      () => _i22.PortfolioBloc(
        gh<_i16.PortfolioRepository>(),
        gh<_i18.MarketQuotesRepository>(),
        gh<_i1057.PortfolioValuationService>(),
        gh<_i816.RecordTransactionUseCase>(),
        gh<_i990.SaveClassTargetsUseCase>(),
        gh<_i472.PortfolioCommandCoordinator>(),
      ),
    );
    gh.lazySingleton<_i669.AuthBloc>(
      () => _i669.AuthBloc(
        gh<_i186.AuthRepository>(),
        gh<_i100.SignInWithGoogleUseCase>(),
        gh<_i220.ContinueAsGuestUseCase>(),
        gh<_i630.SignOutUseCase>(),
      ),
    );
    gh.factory<_i94.PlanStatementBloc>(
      () => _i94.PlanStatementBloc(
        gh<_i749.PlanStatementRepository>(),
        gh<_i133.TransferFiles>(),
        gh<_i472.PortfolioCommandCoordinator>(),
      ),
    );
    gh.factory<_i484.PlanRevertBloc>(
      () => _i484.PlanRevertBloc(
        gh<_i749.PlanStatementRepository>(),
        gh<_i472.PortfolioCommandCoordinator>(),
      ),
    );
    gh.factory<_i997.ExploreComparisonBloc>(
      () => _i997.ExploreComparisonBloc(gh<_i281.CompareSecurities>()),
    );
    return this;
  }
}

class _$RegisterModule extends _i919.RegisterModule {}
