// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:cloud_firestore/cloud_firestore.dart' as _i974;
import 'package:comprei_no_topo_app/core/di/register_module.dart' as _i919;
import 'package:comprei_no_topo_app/core/network/api_health_service.dart'
    as _i412;
import 'package:comprei_no_topo_app/core/network/cnt_auth_client.dart' as _i722;
import 'package:comprei_no_topo_app/core/preferences/device_preferences_store.dart'
    as _i1020;
import 'package:comprei_no_topo_app/core/preferences/macro_strip_store.dart'
    as _i515;
import 'package:comprei_no_topo_app/core/presentation/cubit/a11y_cubit.dart'
    as _i1023;
import 'package:comprei_no_topo_app/core/presentation/cubit/api_health_cubit.dart'
    as _i149;
import 'package:comprei_no_topo_app/core/presentation/cubit/page_size_cubit.dart'
    as _i951;
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart'
    as _i989;
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart'
    as _i690;
import 'package:comprei_no_topo_app/features/admin/data/admin_dividend_remote_datasource.dart'
    as _i370;
import 'package:comprei_no_topo_app/features/admin/data/repositories/admin_dividend_repository_impl.dart'
    as _i291;
import 'package:comprei_no_topo_app/features/admin/domain/repositories/admin_dividend_repository.dart'
    as _i389;
import 'package:comprei_no_topo_app/features/admin/presentation/cubit/dividend_reconciliation_cubit.dart'
    as _i236;
import 'package:comprei_no_topo_app/features/ai_import_export/data/repositories/ai_import_export_repository_impl.dart'
    as _i80;
import 'package:comprei_no_topo_app/features/ai_import_export/data/services/local_file_parser_and_exporter.dart'
    as _i233;
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/ai_import_export_repository.dart'
    as _i595;
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/import_deduplication_service.dart'
    as _i579;
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/import_preset_detector.dart'
    as _i633;
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/portfolio_export_service.dart'
    as _i694;
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart'
    as _i278;
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/smart_import_bloc.dart'
    as _i969;
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/cubit/portfolio_export_cubit.dart'
    as _i645;
import 'package:comprei_no_topo_app/features/assets/domain/services/custom_curve_engine.dart'
    as _i701;
import 'package:comprei_no_topo_app/features/assets/domain/services/security_valuation_service.dart'
    as _i618;
import 'package:comprei_no_topo_app/features/assets/domain/usecases/accrue_yield_curve_usecase.dart'
    as _i472;
import 'package:comprei_no_topo_app/features/assets/domain/usecases/compute_valuation_usecase.dart'
    as _i300;
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/cvm_financials_cubit.dart'
    as _i11;
import 'package:comprei_no_topo_app/features/assets/presentation/cubit/security_raiox_cubit.dart'
    as _i175;
import 'package:comprei_no_topo_app/features/auth/data/datasources/auth_local_datasource.dart'
    as _i327;
import 'package:comprei_no_topo_app/features/auth/data/datasources/auth_remote_datasource.dart'
    as _i711;
import 'package:comprei_no_topo_app/features/auth/data/repositories/auth_repository_impl.dart'
    as _i1061;
import 'package:comprei_no_topo_app/features/auth/domain/repositories/auth_repository.dart'
    as _i186;
import 'package:comprei_no_topo_app/features/auth/domain/usecases/sign_in_with_google_usecase.dart'
    as _i100;
import 'package:comprei_no_topo_app/features/auth/domain/usecases/sign_out_usecase.dart'
    as _i630;
import 'package:comprei_no_topo_app/features/auth/domain/usecases/update_user_preferences_usecase.dart'
    as _i107;
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart'
    as _i669;
import 'package:comprei_no_topo_app/features/dividends/data/datasources/ledger_remote_datasource.dart'
    as _i121;
import 'package:comprei_no_topo_app/features/dividends/data/repositories/ledger_repository_impl.dart'
    as _i590;
import 'package:comprei_no_topo_app/features/dividends/data/services/ledger_file_saver_impl.dart'
    as _i373;
import 'package:comprei_no_topo_app/features/dividends/domain/repositories/ledger_repository.dart'
    as _i1022;
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart'
    as _i58;
