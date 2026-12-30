import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/magic_number_service.dart';
import 'package:comprei_no_topo_app/features/journey/domain/repositories/journey_settings_repository.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_habits.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_income_trail.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_journey.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/load_journey_candles.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/prepare_month_closing.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_bloc.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_habits_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_income_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_recall_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_tops_cubit.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';

/// Os motores da Travessia como o app os registra, sobre [market] e [settings].
/// Quem chama limpa o `getIt`.
void registerJourney({
  required LiveMarketRepository market,
  required JourneySettingsRepository settings,
  DevicePreferences? preferences,
}) {
  const build = BuildJourney();
  final candles = LoadJourneyCandles(
    LoadMarketCandles(market),
    generation: () => 1,
  );
  getIt
    ..registerSingleton(candles)
    ..registerFactory(() => JourneyBloc(build))
    ..registerFactory(() => JourneyTopsCubit(build, candles))
    ..registerFactory(
      () => JourneyIncomeCubit(
        BuildIncomeTrail(const MagicNumberService()),
        settings,
      ),
    );
  if (preferences != null) {
    getIt
      ..registerFactory(() => JourneyRecallCubit(preferences, settings))
      ..registerFactory(
        () => JourneyHabitsCubit(
          BuildHabits(PrepareMonthClosing(const MagicNumberService())),
          settings,
          preferences,
        ),
      );
  }
}
