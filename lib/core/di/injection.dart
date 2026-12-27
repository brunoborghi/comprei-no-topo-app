import 'package:dio/dio.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/benchmark_api.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/benchmark_history.dart';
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
  getIt.registerLazySingleton<LoadBenchmarkHistory>(
    () => BenchmarkApi(getIt<Dio>()).load,
  );
}