import 'package:comprei_no_topo_app/features/dividends/domain/services/ledger_csv_export_service.dart'
    as _i745;
import 'package:comprei_no_topo_app/features/dividends/presentation/cubit/dividends_ledger_cubit.dart'
    as _i185;
import 'package:comprei_no_topo_app/features/dividends/presentation/cubit/ledger_cubit.dart'
    as _i657;
import 'package:comprei_no_topo_app/features/explore_fire_tax/data/datasources/tax_report_remote_datasource.dart'
    as _i19;
import 'package:comprei_no_topo_app/features/explore_fire_tax/data/repositories/tax_report_repository_impl.dart'
    as _i403;
import 'package:comprei_no_topo_app/features/explore_fire_tax/data/services/tax_file_transfer_service_impl.dart'
    as _i253;
import 'package:comprei_no_topo_app/features/explore_fire_tax/data/services/tax_pdf_generator_service_impl.dart'
    as _i606;
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/repositories/tax_report_repository.dart'
    as _i13;
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_catalog_service.dart'
    as _i976;
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart'
    as _i211;
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/explore_cubit.dart'
    as _i635;
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/fire_simulator_cubit.dart'
    as _i566;
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/tax_report_cubit.dart'
    as _i430;
import 'package:comprei_no_topo_app/features/market_news/data/datasources/market_remote_datasource.dart'
    as _i242;
import 'package:comprei_no_topo_app/features/market_news/data/datasources/market_snapshots_firestore_datasource.dart'
    as _i1063;
import 'package:comprei_no_topo_app/features/market_news/data/repositories/live_market_repository_impl.dart'
    as _i313;
import 'package:comprei_no_topo_app/features/market_news/data/repositories/market_intelligence_repository_impl.dart'
    as _i861;
import 'package:comprei_no_topo_app/features/market_news/data/repositories/market_quotes_repository_impl.dart'
    as _i931;
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart'
    as _i277;
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart'
    as _i344;
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_quotes_repository.dart'
    as _i706;
import 'package:comprei_no_topo_app/features/market_news/domain/services/technical_indicators_service.dart'
    as _i1067;
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/live_market_bloc.dart'
    as _i114;
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_intelligence_cubit.dart'
    as _i577;
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_search_bloc.dart'
    as _i557;
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/news_focus_bloc.dart'
    as _i1024;
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/price_alerts_bloc.dart'
    as _i996;
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/benchmark_api.dart'
    as _i90;
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart'
    as _i941;
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_local_datasource.dart'
    as _i312;
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_remote_datasource.dart'
    as _i715;
import 'package:comprei_no_topo_app/features/portfolio/data/repositories/portfolio_repository_impl.dart'
    as _i227;
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/benchmark_history.dart'
    as _i797;
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart'
    as _i15;
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart'
    as _i1057;
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/record_transaction_usecase.dart'
    as _i816;
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/save_class_targets_usecase.dart'
    as _i990;
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/benchmark_cubit.dart'
    as _i964;
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart'
    as _i22;
import 'package:comprei_no_topo_app/features/portfolio/presentation/cubit/overview_market_pulse_cubit.dart'
    as _i356;
import 'package:comprei_no_topo_app/features/risk_cerrado/data/repositories/cerrado_notes_repository_impl.dart'
    as _i184;
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/repositories/cerrado_notes_repository.dart'
    as _i23;
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart'
    as _i410;
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/cubit/risk_cerrado_cubit.dart'
    as _i963;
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
    await gh.lazySingletonAsync<_i460.SharedPreferences>(
      () => registerModule.provideSharedPreferences(),
      preResolve: true,
    );
    gh.lazySingleton<_i59.FirebaseAuth>(
      () => registerModule.provideFirebaseAuth(),
    );
    gh.lazySingleton<_i974.FirebaseFirestore>(
      () => registerModule.provideFirestore(),
    );
    gh.lazySingleton<_i701.CustomCurveEngine>(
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
    gh.lazySingleton<_i410.RiskCerradoService>(
      () => registerModule.provideRiskCerradoService(),
    );
    gh.lazySingleton<_i1067.TechnicalIndicatorsService>(
      () => registerModule.provideTechnicalIndicatorsService(),
    );
    gh.lazySingleton<_i1067.PriceAlertEvaluatorService>(
      () => registerModule.providePriceAlertEvaluatorService(),
    );
    gh.lazySingleton<_i211.FireProjectionService>(
      () => registerModule.provideFireProjectionService(),
    );
    gh.lazySingleton<_i976.ExploreCatalogService>(
      () => registerModule.provideExploreCatalogService(),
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
    gh.lazySingleton<_i745.LedgerCsvExportService>(
      () => registerModule.provideLedgerCsvExportService(),
    );
    gh.lazySingleton<_i13.TaxFileTransferService>(
      () => const _i253.TaxFileTransferServiceImpl(),
    );
    gh.lazySingleton<_i233.LocalFileParserAndExporter>(
      () =>
          _i233.LocalFileParserAndExporter(gh<_i694.PortfolioExportService>()),
    );
    gh.lazySingleton<_i1022.LedgerFileSaver>(
      () => const _i373.LedgerFileSaverImpl(),
    );
    gh.lazySingleton<_i13.TaxPdfGeneratorService>(
      () => const _i606.TaxPdfGeneratorServiceImpl(),
    );
    gh.lazySingleton<_i300.ComputeValuationUseCase>(
      () => registerModule.provideComputeValuationUseCase(
        gh<_i618.SecurityValuationService>(),
      ),
    );
    gh.factory<_i185.DividendsLedgerCubit>(
      () => _i185.DividendsLedgerCubit(
        gh<_i58.DividendsAnalyticsService>(),
        gh<_i706.MarketQuotesRepository>(),
      ),
    );
    gh.lazySingleton<_i472.AccrueYieldCurveUseCase>(
      () => registerModule.provideAccrueYieldCurveUseCase(
        gh<_i701.CustomCurveEngine>(),
      ),
    );
    gh.lazySingleton<_i711.AuthRemoteDataSource>(
      () => _i711.AuthRemoteDataSourceImpl(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
      ),
    );
    gh.lazySingleton<_i715.PortfolioRemoteDataSource>(
      () => _i715.PortfolioRemoteDataSourceImpl(gh<_i974.FirebaseFirestore>()),
    );
    gh.lazySingleton<_i1023.A11yCubit>(
      () => _i1023.A11yCubit(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i951.PageSizeCubit>(
      () => _i951.PageSizeCubit(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i989.PrivacyCubit>(
      () => _i989.PrivacyCubit(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i690.ThemeCubit>(
      () => _i690.ThemeCubit(gh<_i460.SharedPreferences>()),
    );
    gh.factoryParam<
      _i964.BenchmarkCubit,
      _i797.BenchmarkHistoryCallback,
      dynamic
    >((_load, _) => _i964.BenchmarkCubit(_load));
    gh.lazySingleton<_i361.Dio>(
      () => registerModule.provideDio(gh<_i59.FirebaseAuth>()),
    );
    gh.lazySingleton<_i312.PortfolioLocalDataSource>(
      () => _i312.PortfolioLocalDataSourceImpl(gh<_i460.SharedPreferences>()),
    );
    gh.factory<_i566.FireSimulatorCubit>(
      () => _i566.FireSimulatorCubit(gh<_i211.FireProjectionService>()),
    );
    gh.lazySingleton<_i595.AiImportExportRepository>(
      () => _i80.AiImportExportRepositoryImpl(
        gh<_i361.Dio>(),
        gh<_i233.LocalFileParserAndExporter>(),
      ),
    );
    gh.lazySingleton<_i1020.DevicePreferencesStore>(
      () => _i1020.SharedPreferencesDeviceStore(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i23.CerradoNotesRepository>(
      () => _i184.CerradoNotesRepositoryImpl(
        gh<_i460.SharedPreferences>(),
        gh<_i974.FirebaseFirestore>(),
      ),
    );
    gh.lazySingleton<_i1063.MarketSnapshotsFirestoreDataSource>(
      () => _i1063.MarketSnapshotsFirestoreDataSource(
        gh<_i974.FirebaseFirestore>(),
      ),
    );
    gh.lazySingleton<_i327.AuthLocalDataSource>(
      () => _i327.AuthLocalDataSourceImpl(gh<_i460.SharedPreferences>()),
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
    gh.factory<_i1024.NewsFocusBloc>(
      () => _i1024.NewsFocusBloc(gh<_i277.LiveMarketRepository>()),
    );
    gh.lazySingleton<_i941.PortfolioApiDataSource>(
      () => _i941.PortfolioApiDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i121.LedgerRemoteDataSource>(
      () => _i121.LedgerRemoteDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i797.BenchmarkHistoryLoader>(
      () => _i90.BenchmarkApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i996.PriceAlertsBloc>(
      () => _i996.PriceAlertsBloc(
        gh<_i277.LiveMarketRepository>(),
        gh<_i1067.PriceAlertEvaluatorService>(),
      ),
    );
    gh.lazySingleton<_i242.MarketRemoteDataSource>(
      () => _i242.MarketRemoteDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.factory<_i963.RiskCerradoCubit>(
      () => _i963.RiskCerradoCubit(
        gh<_i410.RiskCerradoService>(),
        gh<_i23.CerradoNotesRepository>(),
      ),
    );
    gh.factory<_i356.OverviewMarketPulseCubit>(
      () => _i356.OverviewMarketPulseCubit(gh<_i277.LiveMarketRepository>()),
    );
    gh.lazySingleton<_i515.MacroStripStore>(
      () => _i515.MacroStripStore(gh<_i1020.DevicePreferencesStore>()),
    );
    gh.lazySingleton<_i412.ApiHealthService>(
      () => _i412.ApiHealthService(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i19.TaxReportRemoteDataSource>(
      () => _i19.TaxReportRemoteDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i370.AdminDividendRemoteDataSource>(
      () => _i370.AdminDividendRemoteDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i15.PortfolioRepository>(
      () => _i227.PortfolioRepositoryImpl(
        gh<_i312.PortfolioLocalDataSource>(),
        gh<_i715.PortfolioRemoteDataSource>(),
        gh<_i941.PortfolioApiDataSource>(),
      ),
    );
    gh.lazySingleton<_i706.MarketQuotesRepository>(
      () =>
          _i931.MarketQuotesRepositoryImpl(gh<_i242.MarketRemoteDataSource>()),
    );
    gh.lazySingleton<_i186.AuthRepository>(
      () => _i1061.AuthRepositoryImpl(
        gh<_i711.AuthRemoteDataSource>(),
        gh<_i327.AuthLocalDataSource>(),
        gh<_i722.CntApiAuthClient>(),
      ),
    );
    gh.lazySingleton<_i389.AdminDividendRepository>(
      () => _i291.AdminDividendRepositoryImpl(
        gh<_i370.AdminDividendRemoteDataSource>(),
      ),
    );
    gh.factory<_i236.DividendReconciliationCubit>(
      () => _i236.DividendReconciliationCubit(
        gh<_i389.AdminDividendRepository>(),
      ),
    );
    gh.factory<_i278.AiAnalystBloc>(
      () => _i278.AiAnalystBloc(gh<_i595.AiImportExportRepository>()),
    );
    gh.factory<_i645.PortfolioExportCubit>(
      () => _i645.PortfolioExportCubit(gh<_i595.AiImportExportRepository>()),
    );
    gh.lazySingleton<_i1022.LedgerRepository>(
      () => _i590.LedgerRepositoryImpl(gh<_i121.LedgerRemoteDataSource>()),
    );
    gh.lazySingleton<_i149.ApiHealthCubit>(
      () => _i149.ApiHealthCubit(gh<_i412.ApiHealthService>()),
    );
    gh.lazySingleton<_i816.RecordTransactionUseCase>(
      () => registerModule.provideRecordTransactionUseCase(
        gh<_i15.PortfolioRepository>(),
        gh<_i1057.PortfolioValuationService>(),
        gh<_i701.CustomCurveEngine>(),
      ),
    );
    gh.lazySingleton<_i13.TaxReportRepository>(
      () => _i403.TaxReportRepositoryImpl(gh<_i19.TaxReportRemoteDataSource>()),
    );
    gh.lazySingleton<_i344.MarketIntelligenceRepository>(
      () => _i861.MarketIntelligenceRepositoryImpl(
        gh<_i242.MarketRemoteDataSource>(),
        gh<_i1063.MarketSnapshotsFirestoreDataSource>(),
      ),
    );
    gh.factory<_i11.CvmFinancialsCubit>(
      () => _i11.CvmFinancialsCubit(gh<_i344.MarketIntelligenceRepository>()),
    );
    gh.factory<_i577.MarketIntelligenceCubit>(
      () => _i577.MarketIntelligenceCubit(
        gh<_i344.MarketIntelligenceRepository>(),
      ),
    );
    gh.lazySingleton<_i990.SaveClassTargetsUseCase>(
      () => registerModule.provideSaveClassTargetsUseCase(
        gh<_i15.PortfolioRepository>(),
      ),
    );
    gh.lazySingleton<_i100.SignInWithGoogleUseCase>(
      () => registerModule.provideSignInWithGoogleUseCase(
        gh<_i186.AuthRepository>(),
      ),
    );
    gh.lazySingleton<_i630.SignOutUseCase>(
      () => registerModule.provideSignOutUseCase(gh<_i186.AuthRepository>()),
    );
    gh.lazySingleton<_i107.UpdateUserPreferencesUseCase>(
      () => registerModule.provideUpdateUserPreferencesUseCase(
        gh<_i186.AuthRepository>(),
      ),
    );
    gh.factory<_i657.LedgerCubit>(
      () => _i657.LedgerCubit(
        gh<_i1022.LedgerRepository>(),
        gh<_i745.LedgerCsvExportService>(),
        gh<_i1022.LedgerFileSaver>(),
      ),
    );
    gh.factory<_i114.LiveMarketBloc>(
      () => _i114.LiveMarketBloc(
        gh<_i277.LiveMarketRepository>(),
        gh<_i706.MarketQuotesRepository>(),
        gh<_i515.MacroStripStore>(),
      ),
    );
    gh.factory<_i175.SecurityRaioXCubit>(
      () => _i175.SecurityRaioXCubit(
        gh<_i706.MarketQuotesRepository>(),
        gh<_i300.ComputeValuationUseCase>(),
      ),
    );
    gh.factory<_i557.MarketSearchBloc>(
      () => _i557.MarketSearchBloc(gh<_i706.MarketQuotesRepository>()),
    );
    gh.factory<_i635.ExploreCubit>(
      () => _i635.ExploreCubit(
        gh<_i706.MarketQuotesRepository>(),
        gh<_i344.MarketIntelligenceRepository>(),
      ),
    );
    gh.factory<_i969.SmartImportBloc>(
      () => _i969.SmartImportBloc(
        gh<_i595.AiImportExportRepository>(),
        gh<_i579.ImportDeduplicationService>(),
        gh<_i816.RecordTransactionUseCase>(),
        gh<_i15.PortfolioRepository>(),
        gh<_i633.ImportPresetRegistry>(),
      ),
    );
    gh.factory<_i430.TaxReportCubit>(
      () => _i430.TaxReportCubit(
        gh<_i13.TaxReportRepository>(),
        gh<_i13.TaxPdfGeneratorService>(),
        gh<_i13.TaxFileTransferService>(),
      ),
    );
    gh.lazySingleton<_i22.PortfolioBloc>(
      () => _i22.PortfolioBloc(
        gh<_i15.PortfolioRepository>(),
        gh<_i706.MarketQuotesRepository>(),
        gh<_i1057.PortfolioValuationService>(),
        gh<_i816.RecordTransactionUseCase>(),
        gh<_i990.SaveClassTargetsUseCase>(),
        gh<_i1020.DevicePreferencesStore>(),
      ),
    );
    gh.lazySingleton<_i669.AuthBloc>(
      () => _i669.AuthBloc(
        gh<_i186.AuthRepository>(),
        gh<_i100.SignInWithGoogleUseCase>(),
        gh<_i630.SignOutUseCase>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i919.RegisterModule {}
